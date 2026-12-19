#Requires AutoHotkey v2.0
#SingleInstance Force

; Toggle Caps Lock with the Shift keys, for when the Caps Lock key itself
; is used for something else:
;   - press both Shift keys together, or
;   - double-tap either Shift key.

DoubleTapMs := 300                    ; longest gap between the two taps

~LShift & RShift::
~RShift & LShift::ToggleCapsLock()

~LShift Up::ShiftTap("LShift")
~RShift Up::ShiftTap("RShift")

ToggleCapsLock() {
    SetCapsLockState !GetKeyState("CapsLock", "T")
}

; Called when a Shift key is released. Two clean taps of the same Shift key
; in quick succession toggle Caps Lock. A tap is "clean" when no other key
; was pressed while Shift was down, so normal typing never counts.
ShiftTap(key) {
    static lastKey := "", lastTick := 0
    if !InStr(A_PriorKey, "Shift") {
        lastKey := ""
        return
    }
    now := A_TickCount
    if key = lastKey && now - lastTick <= DoubleTapMs {
        lastKey := ""
        ToggleCapsLock()
    } else {
        lastKey := key
        lastTick := now
    }
}
