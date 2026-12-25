@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0NewRig.ps1"
if errorlevel 1 pause
