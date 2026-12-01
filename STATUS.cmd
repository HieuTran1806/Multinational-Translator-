@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\common\status.ps1"
set "RESULT=%ERRORLEVEL%"
pause
exit /b %RESULT%
