-- ============================================================
-- modules/sea.lua
-- Feature:   9) Auto Sea Event
--               Targets: SeaBeast, Shark, Piranha,
--                        Terrorshark, Ship, HauntedShip
-- ============================================================

local Players    = game:GetService("Players")
local LP         = Players.LocalPlayer

local Config     = require(script.Parent.Parent.core.config)
local Adapter    = require(script.Parent.Parent.core.adapter)
local Cache      = require(script.Parent.Parent.core.cache)
local Combat     = require(script.Parent.Parent.core.combat)
local Movement   = require(script.Parent.Parent.core.movement)
local Scheduler  = require(script.Parent.Parent.core.scheduler)

local Sea = {}

-- ── Target definitions ───────────────────────────────────────
-- Each entry: modelNamePattern, useSeaBeastCache, source
local TARGET_DEFS = {
    SeaBeast    = { pattern="SeaBeast",    cache="sea",   desc="Sea Beast"       },
    Shark       = { pattern="Shark",       cache="enemy", desc="Shark"           },
    Piranha     = { pattern="Piranha",     cache="enemy", desc="Piranha"         },
    Terrorshark = { pattern="Terrorshark", cache="enemy", desc="Terror Shark"    },
    Ship        = { pattern="Ship",        cache="enemy", desc="Ship (NPC crew)" },
    HauntedShip = { pattern="HauntedShip", cache="enemy", desc="Haunted Ship"    },
}

-- ── State ─────────────────────────────────────────────────────
local SE = {}
SE.state   = "find"
SE.target  = nil
SE.killing = false
SE.lastSearch = 0
local SEARCH_COOLDOWN = 3  -- seconds between target searches

-- ── Find target instance ──────────────────────────────────────
local function findTarget()
    local name = Config.Sea.Target
    local def  = TARGET_DEFS[name]
    if not def then return nil end

    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local pos = hrp.Position

    if def.cache == "sea" then
        -- Use sea beast cache
        local best, _ = Cache.closestSeaBeast(pos, 2000)
        return best
    else
        -- Use enemy cache with name filter
        local matches = Cache.enemiesByName(def.pattern)
        if #matches == 0 then return nil end
        -- Return closest
        local best, bestDist = nil, math.huge
        for _, m in ipairs(matches) do
            local mHRP = m:FindFirstChild("HumanoidRootPart")
            if mHRP then
                local d = (mHRP.Position - pos).Magnitude
                if d < bestDist then bestDist = d; best = m end
            end
        end
        return best
    end
end

-- ── Swim toggle ───────────────────────────────────────────────
local function setSwim(enabled)
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        -- Blox Fruits uses a custom swim system; disable by forcing WalkState
        -- Setting JumpHeight = 0 and WalkSpeed temporarily if needed
        -- The standard approach: use CommF_ "SetSwim" or simply noclip-fly
        -- We'll rely on Movement noclip to pass through water safely.
        if not enabled then
            Movement.setNoclip(true)
        end
    end
end

-- ── Main FSM step ─────────────────────────────────────────────
local function seaEventStep()
    if SE.state == "find" then
        local now = tick()
        if now - SE.lastSearch < SEARCH_COOLDOWN then return end
        SE.lastSearch = now

        local t = findTarget()
        if t then
            SE.target = t
            SE.state  = "approach"
        else
            -- No target found; broadcast sea event to try to spawn one
            Adapter.callSeaEvent("SummonSea")
            task.wait(2)
        end

    elseif SE.state == "approach" then
        local t = SE.target
        if not t or not t.Parent then SE.state = "find" return end

        local tHRP = t:FindFirstChild("HumanoidRootPart")
                  or t:FindFirstChild("Root")
                  or t.PrimaryPart
        if not tHRP then SE.state = "find" return end

        -- Disable swim (use noclip flight to reach sea target)
        if Config.Sea.AutoSwimOff then setSwim(false) end

        -- Fly close
        local dest = tHRP.Position + Vector3.new(0, 8, 0)
        Movement.flyToAsync(dest)
        SE.state = "fight"

    elseif SE.state == "fight" then
        local t = SE.target
        if not t or not t.Parent then
            SE.state   = "find"
            SE.killing = false
            Combat.stop()
            return
        end

        local hum = t:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            SE.state   = "find"
            SE.killing = false
            Combat.stop()
            return
        end

        if not SE.killing then
            SE.killing = true
            Combat.attackUntilDead(t, function()
                SE.killing = false
                SE.target  = nil
                SE.state   = "find"
            end)
        end
    end
end

Scheduler.register(4, "AutoSeaEvent", seaEventStep)

-- ── Reset ─────────────────────────────────────────────────────
function Sea.reset()
    SE.state   = "find"
    SE.target  = nil
    SE.killing = false
    Combat.stop()
    Movement.cancel()
end

-- ── Expose target list for UI dropdowns ──────────────────────
function Sea.getTargetList()
    local list = {}
    for k, v in pairs(TARGET_DEFS) do
        list[#list+1] = { id=k, label=v.desc }
    end
    table.sort(list, function(a,b) return a.id < b.id end)
    return list
end

return Sea
