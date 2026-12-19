@echo off
rem Installs the Sun Front key: Caps Lock raises the focused window if it is
rem covered, otherwise sends it to the back. Needs AutoHotkey v2.
rem "Install.cmd /check" only reports whether the prerequisite is present.
setlocal
set "ACTION=install"
if /i "%~1"=="/check" set "ACTION=check"
call "%~dp0..\common\ScriptInstaller.cmd" %ACTION% "%~dp0."
exit /b %errorlevel%
