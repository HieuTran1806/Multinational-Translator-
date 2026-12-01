@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\cloud\start-cloud.ps1"
set "RESULT=%ERRORLEVEL%"
pause
exit /b %RESULT%
