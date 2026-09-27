local wezterm = require("wezterm")

local DEFAULT_FG = { Color = "#9a9eab" }
local DEFAULT_BG = { Color = "#333333" }

local SPACE_1 = " "
local SPACE_3 = "   "

local HEADER_KEY_NORMAL = { Foreground = DEFAULT_FG, Text = "" }
local HEADER_LEADER = { Foreground = { Color = "#ffffff" }, Text = "" }
local HEADER_IME = { Foreground = DEFAULT_FG, Text = "あ" }

local COLORS = {
	"#3c1361",
	"#52307c",
	"#663a82",
	"#7c5295",
	"#b491c8",
}
local TEXT_FG = { Color = "#c0c0c0" }
local SOLID_LEFT_ARROW = utf8.char(0xe0b2)

local function AddIcon(elems, icon)
	table.insert(elems, { Foreground = icon.Foreground })
	table.insert(elems, { Background = DEFAULT_BG })
	table.insert(elems, { Text = SPACE_1 .. icon.Text .. SPACE_3 })
end

local function LeftStatus(window)
	local elems = {}
	local icon = window:leader_is_active() and HEADER_LEADER
		or (window:composition_status() and HEADER_IME or HEADER_KEY_NORMAL)
	AddIcon(elems, icon)
	return wezterm.format(elems)
end

local function RightStatus(pane)
	local cells = {}
	local cwd_uri = pane:get_current_working_dir()
	if cwd_uri then
		local hostname = cwd_uri.host or ""
		hostname = hostname:match("^[^.]*") or ""
		if hostname == "" then
			hostname = wezterm.hostname()
		end
		table.insert(cells, cwd_uri.file_path or "")
		table.insert(cells, hostname)
	end

	table.insert(cells, wezterm.strftime("%a %b %-d %H:%M"))
	for _, battery in ipairs(wezterm.battery_info()) do
		table.insert(cells, string.format("%.0f%%", battery.state_of_charge * 100))
	end

	local elements = {}
	for index, cell in ipairs(cells) do
		local color = COLORS[math.min(index, #COLORS)]
		table.insert(elements, { Foreground = TEXT_FG })
		table.insert(elements, { Background = { Color = color } })
		table.insert(elements, { Text = " " .. cell .. " " })
		if index < #cells then
			local next_color = COLORS[math.min(index + 1, #COLORS)]
			table.insert(elements, { Foreground = { Color = next_color } })
			table.insert(elements, { Text = SOLID_LEFT_ARROW })
		end
	end
	return wezterm.format(elements)
end

wezterm.on("update-status", function(window, pane)
	window:set_left_status(LeftStatus(window))
	window:set_right_status(RightStatus(pane))
end)
