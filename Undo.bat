@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Shift2Fix.ps1" -Action Undo -All
pause
