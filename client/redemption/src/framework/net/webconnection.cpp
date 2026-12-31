/*
 * Copyright (c) 2024 OTArchive <https://otarchive.com>
 * Copyright (c) 2010-2022 OTClient <https://github.com/edubart/otclient>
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
#ifdef __EMSCRIPTEN__

#include "webconnection.h"

#include <framework/core/application.h>
#include <client/game.h>

#include <algorithm>
#include <cstring>
#include <unordered_map>
#include <utility>
#include <asio/buffer.hpp>
#include <framework/core/eventdispatcher.h>


namespace {
std::mutex g_wsRegistryMutex;
std::unordered_map<uintptr_t, std::weak_ptr<WebConnection>> g_wsRegistry;
uintptr_t g_nextWsConnId = 0;

WebConnectionPtr lookupWebConnection(void* userData)
{
    const auto id = reinterpret_cast<uintptr_t>(userData);
    if (id == 0)
        return nullptr;

    std::scoped_lock lock(g_wsRegistryMutex);
    const auto it = g_wsRegistry.find(id);
    if (it == g_wsRegistry.end())
        return nullptr;

    auto ptr = it->second.lock();
    if (!ptr)
        g_wsRegistry.erase(it);
    return ptr;
}
}

std::list<std::shared_ptr<asio::streambuf>> WebConnection::m_outputStreams;
std::mutex WebConnection::m_outputMutex;

WebConnection::WebConnection() = default;

WebConnection::~WebConnection()
{
#ifndef NDEBUG
    assert(!g_app.isTerminated());
#endif
    close();
}

void WebConnection::poll()
{
    std::vector<WebConnectionPtr> active;
    {
        std::scoped_lock lock(g_wsRegistryMutex);
        for (auto it = g_wsRegistry.begin(); it != g_wsRegistry.end();) {
            if (auto ptr = it->second.lock()) {
                active.emplace_back(std::move(ptr));
                ++it;
            } else {
                it = g_wsRegistry.erase(it);
            }
        }
    }

    for (const auto& conn : active) {
        conn->pollInstance();
    }
}

void WebConnection::terminate()
{
    {
        std::scoped_lock lock(g_wsRegistryMutex);
        g_wsRegistry.clear();
    }
    emscripten_websocket_deinitialize();
}

void WebConnection::close()
{
    if (m_closed.exchange(true))
        return;

    const bool wasActive = m_connected.exchange(false) || m_connecting.exchange(false);
    m_waitingRead = false;
    m_pendingReadSize = 0;
    m_connectCallback = nullptr;
    m_errorCallback = nullptr;
    m_recvCallback = nullptr;

    if (m_connId != 0) {
        std::scoped_lock lock(g_wsRegistryMutex);
        g_wsRegistry.erase(m_connId);
        m_connId = 0;
    }

    {
        std::scoped_lock lock(m_inputMutex);
        std::vector<uint8_t>().swap(m_rxBuffer);
        m_rxReadPos = 0;
    }

    if (m_websocket >= 1) {
        emscripten_websocket_set_onopen_callback(m_websocket, nullptr, nullptr);
        emscripten_websocket_set_onerror_callback(m_websocket, nullptr, nullptr);
        emscripten_websocket_set_onclose_callback(m_websocket, nullptr, nullptr);
        emscripten_websocket_set_onmessage_callback(m_websocket, nullptr, nullptr);
        emscripten_websocket_close(m_websocket, 1000, "closed");
        emscripten_websocket_delete(m_websocket);
        m_websocket = 0;
    }

    if (!m_gameWorld || !wasActive)
        return;

    // Workaround for the abrupt termination of the websocket
    g_dispatcher.addEvent([] {
        g_game.forceLogout();
    });
}


void WebConnection::connect(const std::string_view host, uint16_t port, const std::function<void()>& connectCallback, bool gameWorld)
{
    m_gameWorld = gameWorld;

    m_closed = false;
    m_connected = false;
    m_connecting = true;
    m_waitingRead = false;
    m_pendingReadSize = 0;
    m_connectCallback = connectCallback;
    {
        std::scoped_lock lock(m_inputMutex);
        m_rxBuffer.clear();
        m_rxReadPos = 0;
    }

    std::string ip = std::string(host);
    ip.length() == 0 ? ip = "localhost" : ip;

#ifdef NDEBUG
    const std::string prefix = "wss://";
#else
    const std::string prefix = "ws://";
#endif

    const std::string url = prefix + ip + ":" + std::to_string(port);
    EmscriptenWebSocketCreateAttributes attributes =
    {
        url.c_str(),
        "binary",
        EM_FALSE // if the webscocket should be created in the main thread. Currently not implemented by emscripten so this does nothing
    };

    m_websocket = emscripten_websocket_new(&attributes);

    if (m_websocket < 1) {
        if (m_errorCallback)
            m_errorCallback(asio::error::network_unreachable);

        close();
        return;
    }

    {
        std::scoped_lock lock(g_wsRegistryMutex);
        m_connId = ++g_nextWsConnId;
        g_wsRegistry[m_connId] = asWebConnection();
    }
    void* userToken = reinterpret_cast<void*>(m_connId);

    emscripten_websocket_set_onopen_callback(m_websocket, userToken, ([](int /*eventType*/, const EmscriptenWebSocketOpenEvent* /*event*/, void* userData) -> EM_BOOL {
        auto webConnection = lookupWebConnection(userData);
        if (!webConnection || webConnection->m_closed.load())
            return EM_TRUE;

        webConnection->m_activityTimer.restart();
        webConnection->m_readTimer.restart();
        webConnection->m_connected = true;
        webConnection->m_connecting = false;

        g_dispatcher.addEvent([webConnection] {
            if (webConnection->m_closed.load())
                return;
            auto cb = std::move(webConnection->m_connectCallback);
            webConnection->m_connectCallback = nullptr;
            if (cb)
                cb();
        });

        return EM_TRUE;
    }));

    emscripten_websocket_set_onerror_callback(m_websocket, userToken, ([](int /*eventType*/, const EmscriptenWebSocketErrorEvent* /*event*/, void* userData) -> EM_BOOL {
        auto webConnection = lookupWebConnection(userData);
        if (!webConnection || webConnection->m_closed.load())
            return EM_TRUE;

        g_dispatcher.addEvent([webConnection] {
            if (webConnection->m_closed.load())
                return;
            if (webConnection->m_errorCallback) {
                auto cb = std::move(webConnection->m_errorCallback);
                webConnection->m_errorCallback = nullptr;
                cb(asio::error::timed_out);
            }
            webConnection->close();
        });
        return EM_TRUE;
    }));

    emscripten_websocket_set_onclose_callback(m_websocket, userToken, ([](int /*eventType*/, const EmscriptenWebSocketCloseEvent* /*event*/, void* userData) -> EM_BOOL {
        auto webConnection = lookupWebConnection(userData);
        if (!webConnection || webConnection->m_closed.load())
            return EM_TRUE;

        g_dispatcher.addEvent([webConnection] {
            webConnection->close();
        });
        return EM_TRUE;
    }));

    emscripten_websocket_set_onmessage_callback(m_websocket, userToken, ([](int /*eventType*/, const EmscriptenWebSocketMessageEvent* webSocketEvent, void* userData) -> EM_BOOL {
        auto numBytes = webSocketEvent->numBytes;
        if (numBytes == 0 || webSocketEvent->isText || !webSocketEvent->data)
            return EM_TRUE;

        auto webConnection = lookupWebConnection(userData);
        if (!webConnection || webConnection->m_closed.load())
            return EM_TRUE;

        const uint8_t* data = webSocketEvent->data;
        std::scoped_lock lock(webConnection->m_inputMutex);
        webConnection->m_rxBuffer.insert(webConnection->m_rxBuffer.end(), data, data + numBytes);

        return EM_TRUE;
    }));
}

bool WebConnection::sendPacket(uint8_t* buffer, uint16_t size)
{
    if (m_websocket < 1 || m_closed.load()) {
        close();
        return false;
    }

    const EMSCRIPTEN_RESULT result = emscripten_websocket_send_binary(m_websocket, buffer, size);
    return (result == EMSCRIPTEN_RESULT_SUCCESS);
}

void WebConnection::write(uint8_t* buffer, size_t size)
{
    if (!m_connected.load() || m_closed.load())
        return;

    if (!m_outputStream) {
        std::scoped_lock lock(m_outputMutex);
        if (!m_outputStreams.empty()) {
            m_outputStream = m_outputStreams.front();
            m_outputStreams.pop_front();
        } else {
            m_outputStream = std::make_shared<asio::streambuf>();
        }
    }

    std::ostream os(m_outputStream.get());
    os.write((const char*)buffer, size);
    os.flush();

    internal_write();
}

void WebConnection::internal_write()
{
    if (!m_connected.load() || m_closed.load())
        return;

    std::shared_ptr<asio::streambuf> outputStream = std::move(m_outputStream);
    m_outputStream = nullptr;

    const auto* data = asio::buffer_cast<const uint8_t*>(outputStream->data());
    bool writeOk = sendPacket((uint8_t*)data, static_cast<uint16_t>(outputStream->size()));
    if (writeOk) {
        onWrite(outputStream);
    }
}

void WebConnection::read(const uint16_t size, const RecvCallback& callback, int tries)
{
    if (!m_connected.load() || m_closed.load())
        return;

    m_recvCallback = callback;
    m_pendingReadSize = size;
    m_waitingRead = true;
    if (tries == 0) {
        m_readTimer.restart();
    }
}

void WebConnection::pollInstance()
{
    if (!m_connected.load() || m_closed.load() || !m_waitingRead)
        return;

    constexpr int MAX_READ_STEPS_PER_POLL = 128;
    constexpr size_t MAX_BYTES_PER_POLL = 262144;

    int steps = 0;
    size_t bytesProcessed = 0;
    std::vector<uint8_t> chunk;

    while (m_connected.load() && !m_closed.load() && m_waitingRead &&
           steps < MAX_READ_STEPS_PER_POLL && bytesProcessed < MAX_BYTES_PER_POLL) {
        const uint16_t needed = m_pendingReadSize;
        bool ready = false;
        {
            std::scoped_lock lock(m_inputMutex);
            const size_t available = (m_rxBuffer.size() >= m_rxReadPos) ? (m_rxBuffer.size() - m_rxReadPos) : 0;
            if (available >= needed) {
                ready = true;
                if (needed > 0) {
                    chunk.resize(needed);
                    std::memcpy(chunk.data(), m_rxBuffer.data() + m_rxReadPos, needed);
                    m_rxReadPos += needed;
                    bytesProcessed += needed;
                    if (m_rxReadPos >= m_rxBuffer.size()) {
                        m_rxBuffer.clear();
                        m_rxReadPos = 0;
                        if (m_rxBuffer.capacity() > 524288) {
                            std::vector<uint8_t>().swap(m_rxBuffer);
                        }
                    } else if (m_rxReadPos >= 65536 && m_rxReadPos * 2 >= m_rxBuffer.size()) {
                        const size_t rem = m_rxBuffer.size() - m_rxReadPos;
                        std::memmove(m_rxBuffer.data(), m_rxBuffer.data() + m_rxReadPos, rem);
                        m_rxBuffer.resize(rem);
                        m_rxReadPos = 0;
                    }
                }
            }
        }

        if (!ready) {
            if (m_readTimer.elapsed_millis() > READ_TIMEOUT * 1000) {
                onTimeout();
            }
            break;
        }

        m_activityTimer.restart();
        m_readTimer.restart();

        RecvCallback cb = std::move(m_recvCallback);
        m_recvCallback = nullptr;
        m_waitingRead = false;
        m_pendingReadSize = 0;

        if (cb) {
            cb(needed > 0 ? chunk.data() : nullptr, needed);
        }
        ++steps;
    }
}

void WebConnection::onWrite(const std::shared_ptr<asio::streambuf>& outputStream)
{
    outputStream->consume(outputStream->size());
    std::scoped_lock lock(m_outputMutex);
    if (m_outputStreams.size() < 16) {
        m_outputStreams.emplace_back(outputStream);
    }
}

void WebConnection::onTimeout()
{
    auto cb = std::move(m_errorCallback);
    m_errorCallback = nullptr;
    if (cb)
        cb(asio::error::timed_out);

    if (m_connected.load() || m_connecting.load())
        close();
}

int WebConnection::getIp()
{
    g_logger.error("Getting remote ip");
    return 0;
}

#endif