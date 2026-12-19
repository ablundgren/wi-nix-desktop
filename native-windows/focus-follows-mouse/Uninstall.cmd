@echo off
rem Returns window focus to the Windows defaults: click to focus,
rem no focus-follows-mouse, 500 ms hover delay value.
rem Applies immediately for the current user and persists across logins.
setlocal

powershell -NoProfile -Command "$s = Add-Type -Namespace Win32 -Name Spi -PassThru -MemberDefinition '[DllImport(\"user32.dll\")] public static extern bool SystemParametersInfo(uint action, uint uiParam, IntPtr pvParam, uint winIni);'; $ok = $s::SystemParametersInfo(0x1001, 0, [IntPtr]0, 3) -and $s::SystemParametersInfo(0x100D, 0, [IntPtr]0, 3) -and $s::SystemParametersInfo(0x2003, 0, [IntPtr]500, 3); if ($ok) { 'Focus follows mouse: OFF, Windows defaults' } else { 'Failed to change the focus settings.'; exit 1 }"
if not errorlevel 1 goto :ok

if not defined WINIX_NOPAUSE pause
exit /b 1

:ok
if not defined WINIX_NOPAUSE timeout /t 3 >nul
exit /b 0
