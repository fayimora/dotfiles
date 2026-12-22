-- Forge (desktop). Linked to ~/.config/hypr/host.lua.

-- 4K@240 needs DSC over DP 1.4; stays at 120 while the sync-flood crashes are under test.
hl.monitor({ output = "DP-1", mode = "3840x2160@120", position = "auto", scale = 1.6 })
hl.monitor({ output = "HDMI-A-1", mode = "3840x2160@240", position = "auto", scale = 1.6 })

-- Required by XWayland apps such as tsui.
hl.env("XAUTHORITY", "/home/fayi/.Xauthority")

o.bind("SUPER + SHIFT + R", "Reddit", { webapp = "https://reddit.com/" })
