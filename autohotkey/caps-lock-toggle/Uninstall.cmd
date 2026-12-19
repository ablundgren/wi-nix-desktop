@echo off
rem Removes the Shift-key Caps Lock toggles.
call "%~dp0..\common\ScriptInstaller.cmd" uninstall "%~dp0."
exit /b %errorlevel%
