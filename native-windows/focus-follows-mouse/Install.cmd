@echo off
rem Unix-style focus: the window under the pointer gets keyboard focus,
rem without being raised, after a short delay.
rem Applies immediately for the current user and persists across logins.
rem Needs nothing installed and no admin rights.
rem "Install.cmd /check" only reports whether prerequisites are present;
rem this feature has none.
setlocal
if /i "%~1"=="/check" exit /b 0

set DELAY_MS=50

powershell -NoProfile -Command "$s = Add-Type -Namespace Win32 -Name Spi -PassThru -MemberDefinition '[DllImport(\"user32.dll\")] public static extern bool SystemParametersInfo(uint action, uint uiParam, IntPtr pvParam, uint winIni);'; $ok = $s::SystemParametersInfo(0x1001, 0, [IntPtr]1, 3) -and $s::SystemParametersInfo(0x100D, 0, [IntPtr]0, 3) -and $s::SystemParametersInfo(0x2003, 0, [IntPtr]%DELAY_MS%, 3); if ($ok) { 'Focus follows mouse: ON, no raise, %DELAY_MS% ms delay' } else { 'Failed to change the focus settings.'; exit 1 }"
if not errorlevel 1 goto :ok

if not defined WINIX_NOPAUSE pause
exit /b 1

:ok
if not defined WINIX_NOPAUSE timeout /t 3 >nul
exit /b 0
