@echo off
echo.
echo ██████╗  █████╗ ███╗   ███╗    ██████╗  ██████╗ ██╗     ██╗     ███████╗ ██████╗████████╗ ██████╗ ██████╗ 
echo ██╔══██╗██╔══██╗████╗ ████║    ██╔═══╝ ██╔═══██╗██║     ██║     ██╔════╝██╔════╝╚══██╔══╝██╔═══██╗██╔══██╗
echo ██████╔╝███████║██╔████╔██║    ██║     ██║   ██║██║     ██║     █████╗  ██║        ██║   ██║   ██║██████╔╝
echo ██╔══██╗██╔══██║██║╚██╔╝██║    ██║     ██║   ██║██║     ██║     ██╔══╝  ██║        ██║   ██║   ██║██╔══██╗
echo ██║  ██║██║  ██║██║ ╚═╝ ██║    ██████║  ██████╔╝███████╗███████╗███████╗╚██████╗   ██║   ╚██████╔╝██║  ██║
echo ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝     ╚═╝    ╚═════╝  ╚═════╝ ╚══════╝╚══════╝╚══════╝ ╚═════╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝
echo.
@echo off
title Uninstall RAM COLLECTOR Startup Guard
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0RAM_COLLECTOR_CLI.ps1" -UninstallStartup
echo.
echo RAM COLLECTOR Startup Guard removed.
pause
