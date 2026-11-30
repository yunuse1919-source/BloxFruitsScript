-- ============================================================
-- modules/raid.lua
-- Features:  4) Auto Raid (Island 1–5 progression)
--            5) Auto Buy Raid Chip (selectable raid)
-- ============================================================

local Players    = game:GetService("Players")
local LP         = Players.LocalPlayer

local Config     = require(script.Parent.Parent.core.config)
local Adapter    = require(script.Parent.Parent.core.adapter)
local Cache      = require(script.Parent.Parent.core.cache)
local Combat     = require(script.Parent.Parent.core.combat)
local Movement   = require(script.Parent.Parent.core.movement)
local Scheduler  = require(script.Parent.Parent.core.scheduler)

local Raid = {}

-- ── Raid State Machine ────────────────────────────────────────
local State = {
    IDLE       = "idle",
    BUY_CHIP   = "buy_chip",
    TRAVEL     = "travel",
    WAIT_ENTER = "wait_enter",
    FIGHTING   = "fighting",
    NEXT_ISLAND= "next_island",
    DONE       = "done",
}

local _raidState   = State.IDLE
local _islandIndex = 1  -- 1 .. 5
local _lastChipBuy = 0
local _enterAttempt= 0
local MAX_ENTER_ATTEMPTS = 8
local ENTER_TIMEOUT = 25  -- seconds to wait for raid lobby

-- Island spawn CFrames inside the raid instance (approximate stable spots)
local ISLAND_CFRAMES = {
    CFrame.new(0,  200, 0),
    CFrame.new(100,200, 0),
    CFrame.new(200,200, 0),
    CFrame.new(300,200, 0),
    CFrame.new(400,200, 0),
}

-- ── Auto Buy Raid Chip ────────────────────────────────────────
local function buyChip()
    if not Config.Features.AutoBuyChip then return true end  -- skip if disabled
    local now = tick()
    if now - _lastChipBuy < 5 then return false end

    local raidName = Config.Raid.SelectedRaid
    local npcPos   = Config.Raid.RaidNPCs[raidName]
    if not npcPos then
        warn("[Raid] No NPC position for raid:", raidName)
        return false
    end

    -- Fly to NPC
    Movement.flyToAsync(npcPos + Vector3.new(0,5,0))
    task.wait(0.5)

    local res, err = Adapter.buyRaidChip(raidName)
    _lastChipBuy = tick()

    if err and err ~= "throttled" then
        warn("[Raid] BuyChip error:", err)
        return false
    end
    return true
end

-- ── Travel to raid entrance ───────────────────────────────────
local function travelToRaidEntrance()
    local raidName = Config.Raid.SelectedRaid
    local npcPos   = Config.Raid.RaidNPCs[raidName]
    if not npcPos then return end
    Movement.flyToAsync(npcPos + Vector3.new(0,5,0))
end

-- ── Detect if inside raid ────────────────────────────────────
-- Blox Fruits raids load a folder called "RaidMap" or similar.
local function isInsideRaid()
    return game:GetService("Workspace"):FindFirstChild("RaidMap") ~= nil
        or game:GetService("Workspace"):FindFirstChild("RaidArea") ~= nil
end

-- ── Kill all mobs on current island ──────────────────────────
local function clearCurrentIsland()
    local enemies = Cache.enemiesByName("")  -- all enemies
    if #enemies == 0 then return true end   -- already clear

    -- Attack each enemy until dead
    for _, model in ipairs(enemies) do
        if model.Parent and model:FindFirstChildOfClass("Humanoid") then
            local done = false
            Combat.attackUntilDead(model, function() done = true end)
            local t = tick()
            while not done and (tick() - t) < 60 do task.wait(0.2) end
            if not done then
                warn("[Raid] Enemy kill timeout, skipping")
                Combat.stop()
            end
        end
    end
    return #Cache.enemiesByName("") == 0
end

-- ── Main FSM step ─────────────────────────────────────────────
local function raidStep()
    if _raidState == State.IDLE then
        _islandIndex   = 1
        _enterAttempt  = 0
        _raidState     = Config.Features.AutoBuyChip
                         and State.BUY_CHIP or State.TRAVEL

    elseif _raidState == State.BUY_CHIP then
        local ok = buyChip()
        if ok then _raidState = State.TRAVEL end

    elseif _raidState == State.TRAVEL then
        travelToRaidEntrance()
        task.wait(0.5)
        -- Invoke enter portal
        local npcPos = Config.Raid.RaidNPCs[Config.Raid.SelectedRaid]
        if npcPos then Adapter.requestEntrance(npcPos) end
        _raidState   = State.WAIT_ENTER
        _enterAttempt= 0

    elseif _raidState == State.WAIT_ENTER then
        _enterAttempt = _enterAttempt + 1
        if isInsideRaid() then
            _raidState = State.FIGHTING
        elseif _enterAttempt > MAX_ENTER_ATTEMPTS then
            warn("[Raid] Failed to enter raid after", MAX_ENTER_ATTEMPTS, "attempts, retrying")
            _raidState = State.TRAVEL
        end
        task.wait(1)

    elseif _raidState == State.FIGHTING then
        -- Fly to island spawn point
        local cf = ISLAND_CFRAMES[_islandIndex]
        if cf then Movement.flyToAsync(cf.Position) end

        local cleared = clearCurrentIsland()

        if not isInsideRaid() then
            -- Kicked out (raid ended or died)
            _raidState = State.IDLE
            return
        end

        if cleared then
            if Config.Raid.AutoNextIsland and _islandIndex < 5 then
                _islandIndex = _islandIndex + 1
                _raidState   = State.NEXT_ISLAND
            else
                _raidState = State.DONE
            end
        end

    elseif _raidState == State.NEXT_ISLAND then
        task.wait(2)  -- wait for island teleport
        _raidState = State.FIGHTING

    elseif _raidState == State.DONE then
        task.wait(5)
        _raidState = State.IDLE  -- loop for another raid
    end
end

Scheduler.register(2, "AutoRaid", raidStep,
    function() return Config.Features.AutoRaid end)

-- ── Reset state when feature toggled off ──────────────────────
function Raid.reset()
    _raidState   = State.IDLE
    _islandIndex = 1
    Combat.stop()
    Movement.cancel()
end

return Raid
