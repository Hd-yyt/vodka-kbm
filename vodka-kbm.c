#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <imm.h>
#include <strsafe.h>

static void report(const char *message) {
    HANDLE stream = GetStdHandle(STD_ERROR_HANDLE);
    if (stream && stream != INVALID_HANDLE_VALUE) {
        DWORD written;
        WriteFile(stream, message, (DWORD)lstrlenA(message), &written, NULL);
    }
    OutputDebugStringA(message);
}

static BOOL in_vodka(void) {
    WCHAR path[32768];
    DWORD length = GetModuleFileNameW(NULL, path, ARRAYSIZE(path));
    if (!length || length >= ARRAYSIZE(path)) {
        return FALSE;
    }
    LPCWSTR name = path;
    for (LPCWSTR part = path; *part; ++part) {
        if (*part == L'\\' || *part == L'/') {
            name = part + 1;
        }
    }
    return CompareStringOrdinal(name, -1, L"vodka.exe", -1, TRUE) == CSTR_EQUAL;
}

static DWORD WINAPI configure_input(void *parameter) {
    if (!in_vodka()) {
        return 0;
    }

    WCHAR path[32768];
    DWORD length = GetModuleFileNameW((HMODULE)parameter, path, ARRAYSIZE(path));
    if (!length || length >= ARRAYSIZE(path)) {
        report("VODKA-KBM: could not locate its configuration\r\n");
        return 0;
    }
    WCHAR *filename = path + length;
    while (filename > path && filename[-1] != L'\\' && filename[-1] != L'/') {
        --filename;
    }
    if (FAILED(StringCchCopyW(filename, ARRAYSIZE(path) - (filename - path), L"VODKA-KBM.ini"))) {
        report("VODKA-KBM: could not locate its configuration\r\n");
        return 0;
    }

    if (GetPrivateProfileIntW(L"Input", L"DisableIme", 0, path) != 1) {
        report("VODKA-KBM: process IME setting left unchanged\r\n");
        return 0;
    }
    if (ImmDisableIME((DWORD)-1)) {
        report("VODKA-KBM: process IME disabled\r\n");
    } else {
        report("VODKA-KBM: Windows declined to disable process IME\r\n");
    }
    return 0;
}

BOOL WINAPI DllMain(HINSTANCE module, DWORD reason, LPVOID reserved) {
    (void)reserved;
    if (reason == DLL_PROCESS_ATTACH) {
        // VODKA retains native mods for the life of the process. The worker
        // does all IME work outside the loader lock, before window creation.
        HANDLE worker = CreateThread(NULL, 0, configure_input, module, 0, NULL);
        if (worker) {
            CloseHandle(worker);
        } else {
            return FALSE;
        }
    }
    return TRUE;
}
