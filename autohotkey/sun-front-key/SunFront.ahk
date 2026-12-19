#Requires AutoHotkey v2.0
#SingleInstance Force

; Caps Lock as the Sun "Front" key: raise the focused window if another
; window covers it, otherwise send it to the back. Focus does not change.
; Works on its own; pairs well with focus-follows-mouse without raise-on-hover,
; where the focused window is often underneath others.

*CapsLock::FrontKey()

FrontKey() {
    hwnd := WinExist("A")             ; active window = window under the pointer
    if !hwnd || IsShell(hwnd)
        return
    try {
        if IsObscured(hwnd) {
            WinMoveTop hwnd           ; raise, focus unchanged
            if IsObscured(hwnd) {     ; fallback if Windows ignored the raise
                WinSetAlwaysOnTop 1, hwnd
                WinSetAlwaysOnTop 0, hwnd
            }
        } else {
            WinMoveBottom hwnd        ; lower, focus unchanged
        }
    }
}

IsShell(hwnd) {
    try cls := WinGetClass(hwnd)
    catch
        return true
    return cls = "Progman" || cls = "WorkerW" || cls = "Shell_TrayWnd"
        || cls = "Shell_SecondaryTrayWnd"
}

; True if any real window above hwnd in the Z-order overlaps it.
IsObscured(hwnd) {
    GetRect(hwnd, &l, &t, &r, &b)
    for other in WinGetList() {       ; top-to-bottom Z-order
        if other = hwnd
            return false
        if !IsRealWindow(other)
            continue
        GetRect(other, &l2, &t2, &r2, &b2)
        if l2 < r && r2 > l && t2 < b && b2 > t
            return true
    }
    return false
}

IsRealWindow(hwnd) {
    try {
        if IsShell(hwnd) || WinGetMinMax(hwnd) = -1 || IsCloaked(hwnd)
            return false
        ex := WinGetExStyle(hwnd)
        ; skip always-on-top, tool, click-through and no-activate windows
        if ex & 0x8 || ex & 0x80 || ex & 0x20 || ex & 0x08000000
            return false
        return true
    }
    return false
}

IsCloaked(hwnd) {
    cloaked := 0
    DllCall("dwmapi\DwmGetWindowAttribute", "ptr", hwnd, "uint", 14
        , "int*", &cloaked, "uint", 4)
    return cloaked != 0
}

; Visible bounds, without the invisible resize borders Windows adds.
GetRect(hwnd, &l, &t, &r, &b) {
    rc := Buffer(16, 0)
    if DllCall("dwmapi\DwmGetWindowAttribute", "ptr", hwnd, "uint", 9
        , "ptr", rc, "uint", 16) = 0 {
        l := NumGet(rc, 0, "int"), t := NumGet(rc, 4, "int")
        r := NumGet(rc, 8, "int"), b := NumGet(rc, 12, "int")
    } else {
        WinGetPos &x, &y, &w, &h, hwnd
        l := x, t := y, r := x + w, b := y + h
    }
}
