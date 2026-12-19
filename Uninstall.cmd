@echo off
rem Removes every feature of wi-nix-desktop for the current user, by
rem running the Uninstall.cmd in each feature directory.
rem AutoHotkey and PowerToys themselves are not uninstalled.
setlocal

set "SRC=%~dp0"
set "WINIX_NOPAUSE=1"
set "FAILED="

for /d %%D in ("%SRC%*") do if exist "%%D\Uninstall.cmd" call :run "%%D"

echo.
if defined FAILED goto :some_failed
echo All features are removed.
timeout /t 5 >nul
exit /b 0

:some_failed
echo Not removed:%FAILED%
echo See the messages above.
pause
exit /b 1

:run
echo.
echo === %~nx1
call "%~1\Uninstall.cmd"
if errorlevel 1 set "FAILED=%FAILED% %~nx1"
exit /b 0
