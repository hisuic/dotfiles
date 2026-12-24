-- NOTE FOR FUTURE EDITS:
-- This config is shared between macOS and Linux (Arch + Hyprland).
-- Keep every change working on both platforms:
--   * Put OS-specific values behind `is_mac`; do not hardcode them.
--   * Use `mod` / `move_mod` for key bindings instead of a literal CMD.
--     On Linux CMD means SUPER, which Hyprland normally uses for itself.
--   * Fonts must be installed on each OS (the Japanese fallback differs).

local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

-- platform
local is_mac = wezterm.target_triple:find 'darwin' ~= nil
local mod = is_mac and 'CMD' or 'CTRL|ALT'
local move_mod = is_mac and 'CMD|OPT' or 'CTRL|ALT'

-- color
local scheme_name = 'Broadcast'
local scheme = wezterm.color.get_builtin_schemes()[scheme_name]
config.color_scheme = scheme_name

-- fonts
config.font = wezterm.font_with_fallback {
  'FiraCode Nerd Font',
  is_mac and 'Hiragino Sans' or 'Noto Sans CJK JP', -- Japanese font
}
config.font_size = 14.0

-- window
config.window_background_opacity = 0.85
config.macos_window_background_blur = 25 -- macOS only; Hyprland handles blur on Linux
config.window_decorations = is_mac and 'RESIZE' or 'NONE' -- No title bar
config.window_padding = { left = 10, right = 10, top = 10, bottom = 10 }
config.initial_cols = 120
config.initial_rows = 35
config.adjust_window_size_when_changing_font_size = false
config.inactive_pane_hsb = { saturation = 0.9, brightness = 0.6 }

-- general settings
config.scrollback_lines = 10000
config.max_fps = 120
config.audible_bell = 'Disabled'
config.use_ime = true

-- tab bar
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.show_new_tab_button_in_tab_bar = false
config.tab_max_width = 32
config.colors = {
  tab_bar = {
    background = scheme.background,
    active_tab = { bg_color = scheme.ansi[5], fg_color = scheme.background, intensity = 'Bold' },
    inactive_tab = { bg_color = scheme.background, fg_color = scheme.foreground },
    inactive_tab_hover = { bg_color = scheme.selection_bg, fg_color = scheme.foreground },
  },
}

-- tab title format
wezterm.on('format-tab-title', function(tab, _, _, _, _, max_width)
  local title = tab.tab_title
  if not title or title == '' then
    title = tab.active_pane.title
  end
  local zoomed = tab.active_pane.is_zoomed and '[Z] ' or ''
  local text = string.format('%d: %s%s', tab.tab_index + 1, zoomed, title)
  return ' ' .. wezterm.truncate_right(text, max_width - 2) .. ' '
end)

-- key bindings
local split_right = act.SplitHorizontal { domain = 'CurrentPaneDomain' }
local split_down = act.SplitVertical { domain = 'CurrentPaneDomain' }

config.keys = {
  -- split window
  { key = 'Enter', mods = mod, action = split_right },
  { key = 'Enter', mods = mod .. '|SHIFT', action = split_down },

  -- pane actions
  { key = 'LeftArrow', mods = move_mod, action = act.ActivatePaneDirection 'Left' },
  { key = 'RightArrow', mods = move_mod, action = act.ActivatePaneDirection 'Right' },
  { key = 'UpArrow', mods = move_mod, action = act.ActivatePaneDirection 'Up' },
  { key = 'DownArrow', mods = move_mod, action = act.ActivatePaneDirection 'Down' },
  { key = 'w', mods = mod, action = act.CloseCurrentPane { confirm = true } },
}

return config
