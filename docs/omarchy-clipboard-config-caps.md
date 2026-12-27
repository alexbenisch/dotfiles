# Omarchy Clipboard Manager on Caps Lock

How the Omarchy clipboard manager works, and how Caps Lock (disabled as a modifier) is bound to open it.

## Omarchy's Clipboard Manager

Omarchy does not ship a third-party clipboard manager (no cliphist, clipse or CopyQ). Clipboard history is built into the Omarchy shell (Quickshell) as the **`omarchy.clipboard`** plugin.

| Part | Location / Detail |
|------|-------------------|
| Plugin | `/usr/share/omarchy/shell/plugins/clipboard/` (`Clipboard.qml`, `ClipboardHistory.js`, `capture.sh`, `manifest.json`) |
| Capture | Two `wl-paste --watch` processes (text and `image/png`) pipe each copy into `capture.sh` |
| Images | Stored deduplicated by SHA-256 in `~/.local/state/omarchy/clipboard-images/` |
| Sensitive data | Skipped when `CLIPBOARD_STATE=sensitive` or the `x-kde-passwordManagerHint` mime type is set (password managers) |
| Backend | `wl-clipboard` |

### Default Keybindings

From `/usr/share/omarchy/default/hypr/bindings/clipboard.lua`:

| Keys | Action |
|------|--------|
| `SUPER + C` | Universal copy (sends `Ctrl+Insert` in terminals) |
| `SUPER + V` | Universal paste (sends `Shift+Insert` in terminals) |
| `SUPER + CTRL + V` | Clipboard manager (`{ panel = "omarchy.clipboard" }`) |

### Related Commands

```bash
omarchy-menu-clipboard          # Toggle the clipboard manager (= omarchy menu clipboard)
omarchy-clipboard-open
omarchy-clipboard-paste-text
omarchy-clipboard-paste-file
```

## Caps Lock → Clipboard Manager

Both files below are managed by chezmoi (`dot_config/hypr/input.lua` and `dot_config/hypr/bindings.lua`), so on a new machine:

```bash
chezmoi diff ~/.config/hypr/input.lua ~/.config/hypr/bindings.lua    # review first
chezmoi apply ~/.config/hypr/input.lua ~/.config/hypr/bindings.lua
```

After editing the live files, run `chezmoi re-add` on them to update the repo.

### Disabling Caps Lock

Caps Lock is disabled in `~/.config/hypr/input.lua`:

```lua
hl.config({
  input = {
    kb_options = "caps:none,compose:ralt",
  },
})
```

(Omarchy's default is `omarchy:shift_caps_compose`: Caps Lock locks as usual and `Shift + Caps Lock` is the Compose key. Setting `kb_options` replaces it, so Compose moves to Right Alt with `compose:ralt`.)

Omarchy also uses Right Alt for push-to-talk dictation. `bindings.lua` removes that with `hl.unbind("ALT + Alt_R")`; dictation stays on `ALT + SPACE` and the foot pedal.

The keyboard layout is not set here; it comes from Omarchy's default.

With `caps:none` the key produces no keysym (`VoidSymbol`), so it cannot be bound by name. The kernel still delivers the physical keycode, so it can be bound by **keycode 66**.

### Binding

Appended to `~/.config/hypr/bindings.lua`:

```lua
-- Caps Lock toggles the clipboard history. Bound by keycode, since caps:none in
-- input.lua leaves the key without a keysym.
o.bind("code:66", "Clipboard manager", { panel = "omarchy.clipboard" })
```

- `o.bind` is Omarchy's helper (`/usr/share/omarchy/default/hypr/helpers.lua`); it wraps `hl.bind`. `{ panel = ... }` toggles a shell panel, the same form Omarchy uses for `SUPER + CTRL + V`.
- `code:N` syntax is also used by Omarchy's own defaults (e.g. `SUPER + SHIFT + code:201`).
- `SUPER + CTRL + V` keeps working as well.

### Apply and Verify

```bash
hyprctl reload && hyprctl configerrors      # should print "ok" and no errors
hyprctl binds | grep -B8 -A3 'description: Clipboard manager'
```

Expected entry (shortened), next to the `SUPER + CTRL + V` one:

```
bind
	modmask: 0
	key: code:66
	keycode: 66
	description: Clipboard manager
```

Then press Caps Lock — the clipboard manager should toggle.

### Finding a Keycode

If a different key is wanted, find its keycode with:

```bash
wev          # press the key, read "key: <n>" and add 8 → XKB keycode
# or
xev          # under XWayland, prints "keycode <n>" directly
```

Caps Lock is evdev `58` → XKB `66`.

### Revert

Delete the `o.bind("code:66", ...)` lines from `~/.config/hypr/bindings.lua` and the `kb_options` block from `~/.config/hypr/input.lua` (this also moves Compose back to `Shift + Caps Lock`; delete the `hl.unbind("ALT + Alt_R")` line too to restore push-to-talk), run `hyprctl reload`, then `chezmoi re-add` both files.
