@echo off
rem Removes every native Windows feature, by running the Uninstall.cmd in each
rem feature directory here, returning the settings to the Windows defaults.
setlocal

set "HERE=%~dp0"
set "WAIT=1"
if defined WINIX_NOPAUSE set "WAIT="
set "WINIX_NOPAUSE=1"
set "FAILED="

for /d %%D in ("%HERE%*") do if exist "%%D\Uninstall.cmd" call :run "%%D"

if defined FAILED goto :failed
if defined WAIT timeout /t 3 >nul
exit /b 0

:failed
if defined WAIT pause
exit /b 1

:run
call "%~1\Uninstall.cmd"
if errorlevel 1 set "FAILED=1"
exit /b 0
