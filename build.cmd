@echo off
setlocal
cd /d "%~dp0"
where.exe cl.exe >nul 2>&1
if errorlevel 1 (
    echo Run this script from the x64 Native Tools Command Prompt for Visual Studio.
    exit /b 1
)
cl.exe /nologo /O2 /MT /W4 /WX /std:c11 /LD vodka-kbm.c /link /MACHINE:X64 /OUT:VODKA-KBM.dll Imm32.lib Kernel32.lib
exit /b %errorlevel%
