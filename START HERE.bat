@echo off
if not exist "%~dp0Window.ps1" goto zip
if not exist "%~dp0src\Find-Game.ps1" goto zip
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0Window.ps1"
exit /b
:zip
echo.
echo  Please unpack the download first:
echo  right-click the ZIP file, choose "Extract All", then open START HERE in the new folder.
echo.
pause
