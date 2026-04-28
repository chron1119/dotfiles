-- window's bar and tab settings
require("format")
-- status settings
require("status")
require("event")
-- Pull in the wezterm API
local wezterm = require("wezterm")

local config = wezterm.config_builder()

config.color_scheme = "Firefly Traditional"

-- 背景の透過率
config.window_background_opacity = 0.7
-- 背景のぼかし
config.macos_window_background_blur = 1

local host_env = wezterm.target_triple
if host_env == "x86_64-pc-windows-msvc" then
	config.default_prog = { "pwsh", "-Login" }
	config.font_size = 16.0
	config.font = wezterm.font_with_fallback({
		"Hack Nerd Font",
		"源柔ゴシック等幅",
	})

	-- タブバーの設定
	config.use_fancy_tab_bar = true
	config.window_frame = {
		font = wezterm.font({ family = "Hack Nerd Font", weight = "Bold" }),
		font_size = 16.0,
		-- タブバーを透過
		inactive_titlebar_bg = "none",
		active_titlebar_bg = "none",
	}
elseif host_env == "x86_64-unknown-linux-gnu" then
	config.default_prog = { "bash", "-l" }
elseif host_env == "aarch64-apple-darwin" then
	config.font_size = 16.0
	config.font = wezterm.font_with_fallback({
		"Hack Nerd Font",
		"源柔ゴシック等幅",
	})

	-- タブバーの設定
	config.use_fancy_tab_bar = true
	config.window_frame = {
		font = wezterm.font({ family = "Hack Nerd Font", weight = "Bold" }),
		font_size = 16.0,
		-- タブバーを透過
		inactive_titlebar_bg = "none",
		active_titlebar_bg = "none",
	}
end

-- タブバーを背景と同じ色にする
config.window_background_gradient = {
	colors = { "#000000" },
}

config.disable_default_key_bindings = true
config.leader = { key = "\\", mods = "CTRL", timeout_milliseconds = 2000 }
local keybinds = require("keybinds")
config.keys = keybinds.keys
config.key_tables = keybinds.key_tables

config.status_update_interval = 1000

-- タイトルバーを削除
config.window_decorations = "RESIZE"

local mousebinds = require("mousebinds")
config.disable_default_mouse_bindings = false
config.mouse_bindings = mousebinds.mouse_bindings

-- config.ssh_domains = require("ssh")
config.ssh_domains = wezterm.default_ssh_domains()

return config
