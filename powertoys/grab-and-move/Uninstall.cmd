@echo off
rem Turns the PowerToys "Grab And Move" module off. PowerToys itself and
rem its other modules are left as they are.
rem PowerToys is restarted only if something has to change.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\common\ModuleInstaller.ps1" -Action uninstall -Module GrabAndMove -FeatureDir "%~dp0."
if not errorlevel 1 goto :ok

if not defined WINIX_NOPAUSE pause
exit /b 1

:ok
if not defined WINIX_NOPAUSE timeout /t 3 >nul
exit /b 0
