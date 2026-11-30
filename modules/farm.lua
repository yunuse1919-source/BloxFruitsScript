-- ============================================================
-- modules/farm.lua
-- Features:  6) Auto Level Farm [Priority 7]
--            7) Auto Elite Hunter [Priority 3]
--            8) Auto Mob/Boss Farm (live selectable list) [Priority 6]
-- ============================================================

local Config    = getgenv().BF_REQUIRE("core/config.lua")
local Adapter   = getgenv().BF_REQUIRE("core/adapter.lua")
local Cache     = getgenv().BF_REQUIRE("core/cache.lua")
local Combat    = getgenv().BF_REQUIRE("core/combat.lua")
local Movement  = getgenv().BF_REQUIRE("core/movement.lua")
local Scheduler = getgenv().BF_REQUIRE("core/scheduler.lua")
local Quests    = getgenv().BF_REQUIRE("data/quests.lua")

local Players = game:GetService("Players")
local LP      = Players.LocalPlayer

local Farm = {}

-- ── Helpers ──────────────────────────────────────────────────
local function getPlayerLevel()
    local data = LP:FindFirstChild("Data")
    local lv   = data and data:FindFirstChild("Level")
    if lv and tonumber(lv.Value) then
        return tonumber(lv.Value)
    end
    local ls = LP:FindFirstChild("leaderstats")
    local lsv = ls and (ls:FindFirstChild("Level") or ls:FindFirstChild("Lv"))
    if lsv and tonumber(lsv.Value) then
        return tonumber(lsv.Value)
    end
    return 1
end

local function getQuestUIState()
    local pg   = LP:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local qf   = main and main:FindFirstChild("Quest")
    if not qf or not qf.Visible then
        return false, ""
    end
    local cont = qf:FindFirstChild("Container")
    local title = cont and cont:FindFirstChild("QuestTitle")
    local lbl   = title and title:FindFirstChild("Title")
    return true, lbl and tostring(lbl.Text) or ""
end

-- ── 7) AUTO ELITE HUNTER (Priority 3) ────────────────────────
local function findActiveElite()
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local selected = Config.Elite.Target
    if selected and selected ~= "Any (Auto)" then
        return Cache.closestEnemy(hrp.Position, nil, selected)
    end

    for _, name in ipairs(Config.Elite.EliteNames) do
        local match = Cache.closestEnemy(hrp.Position, nil, name)
        if match then return match end
    end
    return nil
end

local function eliteCanRun()
    if not Config.Features.AutoEliteHunter then return false end
    -- Yield to lower tasks (e.g. LevelFarm) if no elite is currently spawned
    if findActiveElite() ~= nil then
        return true
    end
    local lowerActive = Config.Features.AutoSeaEvent
                     or Config.Features.BerryFarm
                     or Config.Features.AutoMobBoss
                     or Config.Features.AutoLevelFarm
    return not lowerActive
end

local function eliteHunterStep()
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    Adapter.getEliteQuest()

    local target = findActiveElite()
    if target then
        Combat.engageTarget(target, { target })
        return
    end

    -- Wait near Elite Hunter NPC when no lower-priority task is active
    local npcPos = Config.Elite.NpcCFrame.Position + Vector3.new(0, 6, 0)
    if (hrp.Position - npcPos).Magnitude > 25 then
        Movement.flyTo(npcPos)
    else
        Movement.cancel()
    end
end

Scheduler.register(3, "AutoEliteHunter", eliteHunterStep, eliteCanRun)

-- ── 8) AUTO MOB / BOSS FARM (Priority 6) ─────────────────────
local function mobBossStep()
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local targetName = Config.MobBoss.Target
    if not targetName or targetName == "" then return end

    local matches = Cache.enemiesByName(targetName)
    local best    = Cache.closestEnemy(hrp.Position, nil, targetName)
    if best then
        Combat.engageTarget(best, matches)
    else
        Movement.cancel()
    end
end

Scheduler.register(6, "AutoMobBoss", mobBossStep, function()
    return Config.Features.AutoMobBoss
end)

-- ── 6) AUTO LEVEL FARM (Priority 7) ──────────────────────────
local function levelFarmStep()
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local level = getPlayerLevel()
    local sea   = Adapter.getSea()
    local q     = Quests.getQuestForLevel(level, sea)
    if not q then return end

    if Config.Farm.AutoQuest then
        local active, titleText = getQuestUIState()
        if active and titleText ~= "" and not titleText:lower():find(q.MobName:lower(), 1, true) then
            Adapter.abandonQuest()
            return
        end

        if not active then
            local qPos = q.QuestCFrame.Position + Vector3.new(0, 5, 0)
            if (hrp.Position - qPos).Magnitude > 18 then
                Movement.flyTo(qPos)
                return
            end
            Movement.cancel()
            Adapter.acceptQuest(q.QuestId, q.QuestIndex or 1)
            return
        end
    end

    local matches = Cache.enemiesByName(q.MobName)
    local best    = Cache.closestEnemy(hrp.Position, nil, q.MobName)

    if best then
        Combat.engageTarget(best, matches)
        return
    end

    -- Travel to mob spawn spot while waiting for respawn
    local spawnPos = q.MobCFrame.Position + Vector3.new(0, 18, 0)
    if (hrp.Position - spawnPos).Magnitude > 22 then
        Movement.flyTo(spawnPos)
    else
        Movement.cancel()
    end
end

Scheduler.register(7, "AutoLevelFarm", levelFarmStep, function()
    return Config.Features.AutoLevelFarm
end)

function Farm.reset()
    Combat.stop()
    Movement.cancel()
end

return Farm
