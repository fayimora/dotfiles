-- FW13 (Framework Laptop 13). Linked to ~/.config/hypr/host.lua.

hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 2 })

hl.config({
	input = {
		kb_options = "compose:caps,shift:both_capslock_cancel,altwin:swap_alt_win",
		sensitivity = 0.20,
	},
})

o.window("org\\.omarchy\\.herdr", { scroll_touchpad = 1.5 })

-- Four-finger horizontal swipes change workspaces.
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })

-- Three-finger horizontal swipes move focus between windows.
hl.gesture({ fingers = 3, direction = "left", action = function() hl.dispatch(hl.dsp.focus({ direction = "r" })) end })
hl.gesture({ fingers = 3, direction = "right", action = function() hl.dispatch(hl.dsp.focus({ direction = "l" })) end })
