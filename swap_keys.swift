import Cocoa

// Global reference for re-enabling tap on timeout
var eventTapRef: CFMachPort?

func swapCmdOption(
    _ proxy: CGEventTapProxy,
    _ type: CGEventType,
    _ event: CGEvent,
    _ refcon: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    // Re-enable tap if it gets disabled
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let tap = eventTapRef {
            CGEvent.tapEnable(tap: tap, enable: true)
        }
        return Unmanaged.passUnretained(event)
    }

    let keyCode = event.getIntegerValueField(.keyboardEventKeycode)

    // Swap keycode for modifier key press/release events
    if type == .flagsChanged {
        switch keyCode {
        case 0x37: // Left Command -> Left Option
            event.setIntegerValueField(.keyboardEventKeycode, value: 0x3A)
        case 0x3A: // Left Option -> Left Command
            event.setIntegerValueField(.keyboardEventKeycode, value: 0x37)
        case 0x36: // Right Command -> Right Option
            event.setIntegerValueField(.keyboardEventKeycode, value: 0x3D)
        case 0x3D: // Right Option -> Right Command
            event.setIntegerValueField(.keyboardEventKeycode, value: 0x36)
        default:
            break
        }
    }

    // Swap modifier flags on all events
    var rawFlags = event.flags.rawValue

    // Swap generic Cmd <-> Option flags
    let hasCmd = rawFlags & UInt64(CGEventFlags.maskCommand.rawValue) != 0
    let hasOpt = rawFlags & UInt64(CGEventFlags.maskAlternate.rawValue) != 0

    if hasCmd != hasOpt {
        rawFlags ^= UInt64(CGEventFlags.maskCommand.rawValue)
        rawFlags ^= UInt64(CGEventFlags.maskAlternate.rawValue)
    }

    // Swap device-specific flags:
    //   Left Command  (0x08) <-> Left Option  (0x20)
    //   Right Command (0x10) <-> Right Option  (0x40)
    let devBits = rawFlags & 0xFF
    var newDevBits = devBits & ~UInt64(0x08 | 0x10 | 0x20 | 0x40)

    if devBits & 0x08 != 0 { newDevBits |= 0x20 }  // L.Cmd  -> L.Opt
    if devBits & 0x20 != 0 { newDevBits |= 0x08 }  // L.Opt  -> L.Cmd
    if devBits & 0x10 != 0 { newDevBits |= 0x40 }  // R.Cmd  -> R.Opt
    if devBits & 0x40 != 0 { newDevBits |= 0x10 }  // R.Opt  -> R.Cmd

    rawFlags = (rawFlags & ~0xFF) | newDevBits
    event.flags = CGEventFlags(rawValue: rawFlags)

    return Unmanaged.passUnretained(event)
}

// --- Main ---

// Check accessibility permission
let trusted = AXIsProcessTrusted()
if !trusted {
    print("[!] Accessibility permission required")
    print("    Go to: System Settings > Privacy & Security > Accessibility")
    print("    Add and enable this program")
    let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
    AXIsProcessTrustedWithOptions(opts)
    print("    Please re-run after granting permission")
    exit(1)
}

// Create event tap
let eventMask: CGEventMask = (1 << CGEventType.keyDown.rawValue)
    | (1 << CGEventType.keyUp.rawValue)
    | (1 << CGEventType.flagsChanged.rawValue)

guard let tap = CGEvent.tapCreate(
    tap: .cgSessionEventTap,
    place: .headInsertEventTap,
    options: .defaultTap,
    eventsOfInterest: eventMask,
    callback: swapCmdOption,
    userInfo: nil
) else {
    print("[x] Failed to create event tap, please check accessibility permission")
    exit(1)
}

eventTapRef = tap

let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
CGEvent.tapEnable(tap: tap, enable: true)

print("[*] Cmd <-> Option swap started")
print("    Windows key (Cmd) -> Option")
print("    Alt key (Option)  -> Cmd")
print("    Press Ctrl+C to exit")

signal(SIGINT) { _ in
    print("\n[*] Stopped, keys restored")
    exit(0)
}

CFRunLoopRun()
