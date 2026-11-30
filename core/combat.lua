-- ============================================================
-- core/combat.lua  –  Safe Fast Attack, Auto Buso, Bring Mob
-- ============================================================
-- Attack loop runs at 0.12–0.16 s with math.random jitter.
-- Weapon auto-equip and Buso Haki use adapter.lua throttling.
-- Bring Mob: ownership-checked, collision-disabled, WalkSpeed=0.
-- ============================================================

local Players    = game:GetService("Players")
local RS         = game:GetService("RunService")
local LP         = Players.LocalPlayer
local Config     = require(script.Parent.config)
local Cache      = require(script.Parent.cache)
local Adapter    = require(script.Parent.adapter)
local Movement   = require(script.Parent.movement)

local Combat       = {}
Combat._attacking  = false
Combat._thread     = nil
Combat._connections = {}

-- ── Helpers ──────────────────────────────────────────────────
local function getHRP()
    local char = LP.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function isAlive(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

local function networkOwned(part)
    -- Prefer the executor-provided isnetworkowner() (client-side, works in exploit context).
    -- Fall back gracefully if the function isn't exposed by the executor.
    local ok, result = pcall(function()
        if type(isnetworkowner) == "function" then
            return isnetworkowner(part)
        end
        -- Secondary fallback: check network ownership tag if present
        return part:FindFirstChild("NetworkOwnership") ~= nil
    end)
    return ok and result == true
end

-- ── Auto Equip Weapon ─────────────────────────────────────────
function Combat.equipWeapon()
    Adapter.equipWeapon(Config.Combat.WeaponType)
end

-- ── Auto Buso ────────────────────────────────────────────────
local _lastBuso = 0
function Combat.checkBuso()
    if not Config.Combat.AutoBuso then return end
    local now = tick()
    if now - _lastBuso < 8 then return end   -- Buso lasts ~8 s, don't re-invoke too often
    local ok = Adapter.enableBuso()
    if ok then _lastBuso = now end
end

-- ── Bring Mob ────────────────────────────────────────────────
-- Pull mobs within BringMobRange that we network-own.
-- Disables collision and freezes WalkSpeed.
function Combat.bringMob(targets)
    if not Config.Combat.BringMob then return end
    local hrp = getHRP()
    if not hrp then return end
    local origin = hrp.Position
    local range  = Config.Combat.BringMobRange

    for _, model in ipairs(targets) do
        if isAlive(model) then
            local mobHRP = model:FindFirstChild("HumanoidRootPart")
            if mobHRP then
                local dist = (mobHRP.Position - origin).Magnitude
                if dist <= range and networkOwned(mobHRP) then
                    -- freeze humanoid
                    local hum = model:FindFirstChildOfClass("Humanoid")
                    if hum then hum.WalkSpeed = 0 end
                    -- disable collision on mob parts
                    for _, p in ipairs(model:GetDescendants()) do
                        if p:IsA("BasePart") then
                            p.CanCollide = false
                        end
                    end
                    -- pull to 8 studs in front of player
                    local pullPos = origin + hrp.CFrame.LookVector * 8
                    mobHRP.CFrame = CFrame.new(pullPos)
                end
            end
        end
    end
end

-- ── Attack Loop ──────────────────────────────────────────────
-- Attacks the given model; loops until dead or cancelled.
-- Uses Adapter.sendAttack (rate-limited 0.12-0.16 s jitter).
function Combat.attackUntilDead(model, onDone)
    Combat.stop()

    Combat._attacking = true
    Combat._thread = task.spawn(function()
        Combat.equipWeapon()
        task.wait(0.4)

        while Combat._attacking and model and model.Parent and isAlive(model) do
            local hrp = getHRP()
            if not hrp then task.wait(0.2) continue end

            local mobHRP = model:FindFirstChild("HumanoidRootPart")
            if not mobHRP then break end

            -- Move within attack range
            local dist = (hrp.Position - mobHRP.Position).Magnitude
            if dist > Config.Combat.AttackRange then
                Movement.flyTo(mobHRP.Position + Vector3.new(0,3,0))
                task.wait(0.1)
                continue
            else
                Movement.cancel()
            end

            -- Buso check
            Combat.checkBuso()

            -- Bring mob
            Combat.bringMob({model})

            -- Fire attack
            Adapter.sendAttack(mobHRP)

            -- Jitter delay
            local jitter = Config.Combat.AttackMin
                + math.random() * (Config.Combat.AttackMax - Config.Combat.AttackMin)
            task.wait(jitter)
        end

        Combat._attacking = false
        if onDone then task.defer(onDone) end
    end)
end

-- ── Stop ─────────────────────────────────────────────────────
function Combat.stop()
    Combat._attacking = false
    if Combat._thread then
        task.cancel(Combat._thread)
        Combat._thread = nil
    end
end

-- ── Cleanup ──────────────────────────────────────────────────
function Combat.destroy()
    Combat.stop()
end

return Combat
