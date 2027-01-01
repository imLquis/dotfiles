--!strict
-- Pop-ups: Hyper+key shows the app over any workspace, and again hides it. Opens the
-- app first if it has no window. Each one uses its own scratchpad slot (1-10); showing
-- one hides the other. (Hyper is Control+Option+Command.)
-- With a tileKey, Hyper+tileKey tiles the pop-up next to the current windows, and again
-- makes it a pop-up. Hyper+key also brings back a window that left (say, by Hyper+F).
type Size = { width: number, height: number }
type Popup = { key: string, tileKey: string?, bundleId: string, slot: number, size: Size? }
local placed: { [string]: boolean } = {} -- windows already centred as a pop-up
local sizes: { [string]: Size } = {} -- pop-up size from before tiling
local zen: { [string]: { x: number, y: number, width: number, height: number } } = {} -- see Zen mode below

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
            local frame = zen[window.id] or window.frame
            if placed[window.id] and frame then -- until placed, it may still have a tile's size
                sizes[window.id] = { width = frame.width, height = frame.height }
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

popup({ key = "N", tileKey = "Shift+N", bundleId = "com.neovide.neovide", slot = 1, size = { width = 900, height = 700 } }) -- scratchpads, :Send → Obsidian Ideas
popup({ key = "M", bundleId = "com.apple.Music", slot = 2 }) -- own size, so the Mini Player stays square

-- Zen mode: Hyper+Return fills the screen with the focused window, tiled or floating, and
-- again puts everything back. The outer gaps stay, so the bar does too. OmniWM's own
-- toggleFullscreen isn't enough: it skips floating windows, and pop-ups stay above it.
local zenHid: { [string]: { number } } = {} -- pop-up slots hidden for a tiled window

local function toggleZen(ctx)
    local focused
    for _, window in ctx.windows or {} do
        if window.id == ctx.windowId then focused = window end
    end
    if not focused then return end
    local id = focused.id

    if focused.floating then
        if zen[id] then
            omniwm.dispatch("window", "set-floating-frame", id, zen[id])
            zen[id] = nil
            return
        end
        for _, monitor in ctx.monitors or {} do
            local area = monitor.workingFrame
            if monitor.id == focused.monitor and area and focused.frame then
                local frame = focused.frame
                zen[id] = { x = frame.x, y = frame.y, width = frame.width, height = frame.height }
                omniwm.dispatch("window", "set-floating-frame", id, {
                    x = area.x, y = area.y, width = area.width, height = area.height,
                })
            end
        end
        return
    end

    local slots, toggles = {}, 1
    if focused.fullscreen == "omniwm" then
        -- Only bring back pop-ups that are still hidden
        for _, slot in zenHid[id] or {} do
            for _, window in ctx.windows or {} do
                if window.scratchpadSlot == slot and window.hiddenReason then
                    table.insert(slots, slot)
                    break
                end
            end
        end
        zenHid[id] = nil
    else
        for _, window in ctx.windows or {} do
            local slot = window.scratchpadSlot
            if slot and window.visible and window.monitor == focused.monitor and not table.find(slots, slot) then
                table.insert(slots, slot)
            end
        end
        zenHid[id] = slots
        toggles = 2 -- a pop-up without focus: the first toggle focuses it, the second hides it
    end
    omniwm.dispatch(omniwm.cmd.toggleFullscreen())
    for _, slot in slots do
        for _ = 1, toggles do omniwm.dispatch(omniwm.cmd.scratchpad("toggle", slot)) end
    end
    -- A pop-up takes the focus once it shows, so take it back after that (timers can't be this short)
    if #slots > 0 then
        omniwm.launch({ "/bin/sleep", "0.3" }, function() omniwm.dispatch("window", "focus", id) end)
    end
end

local zenReads = { "windows", "details", "frames", "monitors" }
omniwm.keymap.set("Control+Option+Command+Return", toggleZen, { reads = zenReads, label = "Zen mode" })

-- A floating window that gets tiled is no longer in zen mode
omniwm.on("window.update_state", function(event)
    if not event.floating then zen[event.id] = nil end
end)

-- Hyper+Minus / Hyper+Equal shrink and grow the focused window in either layout. OmniWM's
-- resizeFocused only works in Dwindle; Niri sets the width of the window's column.
local function resize(dwindle: "grow" | "shrink", niri: string)
    return function(ctx)
        if ctx.layout == "niri" then
            omniwm.dispatch(omniwm.cmd.setContainerPrimarySpan(niri))
        else
            omniwm.dispatch(omniwm.cmd.resizeFocused(dwindle))
        end
    end
end
omniwm.keymap.set("Control+Option+Command+Minus", resize("shrink", "-10%"), { label = "Shrink window" })
omniwm.keymap.set("Control+Option+Command+Equal", resize("grow", "+10%"), { label = "Grow window" })

-- Start the grain and transparency overlays, with their last values (see overlay.sh).
-- On a timer because nothing can be launched while the config is still loading.
-- This also runs when the config reloads; overlays already running are left alone.
omniwm.timer({ afterSeconds = 1 }, function()
    for _, script in { "grain/grain.sh", "veil/veil.sh" } do
        omniwm.launch({ "/bin/bash", "-c", '"$HOME/.config/.dotfiles/' .. script .. '" autostart' })
    end
end)
