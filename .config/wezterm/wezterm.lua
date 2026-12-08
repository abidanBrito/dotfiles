-- wezterm.lua
-- Wezterm config file

local wezterm = require('wezterm')    -- Configuration module
local mux = wezterm.mux               -- Multiplexer layer module
local home = wezterm.home_dir

-- NOTE(abi): config_builder object provides clear error messages.
local config = {}
if wezterm.config_builder then
  config = wezterm.config_builder()
end

--
-- Startup event callback
--
wezterm.on('gui-startup', function()
  mux.spawn_window({
      position = {
        x = 380,
        y = 220,
      },
      width = 85,
      height = 20,
  })
end)

--
-- Sane defaults
--
config.use_dead_keys = false
config.scrollback_lines = 10000
config.exit_behavior = 'Close'
config.audible_bell = 'Disabled'
config.window_close_confirmation = 'NeverPrompt'
config.check_for_updates_interval_seconds = 1209600
config.harfbuzz_features = { 'calt = 1', 'clig = 1', 'liga = 1', 'zero' }
config.adjust_window_size_when_changing_font_size = false
config.canonicalize_pasted_newlines = 'None'
config.max_fps = 120

-- Hardware accelerated rasterization
config.front_end = 'WebGpu'
config.prefer_egl = true
config.webgpu_force_fallback_adapter = false
config.webgpu_power_preference = 'HighPerformance'

-- Default shell
config.default_prog = { "zsh" }

-- Environment variables
config.set_environment_variables = {
  XDG_CONFIG_HOME = home .. '/.config',
  XDG_CACHE_HOME = home .. '/.cache',
  XDG_DATA_HOME = home .. '/.local/share'
}

-- Startup working directory & workspace
config.default_workspace = "main"
config.default_cwd = home .. '/dev'

--
-- Look & feel
--
config.color_scheme = 'Catppuccin Macchiato'
config.line_height = 1.2

-- Window
config.window_decorations = 'NONE'
config.window_background_opacity = 0.9
config.window_padding = {
  left = '1.3cell',
  right = '1.3cell',
  top = '0.6cell',
  bottom = '0.6cell',
}

-- Panes
config.inactive_pane_hsb = {
  saturation = 0.8,
  brightness = 0.6
}

-- Cursor
config.default_cursor_style = 'SteadyBlock'

-- Fonts
config.font = wezterm.font_with_fallback {
    { family = 'Maple Mono NF', weight = 'Regular', scale = 1.0 },
    { family = "Symbols Nerd Font Mono", scale = 1.0 }
}
config.font_size = 13.2
config.cell_width = 1.05
config.use_cap_height_to_scale_fallback_fonts = false
config.freetype_load_target = 'Light'
config.freetype_render_target = 'Light'
config.freetype_load_flags = 'DEFAULT'

-- Tab bar
config.enable_tab_bar = true
config.tab_bar_at_bottom = true
config.use_fancy_tab_bar = false
config.status_update_interval = 1000

local function basename(s)
  if type(s) ~= "string" then return "" end
  return string.gsub(s, "(.*[/\\])", "")
end

-- https://wezfurlong.org/wezterm/config/lua/window-events/format-tab-title.html
local function tab_title(tab_info)
  return tostring(tab_info.tab_index + 1)
end

wezterm.on(
  'format-tab-title',
  function(tab, tabs, panes, config, hover, max_width)
    local background = '#292929'
    local foreground = '#7a7d84'

    if tab.is_active then
      background = '#222222'
      foreground = '#d8dee9'
    elseif hover then
      background = '#252525'
      foreground = '#a3a8b0'
    end

    local edge_foreground = background
    local title = tab_title(tab)

    local SOLID_RIGHT_ARROW = wezterm.nerdfonts.ple_upper_left_triangle

    return {
      { Background = { Color = edge_foreground } },
      { Foreground = { Color = edge_foreground } },
      { Text = "  " },
      -- { Background = { Color = edge_foreground } },
      { Foreground = { Color = foreground } },
      { Text = title },
      -- { Background = { Color = background } },
      { Foreground = { Color = edge_foreground } },
      { Text = SOLID_RIGHT_ARROW .. " " },
    }
  end
)

-- NOTE(abi): actions.lua also listens to this event (pane focus history);
--            don't return false here or its handler stops running.
wezterm.on('update-right-status', function(window, pane)
  local nf = wezterm.nerdfonts

  -- Workspace
  local ws = window:active_workspace()

  -- Current process (unknown for some panes, e.g. WSL: hide the segment then)
  local fg_process = basename(pane:get_foreground_process_name())
  local process_text = (fg_process ~= '') and (nf.fa_code .. " " .. fg_process .. "  ") or ''

  -- Show when a sticky key table (e.g. pane mode) is active
  local mode = window:active_key_table()
  local mode_text = (mode == 'pane') and (nf.cod_layout .. ' PANE  ') or ''

  window:set_right_status(wezterm.format({
    { Foreground = { Color = "#a6da95" }},
    { Text = mode_text },
    { Foreground = { Color = "#7dcfff" }},
    { Text = nf.cod_symbol_method .. " " .. ws .. "  "},
    { Foreground = { Color = "#e0af68" }},
    { Text = process_text },
  }))
end)

--
-- Domains
--
config.default_domain = 'local'
config.wsl_domains = {
    {
    name = 'WSL:udev',
    distribution = 'udev',
    username = "abi",
    default_cwd = "~",
    default_prog = { "zsh" }
  },
}

--
-- Keyboard shortcuts (see keys.lua)
--
require('keys').apply_to_config(config)

return config
