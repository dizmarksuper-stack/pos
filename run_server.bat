@echo off
title SuperMart POS Server Launcher
echo ==========================================
echo   SuperMart POS Server Launcher
echo   Bypassing Execution Policy...
echo ==========================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
echo.
echo Server has stopped. Press any key to exit...
pause > nul
