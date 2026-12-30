/*
 * Copyright (c) 2010-2016 OTClient <https://github.com/edubart/otclient>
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

#include "platform.h"
#include <algorithm>
#include <cctype>
#include <cstring>
#include <emscripten/emscripten.h>
#include <fstream>
#include <unistd.h>
#include <framework/stdext/stdext.h>
#include <framework/core/eventdispatcher.h>
#include <errno.h>

#include <sys/stat.h>

void Platform::init(std::vector<std::string>& args)
{
    processArgs(args);
    setDevice({ Browser, OsUnknown });
}

void Platform::processArgs(std::vector<std::string>& /*args*/)
{
    //nothing todo, linux args are already utf8 encoded
}

bool Platform::spawnProcess(std::string process, const std::vector<std::string>& args)
{
    return false;
}

int Platform::getProcessId()
{
    return getpid();
}

bool Platform::isProcessRunning(const std::string_view /*name*/)
{
    return false;
}

bool Platform::killProcess(const std::string_view /*name*/)
{
    return false;
}

std::string Platform::getTempPath()
{
    return std::filesystem::temp_directory_path();
}

std::string Platform::getCurrentDir()
{
    return std::filesystem::current_path();
}

bool Platform::copyFile(std::string from, std::string to)
{
    return std::filesystem::copy_file(from, to);
}

bool Platform::fileExists(std::string file)
{
    return std::filesystem::exists(file);
}

bool Platform::removeFile(std::string file)
{
    return std::filesystem::remove(file);
}

ticks_t Platform::getFileModificationTime(std::string file)
{
    return 0;
}

bool Platform::openUrl(std::string url, bool now)
{
    auto trimWs = [](std::string& s) {
        while (!s.empty() && std::isspace(static_cast<unsigned char>(s.front())))
            s.erase(s.begin());
        while (!s.empty() && std::isspace(static_cast<unsigned char>(s.back())))
            s.pop_back();
    };
    trimWs(url);
    if (url.empty())
        return false;

    if (url == "autoupdate:" || url == "AUTOUPDATE:") {
        // clang-format off
        const int triggered = MAIN_THREAD_EM_ASM_INT({
            if (typeof window.__otTryWebAutoUpdate === "function") {
                return window.__otTryWebAutoUpdate() ? 1 : 0;
            }
            return 0;
        });
        // clang-format on
        (void)now;
        return triggered != 0;
    }

    bool sameTab = false;
    if (url.size() >= 5 && (url.compare(0, 5, "self:") == 0 || url.compare(0, 5, "SELF:") == 0)) {
        sameTab = true;
        url = url.substr(5);
        trimWs(url);
    }

    auto startsWithCI = [](const std::string& s, const std::string& prefix) {
        if (s.size() < prefix.size())
            return false;
        for (size_t i = 0; i < prefix.size(); ++i) {
            if (std::tolower(static_cast<unsigned char>(s[i])) != std::tolower(static_cast<unsigned char>(prefix[i])))
                return false;
        }
        return true;
    };

    if (!(url[0] == '/' || startsWithCI(url, "http://") || startsWithCI(url, "https://")))
        return false;

    // clang-format off
    const int opened = MAIN_THREAD_EM_ASM_INT({
        var u = UTF8ToString($0);
        var low = u.toLowerCase();
        if (!(u.charAt(0) === "/" || low.indexOf("http://") === 0 || low.indexOf("https://") === 0)) return 0;
        if ($1) {
            window.location.replace(u);
            return 1;
        }
        var win = window.open(u, "_blank", "noopener");
        if (win) {
            try { win.opener = null; } catch (e) {}
            return 1;
        }
        return 0;
    }, url.c_str(), sameTab ? 1 : 0);
    // clang-format on

    (void)now;
    return opened != 0;
}

bool Platform::openDir(std::string path, bool now)
{
    return true;
}

std::string Platform::getCPUName()
{
    return std::string();
}

double Platform::getTotalSystemMemory()
{
    return 0;
}

std::string Platform::getOSName()
{
    return "browser";
}

std::string Platform::traceback(const std::string_view where, int level, int maxDepth)
{
    return "";
}


#endif