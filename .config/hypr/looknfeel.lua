-- Change the default Omarchy look'n'feel.

-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
hl.config({
	general = {
		-- No gaps between windows or borders.
		gaps_in = 2,
		gaps_out = 2,
		border_size = 2,

		-- Change to niri-like side-scrolling layout.
		-- layout = "scrolling",
	},
})

-- Apply the same visible workspace numbers on each monitor. Omarchy assigns
-- each display its own block of IDs and handles floating as a workspace mode.
require("default.hypr.workspace-modes")
local layouts = { [2] = "scrolling", [4] = "scrolling", [5] = "scrolling", [7] = "floating" }
local configured = {}

local function configure_monitor(monitor)
	if monitor.is_mirror then
		return
	end

	local first = o.workspaces.workspace_id(monitor, 1)
	if configured[first] then
		return
	end

	for slot, mode in pairs(layouts) do
		o.workspace_mode({ workspace = first + slot - 1, mode = mode })
	end
	configured[first] = true
end

local function apply_workspace_layouts()
	for _, monitor in ipairs(hl.get_monitors()) do
		configure_monitor(monitor)
	end
end

apply_workspace_layouts()
hl.on("hyprland.start", apply_workspace_layouts)
hl.on("monitor.added", apply_workspace_layouts)

-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
hl.config({
	decoration = {
		-- Use round window corners.
		rounding = 5,

		-- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
		dim_inactive = true,
		dim_strength = 0.3,
	},
})

-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
-- hl.config({
--   animations = {
--     -- Disable all animations.
--     enabled = false,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
-- hl.config({
--   layout = {
--     -- Avoid overly wide single-window layouts on wide screens.
--     single_window_aspect_ratio = { 1, 1 },
--   },
-- })

-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
hl.config({
	scrolling = {
		-- See only one column per screen instead of two.
		column_width = 0.5,
		direction = "right",
		fullscreen_on_one_column = true,
		focus_fit_method = 1,
		follow_focus = true,
	},
})

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.
