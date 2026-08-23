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

-- Workspaces to monitors
hl.workspace_rule({ workspace = "r[1-3]", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })

hl.workspace_rule({ workspace = "r[4-6]", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "4", monitor = "HDMI-A-1", default = true })
