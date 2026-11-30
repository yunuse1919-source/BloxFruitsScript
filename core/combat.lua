-- ============================================================
-- core/combat.lua  –  Safe Fast Attack, Auto Buso, Bring Mob
-- ============================================================
-- Attack jitter: 0.12s - 0.16s.
-- Collects alive targets within 65 studs for RE/RegisterAttack
-- and RE/RegisterHit via Adapter.sendAttack.
-- Hovers 14 studs (12-16 range) above target for consistent hits.
-- Bring Mob: <= 250 studs, pcall-guarded isnetworkowner(),
-- zero GetDescendants() in loops (caches mob parts once).
-- ============================================================

local Config   = getgenv().BF_REQUIRE("core/config.lua")
local Cache    = getgenv().BF_REQUIRE("core/cache.lua")
local Adapter  = getgenv().BF_REQUIRE("core/adapter.lua")
local Movement = getgenv().BF_REQUIRE("core/movement.lua")

local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LP        = Players.LocalPlayer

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

-- ── Collect Alive Targets within ~65 studs as {{model, hrp}, ...} ─
function Combat.collectHitTargets(originPos, primaryModel, maxRadius)
    local radius     = maxRadius or Config.Combat.HitRadius or 65
    local hitTargets = {}
    local seen       = {}

    local function tryAdd(model)
        if seen[model] or not isAlive(model) then return end
        local eHRP = model:FindFirstChild("HumanoidRootPart")
        if eHRP and (eHRP.Position - originPos).Magnitude <= radius then
            seen[model] = true
            table.insert(hitTargets, { model, eHRP })
        end
    end

    if primaryModel then
        tryAdd(primaryModel)
    end
    for model in pairs(Cache.Enemies) do
        tryAdd(model)
    end
    if #hitTargets == 0 then
        local folder = Workspace:FindFirstChild("Enemies")
        if folder then
            for _, child in ipairs(folder:GetChildren()) do
                if child:IsA("Model") then
                    tryAdd(child)
                end
            end
        end
    end

    return hitTargets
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
    local hoverDist = (hrp.Position - hoverPos).Magnitude

    if hoverDist > Config.Combat.AttackRange then
        Movement.flyTo(hoverPos)
        return true
    end

    -- Hover 12-16 studs directly above target mob and zero velocity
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
        local hitTargets = Combat.collectHitTargets(hrp.Position, model, Config.Combat.HitRadius)
        Adapter.sendAttack(mobHRP, hitTargets)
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
