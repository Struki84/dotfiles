-- Personal Hyprland overrides. Loaded via require("hypr.user") from
-- ~/.config/hypr/hyprland.lua, after Omarchy's defaults.
--
-- Validate:  hyprctl reload && hyprctl configerrors
-- Bindings:  omarchy menu keybindings --print

local home = os.getenv("HOME")

-- ENVIRONMENT ----------------------------------------------------------------

hl.env("OMARCHY_SCREENSHOT_DIR", home .. "/Pictures/Screenshots")
hl.env("OMARCHY_SCREENRECORD_DIR", home .. "/Videos/ScreenRecordings")

-- GTK 4.24 tells Hyprland not to blur its windows. This leaves it to Hyprland again.
hl.env("GDK_WAYLAND_DISABLE", "ext_background_effect_manager_v1", true)

-- AUTOSTART ------------------------------------------------------------------

o.launch_on_start("torrent-sentry")
o.launch_on_start("1password")

-- NAVIGATION & SHORTCUTS -----------------------------------------------------
-- Alt is the primary modifier for my own bindings; SUPER stays with Omarchy.

-- Launcher
o.bind("ALT + SPACE", "Launcher", "omarchy-menu")
hl.unbind("SUPER + SPACE")

-- Workspace navigation on the home row.
for index, key in ipairs({ "A", "S", "D", "F" }) do
	local workspace = tostring(index)
	o.bind("ALT + " .. key, "Switch to workspace " .. workspace, hl.dsp.focus({ workspace = workspace }))
	o.bind(
		"ALT + SHIFT + " .. key,
		"Move window silently to workspace " .. workspace,
		hl.dsp.window.move({ workspace = workspace, follow = false })
	)
end

-- Launch-or-focus main apps.
o.bind("ALT + 1", "Brave", { focus = "Brave-browser", launch = "brave" })
o.bind(
	"ALT + 2",
	"Tmux",
	{ focus = "^korriban(?=:)", launch = "alacritty -e bash -c 'tmux attach || tmux new -s Dev'" }
)
-- o.bind(
-- 	"SUPER + 2",
-- 	"Terminal",
-- 	{ focus = "Alacritty", launch = "omarchy-launch-terminal bash -c 'tmux attach || tmux new -s Dev'" }
-- )
o.bind("ALT + 3", "Vesktop", { focus = "Vesktop", launch = "vesktop" })
o.bind("ALT + 4", "Notion", { focus = "Notion", launch = "notion-app" })

-- Close window.
o.bind("ALT + Q", "Close window", hl.dsp.window.close())

-- Terminal opens straight into tmux.
hl.unbind("SUPER + RETURN")
hl.unbind("SUPER + ALT + RETURN")
o.bind("ALT + RETURN", "Terminal", o.launch_terminal())

o.bind("ALT + CTRL + RETURN", "Ask agent", "omarchy-ask")

-- Apple keyboard variant (SUPER instead of ALT). Uncomment to use.
-- hl.unbind("SUPER + S")
-- hl.unbind("SUPER + F")
-- hl.unbind("SUPER + ALT + S")
-- for index, key in ipairs({ "A", "S", "D", "F" }) do
-- 	local workspace = tostring(index)
-- 	o.bind("SUPER + " .. key, "Switch to workspace " .. workspace, hl.dsp.focus({ workspace = workspace }))
-- 	o.bind(
-- 		"SUPER + SHIFT + " .. key,
-- 		"Move window silently to workspace " .. workspace,
-- 		hl.dsp.window.move({ workspace = workspace, follow = false })
-- 	)
-- end
-- for index = 1, 4 do
-- 	hl.unbind("SUPER + code:" .. tostring(index + 9))
-- end
-- o.bind("SUPER + 1", "Brave", { focus = "Brave-browser", launch = "brave" })
-- o.bind(
-- 	"SUPER + 2",
-- 	"Terminal",
-- 	{ focus = "Alacritty", launch = "omarchy-launch-terminal bash -c 'tmux attach || tmux new -s Dev'" }
-- )
-- o.bind("SUPER + 3", "Ferdium", { focus = "Ferdium", launch = "ferdium" })
-- o.bind("SUPER + 4", "Notion", { focus = "Notion", launch = "notion-app" })
--
-- o.bind("SUPER + Q", "Close window", hl.dsp.window.close())
--
-- o.bind("SUPER + CTRL + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

-- Border colors, blur and opacity come from the active Omarchy theme.
hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 4,
		border_size = 1,
		resize_on_border = true,
	},
	decoration = {
		rounding = 4,
		-- active_opacity = 1.0,
		-- inactive_opacity = 0.7,
		fullscreen_opacity = 1,
	},
})

-- WINDOW RULES ---------------------------------------------------------------
-- https://wiki.hypr.land/Configuring/Basics/Window-Rules/
o.window("net.lutris.Lutris", {
	float = true,
	center = true,
	size = { 1000, 700 },
})

o.window({ title = "Battle.net" }, {
	float = true,
	center = true,
	size = { 1000, 700 },
})

-- MONITORS -------------------------------------------------------------------
-- hyprctl monitors all

hl.monitor({ output = "DP-1", mode = "3440x1440@180", position = "0x0", scale = 1 })

o.window("dev.huacnlee.omamail", { tag = "+chromium-based-browser" })
o.window("Beeper", { tag = "+chromium-based-browser" })
