@echo off
rem Installs every native Windows feature, by running the Install.cmd in each
rem feature directory here. Needs nothing beyond Windows itself.
rem "Install.cmd /check" only reports whether the prerequisite is present.
setlocal

set "HERE=%~dp0"
set "ARG=%~1"
set "WAIT=1"
if defined WINIX_NOPAUSE set "WAIT="
if /i "%ARG%"=="/check" set "WAIT="
set "WINIX_NOPAUSE=1"
set "FAILED="

for /d %%D in ("%HERE%*") do if exist "%%D\Install.cmd" call :run "%%D"

if defined FAILED goto :failed
if defined WAIT timeout /t 3 >nul
exit /b 0

:failed
if defined WAIT pause
exit /b 1

:run
call "%~1\Install.cmd" %ARG%
if errorlevel 1 set "FAILED=1"
exit /b 0
