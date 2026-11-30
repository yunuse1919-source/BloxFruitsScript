-- ============================================================
-- modules/world.lua
-- Features:  1) Fruit Sniper (background non-blocking)
--            2) Auto Grab Fruit (+ Auto Store) [Priority 1]
--            3) Berry Farm [Priority 5]
-- ============================================================

local Config    = getgenv().BF_REQUIRE("core/config.lua")
local Cache     = getgenv().BF_REQUIRE("core/cache.lua")
local Adapter   = getgenv().BF_REQUIRE("core/adapter.lua")
local Movement  = getgenv().BF_REQUIRE("core/movement.lua")
local Scheduler = getgenv().BF_REQUIRE("core/scheduler.lua")

local Players = game:GetService("Players")
local LP      = Players.LocalPlayer

local World = {}
World.LastSniped = nil

-- ── Helpers ──────────────────────────────────────────────────
local function getFruitPos(inst)
    local handle = inst:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then
        return handle.Position
    end
    return inst:GetPivot().Position
end

local function isFruitEligible(fruit, sniperOnly)
    if not fruit or not fruit.Parent then return false end
    local name = fruit.Name
    if sniperOnly then
        for key in pairs(Config.Fruit.SniperList) do
            if Config.Fruit.SniperList[key] and name:lower():find(key:lower(), 1, true) then
                return true
            end
        end
        return false
    end
    if Config.Fruit.GrabAll then return true end
    for key in pairs(Config.Fruit.GrabList) do
        if Config.Fruit.GrabList[key] and name:lower():find(key:lower(), 1, true) then
            return true
        end
    end
    return false
end

-- ── 1) FRUIT SNIPER (Non-blocking background watcher) ────────
local _sniperNotify = nil
local _knownFruits  = setmetatable({}, { __mode = "k" })

function World.setSniperNotify(fn)
    _sniperNotify = fn
end

local function fruitSniperStep()
    for fruit in pairs(Cache.DroppedFruits) do
        if fruit.Parent and not _knownFruits[fruit] then
            _knownFruits[fruit] = true
            local name = fruit.Name
            local pos  = getFruitPos(fruit)
            World.LastSniped = name
            if _sniperNotify then
                pcall(_sniperNotify, name, pos)
            end
        end
    end
end

Scheduler.registerBackground("FruitSniper", fruitSniperStep, function()
    return Config.Features.FruitSniper
end)

-- ── 2) AUTO GRAB FRUIT (Priority 1) ──────────────────────────
local function findBestFruit()
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, math.huge end

    local best, bestDist = nil, math.huge
    for fruit in pairs(Cache.DroppedFruits) do
        if fruit.Parent then
            local sniperMatch = Config.Features.FruitSniper and isFruitEligible(fruit, true)
            local grabMatch   = isFruitEligible(fruit, false)
            if sniperMatch or grabMatch then
                local d = (getFruitPos(fruit) - hrp.Position).Magnitude
                if sniperMatch and (not best or not isFruitEligible(best, true)) then
                    best, bestDist = fruit, d
                elseif d < bestDist then
                    best, bestDist = fruit, d
                end
            end
        end
    end
    return best, bestDist
end

local function autoGrabCanRun()
    if not Config.Features.AutoGrabFruit then return false end
    local best = findBestFruit()
    return best ~= nil
end

local function autoGrabFruitStep()
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local best, dist = findBestFruit()
    if not best then return end

    local pos = getFruitPos(best)
    if dist > 8 then
        Movement.flyTo(pos)
        return
    end

    Movement.cancel()
    hrp.CFrame = CFrame.new(pos)

    if Config.Fruit.AutoStore then
        Adapter.storeFruit()
    end
end

Scheduler.register(1, "AutoGrabFruit", autoGrabFruitStep, autoGrabCanRun)

-- ── 3) BERRY FARM (Priority 5) ───────────────────────────────
local _berryVisited = setmetatable({}, { __mode = "k" })

local function findNearestBerry()
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, math.huge end

    local now = tick()
    local best, bestDist = nil, math.huge
    for bush in pairs(Cache.BerryBushes) do
        if bush.Parent then
            local exp = _berryVisited[bush]
            if not exp or now >= exp then
                local pos = bush:GetPivot().Position
                local d   = (pos - hrp.Position).Magnitude
                if d < bestDist then
                    best, bestDist = bush, d
                end
            end
        end
    end
    return best, bestDist
end

local function berryCanRun()
    if not Config.Features.BerryFarm then return false end
    local best = findNearestBerry()
    return best ~= nil
end

local function berryFarmStep()
    local best, dist = findNearestBerry()
    if not best then return end

    local pos = best:GetPivot().Position + Vector3.new(0, 2, 0)
    if dist > 10 then
        Movement.flyTo(pos)
        return
    end

    Movement.cancel()
    -- Fire ProximityPrompt if present & supported
    local prompt = best:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then
        for _, child in ipairs(best:GetChildren()) do
            prompt = child:FindFirstChildOfClass("ProximityPrompt")
            if prompt then break end
        end
    end
    if prompt and type(fireproximityprompt) == "function" then
        pcall(fireproximityprompt, prompt)
    end
    _berryVisited[best] = tick() + Config.Berry.RespawnWait
end

Scheduler.register(5, "BerryFarm", berryFarmStep, berryCanRun)

return World
