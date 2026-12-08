-- Scale, resolution and arrangement are set from the monitor panel in the top
-- bar, as are refresh rate and rotation, and saved for each monitor in
-- ~/.local/state/omarchy/monitors/settings. This file is for what the panel
-- doesn't cover, and it loads after Omarchy's defaults. A choice made in the
-- panel still wins for that monitor, unless the panel's choices are switched
-- off below.
--
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- Ignore the monitor panel's saved choices, so this file alone sets every
-- monitor, such as to keep the same setup in your dotfiles across machines.
-- The panel's changes then last only until Hyprland reloads. With the panel
-- off, match a monitor by its description rather than the port it's in:
-- hl.monitor({ output = "desc:Dell Inc. DELL U2723QE", mode = "preferred", position = "auto", scale = 1.5 })
-- omarchy_monitor_panel_settings = false

-- Scale every monitor without a choice of its own (Omarchy picks "auto").
-- hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.6 })

-- GTK and XWayland scale, a whole number (Omarchy sets 2 until a scale is
-- chosen in the panel, then follows the lowest monitor scale).
-- hl.env("GDK_SCALE", "1")

-- Keep a monitor off, such as the phantom output an Apple 6K XDR can show.
-- hl.monitor({ output = "DP-3", disabled = true })

-- Run a mode the panel doesn't offer: a resolution below 1080p or of another
-- shape, a fast rate at a resolution other than the current one, or a scale
-- outside its presets.
-- hl.monitor({ output = "DP-2", mode = "2560x1440@144", position = "auto", scale = 1.5 })

-- 10-bit color.
-- hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, bitdepth = 10 })

-- Variable refresh rate (0 = off, 1 = always, 2 = fullscreen only, 3 = fullscreen games/video).
-- hl.config({ misc = { vrr = 2 } })

-- Kept from your earlier monitors.lua, which is saved as monitors.lua.bak.1796701583.
--
-- Monitor arrangement is managed with wdisplays at runtime. This config:
--   1. Provides boot defaults (the arrangement captured below).
--   2. On reload, re-applies whatever is CURRENTLY live, so config reloads
--      (theme switches, edits) never revert wdisplays adjustments.
-- After rearranging in wdisplays, update the defaults below if the new layout
-- should survive a reboot.

hl.env("GDK_SCALE", "1")

local defaults = {
  -- DP-1 link is degrading (2026-10-05: drops now happen even at @144, and
  -- more often). Held at @100 until the DP cable is replaced with a certified
  -- DP 1.4/DP80 one, then restore @160 and watch the disconnect count.
  -- DP-1 is at scale 1, not 1.25: OpenLogi's Actions Ring crashes on any
  -- non-100% output (upstream bug AprilNEA/OpenLogi#1989, 2026-11-09). Return
  -- to 1.25 (DP-2 x=2752, DP-3 y=1440) once a release notes the fix.
  { output = "DP-1", mode = "3440x1440@100", position = "0x288", scale = 1, transform = 0, vrr = 1 },
  { output = "DP-2", mode = "1920x1080@60", position = "3440x0", scale = 1, transform = 3 },
  { output = "DP-3", mode = "preferred", position = "832x1728", scale = 1, transform = 3 },
  -- Virtual VNC screen, created on demand by `vnc-monitor` (~/.local/bin).
  -- Ignored while the output doesn't exist.
  { output = "vnc", mode = "2560x1440@60", position = "-2560x288", scale = 1 },
}

-- Fallback for any monitor not matched below.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto", vrr = 1 })

-- Outputs started by `vnc-monitor` have a pidfile in its state dir. Their mode
-- is set at runtime (--mode), so a reload keeps it along with the position.
local vnc_state = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/vnc-monitor/"
local function is_vnc_output(name)
  local f = io.open(vnc_state .. name .. ".pid", "r")
  if f then f:close() end
  return f ~= nil
end

local function preserve_live(cfg, live)
  -- Preserve runtime-configured geometry (wdisplays, hyprctl, …).
  cfg.position = tostring(live.x) .. "x" .. tostring(live.y)
  cfg.scale = live.scale
  cfg.transform = live.transform
  if is_vnc_output(cfg.output) then
    cfg.mode = string.format("%dx%d@%d", live.width, live.height, math.floor(live.refresh_rate))
  end
end

local known = {}
for _, cfg in ipairs(defaults) do
  known[cfg.output] = true
  local live = hl.get_monitor(cfg.output)
  if live then preserve_live(cfg, live) end
  hl.monitor(cfg)
end

-- Extra vnc-monitor outputs (custom --name) have no entry above.
for _, live in ipairs(hl.get_monitors()) do
  if not known[live.name] and is_vnc_output(live.name) then
    local cfg = { output = live.name }
    preserve_live(cfg, live)
    hl.monitor(cfg)
  end
end

-- Workspaces need no assignment here. Omarchy gives every monitor, including a
-- vnc-monitor screen, its own 1-10 (see default/hypr/monitor-workspaces.lua).
