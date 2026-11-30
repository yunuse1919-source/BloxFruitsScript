-- ============================================================
-- modules/raid.lua
-- Features:  4) Auto Raid (Island 1 -> 5 progression) [Priority 2]
--            5) Auto Buy Raid Chip (selectable raid)
-- ============================================================

local Config    = getgenv().BF_REQUIRE("core/config.lua")
local Adapter   = getgenv().BF_REQUIRE("core/adapter.lua")
local Cache     = getgenv().BF_REQUIRE("core/cache.lua")
local Combat    = getgenv().BF_REQUIRE("core/combat.lua")
local Movement  = getgenv().BF_REQUIRE("core/movement.lua")
local Scheduler = getgenv().BF_REQUIRE("core/scheduler.lua")

local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LP        = Players.LocalPlayer

local Raid = {}
Raid._currentIsland = 1

local function hasMicrochip()
    local char = LP.Character
    local bp   = LP:FindFirstChild("Backpack")
    for _, container in ipairs({ char, bp }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and item.Name:find("Microchip") then
                    return true
                end
            end
        end
    end
    return false
end

local function getLocationsFolder()
    local wo = Workspace:FindFirstChild("_WorldOrigin")
    return wo and wo:FindFirstChild("Locations")
end

local function isInRaid()
    local pg = LP:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local timer = main and main:FindFirstChild("Timer")
    if timer and timer.Visible then
        return true
    end
    local locs = getLocationsFolder()
    if locs then
        for i = 1, 5 do
            if locs:FindFirstChild("Island " .. i) then
                return true
            end
        end
    end
    return false
end

local function getActiveIslandPart()
    local locs = getLocationsFolder()
    if not locs then return nil end
    -- Prefer highest spawned island (1 -> 5 progression)
    for i = 5, 1, -1 do
        local isl = locs:FindFirstChild("Island " .. i)
        if isl then
            Raid._currentIsland = i
            return isl
        end
    end
    return nil
end

local function getLabEntrancePos()
    local sea = Adapter.getSea()
    if sea == 3 then
        return Config.Raid.LabEntrance.Sea3
    end
    return Config.Raid.LabEntrance.Sea2
end

-- ── Non-blocking Priority 2 Step ─────────────────────────────
local function raidStep()
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if not isInRaid() then
        Raid._currentIsland = 1

        -- Companion feature: Auto Buy Raid Chip
        if Config.Features.AutoBuyChip and not hasMicrochip() then
            Adapter.buyRaidChip(Config.Raid.SelectedRaid)
        end

        local labPos = getLabEntrancePos()
        if (hrp.Position - labPos).Magnitude > 25 then
            Movement.flyTo(labPos)
            return
        end

        Movement.cancel()
        Adapter.startRaid()
        return
    end

    -- Inside raid: attack nearby mobs first
    local allEnemies = Cache.enemiesByName("")
    local bestEnemy  = Cache.closestEnemy(hrp.Position, 1200)
    if bestEnemy then
        Combat.engageTarget(bestEnemy, allEnemies)
        return
    end

    -- No enemies nearby: advance to current/next island (Island 1 -> 5)
    if Config.Raid.AutoNextIsland then
        local isl = getActiveIslandPart()
        if isl and isl:IsA("BasePart") then
            local targetPos = isl.Position + Vector3.new(0, 35, 0)
            if (hrp.Position - targetPos).Magnitude > 20 then
                Movement.flyTo(targetPos)
            else
                Movement.cancel()
            end
        end
    end
end

Scheduler.register(2, "AutoRaid", raidStep, function()
    return Config.Features.AutoRaid
end)

function Raid.reset()
    Raid._currentIsland = 1
    Combat.stop()
    Movement.cancel()
end

return Raid
