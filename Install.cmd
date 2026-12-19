@echo off
rem Installs every feature of wi-nix-desktop for the current user, by
rem running the Install.cmd in each feature directory.
rem
rem It first checks every feature's prerequisites. If anything is missing
rem it installs NOTHING, says what is missing and how to get it, and waits
rem for a key press. Safe to run again at any time, and the way to deploy
rem changes made in this repository.
setlocal

set "SRC=%~dp0"
set "WAIT=1"
if defined WINIX_NOPAUSE set "WAIT="
set "WINIX_NOPAUSE=1"
set "FAILED="
set "REPORT=%TEMP%\wi-nix-desktop-check.txt"

rem --- Check prerequisites before changing anything -----------------------

if exist "%REPORT%" del "%REPORT%"
for /d %%D in ("%SRC%*") do if exist "%%D\Install.cmd" call :check "%%D"
if not defined FAILED goto :install

echo.
echo ======================================================================
echo   NOTHING WAS INSTALLED: prerequisites are missing
echo ======================================================================
echo.
type "%REPORT%"
del "%REPORT%"
echo.
echo   How to get them:
echo     AutoHotkey v2   winget install AutoHotkey.AutoHotkey
echo                     or https://www.autohotkey.com/  - choose "Current user"
echo     PowerToys       winget install Microsoft.PowerToys
echo                     or the Microsoft Store; start it once after installing
echo.
echo   Install what is missing, then run Install.cmd again.
echo   To install only some features, run the Install.cmd in their directories.
echo.
if defined WAIT pause
exit /b 1

rem --- Install every feature ----------------------------------------------

:install
if exist "%REPORT%" del "%REPORT%"
for /d %%D in ("%SRC%*") do if exist "%%D\Install.cmd" call :run "%%D"

echo.
if defined FAILED goto :some_failed
echo All features are installed.
if defined WAIT timeout /t 5 >nul
exit /b 0

:some_failed
echo ======================================================================
echo   INSTALL FAILED for:%FAILED%
echo ======================================================================
echo   See the messages above.
echo.
if defined WAIT pause
exit /b 1

:check
call "%~1\Install.cmd" /check >>"%REPORT%" 2>&1
if errorlevel 1 set "FAILED=%FAILED% %~nx1"
exit /b 0

:run
echo.
echo === %~nx1
call "%~1\Install.cmd"
if errorlevel 1 set "FAILED=%FAILED% %~nx1"
exit /b 0
