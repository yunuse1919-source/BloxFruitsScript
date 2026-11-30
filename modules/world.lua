-- ============================================================
-- modules/world.lua
-- Features:  1) Fruit Sniper (background)
--            2) Auto Grab Fruit + Auto Store
--            3) Berry Farm
-- ============================================================

local Players    = game:GetService("Players")
local LP         = Players.LocalPlayer

local Config     = require(script.Parent.Parent.core.config)
local Cache      = require(script.Parent.Parent.core.cache)
local Adapter    = require(script.Parent.Parent.core.adapter)
local Movement   = require(script.Parent.Parent.core.movement)
local Scheduler  = require(script.Parent.Parent.core.scheduler)

local World = {}

-- ── 1) FRUIT SNIPER (Background Service) ─────────────────────
-- Monitors Cache.DroppedFruits. Notifies via UI label; optionally
-- flies to rare fruits defined in Config.Fruit.SniperList.
local _sniperLabel  = nil   -- set by UI on start
local _sniperNotify = nil   -- optional callback(fruitName, pos)

function World.setSniperNotify(fn) _sniperNotify = fn end

local _knownFruits = {}  -- [instance] = true  (already seen)

local function fruitSniperStep()
    for fruit in pairs(Cache.DroppedFruits) do
        if not _knownFruits[fruit] then
            _knownFruits[fruit] = true
            local name = fruit.Name
            -- Notify
            if _sniperNotify then
                pcall(_sniperNotify, name, fruit:GetPivot().Position)
            end
            -- Auto-fly if in sniper list
            if Config.Fruit.SniperList[name] then
                Movement.flyTo(fruit:GetPivot().Position)
            end
        end
        -- prune if removed
        if not fruit.Parent then _knownFruits[fruit] = nil end
    end
end

-- Register as background (non-FSM)
Scheduler.registerBackground("FruitSniper", fruitSniperStep,
    function() return Config.Features.FruitSniper end)

-- ── 2) AUTO GRAB FRUIT ────────────────────────────────────────
-- Priority 1 FSM task.
-- Flies to nearest dropped fruit and touches it.
-- If AutoStore is true, invokes storeFruit after pickup.

local _grabCooldown = 0
local GRAB_CD = 3  -- seconds between grab attempts

local function autoGrabFruitStep()
    local now = tick()
    if now - _grabCooldown < GRAB_CD then return end

    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    -- Find closest fruit
    local best, bestDist = nil, math.huge
    for fruit in pairs(Cache.DroppedFruits) do
        if fruit.Parent then
            local d = (fruit:GetPivot().Position - hrp.Position).Magnitude
            if d < bestDist then
                -- Optional: only grab fruits in GrabList (if not GrabAll)
                local name = fruit.Name
                if Config.Fruit.GrabAll or Config.Fruit.GrabList[name] then
                    bestDist = d; best = fruit
                end
            end
        end
    end

    if not best then return end

    -- Fly to fruit
    Movement.flyToAsync(best:GetPivot().Position)
    task.wait(0.3)

    -- Auto store if enabled
    if Config.Fruit.AutoStore then
        Adapter.storeFruit()
        task.wait(1)
    end

    _grabCooldown = tick()
end

Scheduler.register(1, "AutoGrabFruit", autoGrabFruitStep)

-- ── 3) BERRY FARM ─────────────────────────────────────────────
-- Priority 5 FSM task.
-- Flies to nearest BerryBush within CollectRadius and touches it.

local _berryVisited = {}  -- [instance] = expiry tick (respawn ~60 s)
local BERRY_RESPAWN = 62

local function berryFarmStep()
    local char = LP.Character
    if not char then return end
    local hrp  = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local now  = tick()

    local best, bestDist = nil, math.huge
    for bush in pairs(Cache.BerryBushes) do
        if bush.Parent then
            -- Skip recently collected
            local exp = _berryVisited[bush]
            if exp and now < exp then continue end
            local d = (bush:GetPivot().Position - hrp.Position).Magnitude
            if d < bestDist then bestDist = d; best = bush end
        end
    end

    if not best then return end

    -- Fly there
    Movement.flyToAsync(best:GetPivot().Position + Vector3.new(0,2,0))
    task.wait(0.3)
    _berryVisited[best] = tick() + BERRY_RESPAWN
end

Scheduler.register(5, "BerryFarm", berryFarmStep)

return World
