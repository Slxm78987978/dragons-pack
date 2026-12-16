@echo off
rem Installs the Dragons Pack auto-updater into your Prism instance. Only adds a pre-launch command; changes no other settings.
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ((New-Object Net.WebClient).DownloadString('https://raw.githubusercontent.com/Slxm78987978/dragons-pack/main/install.ps1'))"
pause
