@echo off
rem Installs the Dragons Pack auto-updater into your Prism instance. Only adds a pre-launch command; changes no other settings.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
pause
