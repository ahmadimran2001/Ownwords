@echo off
setlocal
cd /d "%~dp0"

echo.
echo  ownwords installer
echo  This finds Claude, Codex / ChatGPT, Gemini, and Cursor on this computer
echo  and copies the skill into each app's skills folder.
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1" %*
set "ERR=%ERRORLEVEL%"

echo.
pause
exit /b %ERR%
