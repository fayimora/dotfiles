-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Swap notification shortcuts: plain Super dismisses; Alt acts on the card.
o.rebind("SUPER + comma", "Dismiss last notification", { ipc = "notifications.dismissOne" })
o.rebind("SUPER + ALT + comma", "Dismiss, invoke, or focus last notification", { ipc = "notifications.act" })

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- o.bind("SUPER + SHIFT + T", "Float, resize, and center window", function()
-- 	local window = hl.get_active_window()
-- 	local monitor = hl.get_active_monitor()
-- 	if not window or not monitor then
-- 		return
-- 	end

-- 	if not window.floating then
-- 		hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
-- 	end

-- 	hl.dispatch(hl.dsp.window.resize({
-- 		x = math.floor(monitor.width * 0.3),
-- 		y = math.floor(monitor.height * 0.3),
-- 		relative = false,
-- 	}))
-- 	hl.dispatch(hl.dsp.window.center())
-- end)

-- Replace the Omarchy menu with Omacast; keep the hotkey active in its submap.
o.rebind("SUPER + SPACE", "Omacast launcher", hl.dsp.global("omacast:toggle"), { submap_universal = true })

-- Omacast uses this submap so Super+J/K reach the launcher for navigation.
hl.define_submap("omacast", function()
	hl.bind("SUPER + F24", hl.dsp.no_op()) -- a submap needs one bind to exist
end)

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- Restore personal web-app and application bindings from before Quattro.
hl.unbind("SUPER + SHIFT + A") -- was: ChatGPT
hl.unbind("SUPER + SHIFT + G") -- was: Signal
hl.unbind("SUPER + SHIFT + C") -- was: HEY Calendar
hl.unbind("SUPER + SHIFT + E") -- was: HEY Email

o.bind("SUPER + SHIFT + A", "OpenWebUI", { webapp = "https://chat.fayi.network" })
o.bind("SUPER + SHIFT + G", "Telegram", { launch = "Telegram", focus = "^org\\.telegram\\.desktop$" })
o.bind("SUPER + SHIFT + C", "Google Calendar", { webapp = "https://calendar.google.com" })
o.bind("SUPER + SHIFT + E", "Gmail", { webapp = "https://mail.google.com", focus = true })

-- Disable Quattro's Work tmux binding. Herdr remains on SUPER + CTRL + RETURN.
hl.unbind("SUPER + ALT + RETURN") -- was: attach/create the Work tmux session

-- Expand scrolling-layout columns independently; restore every column separately.
o.bind("SUPER + SHIFT + L", "Expand active column", function()
	hl.dispatch(hl.dsp.layout("colresize 1.0"))
end)

o.bind("SUPER + SHIFT + CTRL + L", "Reset all column widths", function()
	hl.dispatch(hl.dsp.layout("colresize all 0.5"))
end)

-- Consume or expel windows on either side of the active scrolling column.
o.bind("SUPER + BRACKETLEFT", "Consume or expel previous window", hl.dsp.layout("consume_or_expel prev"))
o.bind("SUPER + BRACKETRIGHT", "Consume or expel next window", hl.dsp.layout("consume_or_expel next"))

-- Freeze or release the scrolling viewport on the active workspace.
-- o.bind("SUPER + SHIFT + I", "Toggle scrolling viewport lock", hl.dsp.layout("inhibit_scroll"))

-- Keep SUPER + J's default Dwindle behavior, but make it manage columns when
-- the active workspace uses the scrolling layout.
hl.unbind("SUPER + J") -- was: Toggle window split
o.bind("SUPER + J", "Toggle split / consume or expel", function()
	local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
	if not workspace then
		return
	end

	if workspace.tiled_layout == "scrolling" then
		hl.dispatch(hl.dsp.layout("consume_or_expel prev"))
	elseif workspace.tiled_layout == "dwindle" then
		hl.dispatch(hl.dsp.layout("togglesplit"))
	end
end)

-- strata-installer: file-manager start
hl.unbind("SUPER + SHIFT + F")
hl.unbind("SUPER + ALT + SHIFT + F")
o.bind("SUPER + SHIFT + F", "File manager", { launch = "/usr/bin/strata" })
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)",
  "uwsm-app -- /usr/bin/strata \"$(omarchy-cmd-terminal-cwd)\"")
-- strata-installer: file-manager end

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.rebind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end
