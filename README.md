# win2mac-keyboard

Swap **Cmd** and **Option** keys on macOS — designed for Windows users remoting into a Mac.

When using a Windows keyboard to remote into macOS (via RDP, AnyDesk, etc.), the key mapping is:

| Windows Key | Maps to (Mac) | Expected (Mac) |
|---|---|---|
| Windows key | Cmd | Option |
| Alt | Option | Cmd |

This tool swaps Cmd and Option at the macOS system level using `CGEventTap`, so your muscle memory works naturally.

## Build

```bash
swiftc -O -o swap_keys swap_keys.swift -framework Cocoa
```

## Usage

```bash
# Run in foreground
./swap_keys

# Run in background
nohup ./swap_keys > /tmp/swap_keys.log 2>&1 &

# Stop
pkill -f swap_keys
```

### Shell Aliases (optional)

Add to your `~/.zshrc` or `~/.bashrc`:

```bash
_W2M_BIN="$HOME/Documents/dev/github/win2mac-keyboard/swap_keys"
alias keys-on='nohup "$_W2M_BIN" > /tmp/swap_keys.log 2>&1 & echo "Cmd <-> Option swap started (PID: $!)"'
alias keys-off='pkill -f "$_W2M_BIN" 2>/dev/null && echo "Cmd <-> Option swap stopped" || echo "No running instance"'
alias keys-status='pgrep -f "$_W2M_BIN" > /dev/null 2>&1 && echo "Running (PID: $(pgrep -f "$_W2M_BIN"))" || echo "Not running"'
```

Then use: `keys-on`, `keys-off`, `keys-status`.

## Requirements

- macOS
- **Accessibility permission** required: System Settings > Privacy & Security > Accessibility

## License

MIT
