@echo off
title Database Intelligence AI
echo ====================================================
echo   Database Intelligence AI - Launching...
echo ====================================================
echo.

:: Get the directory of this script
cd /d "%~dp0"

:: Open the app in default browser
echo Opening Database Intelligence in your browser...
start "" "index.html"

echo.
echo ====================================================
echo   App is now running in your browser!
echo   
echo   Make sure Molt Gateway is running at:
echo   ws://127.0.0.1:18789
echo ====================================================
echo.
echo Press any key to close this window...
pause > nul
