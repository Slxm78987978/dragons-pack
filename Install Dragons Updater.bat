@echo off
rem Installs the Dragons Pack auto-updater into your Prism instance. Only adds a pre-launch command; changes no other settings.
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0dragons-updater.ps1" -Install
