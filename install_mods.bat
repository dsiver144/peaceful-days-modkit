@echo off
rem Copies the mods in dist\ into the game's mods folder.
rem For another folder: install_mods.bat -ModsFolder "D:\Games\Peaceful Days\Mods"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\install_mods.ps1" %*
pause
