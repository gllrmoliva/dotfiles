-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

local omarchy_gdk_scale = 1
local omarchy_monitor_scale = 1.25

hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))

-- Monitor Integrado
hl.monitor({output = "eDP-1",
            mode = "preferred",
            position = "auto",
            scale = omarchy_monitor_scale,
})

-- HDMI
hl.monitor({output = "HDMI-A-1",
            mode = "preferred",
            position = "auto",
            scale = omarchy_monitor_scale,
            -- mirror = "eDP-1",
            -- disabled = true,
})

-- Leave workspace placement to Omarchy's per-monitor workspace manager.
-- Each display has slots 1–10 (including 4–6 on the undocked laptop).
-- It moves occupied workspaces off a disconnected display and restores them
-- when that display returns. Hard-coded global workspace IDs fight that logic.
