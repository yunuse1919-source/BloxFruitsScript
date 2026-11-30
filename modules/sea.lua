-- ============================================================
-- modules/sea.lua
-- Feature:   9) Auto Sea Event [Priority 4]
--               Targets: SeaBeast, Shark, Piranha,
--                        Terrorshark, Ship, HauntedShip
-- ============================================================

local Config    = getgenv().BF_REQUIRE("core/config.lua")
local Cache     = getgenv().BF_REQUIRE("core/cache.lua")
local Combat    = getgenv().BF_REQUIRE("core/combat.lua")
local Movement  = getgenv().BF_REQUIRE("core/movement.lua")
local Scheduler = getgenv().BF_REQUIRE("core/scheduler.lua")

local Players = game:GetService("Players")
local LP      = Players.LocalPlayer

local Sea = {}

local TARGET_DEFS = {
    SeaBeast    = { patterns = { "SeaBeast" },                         cache = "sea",   desc = "Sea Beast"       },
    Shark       = { patterns = { "Shark" },                            cache = "enemy", desc = "Shark"           },
    Piranha     = { patterns = { "Piranha" },                          cache = "enemy", desc = "Piranha"         },
    Terrorshark = { patterns = { "Terrorshark", "Terror" },            cache = "enemy", desc = "Terror Shark"    },
    Ship        = { patterns = { "Brigade", "Ship" },                  cache = "enemy", desc = "Ship (NPC Crew)" },
    HauntedShip = { patterns = { "HauntedShip", "Ghost Ship", "Ghost" }, cache = "enemy", desc = "Haunted Ship"    },
}

local function findTarget(pos)
    local def = TARGET_DEFS[Config.Sea.Target]
    if not def then return nil end

    if def.cache == "sea" then
        return Cache.closestSeaBeast(pos, 3500)
    end

    local best, bestDist = nil, math.huge
    for _, pattern in ipairs(def.patterns) do
        local cand, dist = Cache.closestEnemy(pos, 3500, pattern)
        if cand and dist < bestDist then
            -- Ensure "Shark" does not accidentally match "Terrorshark" unless selected
            if Config.Sea.Target ~= "Shark" or not cand.Name:lower():find("terror", 1, true) then
                best, bestDist = cand, dist
            end
        end
    end
    return best
end

local function seaEventCanRun()
    if not Config.Features.AutoSeaEvent then return false end
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    if findTarget(hrp.Position) ~= nil then
        return true
    end
    local lowerActive = Config.Features.BerryFarm
                     or Config.Features.AutoMobBoss
                     or Config.Features.AutoLevelFarm
    return not lowerActive
end

local function seaEventStep()
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if Config.Sea.AutoSwimOff then
        Movement.setNoclip(true)
    end

    local target = findTarget(hrp.Position)
    if not target then
        -- Optional boat cruise assist if seated on a boat
        local boat = Cache.closestBoat(hrp.Position, 300)
        local hum  = char:FindFirstChildOfClass("Humanoid")
        if boat and hum and hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") then
            Movement.steerBoatTo(hum.SeatPart, hrp.Position + Vector3.new(0, 0, 250))
        else
            Movement.cancel()
        end
        return
    end

    local tHRP = target:FindFirstChild("HumanoidRootPart")
              or target:FindFirstChild("Root")
              or target.PrimaryPart
    if not tHRP then return end

    -- SeaBeast / Terrorshark often lack standard HumanoidRootPart bring behavior:
    -- hover safely above and engage with Combat
    local hoverPos = tHRP.Position + Vector3.new(0, Config.Sea.HoverHeight, 0)
    if (hrp.Position - hoverPos).Magnitude > 22 then
        Movement.flyTo(hoverPos)
        return
    end

    Movement.cancel()
    hrp.AssemblyLinearVelocity  = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(hoverPos, tHRP.Position)

    Combat.equipWeapon()
    Combat.checkBuso()
    local Adapter = getgenv().BF_REQUIRE("core/adapter.lua")
    Adapter.sendAttack(tHRP, { target })
end

Scheduler.register(4, "AutoSeaEvent", seaEventStep, seaEventCanRun)

function Sea.reset()
    Combat.stop()
    Movement.cancel()
end

function Sea.getTargetList()
    local list = {}
    for _, id in ipairs(Config.Sea.Targets) do
        local def = TARGET_DEFS[id]
        if def then
            table.insert(list, { id = id, label = def.desc })
        end
    end
    return list
end

return Sea
