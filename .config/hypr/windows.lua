-- Personal window rules, loaded after Omarchy's defaults and the current
-- theme. See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- Omarchy already floats 1Password and LocalSend. The floating-window tag
-- floats, centres and sizes a window to 875x600.

-- Open TickTick and Obsidian in the scratchpad without switching to it.
o.window("^brave-ticktick\\.com__-Default$", { workspace = "special:scratchpad silent" })
o.window("^md\\.obsidian\\.Obsidian$", { workspace = "special:scratchpad silent" })

-- Omarchy's terminal list lacks Tern. Without the tag, SUPER+C and SUPER+V send
-- it plain CTRL+C and CTRL+V instead of the CTRL+SHIFT terminal shortcuts.
o.window("so\\.stencil\\.tern", { tag = "+terminal" })

-- Float Yazi, whether it runs as its own app or in a Ghostty window.
o.window("org\\.omarchy\\.yazi", { tag = "+floating-window" })
o.window({ class = "com\\.mitchellh\\.ghostty", title = "^Yazi:.*" }, { tag = "+floating-window" })

o.window("com.nextcloud.desktopclient.nextcloud", { float = true, center = true })

-- Homelab web apps.
o.window("^brave-homepage\\.fayi\\.network__-Default$", { float = true })
o.window("^brave-haos\\.fayi\\.network__-Default$", { float = true })

-- Chromium data-HTML popups, such as Glimpse.
o.window("^chrome-_text_html.*_body___body_-Default$", { float = true, center = true, size = { 1040, 720 } })

-- Ghostty uses one shared app class, so cliamp is only identifiable after it
-- updates the window title. Float and center it when the suffix appears.
hl.on("window.title", function(window)
	if window ~= nil and window.title:match("%| cliamp$") then
		hl.dispatch(hl.dsp.window.float({ action = "set", window = window }))
		hl.dispatch(hl.dsp.window.center({ window = window }))
	end
end)
