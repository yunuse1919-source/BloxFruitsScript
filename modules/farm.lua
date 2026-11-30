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

local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LP        = Players.LocalPlayer

local Farm = {}

-- ── Helpers ──────────────────────────────────────────────────
local function getPlayerLevel()
    local data = LP:FindFirstChild("Data")
    local lv   = data and data:FindFirstChild("Level")
    if lv and tonumber(lv.Value) then
        return tonumber(lv.Value)
    end
    local ls  = LP:FindFirstChild("leaderstats")
    local lsv = ls and (ls:FindFirstChild("Level") or ls:FindFirstChild("Lv"))
    if lsv and tonumber(lsv.Value) then
        return tonumber(lsv.Value)
    end
    return 1
end

-- Language-independent quest check (works on Turkish / English / any locale).
-- Never checks English QuestTitle.Text to decide whether to abandon or fight.
local function isQuestActive()
    local pg   = LP:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local qf   = main and main:FindFirstChild("Quest")
    return qf ~= nil and qf.Visible == true
end

local function isAliveEnemy(model)
    if not model or not model.Parent then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local hrp = model:FindFirstChild("HumanoidRootPart")
    return hum ~= nil and hum.Health > 0 and hrp ~= nil
end

-- Strip "[Lv. 123]" / "[Sv. 123]" prefix and match Workspace.Enemies English names
local function findMatchingEnemies(pos, targetName)
    local matches = Cache.enemiesByName(targetName)
    local best    = Cache.closestEnemy(pos, nil, targetName)

    if best then
        return best, matches
    end

    -- Fallback direct scan of Workspace.Enemies:GetChildren() in case of NPCStreaming
    local folder = Workspace:FindFirstChild("Enemies")
    if not folder then return nil, {} end

    local wantLower = Cache.normalizeName(targetName):lower()
    local bestDist  = math.huge
    for _, child in ipairs(folder:GetChildren()) do
        if child:IsA("Model") and isAliveEnemy(child) then
            local clean = Cache.normalizeName(child.Name):lower()
            if clean == wantLower or clean:find(wantLower, 1, true) then
                Cache.Enemies[child] = true
                table.insert(matches, child)
                local eHRP = child:FindFirstChild("HumanoidRootPart")
                local d    = (eHRP.Position - pos).Magnitude
                if d < bestDist then
                    bestDist = d
                    best     = child
                end
            end
        end
    end

    return best, matches
end

-- ── 7) AUTO ELITE HUNTER (Priority 3) ────────────────────────
local function findActiveElite()
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local selected = Config.Elite.Target
    if selected and selected ~= "Any (Auto)" then
        local match = findMatchingEnemies(hrp.Position, selected)
        return match
    end

    for _, name in ipairs(Config.Elite.EliteNames) do
        local match = findMatchingEnemies(hrp.Position, name)
        if match then return match end
    end
    return nil
end

local function eliteCanRun()
    if not Config.Features.AutoEliteHunter then return false end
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

    local best, matches = findMatchingEnemies(hrp.Position, targetName)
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

    -- Accept quest if QuestFrame is not visible (language-safe)
    if Config.Farm.AutoQuest and not isQuestActive() then
        local qPos = q.QuestCFrame.Position + Vector3.new(0, 5, 0)
        if (hrp.Position - qPos).Magnitude > 18 then
            Movement.flyTo(qPos)
            return
        end
        Movement.cancel()
        Adapter.acceptQuest(q.QuestId, q.QuestIndex or 1)
        return
    end

    -- Quest active (or AutoQuest off): search matching enemies by English model name
    local best, matches = findMatchingEnemies(hrp.Position, q.MobName)
    if best then
        Combat.engageTarget(best, matches)
        return
    end

    -- No matching enemy streamed yet: fly to MobCFrame + 15 studs so NPCStreaming loads them
    local spawnPos = q.MobCFrame.Position + Vector3.new(0, 15, 0)
    if (hrp.Position - spawnPos).Magnitude > 16 then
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
