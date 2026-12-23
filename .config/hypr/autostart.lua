-- Extra autostart processes.
-- o.launch_on_start("my-service")

-- Launch TickTick when the Hyprland session starts.
o.exec_on_start("omarchy-launch-webapp https://ticktick.com/")

-- Launch Obsidian when the Hyprland session starts.
o.launch_on_start("obsidian")

-- Run Solaar in the tray so it reapplies mouse settings on reconnect.
o.launch_on_start("solaar --window=hide")
