/*
 * Copyright (c) 2010-2024 OTClient <https://github.com/edubart/otclient>
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 * THE SOFTWARE.
 */

#include <framework/core/eventdispatcher.h>
#include <framework/util/crypt.h>

#include <algorithm>
#include <cctype>
#include <cstdio>
#include <cstdlib>
#include <utility>

#include "protocolhttp.h"

namespace {

std::string toLowerAscii(std::string value)
{
    std::transform(value.begin(), value.end(), value.begin(),
                   [](unsigned char ch) { return static_cast<char>(std::tolower(ch)); });
    return value;
}

std::string trimAscii(const std::string& value)
{
    const size_t first = value.find_first_not_of(" \t\r\n");
    if (first == std::string::npos)
        return "";
    const size_t last = value.find_last_not_of(" \t\r\n");
    return value.substr(first, last - first + 1);
}

std::string sanitizeUriQuery(const std::string& rawQuery)
{
    const size_t qPos = rawQuery.find('?');
    const std::string pathPart = (qPos == std::string::npos) ? rawQuery : rawQuery.substr(0, qPos);
    const std::string queryPart = (qPos == std::string::npos) ? "" : rawQuery.substr(qPos);

    std::string encoded;
    encoded.reserve(pathPart.size() + 16);
    for (unsigned char ch : pathPart) {
        if (ch == ' ' || ch < 0x20 || ch >= 0x7f) {
            char buf[4];
            std::snprintf(buf, sizeof(buf), "%%%02X", static_cast<unsigned int>(ch));
            encoded.append(buf);
        } else {
            encoded.push_back(static_cast<char>(ch));
        }
    }
    encoded.append(queryPart);
    return encoded;
}

int parseHttpStatusCode(const std::string& headers)
{
    const size_t lineEnd = headers.find("\r\n");
    const std::string statusLine = (lineEnd == std::string::npos) ? headers : headers.substr(0, lineEnd);
    const size_t sp1 = statusLine.find(' ');
    if (sp1 == std::string::npos)
        return 0;
    const size_t codeStart = statusLine.find_first_not_of(' ', sp1);
    if (codeStart == std::string::npos)
        return 0;
    return static_cast<int>(std::strtol(statusLine.c_str() + codeStart, nullptr, 10));
}

bool startsWithCI(const std::string& value, const std::string& prefix)
{
    if (value.size() < prefix.size())
        return false;
    for (size_t i = 0; i < prefix.size(); ++i) {
        if (std::tolower(static_cast<unsigned char>(value[i])) != std::tolower(static_cast<unsigned char>(prefix[i])))
            return false;
    }
    return true;
}

bool isRedirectStatusCode(const int status)
{
    return status == 301 || status == 302 || status == 303 || status == 307 || status == 308;
}

std::string findHeaderValueCI(const std::string& headers, const std::string& lowerHeaderName)
{
    size_t pos = 0;
    while (pos < headers.size()) {
        const size_t lineEnd = headers.find("\r\n", pos);
        const size_t nextPos = (lineEnd == std::string::npos) ? headers.size() : (lineEnd + 2);
        const std::string line = headers.substr(pos, (lineEnd == std::string::npos) ? std::string::npos : (lineEnd - pos));
        const size_t colon = line.find(':');
        if (colon != std::string::npos) {
            if (toLowerAscii(trimAscii(line.substr(0, colon))) == lowerHeaderName) {
                return trimAscii(line.substr(colon + 1));
            }
        }
        pos = nextPos;
    }
    return "";
}

bool decodeChunkedBody(const std::string& raw, std::string& out)
{
    out.clear();
    size_t pos = 0;
    const size_t total = raw.size();
    while (pos < total) {
        const size_t lineEnd = raw.find('\n', pos);
        if (lineEnd == std::string::npos)
            return false;

        std::string sizeLine = raw.substr(pos, lineEnd - pos);
        if (!sizeLine.empty() && sizeLine.back() == '\r')
            sizeLine.pop_back();

        const size_t semi = sizeLine.find(';');
        if (semi != std::string::npos)
            sizeLine.resize(semi);
        sizeLine = trimAscii(sizeLine);
        if (sizeLine.empty())
            return false;

        size_t chunkSize = 0;
        for (unsigned char ch : sizeLine) {
            chunkSize <<= 4;
            if (ch >= '0' && ch <= '9')
                chunkSize |= static_cast<size_t>(ch - '0');
            else if (ch >= 'a' && ch <= 'f')
                chunkSize |= static_cast<size_t>(ch - 'a' + 10);
            else if (ch >= 'A' && ch <= 'F')
                chunkSize |= static_cast<size_t>(ch - 'A' + 10);
            else
                return false;
        }

        pos = lineEnd + 1;
        if (chunkSize == 0)
            return true;

        if (chunkSize > total - pos)
            return false;

        out.append(raw, pos, chunkSize);
        pos += chunkSize;

        if (pos < total && raw[pos] == '\r')
            ++pos;
        if (pos < total && raw[pos] == '\n')
            ++pos;
        else if (pos < total)
            return false;
    }
    return false;
}

} // namespace

Http g_http;

void Http::init()
{
    m_working = true;
    m_thread = std::thread([this] { m_ios.run(); });
}

void Http::terminate()
{
    if (!m_working)
        return;
    m_working = false;
    for (const auto& ws : m_websockets) {
        ws.second->close();
    }
    for (const auto& op : m_operations) {
        if (const auto& session = op.second->session.lock())
            session->close();
    }
    m_guard.reset();
    if (!m_thread.joinable()) {
        stdext::millisleep(100);
        m_ios.stop();
    }
    m_thread.join();
}

int Http::get(const std::string& url, int timeout)
{
    if (!timeout) // lua is not working with default values
        timeout = 5;
    int operationId = m_operationId++;

    asio::post(m_ios, [&, url, timeout, operationId] {
        auto result = std::make_shared<HttpResult>();
        result->url = url;
        result->operationId = operationId;
        m_operations[operationId] = result;
        const auto& session = std::make_shared<HttpSession>(m_ios, url, m_userAgent, m_enable_time_out_on_read_write, m_custom_header, timeout,
                                                     false, true, result, [this, operationId](HttpResult_ptr result) {
            bool finished = result->finished;
            g_dispatcher.addEvent([result, finished] {
                if (!finished) {
                    g_lua.callGlobalField("g_http", "onGetProgress", result->operationId, result->url, result->progress);
                    return;
                }
                g_lua.callGlobalField("g_http", "onGet", result->operationId, result->url, result->error, result->response);
            });
            if (finished) {
                m_operations.erase(operationId);
            }
        });
        result->session = session;
        session->start();
    });

    return operationId;
}

int Http::post(const std::string& url, const std::string& data, int timeout, bool isJson, bool checkContentLength)
{
    if (!timeout) // lua is not working with default values
        timeout = 5;
    if (data.empty()) {
        g_logger.error(stdext::format("Invalid post request for %s, empty data, use get instead", url));
        return -1;
    }

    int operationId = m_operationId++;
    asio::post(m_ios, [&, url, data, timeout, isJson, checkContentLength, operationId] {
        auto result = std::make_shared<HttpResult>();
        result->url = url;
        result->operationId = operationId;
        result->postData = data;
        m_operations[operationId] = result;
        const auto& session = std::make_shared<HttpSession>(m_ios, url, m_userAgent, m_enable_time_out_on_read_write, m_custom_header, timeout,
                                                     isJson, checkContentLength, result, [this, operationId](HttpResult_ptr result) {
            bool finished = result->finished;
            g_dispatcher.addEvent([result, finished] {
                if (!finished) {
                    g_lua.callGlobalField("g_http", "onPostProgress", result->operationId, result->url, result->progress);
                    return;
                }
                g_lua.callGlobalField("g_http", "onPost", result->operationId, result->url, result->error, result->response);
            });
            if (finished) {
                m_operations.erase(operationId);
            }
        });
        result->session = session;
        session->start();
    });
    return operationId;
}

int Http::download(const std::string& url, const std::string& path, int timeout)
{
    if (!timeout) // lua is not working with default values
        timeout = 5;

    int operationId = m_operationId++;
    asio::post(m_ios, [&, url, path, timeout, operationId] {
        auto result = std::make_shared<HttpResult>();
        result->url = url;
        result->operationId = operationId;
        m_operations[operationId] = result;
        const auto& session = std::make_shared<HttpSession>(m_ios, url, m_userAgent, m_enable_time_out_on_read_write, m_custom_header, timeout,
                                                     false, true, result, [&, path](HttpResult_ptr result) {
            if (!result->finished) {
                g_dispatcher.addEvent([result] {
                    g_lua.callGlobalField("g_http", "onDownloadProgress", result->operationId, result->url, result->progress, result->speed);
                });
                return;
            }

            auto checksum = g_crypt.crc32(result->response, false);
            g_dispatcher.addEvent([this, result, path, checksum] {
                if (result->error.empty()) {
                    if (!path.empty() && path[0] == '/')
                        m_downloads[path.substr(1)] = result;
                    else
                        m_downloads[path] = result;
                }
                g_lua.callGlobalField("g_http", "onDownload", result->operationId, result->url, result->error, path, checksum);
            });

            m_operations.erase(operationId);
        });
        result->session = session;
        session->start();
    });

    return operationId;
}

int Http::ws(const std::string& url, int timeout)
{
    if (!timeout) // lua is not working with default values
        timeout = 5;
    int operationId = m_operationId++;

    asio::post(m_ios, [&, url, timeout, operationId] {
        auto result = std::make_shared<HttpResult>();
        result->url = url;
        result->operationId = operationId;
        m_operations[operationId] = result;
        const auto& session = std::make_shared<WebsocketSession>(m_ios, url, m_userAgent, m_enable_time_out_on_read_write, timeout, result, [&, result](WebsocketCallbackType type, std::string message) {
            g_dispatcher.addEvent([result, type, message] {
                if (type == WebsocketCallbackType::OPEN) {
                    g_lua.callGlobalField("g_http", "onWsOpen", result->operationId, message);
                } else if (type == WebsocketCallbackType::MESSAGE) {
                    g_lua.callGlobalField("g_http", "onWsMessage", result->operationId, message);
                } else if (type == WebsocketCallbackType::CLOSE) {
                    g_lua.callGlobalField("g_http", "onWsClose", result->operationId, message);
                } else if (type == WebsocketCallbackType::ERROR_) {
                    g_lua.callGlobalField("g_http", "onWsError", result->operationId, message);
                }
            });
            if (type == WebsocketCallbackType::CLOSE) {
                m_websockets.erase(result->operationId);
            }
        });
        m_websockets[result->operationId] = session;
        session->start();
    });

    return operationId;
}

bool Http::wsSend(int operationId, const std::string& message)
{
    asio::post(m_ios, [&, operationId, message] {
        const auto wit = m_websockets.find(operationId);
        if (wit == m_websockets.end()) {
            return;
        }
        wit->second->send(message);
    });
    return true;
}

bool Http::wsClose(const int operationId)
{
    cancel(operationId);
    return true;
}

bool Http::cancel(int id)
{
    asio::post(m_ios, [&, id] {
        const auto wit = m_websockets.find(id);
        if (wit != m_websockets.end()) {
            wit->second->close();
        }
        const auto it = m_operations.find(id);
        if (it == m_operations.end())
            return;
        if (it->second->canceled)
            return;
        const auto& session = it->second->session.lock();
        if (session)
            session->close();
    });
    return true;
}

void HttpSession::start()
{
    instance_uri = parseURI(m_url);
    if (instance_uri.domain.empty()) {
        onError("HttpSession invalid URL: " + m_url);
        return;
    }

    const bool isHttps = (toLowerAscii(instance_uri.protocol) == "https" || instance_uri.port == "443");
    const std::string hostHeader = ((isHttps && instance_uri.port == "443") || (!isHttps && instance_uri.port == "80"))
        ? instance_uri.domain
        : (instance_uri.domain + ":" + instance_uri.port);
    const std::string safeQuery = sanitizeUriQuery(instance_uri.query);

    const asio::ip::tcp::resolver::query query_resolver(instance_uri.domain, instance_uri.port);

    if (m_result->postData == "") {
        m_request.append("GET " + safeQuery + " HTTP/1.1\r\n");
        m_request.append("Host: " + hostHeader + "\r\n");
        m_request.append("User-Agent: " + m_agent + "\r\n");
        m_request.append("Accept: */*\r\n");
        for (const auto& ch : m_custom_header) {
            m_request.append(ch.first + ch.second + "\r\n");
        }
        m_request.append("Connection: close\r\n\r\n");
    } else {
        m_request.append("POST " + safeQuery + " HTTP/1.1\r\n");
        m_request.append("Host: " + hostHeader + "\r\n");
        m_request.append("User-Agent: " + m_agent + "\r\n");
        m_request.append("Accept: */*\r\n");
        for (const auto& ch : m_custom_header) {
            m_request.append(ch.first + ch.second + "\r\n");
        }
        if (m_isJson) {
            m_request.append("Content-Type: application/json\r\n");
        } else {
            m_request.append("Content-Type: application/x-www-form-urlencoded\r\n");
        }
        m_request.append("Content-Length: " + std::to_string(m_result->postData.size()) + "\r\n");
        m_request.append("Connection: close\r\n\r\n");
        m_request.append(m_result->postData);
    }

    m_resolver.async_resolve(
        query_resolver,
        [sft = shared_from_this()](
        const std::error_code& ec, asio::ip::tcp::resolver::iterator iterator) {
        sft->on_resolve(ec, std::move(iterator));
    });
}

void HttpSession::on_resolve(const std::error_code& ec, asio::ip::tcp::resolver::iterator iterator)
{
    if (ec) {
        onError("HttpSession unable to resolve " + m_url + ": " + ec.message());
        return;
    }

    std::error_code _ec;
    if (useTls()) {
        while (iterator != asio::ip::tcp::resolver::iterator()) {
            m_ssl.lowest_layer().close();
            m_ssl.lowest_layer().connect(*iterator++, _ec);
            if (!_ec) {
                const std::error_code __ec;
                on_connect(__ec);
                break;
            }
        }
    } else {
        while (iterator != asio::ip::tcp::resolver::iterator()) {
            m_socket.close();
            m_socket.connect(*iterator++, _ec);
            if (!_ec) {
                const std::error_code __ec;
                on_connect(__ec);
                break;
            }
        }
    }

    if (_ec) {
        onError("HttpSession unable to connect " + m_url + ": " + _ec.message());
        return;
    }

    m_timer.cancel();
    m_timer.expires_after(std::chrono::seconds(m_timeout));
    m_timer.async_wait([sft = shared_from_this()](const std::error_code& ec) {sft->onTimeout(ec); });
}

void HttpSession::on_connect(const std::error_code& ec)
{
    if (ec) {
        onError("HttpSession unable to connect " + m_url + ": " + ec.message());
        return;
    }

    if (useTls()) {
        m_ssl.set_verify_mode(asio::ssl::verify_peer);
        m_ssl.set_verify_callback([](bool, const asio::ssl::verify_context&) { return true; });
        if (!SSL_set_tlsext_host_name(m_ssl.native_handle(), instance_uri.domain.c_str())) {
            const std::error_code _ec{ static_cast<int>(ERR_get_error()), asio::error::get_ssl_category() };
            onError("HttpSession on SSL_set_tlsext_host_name unable to handshake " + m_url + ": " + _ec.message());
            return;
        }

        m_ssl.async_handshake(asio::ssl::stream_base::client,
                              [sft = shared_from_this()](const std::error_code& ec) {
            if (ec) {
                sft->onError("HttpSession unable to handshake " + sft->m_url + ": " + ec.message());
                return;
            }
            sft->on_write();
        });
    } else {
        on_write();
    }

    m_timer.cancel();
    m_timer.expires_after(std::chrono::seconds(m_timeout));
    m_timer.async_wait([sft = shared_from_this()](const std::error_code& ec) {sft->onTimeout(ec); });
}

void HttpSession::on_write()
{
    if (useTls()) {
        async_write(m_ssl, asio::buffer(m_request), [sft = shared_from_this()]
        (const std::error_code& ec, const size_t bytes) { sft->on_request_sent(ec, bytes); });
    } else {
        async_write(m_socket, asio::buffer(m_request), [sft = shared_from_this()]
        (const std::error_code& ec, const size_t bytes) {sft->on_request_sent(ec, bytes); });
    }

    m_timer.cancel();
    m_timer.expires_after(std::chrono::seconds(m_timeout));
    m_timer.async_wait([sft = shared_from_this()](const std::error_code& ec) {sft->onTimeout(ec); });
}

bool HttpSession::useTls() const
{
    return toLowerAscii(instance_uri.protocol) == "https" || instance_uri.port == "443";
}

std::string HttpSession::resolveRedirectUrl(const std::string& location) const
{
    std::string loc = trimAscii(location);
    if (loc.empty())
        return "";

    std::string resolved;
    const std::string curProto = toLowerAscii(instance_uri.protocol.empty() ? "http" : instance_uri.protocol);
    const bool curDefaultPort = (curProto == "http" && instance_uri.port == "80")
        || (curProto == "https" && instance_uri.port == "443")
        || instance_uri.port.empty();
    const std::string curOrigin = curProto + "://" + instance_uri.domain
        + (curDefaultPort ? "" : (":" + instance_uri.port));

    if (startsWithCI(loc, "http://")) {
        resolved = "http://" + loc.substr(7);
    } else if (startsWithCI(loc, "https://")) {
        resolved = "https://" + loc.substr(8);
    } else if (loc.size() >= 2 && loc[0] == '/' && loc[1] == '/') {
        resolved = curProto + ":" + loc;
    } else if (loc[0] == '/') {
        resolved = curOrigin + loc;
    } else {
        const size_t qPos = instance_uri.query.find('?');
        const std::string curPath = (qPos == std::string::npos) ? instance_uri.query : instance_uri.query.substr(0, qPos);
        const size_t slashPos = curPath.rfind('/');
        const std::string baseDir = (slashPos == std::string::npos) ? "/" : curPath.substr(0, slashPos + 1);
        resolved = curOrigin + baseDir + loc;
    }

    const size_t schemeEnd = resolved.find("://");
    if (schemeEnd != std::string::npos && resolved.find('/', schemeEnd + 3) == std::string::npos) {
        resolved.push_back('/');
    }
    return resolved;
}

bool HttpSession::processResponseHeaders(const size_t headerSize)
{
    const std::string header(
        buffers_begin(m_response.data()),
        buffers_begin(m_response.data()) + headerSize);
    m_response.consume(headerSize);

    m_httpStatus = parseHttpStatusCode(header);
    m_result->status = m_httpStatus;

    if (isRedirectStatusCode(m_httpStatus)) {
        m_redirectLocation = findHeaderValueCI(header, "location");
        if (!m_redirectLocation.empty() && m_result->redirects < 5 && !m_result->canceled) {
            const std::string targetUrl = resolveRedirectUrl(m_redirectLocation);
            const ParsedURI targetParsed = parseURI(targetUrl);
            if (!targetParsed.domain.empty()) {
                ++m_result->redirects;
                m_result->url = targetUrl;
                if (m_httpStatus == 301 || m_httpStatus == 302 || m_httpStatus == 303) {
                    m_result->postData.clear();
                }
                m_result->status = 0;
                m_result->size = 0;
                m_result->progress = 0;
                m_result->speed = 0;
                m_result->response.clear();
                m_redirected = true;

                m_timer.cancel();
                std::error_code closeEc;
                if (useTls()) {
                    m_ssl.lowest_layer().close(closeEc);
                } else {
                    m_socket.close(closeEc);
                }

                const auto nextSession = std::make_shared<HttpSession>(
                    m_service, targetUrl, m_agent, m_enable_time_out_on_read_write,
                    m_custom_header, m_timeout, m_isJson, m_checkContentLength,
                    m_result, m_callback);
                m_result->session = nextSession;
                asio::post(m_service, [nextSession] { nextSession->start(); });
                return false;
            }
        }
    }

    const std::string transferEncoding = toLowerAscii(findHeaderValueCI(header, "transfer-encoding"));
    m_isChunked = (transferEncoding.find("chunked") != std::string::npos);

    const std::string contentLengthStr = findHeaderValueCI(header, "content-length");
    if (!contentLengthStr.empty()) {
        const size_t len = std::strtoul(contentLengthStr.c_str(), nullptr, 10);
        const size_t buffered = m_response.size();
        m_result->size = (len > buffered) ? static_cast<int>(len - buffered) : 0;
    } else if (!m_isChunked && !useTls() && m_checkContentLength && m_httpStatus != 204 && m_httpStatus != 304 && !isRedirectStatusCode(m_httpStatus)) {
        onError("HttpSession error receiving header " + m_url + ": Content-Length not found");
        return false;
    }

    return true;
}

void HttpSession::on_request_sent(const std::error_code& ec, size_t /*bytes_transferred*/)
{
    if (ec) {
        onError("HttpSession error on sending request " + m_url + ": " + ec.message());
        return;
    }

    if (useTls()) {
        async_read_until(
            m_ssl, m_response, "\r\n\r\n",
            [sft = shared_from_this()](const std::error_code& ec, const size_t size) {
            if (ec) {
                sft->onError("HttpSession error receiving header " + sft->m_url + ": " + ec.message());
                return;
            }
            if (!sft->processResponseHeaders(size))
                return;

            async_read(sft->m_ssl, sft->m_response,
                             asio::transfer_at_least(1),
                             [sft](
                       const std::error_code& ec, const size_t bytes) {
                sft->on_read(ec, bytes);
            });
        });
    } else {
        async_read_until(
            m_socket, m_response, "\r\n\r\n",
            [sft = shared_from_this()](const std::error_code& ec, const size_t size) {
            if (ec) {
                sft->onError("HttpSession error receiving header " + sft->m_url + ": " + ec.message());
                return;
            }
            if (!sft->processResponseHeaders(size))
                return;

            async_read(sft->m_socket, sft->m_response,
                             asio::transfer_at_least(1),
                             [sft](
                       const std::error_code& ec, const size_t bytes) {
                sft->on_read(ec, bytes);
            });
        });
    }

    m_timer.cancel();
    m_timer.expires_after(std::chrono::seconds(m_timeout));
    m_timer.async_wait([sft = shared_from_this()](const std::error_code& ec) {sft->onTimeout(ec); });
}

void HttpSession::on_read(const std::error_code& ec, const size_t bytes_transferred)
{
    auto on_done_read = [this] {
        m_timer.cancel();
        const auto& data = m_response.data();
        const std::string raw(buffers_begin(data), buffers_end(data));
        if (m_isChunked) {
            std::string decoded;
            if (decodeChunkedBody(raw, decoded)) {
                m_result->response.append(decoded);
            } else {
                m_result->error = "HttpSession invalid chunked response from " + m_url;
            }
        } else {
            m_result->response.append(raw);
        }

        if (m_result->error.empty()) {
            if (isRedirectStatusCode(m_httpStatus)) {
                m_result->error = "HttpSession HTTP " + std::to_string(m_httpStatus) + " redirect failed for " + m_url;
            } else if (m_httpStatus >= 400) {
                if (!m_isJson && m_checkContentLength) {
                    m_result->error = "HttpSession HTTP " + std::to_string(m_httpStatus) + " for " + m_url;
                } else if (m_isJson) {
                    const std::string trimmed = trimAscii(m_result->response);
                    if (trimmed.empty() || (trimmed.front() != '{' && trimmed.front() != '[')) {
                        m_result->error = "HttpSession HTTP " + std::to_string(m_httpStatus) + " for " + m_url;
                    }
                }
            }
        }

        m_result->finished = true;
        m_callback(m_result);
    };

    if (ec && ec != asio::error::eof) {
        onError("HttpSession unable to on_read " + m_url + ": " + ec.message());
        return;
    }

    sum_bytes_response += bytes_transferred;
    sum_bytes_speed_response += bytes_transferred;

    if (stdext::millis() > m_last_progress_update) {
        const ticks_t elapsed = (stdext::millis() - (m_last_progress_update - 100));
        m_result->speed = static_cast<int>(sum_bytes_speed_response / (elapsed > 0 ? elapsed : 1));
        if (m_result->size > 0) {
            m_result->progress = static_cast<int>((static_cast<double>(sum_bytes_response) / m_result->size) * 100);
        }
        m_last_progress_update = stdext::millis() + 100;
        sum_bytes_speed_response = 0;
        m_callback(m_result);
    }

    if (ec == asio::error::eof && bytes_transferred == 0) {
        on_done_read();
        return;
    }

    if (m_enable_time_out_on_read_write) {
        m_timer.expires_after(std::chrono::seconds(m_timeout));
        m_timer.async_wait([sft = shared_from_this()](const std::error_code& ec) {sft->onTimeout(ec); });
    } else {
        m_timer.cancel();
    }

    if (useTls()) {
        async_read(m_ssl, m_response,
                         asio::transfer_at_least(1),
                         [sft = shared_from_this(), on_done_read](
                   const std::error_code& ec, const size_t bytes) {
            if (bytes > 0) {
                sft->on_read(ec, bytes);
            } else {
                on_done_read();
            }
        });
    } else {
        async_read(m_socket, m_response,
                         asio::transfer_at_least(1),
                         [sft = shared_from_this(), on_done_read](
                   const std::error_code& ec, const size_t bytes) {
            if (bytes > 0) {
                sft->on_read(ec, bytes);
            } else {
                on_done_read();
            }
        });
    }
}

void HttpSession::close()
{
    m_result->canceled = true;
    g_logger.error(stdext::format("HttpSession close"));
    if (useTls()) {
        m_ssl.async_shutdown(
            [sft = shared_from_this()](
            std::error_code ec) {
            if (ec == asio::error::eof) {
                ec = {};
            }

            if (ec) {
                sft->onError("shutdown " + sft->m_url + ": " + ec.message());
            }
        });
    } else {
        std::error_code ec;
        m_socket.shutdown(asio::ip::tcp::socket::shutdown_both, ec);

        // not_connected happens sometimes so don't bother reporting it.
        if (ec && ec != asio::error::not_connected) {
            onError("shutdown " + m_url + ": " + ec.message());
        }
    }
}

void HttpSession::onTimeout(const std::error_code& ec)
{
    if (!ec && !m_redirected && !m_result->finished) {
        onError(stdext::format("HttpSession ontimeout %s", ec.message()));
    }
}

void HttpSession::onError(const std::string& ec, const std::string& /*details*/) const
{
    if (m_redirected || m_result->finished)
        return;
    g_logger.error(stdext::format("%s", ec));
    m_result->error = stdext::format("%s", ec);
    m_result->finished = true;
    m_callback(m_result);
}

void WebsocketSession::start()
{
    instance_uri = parseURI(m_url);
    const asio::ip::tcp::resolver::query query_resolver(instance_uri.domain, instance_uri.port);

    m_request.append("GET " + instance_uri.query + " HTTP/1.1\r\n");
    m_request.append("Host: " + instance_uri.domain + ":" + instance_uri.port + "\r\n");
    m_request.append("Upgrade: websocket\r\n");
    m_request.append("Connection: Upgrade\r\n");
    m_request.append("Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\n");
    m_request.append("Sec-WebSocket-Version: 13\r\n");
    m_request.append("\r\n");

    m_resolver.async_resolve(
        query_resolver,
        [sft = shared_from_this()](
        const std::error_code& ec, asio::ip::tcp::resolver::iterator iterator) {
        sft->on_resolve(ec, std::move(iterator));
    });
}

void WebsocketSession::on_resolve(const std::error_code& ec, asio::ip::tcp::resolver::iterator iterator)
{
    if (ec) {
        onError("WebsocketSession unable to resolve " + m_url + ": " + ec.message());
        return;
    }

    std::error_code _ec;
    if (instance_uri.port == "443") {
        while (iterator != asio::ip::tcp::resolver::iterator()) {
            m_ssl.lowest_layer().close();
            m_ssl.lowest_layer().connect(*iterator++, _ec);
            if (!_ec) {
                const std::error_code __ec;
                on_connect(__ec);
                break;
            }
        }
    } else {
        while (iterator != asio::ip::tcp::resolver::iterator()) {
            m_socket.close();
            m_socket.connect(*iterator++, _ec);
            if (!_ec) {
                const std::error_code __ec;
                on_connect(__ec);
                break;
            }
        }
    }

    if (_ec) {
        onError("WebsocketSession unable to resolve " + m_url + ": " + ec.message());
        return;
    }

    m_timer.cancel();
    m_timer.expires_after(std::chrono::seconds(m_timeout));
    m_timer.async_wait([sft = shared_from_this()](const std::error_code& ec) {sft->onTimeout(ec); });
}

void WebsocketSession::on_connect(const std::error_code& ec)
{
    if (ec) {
        onError("WebsocketSession unable to on_connect " + m_url + ": " + ec.message());
        return;
    }

    if (instance_uri.port == "443") {
        std::error_code _ec;
        m_ssl.handshake(asio::ssl::stream_base::client, _ec);
        if (_ec) {
            onError("WebsocketSession unable to handshake " + m_url + ": " + _ec.message());
            return;
        }
        async_write(
            m_ssl, asio::buffer(m_request),
            [sft = shared_from_this()](
            const std::error_code& ec, const size_t bytes) {
            sft->on_request_sent(ec, bytes);
        });
    } else {
        async_write(
            m_socket, asio::buffer(m_request),
            [sft = shared_from_this()](
            const std::error_code& ec, const size_t bytes) {
            sft->on_request_sent(ec, bytes);
        });
    }

    m_timer.cancel();
    m_timer.expires_after(std::chrono::seconds(m_timeout));
    m_timer.async_wait([sft = shared_from_this()](const std::error_code& ec) {sft->onTimeout(ec); });
}

void WebsocketSession::on_request_sent(const std::error_code& ec, size_t /*bytes_transferred*/)
{
    if (ec) {
        onError("WebsocketSession error on sending request " + m_url + ": " + ec.message());
        return;
    }

    if (instance_uri.port == "443") {
        async_read_until(
            m_ssl, m_response, "\r\n\r\n",
            [this](const std::error_code& ec, const size_t size) {
            if (ec) {
                onError("WebsocketSession error receiving header " + m_url + ": " + ec.message());
                return;
            }
            std::string header(
                buffers_begin(m_response.data()),
                buffers_begin(m_response.data()) + size);
            m_response.consume(size);

            //TODO: Local variable 'websocket_accept' is only assigned but never accessed
            /*size_t pos = header.find("Sec-WebSocket-Accept: ");
            std::string websocket_accept;
            if (pos != std::string::npos) {
                websocket_accept = header.c_str() + pos + sizeof("Sec-WebSocket-Accept: ") - 1;
            }*/

            async_read(m_ssl, m_response,
                             asio::transfer_at_least(1),
                             [sft = shared_from_this()](
                       const std::error_code& ec, const size_t bytes) {
                sft->on_read(ec, bytes);
            });
        });
    } else {
        async_read_until(
            m_socket, m_response, "\r\n\r\n",
            [this](const std::error_code& ec, const size_t size) {
            if (ec) {
                onError("WebsocketSession error receiving header " + m_url + ": " + ec.message());
                return;
            }
            std::string header(
                buffers_begin(m_response.data()),
                buffers_begin(m_response.data()) + size);
            m_response.consume(size);

            //TODO: Local variable 'websocket_accept' is only assigned but never accessed
            /*size_t pos = header.find("Sec-WebSocket-Accept: ");
            std::string websocket_accept;
            if (pos != std::string::npos) {
                websocket_accept = header.c_str() + pos + sizeof("Sec-WebSocket-Accept: ") - 1;
            }*/

            async_read(m_socket, m_response,
                             asio::transfer_at_least(1),
                             [sft = shared_from_this()](
                       const std::error_code& ec, const size_t bytes) {
                sft->on_read(ec, bytes);
            });
        });
    }
    m_callback(WebsocketCallbackType::OPEN, "code::websocket_open");
    m_timer.cancel();
}

void WebsocketSession::on_write(const std::error_code& ec, size_t /*bytes_transferred*/)
{
    if (ec) {
        onError("WebsocketSession unable to on_write " + m_url + ": " + ec.message());
        return;
    }

    if (m_enable_time_out_on_read_write) {
        m_timer.expires_after(std::chrono::seconds(m_timeout));
        m_timer.async_wait([sft = shared_from_this()](const std::error_code& ec) {sft->onTimeout(ec); });
    } else {
        m_timer.cancel();
    }

    if (!m_sendQueue.empty()) {
        m_sendQueue.pop();
    }

    if (instance_uri.port == "443") {
        if (!m_sendQueue.empty())
            async_write(m_ssl, asio::buffer(m_sendQueue.front()), [sft = shared_from_this()](const std::error_code& ec, const size_t bytes) {
            sft->on_write(ec, bytes);
        });
    } else {
        if (!m_sendQueue.empty())
            async_write(
            m_socket, asio::buffer(m_sendQueue.front()),
            [sft = shared_from_this()](
            const std::error_code& ec, const size_t bytes) {
            sft->on_write(ec, bytes);
        });
    }
}

void WebsocketSession::on_read(const std::error_code& ec, const size_t bytes_transferred)
{
    if (ec && ec != asio::error::eof) {
        onError("WebsocketSession unable to on_read " + m_url + ": " + ec.message());
        return;
    }

    if (m_closed) {
        return;
    }

    stdext::millisleep(100);
    if (bytes_transferred > 0) {
        m_response.prepare(bytes_transferred);
        const auto& data = m_response.data();
        std::string response = { buffers_begin(data), buffers_end(data) };
        const uint8_t fin_code = response.at(0);
        // size_t length = (response.at(1) & 127);
        response.erase(0, 1);

        //  close connection
        if (fin_code == 0x88) {
            close();
            // to ping
        } else if (fin_code == 0x89) {
            send("", fin_code + 1);
            // to pong
        } else if (fin_code == 0x8A) {
            //  fragmented message
        } else if (fin_code == 0x80) {
            m_callback(WebsocketCallbackType::MESSAGE, response);
        } else {
            m_callback(WebsocketCallbackType::MESSAGE, response);
        }

        m_response.consume(bytes_transferred);
    }

    if (instance_uri.port == "443") {
        async_read(m_ssl, m_response,
                         asio::transfer_at_least(1),
                         [sft = shared_from_this()](
                   const std::error_code& ec, const size_t bytes) {
            sft->on_read(ec, bytes);
        });
    } else {
        async_read(m_socket, m_response,
                         asio::transfer_at_least(1),
                         [sft = shared_from_this()](
                   const std::error_code& ec, const size_t bytes) {
            sft->on_read(ec, bytes);
        });
    }
}

void WebsocketSession::on_close(const std::error_code& ec)
{
    if (!ec) {
        onError("WebsocketSession unable to on_close " + m_url + ": " + ec.message());
        return;
    }
    m_closed = true;
    m_callback(WebsocketCallbackType::CLOSE, "close_code::normal");
}

void WebsocketSession::onError(const std::string& ec, const std::string& /*details*/)
{
    g_logger.error(stdext::format("WebsocketSession error %s", ec));
    m_closed = true;
    m_callback(WebsocketCallbackType::ERROR_, "close_code::error " + ec);
}

void WebsocketSession::onTimeout(const std::error_code& ec)
{
    if (!ec) {
        g_logger.error(stdext::format("WebsocketSession ontimeout %s", ec.message()));
        m_closed = true;
        m_callback(WebsocketCallbackType::ERROR_, "close_code::ontimeout " + ec.message());
        close();
    }
}

void WebsocketSession::send(const std::string& data, const uint8_t ws_opcode)
{
    std::vector<uint8_t> ws_frame;
    std::array<unsigned char, 4> mask;
    std::uniform_int_distribution<unsigned short> dist(0, 255);
    std::random_device rd;
    for (auto c = 0; c < 4; c++)
        mask[c] = static_cast<unsigned char>(dist(rd));

    const size_t length = data.size();

    if (ws_opcode == 0) {
        /*
            0x81 in binary format is 1000 0001
            1... .... = Fin: True
            .000 .... = Reserved: 0x0
            .... 0001 = Opcode: Text (1)
        */
        ws_frame.push_back(0x81);

        /*
            0x82 in binary format is 1000 0010
            1... .... = Fin: True
            .000 .... = Reserved: 0x0
            .... 0010 = Opcode: Binary (1)

            ws_frame.push_back(0x82);
        */
    } else {
        ws_frame.push_back(ws_opcode);
    }

    /*
        ... size < 126 ...
            128 in binary is 1000 0000 the first bit represent a mask.
            now the other 7 bits represent a size payload

             1000 0000
            +1000 0011
            =1000 0011

            ...
            1... .... = Mask: True
            .000 0011 = Payload length: 3
            ...

        ... size < 65535 ...
            128 ->  1000 0000
            126 -> +0111 1110
            254 -> =1111 1110

            1... .... = Mask: True
            .111 1110 = Payload length: 126 Extended Payload Length (16 bits)
            Extended Payload length (16 bits): 276
    */
    if (length < 126) {
        /*
            7 bit length, 1 bit is to mask
            ...
            1... .... = Mask: True
            .000 0011 = Payload length: 3
            ...
        */
        ws_frame.push_back(length + 128);
    } else {
        size_t num_bytes;
        if (length < 65535) {    // 16 bit length
            /*
                7 bit length, 1 bit is to mask
                1111 1110 == 254
                ...
                1... .... = Mask: True
                .111 1110 = Payload length: 126 Extended Payload Length (16 bits)
                Extended Payload length (16 bits): 276
                ...
            */
            num_bytes = 2;
            ws_frame.push_back(126 + 128);
        } else {                  // 64 bit length
            /*
                7 bit length, 1 bit is to mask
                1111 1111 == 255
                ...
                1... .... = Mask: True
                .111 1111 = Payload length: 127 Extended Payload Length (64 bits)
                Extended Payload length (64 bits): 273299
                ...
            */
            num_bytes = 8;
            ws_frame.push_back(127 + 128);
        }

        for (auto c = num_bytes - 1; c != static_cast<size_t>(-1); c--)
            ws_frame.push_back((static_cast<unsigned long long>(length) >> (8 * c)) % 256);
    }

    //  add mask, the size of mask is 32bits
    for (auto c = 0; c < 4; c++)
        ws_frame.push_back(static_cast<char>(mask[c]));

    // the payload use a mask with xor
    for (size_t c = 0; c < length; c++)
        ws_frame.push_back(data.at(c) ^ mask[c % 4]);

    m_sendQueue.emplace(ws_frame.begin(), ws_frame.end());

    if (m_sendQueue.size() > 1)
        return;

    if (instance_uri.port == "443") {
        async_write(
            m_ssl, asio::buffer(m_sendQueue.front()),
            [sft = shared_from_this()](
            const std::error_code& ec, const size_t bytes) {
            sft->on_write(ec, bytes);
        });
    } else {
        async_write(
            m_socket, asio::buffer(m_sendQueue.front()),
            [sft = shared_from_this()](
            const std::error_code& ec, const size_t bytes) {
            sft->on_write(ec, bytes);
        });
    }
}

void WebsocketSession::close()
{
    if (!m_closed) {
        /*
            0x88 in binary format is 1000 1000
            1... .... = Fin: True
            .000 .... = Reserved: 0x0
            .... 1000 = Opcode: Connection Close (8)
        */
        send("", 0x88);
        if (instance_uri.port == "443") {
            m_ssl.lowest_layer().close();
            m_ssl.async_shutdown(
                [sft = shared_from_this()](
                std::error_code ec) {
                if (ec == asio::error::eof) {
                    ec = {};
                }

                if (ec) {
                    sft->onError("shutdown " + sft->m_url + ": " + ec.message());
                }
            });
        } else {
            m_socket.close();
            std::error_code ec;
            m_socket.shutdown(asio::ip::tcp::socket::shutdown_both, ec);
            // not_connected happens sometimes so don't bother reporting it.
            if (ec && ec != asio::error::not_connected) {
                onError("shutdown " + m_url + ": " + ec.message());
            }
        }
    }
}