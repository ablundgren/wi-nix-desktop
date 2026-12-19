# wi-nix-desktop

Unix-style desktop habits for Windows 11: the window behaviours you got from
Sun workstations running SunOS and Solaris in the late 1980s and 1990s, and
still get from KDE and other Unix window managers today, rebuilt from
Windows settings, PowerToys and two small AutoHotkey scripts.

## Features

Each feature lives in its own directory and can be installed on its own.

| Directory | Behaviour | Needs |
|---|---|---|
| `native-windows/focus-follows-mouse` | The window under the pointer gets keyboard focus, without being raised | Windows only |
| `powertoys/grab-and-move` | Alt + drag moves a window, Alt + right-drag resizes it | PowerToys |
| `autohotkey/sun-front-key` | Caps Lock raises the focused window if it is covered, otherwise sends it to the back | AutoHotkey v2 |
| `autohotkey/caps-lock-toggle` | Both Shift keys together, or a double-tap of either Shift, toggles Caps Lock | AutoHotkey v2 |

Features are grouped by the tool they depend on. Everything that needs
AutoHotkey is under `autohotkey`, everything that needs PowerToys is
under `powertoys`, and everything that needs only Windows itself is under
`native-windows`. A group has a `common` directory when its features share
install logic.

### The Sun Front key

The Sun Front key is modelled on the `Front` key found on Sun keyboards of
the late 1980s and 1990s, which raised or lowered a window under OpenWindows
and later CDE. It lives on as the keysym `SunFront`, which still works on
Linux desktops today under both X11 and Wayland, for example by remapping
Caps Lock to it and binding it to raise/lower in the window manager.

It acts on the focused window and works on its own. It pairs well with
`focus-follows-mouse`, where the focused window is often underneath others
and the key brings it forward. With ordinary click-to-focus the focused
window is usually already in front, so the key mostly sends it to the back.

## Installing

1. Get this repository onto the machine (clone it, or download it as a ZIP).
2. Double-click `Install.cmd`.

`Install.cmd` runs the `Install.cmd` in every top-level directory. Those in
`autohotkey`, `powertoys` and `native-windows` run the one in each feature
beneath them. It checks every feature's prerequisites first. If AutoHotkey
v2 or PowerToys is
missing it installs nothing, shows which features need what and how to get
it, and waits for a key press. Install what is missing and run `Install.cmd`
again.

Each feature's `Install.cmd` accepts `/check`, which changes nothing and
only reports whether that feature's prerequisite is present.

| Prerequisite | Install with | Or from |
|---|---|---|
| AutoHotkey v2 | `winget install AutoHotkey.AutoHotkey` | <https://www.autohotkey.com/> ("Current user" needs no admin rights) |
| PowerToys | `winget install Microsoft.PowerToys` | Microsoft Store, or <https://github.com/microsoft/PowerToys/releases> |

Start PowerToys once after installing it, so that it creates its settings.

To install or remove a single feature, run the `Install.cmd` or
`Uninstall.cmd` inside its directory. `Uninstall.cmd` at the top level
removes all of them. AutoHotkey and PowerToys themselves are never
uninstalled.

## What each installer does

- **`native-windows/focus-follows-mouse`:** sets three per-user Windows settings (focus
  follows mouse on, raise on hover off, hover delay). Uninstalling returns
  them to the Windows defaults.
- **`powertoys/grab-and-move`:** turns on the PowerToys Grab And Move module and
  copies `settings.json` into PowerToys' data folder. PowerToys is restarted
  only if something had to change. Uninstalling turns the module off.
- **`autohotkey/sun-front-key`, `autohotkey/caps-lock-toggle`:** copy the
  feature's `.ahk` file to
  `Documents\AutoHotkey\wi-nix-desktop\<feature>`, rebuild the entry script
  `Wi-Nix-Desktop.ahk` there so it includes every installed feature, add a
  login shortcut for it, and start it. All AutoHotkey features run in one
  process with one tray icon.

## Developing

This repository is where the scripts are developed. They do not run from
here. Edit the files here, then run `Install.cmd` (top level, or the
feature's own) to deploy; the installed copies are overwritten, so do not
edit them directly.

To add an AutoHotkey feature, create a directory under `autohotkey` with its
`.ahk` file and copy `Install.cmd` and `Uninstall.cmd` from
`autohotkey/sun-front-key`. `autohotkey/Install.cmd` picks up any directory
there that contains an `Install.cmd`, and the top-level installer does the
same for top-level directories.

`autohotkey/common/ScriptInstaller.cmd` holds the install logic the
AutoHotkey features share: copying a feature's script, rebuilding the entry
script, and managing the login shortcut. It does not install AutoHotkey.

`powertoys/common/ModuleInstaller.ps1` holds the logic for PowerToys
features: turning a named module on or off and copying its `settings.json`.
To add another PowerToys feature, create a directory under `powertoys` with
the module's `settings.json` and copy `Install.cmd` and `Uninstall.cmd` from
`powertoys/grab-and-move`, changing the module name. It does not install
PowerToys.

## Adjusting

- **Hover delay:** `DELAY_MS` at the top of
  `native-windows/focus-follows-mouse/Install.cmd`, in milliseconds.
- **Double-tap speed:** `DoubleTapMs` at the top of
  `autohotkey/caps-lock-toggle/CapsLockToggle.ahk`.
- **Grab and move options:** change them in the PowerToys settings window,
  then copy `%LOCALAPPDATA%\Microsoft\PowerToys\GrabAndMove\settings.json`
  over `powertoys/grab-and-move/settings.json` to keep them.

Run the feature's `Install.cmd` after changing a file here.

## Notes and limits

- Everything is per user and needs no admin rights.
- The installers run short PowerShell commands. They fail if PowerShell is
  locked to Constrained Language Mode. The PowerToys features run a script
  file with `-ExecutionPolicy Bypass`, which an execution policy set by
  Group Policy overrides.
- The PowerToys features edit PowerToys' own settings files, which are not a
  documented interface. It changes one true/false value and stops with a
  message if it does not find it.
- Nothing else may remap Caps Lock (for example PowerToys Keyboard Manager).
- The Control Panel option "Activate a window by hovering over it with the
  mouse" also turns on raise-on-hover. If you tick it, run
  `native-windows/focus-follows-mouse/Install.cmd` again afterwards.
- The Sun Front key and Caps Lock toggles do not work while an elevated (admin)
  window has focus, unless AutoHotkey itself runs elevated.
- A window counts as "covered" when another window's rectangle overlaps it,
  so oddly shaped or transparent windows can count as covering.
- Raising a window without changing focus relies on Windows allowing it for
  the focused window, with an always-on-top on/off toggle as a fallback.

## Licence

MIT; see `LICENSE`. AutoHotkey and PowerToys are separate programs with
their own licences and are not included here.
