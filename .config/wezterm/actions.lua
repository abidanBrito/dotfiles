-- actions.lua
-- Custom actions used by keys.lua

local wezterm = require('wezterm')
local act = wezterm.action

local M = {}

-- Smooth half-page scrolling
-- NOTE(abi): WezTerm can't scroll smoothly, so animate it one frame at a time.
local SMOOTH_SCROLL_DURATION = 0.15 -- seconds
local SMOOTH_SCROLL_FRAME = 1 / 120 -- seconds per step

-- NOTE(abi): tracked per pane, so a repeated press extends the running animation.
local scroll_anim = {}

local function ease_out_cubic(t)
  return 1 - (1 - t) ^ 3
end

local function smooth_scroll(window, pane, lines)
  local id = pane:pane_id()
  local prev = scroll_anim[id]
  local carry = prev and (prev.total - prev.done) or 0

  local state = { total = lines + carry, done = 0, gen = (prev and prev.gen or 0) + 1 }
  scroll_anim[id] = state

  local steps = math.max(1, math.floor(SMOOTH_SCROLL_DURATION / SMOOTH_SCROLL_FRAME))
  local step = 0

  local function tick()
    if scroll_anim[id] ~= state then return end -- superseded
    step = step + 1
    local target = math.floor(state.total * ease_out_cubic(step / steps) + 0.5)
    local delta = target - state.done
    if delta ~= 0 then
      window:perform_action(act.ScrollByLine(delta), pane)
      state.done = target
    end
    if step < steps then
      wezterm.time.call_after(SMOOTH_SCROLL_FRAME, tick)
    else
      scroll_anim[id] = nil
    end
  end
  tick()
end

-- Last focused pane, per tab
local pane_focus = {} -- tab_id -> { current = pane_id, left = pane_id }

local function note_focus(tab, pane_id)
  local tid = tab:tab_id()
  local st = pane_focus[tid] or {}
  if st.current ~= pane_id then
    st.left, st.current = st.current, pane_id
  end
  pane_focus[tid] = st
end

local function note_active_pane(window)
  local tab = window:active_tab()
  local pane = window:active_pane()
  if tab and pane then note_focus(tab, pane:pane_id()) end
end

-- NOTE(abi): catches mouse focus changes, which keyboard actions don't see.
--            wezterm.lua also listens to this event; don't return false here.
wezterm.on('update-right-status', note_active_pane)

local function other_pane(window, pane)
  local tab = pane:tab()
  if not tab then return nil end
  local cur = pane:pane_id()
  note_focus(tab, cur)
  local alive = {}
  for _, p in ipairs(tab:panes()) do alive[p:pane_id()] = p end
  local left = pane_focus[tab:tab_id()].left
  if left and left ~= cur and alive[left] then return alive[left] end
  -- Fall back to any other pane
  for pid, p in pairs(alive) do
    if pid ~= cur then return p end
  end
  return nil
end

-- Move to a pane, recording the one we leave
function M.activate_pane_direction(direction)
  return wezterm.action_callback(function(window, pane)
    local tab = pane:tab()
    local target = tab and tab:get_pane_direction(direction)
    if target then note_focus(tab, pane:pane_id()) end
    window:perform_action(act.ActivatePaneDirection(direction), pane)
    if target then note_focus(tab, target:pane_id()) end
  end)
end

local function scroll_or_send(amount, key, resolve)
  return wezterm.action_callback(function(window, pane)
    if resolve then pane = resolve(window, pane) end
    if not pane then return end
    -- NOTE(abi): full-screen apps have no scrollback, so send them the key instead.
    if pane:is_alt_screen_active() then
      window:perform_action(act.SendKey { key = key, mods = 'ALT' }, pane)
    else
      local rows = pane:get_dimensions().viewport_rows
      smooth_scroll(window, pane, math.floor(rows * amount + (amount < 0 and -0.5 or 0.5)))
    end
  end)
end

-- Half-page smooth scroll in the active pane
function M.scroll_half_page(amount, key)
  return scroll_or_send(amount, key)
end

-- Half-page smooth scroll in the other pane
function M.scroll_half_page_other(amount, key)
  return scroll_or_send(amount, key, other_pane)
end

return M
