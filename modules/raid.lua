-- ============================================================
-- modules/raid.lua
-- Features:  4) Auto Raid (Island 1 -> 5 progression) [Priority 2]
--            5) Auto Buy Raid Chip (selectable raid + fruit trade fallback)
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
Raid._lastChipTry   = 0

local function hasMicrochip()
    local char = LP.Character
    local bp   = LP:FindFirstChild("Backpack")
    for _, container in ipairs({ char, bp }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    local n = item.Name:lower()
                    if n:find("special microchip", 1, true) or n:find("microchip", 1, true) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function findCheapFruitTool()
    local char = LP.Character
    local bp   = LP:FindFirstChild("Backpack")
    for _, container in ipairs({ char, bp }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    local itemLower = item.Name:lower()
                    for _, fruitKey in ipairs(Config.Raid.CheapFruits) do
                        local base = fruitKey:match("^([^%-]+)") or fruitKey
                        if itemLower:find(base:lower(), 1, true) and (itemLower:find("fruit", 1, true) or item:FindFirstChild("Fruit")) then
                            return item
                        end
                    end
                end
            end
        end
    end
    return nil
end

local function loadCheapFruitFromInventory()
    local inv, err = Adapter.getInventory()
    if type(inv) ~= "table" then
        -- Fallback: directly try LoadFruit on cheap fruits in ascending cost order
        for _, fruitName in ipairs(Config.Raid.CheapFruits) do
            Adapter.loadFruit(fruitName)
            task.wait(0.25)
            local tool = findCheapFruitTool()
            if tool then return tool end
        end
        return nil
    end

    local owned = {}
    for _, entry in ipairs(inv) do
        if type(entry) == "table" and entry.Name then
            owned[entry.Name] = true
        end
    end

    for _, fruitName in ipairs(Config.Raid.CheapFruits) do
        if owned[fruitName] then
            Adapter.loadFruit(fruitName)
            task.wait(0.25)
            local tool = findCheapFruitTool()
            if tool then return tool end
        end
    end
    return nil
end

-- ── Chip Purchase Routine (Beli first, optional cheap-fruit trade fallback) ─
function Raid.ensureChip()
    if Adapter.getSea() < 2 then
        return false
    end
    if hasMicrochip() then
        return true
    end

    local now = tick()
    if (now - Raid._lastChipTry) < 2.0 then
        return false
    end
    Raid._lastChipTry = now

    local raidName = Config.Raid.SelectedRaid or "Flame"

    -- 1) Primary Beli chip purchase
    Adapter.buyRaidChip(raidName)
    task.wait(0.2)
    if hasMicrochip() then
        return true
    end

    -- 2) Optional fallback: trade a cheap fruit if Beli purchase is on cooldown
    if Config.Raid.TradeFruitForChip then
        local fruitTool = findCheapFruitTool() or loadCheapFruitFromInventory()
        if fruitTool and LP.Character then
            local hum = LP.Character:FindFirstChildOfClass("Humanoid")
            if hum and fruitTool.Parent ~= LP.Character then
                pcall(function()
                    hum:EquipTool(fruitTool)
                end)
                task.wait(0.25)
            end
            Adapter.buyRaidChip(raidName)
            task.wait(0.2)
        end
    end

    return hasMicrochip()
end

local function getLocationsFolder()
    local wo = Workspace:FindFirstChild("_WorldOrigin")
    return wo and wo:FindFirstChild("Locations")
end

local function isInRaid()
    local pg    = LP:FindFirstChild("PlayerGui")
    local main  = pg and pg:FindFirstChild("Main")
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

-- ── Standalone Auto Buy Chip (Priority 2 when AutoRaid is OFF) ─
local function autoBuyChipCanRun()
    if not Config.Features.AutoBuyChip then return false end
    if Config.Features.AutoRaid then return false end
    if Adapter.getSea() < 2 then return false end
    if hasMicrochip() then return false end
    return (tick() - Raid._lastChipTry) >= 2.0
end

local function autoBuyChipStep()
    Raid.ensureChip()
end

Scheduler.register(2, "AutoBuyChip", autoBuyChipStep, autoBuyChipCanRun)

-- ── Priority 2: Auto Raid (Island 1 -> 5) ────────────────────
local function raidStep()
    if Adapter.getSea() < 2 then return end

    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if not isInRaid() then
        Raid._currentIsland = 1

        if Config.Features.AutoBuyChip and not hasMicrochip() then
            Raid.ensureChip()
        end

        local labPos = getLabEntrancePos()
        if (hrp.Position - labPos).Magnitude > 25 then
            Movement.flyTo(labPos)
            return
        end

        Movement.cancel()
        if hasMicrochip() then
            Adapter.startRaid()
        end
        return
    end

    local allEnemies = Cache.enemiesByName("")
    local bestEnemy  = Cache.closestEnemy(hrp.Position, 1200)
    if bestEnemy then
        Combat.engageTarget(bestEnemy, allEnemies)
        return
    end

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
