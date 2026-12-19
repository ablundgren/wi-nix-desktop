@echo off
rem Removes the Sun Front key. Caps Lock goes back to being Caps Lock.
call "%~dp0..\common\ScriptInstaller.cmd" uninstall "%~dp0."
exit /b %errorlevel%
