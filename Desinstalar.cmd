@echo off
setlocal
title Leonida Police - VIctory Suspect - Desinstalar
set "ps=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "ps=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
"%ps%" -NoLogo -NoProfile -File "%~dp0Suspect.ps1" -Modo Desinstalar
set "rc=%ERRORLEVEL%"
if not "%rc%"=="0" echo No se pudo terminar. Conserva el mensaje de arriba y consulta README.md.
pause
exit /b %rc%
