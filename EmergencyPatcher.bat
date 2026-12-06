```bat
@echo off
title Emergency 2013 Patcher

echo ========================================
echo       Emergency 2013 Patcher
echo ========================================
echo.
echo Searching for PowerShell...

if exist "%ProgramFiles%\PowerShell\7\pwsh.exe" (
    echo PowerShell 7 detected.
    "%ProgramFiles%\PowerShell\7\pwsh.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0Patch-Emergency.ps1"
    goto :end
)

where pwsh.exe >nul 2>&1
if not errorlevel 1 (
    echo PowerShell 7 detected.
    pwsh.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Patch-Emergency.ps1"
    goto :end
)

where powershell.exe >nul 2>&1
if not errorlevel 1 (
    echo Windows PowerShell detected.
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Patch-Emergency.ps1"
    goto :end
)

echo ERROR: No compatible PowerShell installation found!

:end
echo.
echo ========================================
echo             Finished
echo ========================================
pause
```