@echo off
rem Installs the Caps Lock toggle: both Shift keys together, or a double-tap
rem of either Shift, toggles Caps Lock. Needs AutoHotkey v2.
rem "Install.cmd /check" only reports whether the prerequisite is present.
setlocal
set "ACTION=install"
if /i "%~1"=="/check" set "ACTION=check"
call "%~dp0..\common\ScriptInstaller.cmd" %ACTION% "%~dp0."
exit /b %errorlevel%
