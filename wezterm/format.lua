local wezterm = require("wezterm")

local function BaseName(s)
	return string.gsub(s, "(.*[/\\])(.*)", "%2")
end

local function TabTitle(tab)
	if tab.tab_title and tab.tab_title ~= "" then
		return tab.tab_title
	end
	local title = tab.active_pane.title
	return BaseName(title and title ~= "" and title or "WezTerm")
end

wezterm.on("format-window-title", function(tab)
	local title = tab.active_pane.foreground_process_name
	if not title or title == "" then
		title = tab.active_pane.title
	end
	return BaseName(title and title ~= "" and title or "WezTerm")
end)

local HEADER = ""

-- local SYMBOL_COLOR = { "#ffb2cc", "#a4a4a4" }
local SYMBOL_COLOR = { "#ffb2cc", "#a4a4a4" }
local FONT_COLOR = { "#dddddd", "#888888" }
local BACK_COLOR = { "#3d3d3d", "#2d2d2d" }
local HOVER_COLOR = "#434343"

wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
	local index = tab.is_active and 1 or 2

	local bg = hover and HOVER_COLOR or BACK_COLOR[index]
	local zoomed = tab.active_pane.is_zoomed and "🔎 " or " "
	local prefix = HEADER .. zoomed
	local title = wezterm.truncate_right(TabTitle(tab), math.max(0, max_width - wezterm.column_width(prefix)))

	return {
		{ Foreground = { Color = SYMBOL_COLOR[index] } },
		{ Background = { Color = bg } },
		{ Text = prefix },

		{ Foreground = { Color = FONT_COLOR[index] } },
		{ Background = { Color = bg } },
		{ Text = title },
	}
end)
