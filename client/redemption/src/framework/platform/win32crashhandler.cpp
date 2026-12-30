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

#include "framework/core/application.h"
#if defined(WIN32) && defined(CRASH_HANDLER)

#include "crashhandler.h"
#include <framework/global.h>

#include <windows.h>
#include <winsock2.h>

#ifdef _MSC_VER

#pragma warning (push)
#pragma warning (disable:4091) // warning C4091: 'typedef ': ignored on left of '' when no variable is declared
#include <imagehlp.h>
#pragma warning (pop)

#else

#include <imagehlp.h>

#endif

#include <framework/core/graphicalapplication.h>
#include <fstream>

const char* getExceptionName(const DWORD exceptionCode)
{
    switch (exceptionCode) {
        case EXCEPTION_ACCESS_VIOLATION:         return "Access violation";
        case EXCEPTION_DATATYPE_MISALIGNMENT:    return "Datatype misalignment";
        case EXCEPTION_BREAKPOINT:               return "Breakpoint";
        case EXCEPTION_SINGLE_STEP:              return "Single step";
        case EXCEPTION_ARRAY_BOUNDS_EXCEEDED:    return "Array bounds exceeded";
        case EXCEPTION_FLT_DENORMAL_OPERAND:     return "Float denormal operand";
        case EXCEPTION_FLT_DIVIDE_BY_ZERO:       return "Float divide by zero";
        case EXCEPTION_FLT_INEXACT_RESULT:       return "Float inexact result";
        case EXCEPTION_FLT_INVALID_OPERATION:    return "Float invalid operation";
        case EXCEPTION_FLT_OVERFLOW:             return "Float overflow";
        case EXCEPTION_FLT_STACK_CHECK:          return "Float stack check";
        case EXCEPTION_FLT_UNDERFLOW:            return "Float underflow";
        case EXCEPTION_INT_DIVIDE_BY_ZERO:       return "Integer divide by zero";
        case EXCEPTION_INT_OVERFLOW:             return "Integer overflow";
        case EXCEPTION_PRIV_INSTRUCTION:         return "Privileged instruction";
        case EXCEPTION_IN_PAGE_ERROR:            return "In page error";
        case EXCEPTION_ILLEGAL_INSTRUCTION:      return "Illegal instruction";
        case EXCEPTION_NONCONTINUABLE_EXCEPTION: return "Noncontinuable exception";
        case EXCEPTION_STACK_OVERFLOW:           return "Stack overflow";
        case EXCEPTION_INVALID_DISPOSITION:      return "Invalid disposition";
        case EXCEPTION_GUARD_PAGE:               return "Guard page";
        case EXCEPTION_INVALID_HANDLE:           return "Invalid handle";
    }
    return "Unknown exception";
}

void Stacktrace(LPEXCEPTION_POINTERS e, std::stringstream& ss)
{
#ifdef _WIN64
    STACKFRAME64 sf;
    DWORD64 dwModBase = 0;
    DWORD64 Disp = 0;
    alignas(IMAGEHLP_SYMBOL64) char symBuffer[sizeof(IMAGEHLP_SYMBOL64) + 256];
    auto* pSym = reinterpret_cast<PIMAGEHLP_SYMBOL64>(symBuffer);
#else
    STACKFRAME sf;
    ULONG_PTR dwModBase = 0, Disp = 0;
    char symBuffer[sizeof(IMAGEHLP_SYMBOL) + 256];
    auto* pSym = reinterpret_cast<PIMAGEHLP_SYMBOL>(symBuffer);
#endif
    BOOL more = FALSE;
    DWORD machineType;
    int count = 0;
    char modname[MAX_PATH];

    ZeroMemory(&sf, sizeof(sf));
#ifdef _WIN64
    sf.AddrPC.Offset = e->ContextRecord->Rip;
    sf.AddrStack.Offset = e->ContextRecord->Rsp;
    sf.AddrFrame.Offset = e->ContextRecord->Rbp;
    machineType = IMAGE_FILE_MACHINE_AMD64;
#else
    sf.AddrPC.Offset = e->ContextRecord->Eip;
    sf.AddrStack.Offset = e->ContextRecord->Esp;
    sf.AddrFrame.Offset = e->ContextRecord->Ebp;
    machineType = IMAGE_FILE_MACHINE_I386;
#endif

    sf.AddrPC.Mode = AddrModeFlat;
    sf.AddrStack.Mode = AddrModeFlat;
    sf.AddrFrame.Mode = AddrModeFlat;

    const HANDLE process = GetCurrentProcess();
    const HANDLE thread = GetCurrentThread();

    while (count < 64) {
#ifdef _WIN64
        more = StackWalk64(machineType, process, thread, &sf, e->ContextRecord, nullptr, SymFunctionTableAccess64, SymGetModuleBase64, nullptr);
#else
        more = StackWalk(machineType, process, thread, &sf, e->ContextRecord, nullptr, SymFunctionTableAccess, SymGetModuleBase, nullptr);
#endif
        if (!more || sf.AddrPC.Offset == 0)
            break;

#ifdef _WIN64
        dwModBase = SymGetModuleBase64(process, sf.AddrPC.Offset);
#else
        dwModBase = SymGetModuleBase(process, sf.AddrPC.Offset);
#endif
        if (dwModBase)
            GetModuleFileNameA(reinterpret_cast<HINSTANCE>(dwModBase), modname, MAX_PATH);
        else
            std::snprintf(modname, sizeof(modname), "Unknown");

        Disp = 0;
        ZeroMemory(symBuffer, sizeof(symBuffer));
        pSym->SizeOfStruct = sizeof(*pSym);
        pSym->MaxNameLength = 254;

#ifdef _WIN64
        if (SymGetSymFromAddr64(process, sf.AddrPC.Offset, &Disp, pSym))
            ss << stdext::format("    %d: %s(%s+%#0llx) [0x%016llX]\n", count, modname, pSym->Name, Disp, sf.AddrPC.Offset);
        else
            ss << stdext::format("    %d: %s [0x%016llX]\n", count, modname, sf.AddrPC.Offset);
#else
        if (SymGetSymFromAddr(process, sf.AddrPC.Offset, &Disp, pSym))
            ss << stdext::format("    %d: %s(%s+%#0lx) [0x%08lX]\n", count, modname, pSym->Name, Disp, sf.AddrPC.Offset);
        else
            ss << stdext::format("    %d: %s [0x%08lX]\n", count, modname, sf.AddrPC.Offset);
#endif
        ++count;
    }
}

LONG CALLBACK ExceptionHandler(const LPEXCEPTION_POINTERS e)
{
    // generate crash report
    SymInitialize(GetCurrentProcess(), nullptr, TRUE);
    std::stringstream ss;
    ss << "== application crashed\n";
    ss << stdext::format("app name: %s\n", g_app.getName());
    ss << stdext::format("app version: %s\n", g_app.getVersion());
    ss << stdext::format("build compiler: %s - %s\n", g_app.getBuildCompiler(), g_app.getBuildArch());
    ss << stdext::format("build date: %s\n", g_app.getBuildDate());
    ss << stdext::format("build type: %s\n", g_app.getBuildType());
    ss << stdext::format("build revision: %s (%s)\n", g_app.getBuildRevision(), g_app.getBuildCommit());
    ss << stdext::format("crash date: %s\n", stdext::date_time_string());
    ss << stdext::format("thread id: %lu\n", GetCurrentThreadId());
    ss << stdext::format("exception: %s (0x%08lx)\n", getExceptionName(e->ExceptionRecord->ExceptionCode), e->ExceptionRecord->ExceptionCode);
    ss << stdext::format("exception address: 0x%016llx\n", reinterpret_cast<unsigned long long>(e->ExceptionRecord->ExceptionAddress));
    ss << "  backtrace:\n";
    Stacktrace(e, ss);
    ss << "\n";
    SymCleanup(GetCurrentProcess());

    // write directly to crashreport.log and the active client log (e.g. otserver.log) so cross-thread crashes still flush
    char dir[MAX_PATH];
    GetCurrentDirectoryA(sizeof(dir) - 1, dir);
    const std::string activeLog = g_logger.getLogFile();
    std::string crashDir = dir;
    if (!activeLog.empty()) {
        const size_t slashPos = activeLog.find_last_of("\\/");
        if (slashPos != std::string::npos)
            crashDir = activeLog.substr(0, slashPos);
    }
    const std::string fileName = stdext::format("%s\\crashreport.log", crashDir);
    std::ofstream fout(fileName.data(), std::ios::out | std::ios::app);
    if (fout.is_open() && fout.good()) {
        fout << ss.str();
        fout.flush();
        fout.close();
    }
    const std::string clientLog = !activeLog.empty() ? activeLog : stdext::format("%s\\otclient.log", crashDir);
    std::ofstream logOut(clientLog.data(), std::ios::out | std::ios::app);
    if (logOut.is_open() && logOut.good()) {
        logOut << ss.str();
        logOut.flush();
        logOut.close();
    }

    // also forward to logger if on dispatcher thread
    g_logger.info(ss.str());

    // inform the user
    const std::string msg = stdext::format(
        "The application has crashed.\n\n"
        "A crash report has been written to:\n"
        "%s", fileName.data());
    MessageBox(nullptr, msg.data(), "Application crashed", 0);

    // this seems to silently close the application
    //return EXCEPTION_EXECUTE_HANDLER;

    // this triggers the microsoft "application has crashed" error dialog
    return EXCEPTION_CONTINUE_SEARCH;
}

void installCrashHandler()
{
    SetUnhandledExceptionFilter(ExceptionHandler);
}

#endif