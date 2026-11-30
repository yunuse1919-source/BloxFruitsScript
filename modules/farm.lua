-- ============================================================
-- modules/farm.lua
-- Features:  6) Auto Level Farm (quest-based)
--            7) Auto Elite Hunter
--            8) Auto Mob/Boss Farm (live selectable target)
-- ============================================================

local Players    = game:GetService("Players")
local LP         = Players.LocalPlayer

local Config     = require(script.Parent.Parent.core.config)
local Adapter    = require(script.Parent.Parent.core.adapter)
local Cache      = require(script.Parent.Parent.core.cache)
local Combat     = require(script.Parent.Parent.core.combat)
local Movement   = require(script.Parent.Parent.core.movement)
local Scheduler  = require(script.Parent.Parent.core.scheduler)
local Quests     = require(script.Parent.Parent.data.quests)

local Farm = {}

-- ── Helpers ──────────────────────────────────────────────────
local function getPlayerLevel()
    -- Blox Fruits stores level in leaderstats
    local ls = LP:FindFirstChild("leaderstats")
    if ls then
        local lv = ls:FindFirstChild("Level") or ls:FindFirstChild("Lv")
        if lv then return tonumber(lv.Value) or 1 end
    end
    return 1
end

local function isQuestActive()
    -- Check if the player has an active quest via a BoolValue or similar
    local gui = LP:FindFirstChild("PlayerGui")
    if gui then
        local qf = gui:FindFirstChild("QuestFrame", true)
        if qf then return qf.Visible end
    end
    -- Fallback: check for a "CurrentQuest" value
    local cv = LP:FindFirstChild("CurrentQuest")
    return cv ~= nil and cv.Value ~= ""
end

-- ── 6) AUTO LEVEL FARM ───────────────────────────────────────
-- Priority 7 FSM task.
-- 1. Determine current level + sea
-- 2. Look up quest
-- 3. Travel to quest NPC → accept
-- 4. Farm mobs until quest completes or timeout
-- 5. Abandon/re-accept and repeat

local LF = {}  -- local state
LF.state        = "find_quest"  -- "find_quest"|"travel_quest"|"accept"|"farm"|"done"
LF.currentQuest = nil
LF.farmStart    = 0
LF.FARM_TIMEOUT = 120  -- seconds max per quest cycle

local function levelFarmStep()
    local level = getPlayerLevel()
    local sea   = Adapter.getSea()

    if LF.state == "find_quest" then
        LF.currentQuest = Quests.getQuestForLevel(level, sea)
        if not LF.currentQuest then
            warn("[LevelFarm] No quest found for level", level, "sea", sea)
            task.wait(5)
            return
        end
        LF.state = "travel_quest"

    elseif LF.state == "travel_quest" then
        local q = LF.currentQuest
        Movement.flyToAsync(q.QuestCFrame.Position + Vector3.new(0,5,0))
        task.wait(0.5)
        LF.state = "accept"

    elseif LF.state == "accept" then
        local q   = LF.currentQuest
        local ok, err = Adapter.acceptQuest(q.QuestId)
        if err and err ~= "throttled" then
            task.wait(2)
            return
        end
        LF.farmStart = tick()
        LF.state     = "farm"

    elseif LF.state == "farm" then
        local q   = LF.currentQuest
        local now = tick()

        -- Timeout guard
        if now - LF.farmStart > LF.FARM_TIMEOUT then
            Adapter.abandonQuest()
            task.wait(1)
            LF.state = "find_quest"
            return
        end

        -- Quest finished detection (health bar gone / notification)
        if not isQuestActive() then
            LF.state = "find_quest"
            return
        end

        -- Find mobs matching quest mob name
        local targets = Cache.enemiesByName(q.MobName)

        if #targets == 0 then
            -- Travel to mob spawn area
            Movement.flyToAsync(q.MobCFrame.Position + Vector3.new(0,5,0))
            task.wait(1)
            return
        end

        -- Attack nearest mob
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then task.wait(0.2) return end
        local best, _ = Cache.closestEnemy(hrp.Position, 300)
        if best then
            local done = false
            Combat.attackUntilDead(best, function() done = true end)
            local t = tick()
            while not done and (tick() - t) < 30 do task.wait(0.2) end
            Combat.stop()
        end
    end
end

Scheduler.register(7, "AutoLevelFarm", levelFarmStep)

-- ── 7) AUTO ELITE HUNTER ─────────────────────────────────────
-- Priority 3 FSM task.
-- Flies to configured elite boss CFrame, fights until dead, repeats.

local EH = {}
EH.state    = "travel"
EH.killing  = false

local function eliteHunterStep()
    local targetName = Config.Elite.Target
    local targetCF   = Config.Elite.Targets[targetName]
    if not targetCF then
        warn("[EliteHunter] Unknown target:", targetName)
        task.wait(5)
        return
    end

    if EH.state == "travel" then
        Movement.flyToAsync(targetCF.Position + Vector3.new(0,5,0))
        EH.state = "find"

    elseif EH.state == "find" then
        local targets = Cache.enemiesByName(targetName)
        if #targets > 0 then
            EH.state  = "fight"
            EH.target = targets[1]
        else
            -- Orbit spawn point waiting for respawn
            task.wait(2)
        end

    elseif EH.state == "fight" then
        local t = EH.target
        if not t or not t.Parent then
            EH.state = "travel"
            return
        end
        local hum = t:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            EH.state = State.travel
            return
        end

        if not EH.killing then
            EH.killing = true
            Combat.attackUntilDead(t, function()
                EH.killing = false
                EH.state   = "travel"
            end)
        end
    end
end

Scheduler.register(3, "AutoEliteHunter", eliteHunterStep)

-- ── 8) AUTO MOB/BOSS FARM ────────────────────────────────────
-- Priority 6 FSM task.
-- Attacks enemies matching Config.MobBoss.Target.
-- Target name is live-selectable from UI.

local MB = {}
MB.state   = "find"
MB.killing = false

local function mobBossStep()
    local targetName = Config.MobBoss.Target
    if not targetName or targetName == "" then task.wait(1) return end

    if MB.state == "find" then
        local targets = Cache.enemiesByName(targetName)

        if #targets == 0 then
            -- Stand still, wait for mobs to spawn
            task.wait(1)
            return
        end

        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then task.wait(0.2) return end
        local best = Cache.closestEnemy(hrp.Position, Config.Combat.BringMobRange * 2)
        if best then
            MB.target = best
            MB.state  = "fight"
        end

    elseif MB.state == "fight" then
        local t = MB.target
        if not t or not t.Parent then
            MB.state   = "find"
            MB.killing = false
            return
        end
        local hum = t:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            MB.state   = "find"
            MB.killing = false
            return
        end

        if not MB.killing then
            MB.killing = true
            Combat.attackUntilDead(t, function()
                MB.killing = false
                MB.state   = "find"
            end)
        end
    end
end

Scheduler.register(6, "AutoMobBoss", mobBossStep)

-- ── Reset helpers for UI ─────────────────────────────────────
function Farm.resetLevelFarm()
    LF.state = "find_quest"
    Combat.stop()
    Movement.cancel()
end

function Farm.resetEliteHunter()
    EH.state   = "travel"
    EH.killing = false
    Combat.stop()
    Movement.cancel()
end

function Farm.resetMobBoss()
    MB.state   = "find"
    MB.killing = false
    Combat.stop()
    Movement.cancel()
end

return Farm
