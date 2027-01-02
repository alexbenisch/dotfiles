-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable only the preinstalled app/webapp bindings, set this in the same
-- place in ~/.config/hypr/hyprland.lua:
--   omarchy_preinstalled_bindings = false

-- Add a new binding. xdg-terminal-exec opens the default terminal.
-- o.bind("SUPER + SHIFT + R", "SSH", "xdg-terminal-exec -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- Caps Lock toggles the clipboard history. Bound by keycode, since caps:none in
-- input.lua leaves the key without a keysym.
o.bind("code:66", "Clipboard manager", { panel = "omarchy.clipboard" })

-- Right Alt is the compose key (compose:ralt in input.lua), so drop Omarchy's
-- push-to-talk on it. Dictation stays on Alt + Space and the foot pedal.
hl.unbind("ALT + Alt_R")

-- Tapping SUPER on its own toggles Exposé (the expose.window-overview shell
-- plugin). A tap is short and involves no other key, so SUPER shortcuts and
-- holding SUPER to drag a window do not open it.
do
  local SUPER_L, TAP_MS, STALE_MS = 133, 400, 5000
  local pressed_at, alone, tapped = nil, false, false
  local held = {}

  hl.on("input.keyboard.key", function(code, time, state)
    if state ~= 0 and state ~= 1 then return end
    if code ~= SUPER_L then
      held[code] = state == 1 and time or nil
      alone = false
    elseif state == 1 then
      pressed_at, alone, tapped = time, true, false
      -- Pressed while another key is down. A key held for long is more likely
      -- one whose release was never seen.
      for _, since in pairs(held) do
        if time - since < STALE_MS then alone = false end
      end
    else
      tapped = alone and pressed_at ~= nil and time - pressed_at <= TAP_MS
      pressed_at, alone = nil, false
    end
  end)

  o.bind("SUPER + Super_L", "Exposé (tap SUPER)", function()
    if tapped then hl.dispatch(hl.dsp.event("expose.window-overview:toggle")) end
    tapped = false
  end, { release = true })
end
