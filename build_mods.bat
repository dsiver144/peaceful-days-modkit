@echo off
rem Puts every mod in Mods\ into dist\<Name>\, finished: ready for the game's mods folder.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\build_mods.ps1" %*
pause
