local wezterm = require("wezterm")

local DPI_CHANGE_NUM = 140
local DPI_CHANGE_FONT_SIZE = 12.0
local MANUAL_FONT_SIZE = 10.0

local function dpi_font_size(window)
  return window:get_dimensions().dpi < DPI_CHANGE_NUM and DPI_CHANGE_FONT_SIZE or nil
end

local function update_font_size(window)
  local overrides = window:get_config_overrides() or {}
  if overrides.font_size == MANUAL_FONT_SIZE then
    return
  end

  local font_size = dpi_font_size(window)
  if overrides.font_size == font_size then
    return
  end

  overrides.font_size = font_size
  window:set_config_overrides(overrides)
end

wezterm.on("toggle-font-size", function(window, _)
  local overrides = window:get_config_overrides() or {}
  if overrides.font_size == MANUAL_FONT_SIZE then
    overrides.font_size = dpi_font_size(window)
  else
    overrides.font_size = MANUAL_FONT_SIZE
  end
  window:set_config_overrides(overrides)
end)

wezterm.on("window-focus-changed", function(window, _)
  if window:is_focused() then
    update_font_size(window)
  end
end)

wezterm.on("window-resized", function(window, _)
  update_font_size(window)
end)
