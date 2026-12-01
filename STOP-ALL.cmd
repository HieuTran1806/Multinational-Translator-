@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\common\stop-all.ps1"
set "RESULT=%ERRORLEVEL%"
pause
exit /b %RESULT%
