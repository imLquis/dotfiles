--!strict
-- Tells SketchyBar when workspaces or windows change. The event keeps its AeroSpace
-- name because every bar layout listens for it.

local SKETCHYBAR = "/opt/homebrew/bin/sketchybar"
local EVENT = "aerospace_workspace_change"

omniwm.on("workspace.active", function(event)
    if event.name then
        omniwm.launch({ SKETCHYBAR, "--trigger", EVENT, "FOCUSED_WORKSPACE=" .. event.name })
    end
end)

-- Without FOCUSED_WORKSPACE the bar asks OmniWM itself (sketchybar/plugins/wm.sh)
local function refresh()
    omniwm.launch({ SKETCHYBAR, "--trigger", EVENT })
end
omniwm.on("window.open", refresh)
omniwm.on("window.close", refresh)
omniwm.on("window.move_to_workspace", refresh)

-- Pop-ups: Hyper+key shows the app over any workspace, and again hides it. Opens the
-- app first if it has no window. Each one uses its own scratchpad slot (1-10); showing
-- one hides the other. (Hyper is Control+Option+Command.)
-- With a tileKey, Hyper+tileKey tiles the pop-up next to the current windows, and again
-- makes it a pop-up. Hyper+key also brings back a window that left (say, by Hyper+F).
type Size = { width: number, height: number }
type Popup = { key: string, tileKey: string?, bundleId: string, slot: number, size: Size? }
local placed: { [string]: boolean } = {} -- windows already centred as a pop-up
local sizes: { [string]: Size } = {} -- pop-up size from before tiling

local function popup(app: Popup)
    local bundleId, slot = app.bundleId, app.slot
    omniwm.rule({ bundleId = bundleId, scratchpad = slot })

    local function toggle()
        omniwm.dispatch(omniwm.cmd.scratchpad("toggle", slot))
    end

    -- The app's windows, split into those in the scratchpad and those outside it
    local function split(ctx)
        local inside, outside = {}, {}
        for _, window in ctx.windows or {} do
            if window.bundleId == bundleId then
                table.insert(if window.scratchpad then inside else outside, window)
            end
        end
        return inside, outside
    end

    -- Centre a pop-up, at the size it had before tiling, else app.size, else its own
    local function place(window, monitors)
        for _, monitor in monitors or {} do
            local area = monitor.workingFrame
            if monitor.id == window.monitor and area and window.frame then
                local size = sizes[window.id] or app.size or window.frame
                local width = math.min(size.width, area.width)
                local height = math.min(size.height, area.height)
                omniwm.dispatch("window", "set-floating-frame", window.id, {
                    x = area.x + (area.width - width) / 2,
                    y = area.y + (area.height - height) / 2,
                    width = width,
                    height = height,
                })
                placed[window.id] = true
            end
        end
    end

    -- Assigning a window again releases it, so only call these on the right ones
    local function bringBack(windows, monitors)
        for _, window in windows do
            omniwm.dispatch("window", "assign-to-scratchpad", window.id, slot)
        end
        -- It still has its tile's size. Do this before showing it: afterwards would cancel that.
        for _, window in windows do place(window, monitors) end
        toggle()
    end
    local function tile(windows, away)
        for _, window in windows do
            if placed[window.id] and window.frame then -- until placed, it may still have a tile's size
                sizes[window.id] = { width = window.frame.width, height = window.frame.height }
            end
        end
        if away then toggle() end -- showing it first moves it to this workspace
        for _, window in windows do
            omniwm.dispatch("window", "assign-to-scratchpad", window.id, slot)
        end
    end

    -- Binds Hyper+key. The action also learns whether the pop-up is away: hidden or on
    -- another workspace. An app hidden with Cmd+H can't be shown by OmniWM ("not found"),
    -- so unhide it first, and act once its window is back.
    local function bind(key, label, action)
        local reads = { "windows", "details", "frames", "monitors" }
        omniwm.keymap.set("Control+Option+Command+" .. key, function(ctx)
            local hidden, away = false, false
            for _, window in (split(ctx)) do
                hidden = hidden or window.appHidden
                away = away or window.hiddenReason ~= nil
            end
            if hidden then
                omniwm.launch({ "/bin/sh", "-c", 'open -b "$0" && sleep 0.4', bundleId }, function(_, later)
                    action(later, away, true)
                end, { reads = reads })
            else
                action(ctx, away, false)
            end
        end, { reads = reads, label = label })
    end

    bind(app.key, "Pop-up " .. slot, function(ctx, away, unhidden)
        local inside, outside = split(ctx)
        if #inside > 0 then
            -- If it was showing before Cmd+H, unhiding was enough
            if away or not unhidden then toggle() end
        elseif #outside > 0 then
            bringBack(outside, ctx.monitors)
        else
            omniwm.openApp(bundleId)
        end
    end)

    if app.tileKey then
        bind(app.tileKey, "Tile pop-up " .. slot, function(ctx, away)
            local inside, outside = split(ctx)
            if #inside > 0 then
                tile(inside, away)
            elseif #outside > 0 then
                bringBack(outside, ctx.monitors)
            else
                omniwm.openApp(bundleId)
            end
        end)
    end

    -- The first time each window appears, centre it. After that it keeps whatever size and
    -- place you give it.
    omniwm.on("window.active", function(event)
        if not event.id or placed[event.id] then return end
        for _, window in event.windows or {} do
            if window.id == event.id and window.floating then place(window, event.monitors) end
        end
    end, { filter = { bundleId = bundleId }, reads = { "windows", "monitors", "frames" } })
end

popup({ key = "O", tileKey = "Shift+O", bundleId = "md.obsidian", slot = 1, size = { width = 1100, height = 850 } })
popup({ key = "M", bundleId = "com.apple.Music", slot = 2 }) -- own size, so the Mini Player stays square

-- Start the grain and transparency overlays, with their last values (see overlay.sh).
-- On a timer because nothing can be launched while the config is still loading.
-- This also runs when the config reloads; overlays already running are left alone.
omniwm.timer({ afterSeconds = 1 }, function()
    for _, script in { "grain/grain.sh", "veil/veil.sh" } do
        omniwm.launch({ "/bin/bash", "-c", '"$HOME/.config/.dotfiles/' .. script .. '" autostart' })
    end
end)
