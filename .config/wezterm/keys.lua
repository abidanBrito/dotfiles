-- keys.lua
-- Keyboard shortcuts and key tables

local wezterm = require('wezterm')
local act = wezterm.action
local actions = require('actions')

local M = {}

-- Leader (Ctrl+ñ)
local leader = { key = 'phys:Semicolon', mods = 'CTRL', timeout_milliseconds = 1000 }

local my_keys = {}

-- Tabs
table.insert(my_keys, { key = 't', mods = 'CTRL|SHIFT', action = act({ SpawnTab = 'CurrentPaneDomain' }) })
table.insert(my_keys, { key = 'w', mods = 'CTRL|SHIFT', action = act.CloseCurrentTab { confirm = false } })

-- Reorder tabs
table.insert(my_keys, { key = 'N', mods = 'ALT|SHIFT', action = act.MoveTabRelative(1) })
table.insert(my_keys, { key = 'P', mods = 'ALT|SHIFT', action = act.MoveTabRelative(-1) })

-- Jump to tab by number
for i = 1, 9 do
  local tab = (i == 9) and -1 or (i - 1)
  table.insert(my_keys, { key = 'phys:' .. i, mods = 'CTRL|SHIFT', action = act.ActivateTab(tab) })
end

-- Disable the default tab number keys
-- NOTE(abi): they assume a US layout and misfire on the Spanish one.
local DEFAULT_TAB_KEYS = { '!', '@', '#', '$', '%', '^', '&', '*', '(', ')' }
for _, key in ipairs(DEFAULT_TAB_KEYS) do
  for _, mods in ipairs({ 'CTRL', 'CTRL|SHIFT' }) do
    table.insert(my_keys, { key = key, mods = mods, action = act.DisableDefaultAssignment })
  end
end
for i = 1, 9 do
  table.insert(my_keys, { key = tostring(i), mods = 'CTRL|SHIFT', action = act.DisableDefaultAssignment })
  table.insert(my_keys, { key = tostring(i), mods = 'SUPER', action = act.DisableDefaultAssignment })
end

-- Panes
table.insert(my_keys, { key = 'i', mods = 'ALT', action = act({ SplitVertical = { domain = 'CurrentPaneDomain' } }) })
table.insert(my_keys, { key = 'o', mods = 'ALT', action = act({ SplitHorizontal = { domain = 'CurrentPaneDomain'} }) })

table.insert(my_keys, { key = 'h', mods = 'LEADER', action = actions.activate_pane_direction('Left') })
table.insert(my_keys, { key = 'j', mods = 'LEADER', action = actions.activate_pane_direction('Down') })
table.insert(my_keys, { key = 'k', mods = 'LEADER', action = actions.activate_pane_direction('Up') })
table.insert(my_keys, { key = 'l', mods = 'LEADER', action = actions.activate_pane_direction('Right') })

-- Pane mode (h/j/k/l to move, H/J/K/L to resize)
table.insert(my_keys, { key = 'p', mods = 'LEADER', action = act.ActivateKeyTable { name = 'pane', one_shot = false } })

-- Resize panes
table.insert(my_keys, { key = 'h', mods = 'CTRL|ALT', action = act.AdjustPaneSize { 'Left', 1 } })
table.insert(my_keys, { key = 'j', mods = 'CTRL|ALT', action = act.AdjustPaneSize { 'Down', 1 } })
table.insert(my_keys, { key = 'k', mods = 'CTRL|ALT', action = act.AdjustPaneSize { 'Up', 1 } })
table.insert(my_keys, { key = 'l', mods = 'CTRL|ALT', action = act.AdjustPaneSize { 'Right', 1 } })

-- Half-page scrolling
table.insert(my_keys, { key = 'u', mods = 'ALT', action = actions.scroll_half_page(-0.5, 'u') })
table.insert(my_keys, { key = 'd', mods = 'ALT', action = actions.scroll_half_page(0.5, 'd') })

-- Half-page scrolling in the other pane
table.insert(my_keys, { key = 'U', mods = 'ALT|SHIFT', action = actions.scroll_half_page_other(-0.5, 'u') })
table.insert(my_keys, { key = 'D', mods = 'ALT|SHIFT', action = actions.scroll_half_page_other(0.5, 'd') })

-- Jump between prompts
-- NOTE(abi): needs WezTerm's shell integration.
table.insert(my_keys, { key = 'UpArrow', mods = 'CTRL|SHIFT', action = act.ScrollToPrompt(-1) })
table.insert(my_keys, { key = 'DownArrow', mods = 'CTRL|SHIFT', action = act.ScrollToPrompt(1) })

-- Miscellaneous actions
table.insert(my_keys, { key = 'c', mods = 'ALT', action = act.ActivateCopyMode })
table.insert(my_keys, { key = 'q', mods = 'ALT', action = act.QuickSelect })
-- Pick a line and copy it
table.insert(my_keys, { key = 'y', mods = 'LEADER', action = act.QuickSelectArgs {
  patterns = { "^.+$" },
  action = act.Multiple { act.CopyTo 'ClipboardAndPrimarySelection', act.ClearSelection },
} })
table.insert(my_keys, { key = 's', mods = 'ALT', action = act.Search { CaseSensitiveString = '' } })

table.insert(my_keys, { key = 'n', mods = 'ALT', action = act.TogglePaneZoomState })
table.insert(my_keys, { key = 'p', mods = 'CTRL|SHIFT', action = act.ActivateCommandPalette })
table.insert(my_keys, { key = 'T', mods = 'ALT|SHIFT', action = act.ShowTabNavigator })
table.insert(my_keys, { key = 'l', mods = 'CTRL|SHIFT', action = act.ShowLauncher })
table.insert(my_keys, { key = 'u', mods = 'CTRL|SHIFT', action = act.CharSelect })
table.insert(my_keys, { key = 'd', mods = 'CTRL|SHIFT', action = act.ShowDebugOverlay })

-- Copy mode
local copy_mode = wezterm.gui.default_key_tables().copy_mode

-- NOTE(abi): symbols need different modifiers on each layout, and WezTerm matches
--            those too, so bind them under every combination.
local SYMBOL_MODS = { 'NONE', 'SHIFT', 'ALT', 'CTRL|ALT' }
local function bind_symbol(tbl, key, action)
  for _, mods in ipairs(SYMBOL_MODS) do
    table.insert(tbl, { key = key, mods = mods, action = action })
  end
end

-- Jump between prompts and command outputs
bind_symbol(copy_mode, '[', act.CopyMode { MoveBackwardZoneOfType = 'Prompt' })
bind_symbol(copy_mode, ']', act.CopyMode { MoveForwardZoneOfType = 'Prompt' })
bind_symbol(copy_mode, '{', act.CopyMode { MoveBackwardZoneOfType = 'Output' })
bind_symbol(copy_mode, '}', act.CopyMode { MoveForwardZoneOfType = 'Output' })

-- Select the whole zone under the cursor
table.insert(copy_mode, { key = 'z', mods = 'NONE', action = act.CopyMode { SetSelectionMode = 'SemanticZone' } })

-- Repeat the last f/t jump
bind_symbol(copy_mode, ';', act.CopyMode 'JumpAgain')

-- Copy and clear the selection
table.insert(copy_mode, { key = 'y', mods = 'NONE', action = act.Multiple {
  act.CopyTo 'ClipboardAndPrimarySelection',
  act.ClearSelection,
  act.ScrollToBottom,
  act.CopyMode 'Close',
} })

-- Vim-style search
bind_symbol(copy_mode, '/', act.Multiple { act.CopyMode 'ClearPattern', act.CopyMode 'EditPattern' })
table.insert(copy_mode, { key = 'n', mods = 'NONE', action = act.CopyMode 'NextMatch' })
table.insert(copy_mode, { key = 'N', mods = 'SHIFT', action = act.CopyMode 'PriorMatch' })

-- Search mode
-- NOTE(abi): escape cancels the search, but stays in copy mode (like vim).
local search_mode = wezterm.gui.default_key_tables().search_mode
table.insert(search_mode, { key = 'Enter', mods = 'NONE', action = act.CopyMode 'AcceptPattern' })
table.insert(search_mode, { key = 'Escape', mods = 'NONE', action = act.Multiple { act.CopyMode 'ClearPattern', act.CopyMode 'AcceptPattern' } })

-- Pane mode
local PANE_RESIZE_STEP = 3 -- cells per press

local pane_mode = {
  { key = 'h', mods = 'NONE', action = actions.activate_pane_direction('Left') },
  { key = 'j', mods = 'NONE', action = actions.activate_pane_direction('Down') },
  { key = 'k', mods = 'NONE', action = actions.activate_pane_direction('Up') },
  { key = 'l', mods = 'NONE', action = actions.activate_pane_direction('Right') },
  { key = 'H', mods = 'SHIFT', action = act.AdjustPaneSize { 'Left', PANE_RESIZE_STEP } },
  { key = 'J', mods = 'SHIFT', action = act.AdjustPaneSize { 'Down', PANE_RESIZE_STEP } },
  { key = 'K', mods = 'SHIFT', action = act.AdjustPaneSize { 'Up', PANE_RESIZE_STEP } },
  { key = 'L', mods = 'SHIFT', action = act.AdjustPaneSize { 'Right', PANE_RESIZE_STEP } },
  { key = 'Escape', mods = 'NONE', action = 'PopKeyTable' },
  { key = 'Enter', mods = 'NONE', action = 'PopKeyTable' },
}

function M.apply_to_config(config)
  config.leader = leader
  config.keys = my_keys
  config.key_tables = { copy_mode = copy_mode, search_mode = search_mode, pane = pane_mode }
end

return M
