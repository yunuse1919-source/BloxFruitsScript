-- ============================================================
-- core/combat.lua  –  Safe Fast Attack, Auto Buso, Bring Mob
-- ============================================================
-- Attack jitter: 0.12s - 0.16s.
-- Auto equip selected weapon & Buso Haki.
-- Bring Mob: <= 250 studs, pcall-guarded isnetworkowner(),
-- zero GetDescendants() in loops (caches mob parts once).
-- ============================================================

local Config   = getgenv().BF_REQUIRE("core/config.lua")
local Cache    = getgenv().BF_REQUIRE("core/cache.lua")
local Adapter  = getgenv().BF_REQUIRE("core/adapter.lua")
local Movement = getgenv().BF_REQUIRE("core/movement.lua")

local Players = game:GetService("Players")
local LP      = Players.LocalPlayer

local Combat      = {}
Combat._attacking = false
Combat._thread    = nil
Combat._nextHit   = 0

-- Weak-keyed cache of mob BaseParts so BringMob never calls GetDescendants() in a loop
local _mobParts = setmetatable({}, { __mode = "k" })

local function getHRP()
    local char = LP.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function isAlive(model)
    if not model or not model.Parent then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function networkOwned(part)
    local ok, owned = pcall(function()
        if type(isnetworkowner) == "function" then
            return isnetworkowner(part)
        end
        return true
    end)
    return ok and owned == true
end

local function getMobParts(model)
    local list = _mobParts[model]
    if list then return list end
    list = {}
    for _, inst in ipairs(model:GetChildren()) do
        if inst:IsA("BasePart") then
            table.insert(list, inst)
        end
    end
    _mobParts[model] = list
    return list
end

function Combat.equipWeapon()
    return Adapter.equipWeapon(Config.Combat.WeaponType)
end

function Combat.checkBuso()
    if Config.Combat.AutoBuso then
        Adapter.enableBuso()
    end
end

-- ── Bring Mob (ownership-checked, collision-off, WalkSpeed=0) ─
function Combat.bringMob(targets, anchorPos)
    if not Config.Combat.BringMob then return end
    local hrp = getHRP()
    if not hrp then return end
    local origin  = hrp.Position
    local range   = Config.Combat.BringMobRange
    local pullPos = anchorPos or (origin + hrp.CFrame.LookVector * 6)

    for _, model in ipairs(targets) do
        if isAlive(model) then
            local mobHRP = model:FindFirstChild("HumanoidRootPart")
            if mobHRP then
                local dist = (mobHRP.Position - origin).Magnitude
                if dist <= range and networkOwned(mobHRP) then
                    local hum = model:FindFirstChildOfClass("Humanoid")
                    if hum and hum.WalkSpeed ~= 0 then
                        hum.WalkSpeed = 0
                    end
                    for _, part in ipairs(getMobParts(model)) do
                        if part.Parent and part.CanCollide then
                            part.CanCollide = false
                        end
                    end
                    if (mobHRP.Position - pullPos).Magnitude > 4 then
                        mobHRP.CFrame = CFrame.new(pullPos)
                    end
                end
            end
        end
    end
end

-- ── Non-blocking Single Attack Step (called by FSM ticks) ────
function Combat.engageTarget(model, extraTargets)
    if not isAlive(model) then return false end
    local hrp    = getHRP()
    local mobHRP = model:FindFirstChild("HumanoidRootPart")
    if not hrp or not mobHRP then return false end

    local hoverPos = mobHRP.Position + Config.Combat.AttackOffset
    local dist     = (hrp.Position - mobHRP.Position).Magnitude

    if dist > (Config.Combat.AttackRange + 10) then
        Movement.flyTo(hoverPos)
        return true
    end

    -- Hover safely above target and zero velocity
    Movement.cancel()
    hrp.AssemblyLinearVelocity  = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(hoverPos, mobHRP.Position)

    Combat.equipWeapon()
    Combat.checkBuso()

    if type(extraTargets) == "table" and #extraTargets > 0 then
        Combat.bringMob(extraTargets, mobHRP.Position)
    else
        Combat.bringMob({ model }, mobHRP.Position)
    end

    local now = tick()
    if now >= Combat._nextHit then
        Adapter.sendAttack(mobHRP, extraTargets)
        local jitter = Config.Combat.AttackMin
            + math.random() * (Config.Combat.AttackMax - Config.Combat.AttackMin)
        Combat._nextHit = now + jitter
    end

    return true
end

-- ── Blocking Helper (optional for standalone usage) ──────────
function Combat.attackUntilDead(model, onDone)
    Combat.stop()
    Combat._attacking = true
    Combat._thread = task.spawn(function()
        while Combat._attacking and isAlive(model) do
            Combat.engageTarget(model)
            task.wait(0.05)
        end
        Combat._attacking = false
        if onDone then task.defer(onDone) end
    end)
end

function Combat.stop()
    Combat._attacking = false
    if Combat._thread then
        pcall(task.cancel, Combat._thread)
        Combat._thread = nil
    end
end

function Combat.destroy()
    Combat.stop()
    table.clear(_mobParts)
end

return Combat
