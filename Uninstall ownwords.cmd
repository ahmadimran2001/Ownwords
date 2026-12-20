@echo off
setlocal
cd /d "%~dp0"

echo.
echo  ownwords uninstaller
echo  This removes the skill from the Claude, Codex / ChatGPT, Gemini, and Cursor folders.
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1" -Uninstall %*
set "ERR=%ERRORLEVEL%"

echo.
pause
exit /b %ERR%
