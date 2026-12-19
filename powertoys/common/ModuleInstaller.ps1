# Shared install logic for the PowerToys features in this directory's
# siblings (grab-and-move). It does not install PowerToys.
#
# Turns one PowerToys module on with the settings.json from a feature
# directory (install), or off (uninstall). "check" changes nothing and only
# reports whether PowerToys is present and has that module.
#
# PowerToys only reads its settings files when it starts, so when a change
# is needed this stops PowerToys, edits the files and starts it again.
# When nothing needs changing, PowerToys is left alone.
param(
    [ValidateSet('install', 'uninstall', 'check')]
    [string]$Action = 'install',

    # The module's name in PowerToys' settings, for example GrabAndMove.
    # It is both the key in the "enabled" list and the module's data folder.
    [Parameter(Mandatory)]
    [string]$Module,

    # The feature directory in this repository; holds the settings.json to
    # install. Its name is used in messages.
    [Parameter(Mandatory)]
    [string]$FeatureDir
)
$ErrorActionPreference = 'Stop'

$FeatureDir = (Resolve-Path $FeatureDir).Path
$feature    = Split-Path $FeatureDir -Leaf

# Reports a missing prerequisite and exits with an error.
function Stop-Missing([string]$reason, [string[]]$help) {
    if ($Action -eq 'check') {
        "  ${feature}: $reason"
    } else {
        "$feature was NOT installed: $reason"
        $help | ForEach-Object { "  $_" }
        '  Then run this again.'
    }
    exit 1
}

$exe = @("$env:ProgramFiles\PowerToys\PowerToys.exe", "$env:LOCALAPPDATA\PowerToys\PowerToys.exe") |
    Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $exe) {
    if ($Action -eq 'uninstall') { "${feature}: PowerToys is not installed; nothing to do."; exit 0 }
    Stop-Missing 'needs PowerToys, which is not installed.' @(
        'Install it with:   winget install Microsoft.PowerToys',
        'or get it from the Microsoft Store or',
        'https://github.com/microsoft/PowerToys/releases',
        'Start PowerToys once after installing it.')
}

$data    = Join-Path $env:LOCALAPPDATA 'Microsoft\PowerToys'
$general = Join-Path $data 'settings.json'
$modDir  = Join-Path $data $Module
$modFile = Join-Path $modDir 'settings.json'
$wanted  = Join-Path $FeatureDir 'settings.json'
$want    = ($Action -eq 'install')
$pattern = '"' + [regex]::Escape($Module) + '"\s*:\s*(true|false)'

if (-not (Test-Path $general)) {
    if ($Action -eq 'uninstall') { "${feature}: PowerToys has no settings yet; nothing to do."; exit 0 }
    Stop-Missing 'PowerToys is installed but has never been started.' @(
        'Start PowerToys once so that it creates its settings.')
}

$match = [regex]::Match([IO.File]::ReadAllText($general), $pattern)
if (-not $match.Success) {
    if ($Action -eq 'uninstall') { "${feature}: this PowerToys has no $Module module; nothing to do."; exit 0 }
    Stop-Missing "this version of PowerToys has no $Module module." @(
        "Update PowerToys to a version that includes $Module.")
}

if ($Action -eq 'check') { exit 0 }

$isOn = $match.Groups[1].Value -eq 'true'
$same = (Test-Path $modFile) -and
    ((Get-Content $modFile -Raw).Trim() -eq (Get-Content $wanted -Raw).Trim())

if ($want -and $isOn -and $same) { "${feature}: already on with these settings."; exit 0 }
if (-not $want -and -not $isOn)  { "${feature}: already off."; exit 0 }

$running = Get-Process PowerToys -ErrorAction SilentlyContinue
if ($running) {
    try {
        $running | Stop-Process -Force
        $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
    } catch {
        "$feature was NOT changed: could not stop PowerToys."
        '  It may be running as administrator. Change the module in the'
        '  PowerToys settings window instead.'
        exit 1
    }
}

if ($want) {
    New-Item -ItemType Directory -Force $modDir | Out-Null
    Copy-Item $wanted $modFile -Force
}

# Change only the one true/false value, keeping the rest of the file and
# its encoding exactly as PowerToys wrote it.
$bytes  = [IO.File]::ReadAllBytes($general)
$hasBom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
$text   = [IO.File]::ReadAllText($general)
$match  = [regex]::Match($text, $pattern)
$value  = if ($want) { 'true' } else { 'false' }
$text   = $text.Substring(0, $match.Index) + '"' + $Module + '":' + $value +
          $text.Substring($match.Index + $match.Length)
[IO.File]::WriteAllText($general, $text, (New-Object Text.UTF8Encoding $hasBom))

Start-Process $exe
if ($want) { "${feature}: ON. PowerToys was restarted." }
else       { "${feature}: OFF. PowerToys was restarted." }
exit 0
