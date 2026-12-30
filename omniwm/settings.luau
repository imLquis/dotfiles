--!strict
-- OmniWM settings: the AeroSpace shortcuts (aerospace/aerospace.toml) on the
-- Hyprland-style Dwindle layout. Anything not listed keeps OmniWM's default,
-- except shortcuts: with a hotkeys list, unlisted global ones are unassigned.
-- That keeps Option free for typing special characters.
--
-- Key names are US positions, as in AeroSpace. On a German keyboard:
-- Minus = ß, Equal = ´, Slash = -

local HYPER = "Control+Option+Command+" -- Tinycast's Hyper Key (Right Command), without Shift

local hotkeys = {
    -- Focus
    { id = "focus.left", binding = HYPER .. "H" },
    { id = "focus.down", binding = HYPER .. "J" },
    { id = "focus.up", binding = HYPER .. "K" },
    { id = "focus.right", binding = HYPER .. "L" },

    -- Move window (onto a neighbouring tile it joins that tile as a tab)
    { id = "move.left", binding = HYPER .. "Shift+H" },
    { id = "move.down", binding = HYPER .. "Shift+J" },
    { id = "move.up", binding = HYPER .. "Shift+K" },
    { id = "move.right", binding = HYPER .. "Shift+L" },

    -- Size and layout
    -- Shrink and grow (Minus, Equal) are in init.luau, as each layout has its own command
    { id = "cycleSizeForward", binding = HYPER .. "Shift+M" }, -- next split ratio (Hyper+M is Music, init.luau)
    { id = "toggleSplit", binding = HYPER .. "Slash" }, -- side by side <-> stacked
    { id = "toggleFocusedWindowFloating", binding = HYPER .. "F" },

    -- Previous workspace
    { id = "workspaceBackAndForth", binding = HYPER .. "Tab" },
}

-- Workspaces 1-9: Hyper+N switches, Hyper+Shift+N moves the window there.
-- (The ids in the workspaces list below are how OmniWM recognises them: keep them.)
for n = 1, 9 do
    -- Action ids count from 0
    table.insert(hotkeys, { id = "switchWorkspace." .. (n - 1), binding = HYPER .. n })
    table.insert(hotkeys, { id = "moveToWorkspace." .. (n - 1), binding = HYPER .. "Shift+" .. n })
end

return {
    general = {
        defaultLayoutType = "dwindle",
        slideWorkspaceSwitches = false, -- needs Screen Recording; switches are instant without it
        workspaceSlideDirection = "horizontal",
        tileSettingsWindow = false,
        ipcEnabled = true, -- omniwmctl, which islet uses
        workspaceAutoBackAndForth = false,
        animationSpeed = 3,
        animationsEnabled = true,
    },
    workspaceBar = {
        enabled = false, -- islet is the bar
    },
    borders = {
        enabled = false, -- JankyBorders draws it in the wallpaper's colour; islet starts it
        inactiveWindowDimming = {
            enabled = false,
            strength = 0.07,
        },
    },
    -- islet rewrites the marked lines when its layout changes. top counts from the screen
    -- edge, so it includes the 38 pt beside the notch.
    gaps = {
        size = 16,
        outer = {
            top = 42, -- islet
            bottom = 20, -- islet
            left = 20, -- islet
            right = 20, -- islet
        },
        fullscreenUsesOuterGaps = true,
    },
    monitorGapOverrides = { { id = "00000000-0000-4000-8000-000000000003", monitorDisplayUUID = "00000000-0000-4000-8000-000000000003", monitorName = "Monitor 3", outerGapTop = 48, outerGapBottom = 20, outerGapLeft = 20, outerGapRight = 20 }, { id = "00000000-0000-4000-8000-000000000001", monitorDisplayUUID = "00000000-0000-4000-8000-000000000001", monitorName = "Monitor 1", outerGapTop = 20, outerGapBottom = 20, outerGapLeft = 50, outerGapRight = 20 } }, -- islet
    focus = {
        followsWindowToMonitor = true, -- follow a window moved to another workspace
    },
    hotkeys = hotkeys,
    workspaces = {
        {
            id = "7A1C0DE0-0000-4000-8000-000000000001",
            layoutType = "dwindle",
            monitorAssignment = {
                type = "main",
            },
            name = "1",
        },
        {
            id = "7A1C0DE0-0000-4000-8000-000000000002",
            layoutType = "dwindle",
            monitorAssignment = {
                type = "secondary",
            },
            name = "2",
        },
        {
            id = "7A1C0DE0-0000-4000-8000-000000000003",
            layoutType = "dwindle",
            monitorAssignment = {
                type = "tertiary",
            },
            name = "3",
        },
        {
            id = "7A1C0DE0-0000-4000-8000-000000000004",
            layoutType = "dwindle",
            monitorAssignment = {
                type = "main",
            },
            name = "4",
        },
        {
            id = "7A1C0DE0-0000-4000-8000-000000000005",
            layoutType = "dwindle",
            monitorAssignment = {
                type = "secondary",
            },
            name = "5",
        },
        {
            id = "7A1C0DE0-0000-4000-8000-000000000006",
            layoutType = "dwindle",
            monitorAssignment = {
                type = "tertiary",
            },
            name = "6",
        },
        {
            id = "7A1C0DE0-0000-4000-8000-000000000007",
            layoutType = "dwindle",
            monitorAssignment = {
                type = "main",
            },
            name = "7",
        },
        {
            id = "7A1C0DE0-0000-4000-8000-000000000008",
            layoutType = "dwindle",
            monitorAssignment = {
                type = "secondary",
            },
            name = "8",
        },
        {
            id = "7A1C0DE0-0000-4000-8000-000000000009",
            layoutType = "dwindle",
            monitorAssignment = {
                type = "tertiary",
            },
            name = "9",
        },
    },
    appTheming = {
        terminalColors = "standard",
        neovim = {
            enabled = false,
        },
        ghostty = {
            enabled = false,
        },
    },
    statusBar = {
        pillStyle = true,
        showLayout = false,
        showAppNames = true,
        showIcon = true,
        enabled = false,
    },
    windowSwitcher = {
        enabled = true,
        optionTab = "disabled",
        commandTab = "activeWorkspace",
        showFooter = true,
        order = "omniLayout",
        scope = "activeWorkspace",
    },
    appearance = {
        tabRailAppIcons = true,
        tabRailPosition = "left",
        tabRailMode = "hidden",
    },
    dwindle = {
        singleWindowFit = "fill",
    },
    gestures = {
        workspaceSwipeEnabled = false,
        overviewGestureEnabled = true,
        workspaceSwipeSensitivity = 1.4,
        workspaceSwipeAxis = "horizontal",
        scrollEnabled = true,
        trackpadScrollStyle = "momentum",
    },
    quakeTerminal = {
        provider = "foot",
        enabled = false,
    },
    routing = {
        arrangements = {
            {
                id = "65DBF99E-78B1-4AD3-8F2F-290C0B04BBCB",
                monitors = {
                    {
                        gridColumn = 1,
                        gridRow = 0,
                        monitorDisplayUUID = "00000000-0000-4000-8000-000000000001",
                        monitorName = "Monitor 1",
                    },
                    {
                        gridColumn = 0,
                        gridRow = 0,
                        monitorDisplayUUID = "00000000-0000-4000-8000-000000000002",
                        monitorName = "Monitor 2",
                    },
                },
            },
        },
        mode = "custom",
    },
    monitors = {
        ranking = {
            {
                displayUUID = "00000000-0000-4000-8000-000000000001",
                name = "Monitor 1",
            },
            {
                displayUUID = "00000000-0000-4000-8000-000000000002",
                name = "Monitor 2",
            },
        },
    },
    island = {
        enabled = false,
    },
    scratchpads = {
        autoHide = true,
    },
}
