@echo off
rem Installs grab and move: Alt + drag moves a window, Alt + right-drag
rem resizes it. Turns on the PowerToys "Grab And Move" module with the
rem settings in settings.json. Needs PowerToys.
rem PowerToys is restarted only if something has to change.
rem "Install.cmd /check" only reports whether the prerequisite is present.
setlocal
set "ACTION=install"
if /i "%~1"=="/check" set "ACTION=check"

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\common\ModuleInstaller.ps1" -Action %ACTION% -Module GrabAndMove -FeatureDir "%~dp0."
if not errorlevel 1 goto :ok

if /i "%ACTION%"=="check" exit /b 1
if not defined WINIX_NOPAUSE pause
exit /b 1

:ok
if /i "%ACTION%"=="check" exit /b 0
if not defined WINIX_NOPAUSE timeout /t 3 >nul
exit /b 0
