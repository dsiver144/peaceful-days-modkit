@echo off
rem Creates a mod in Mods\<Name>\, asking for its name and the rest of its manifest.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\create_mod.ps1" %*
pause
