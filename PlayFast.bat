@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Fast.ps1" -Play
if errorlevel 1 pause
