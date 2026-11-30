-- ============================================================
-- core/movement.lua  –  Single Heartbeat Flight + Noclip
-- ============================================================
-- ONE RunService.Heartbeat drives all locomotion.
-- Speed capped to 260-295 studs/sec (configurable in config).
-- Zero AssemblyLinearVelocity / AngularVelocity during flight.
-- Noclip applied only to cached CharParts (never re-scanned).
-- ============================================================

local RS      = game:GetService("RunService")
local Players = game:GetService("Players")
local LP      = Players.LocalPlayer
local Config  = require(script.Parent.config)
local Cache   = require(script.Parent.cache)
local Adapter = require(script.Parent.adapter)

local Movement   = {}
Movement._conn   = nil   -- Heartbeat connection (single)
Movement._active = false
Movement._dest   = nil   -- Vector3 current destination
Movement._onArrival = nil -- callback()
Movement._noclip = false
Movement._flying = false

-- arrival threshold (studs)
local ARRIVE_EPS = 3.5

-- ── Noclip tick ─────────────────────────────────────────────
local function applyNoclip()
    for _, part in ipairs(Cache.CharParts) do
        if part and part.Parent then
            part.CanCollide = false
        end
    end
end

-- ── Heartbeat driver ─────────────────────────────────────────
local function onHeartbeat(dt)
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    -- Noclip
    if Movement._noclip then applyNoclip() end

    -- Flight
    if not Movement._flying or not Movement._dest then return end

    local pos  = hrp.Position
    local dest = Movement._dest
    local diff = dest - pos
    local dist = diff.Magnitude

    if dist <= ARRIVE_EPS then
        -- arrived
        Movement._flying = false
        Movement._dest   = nil
        hrp.AssemblyLinearVelocity  = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        if Movement._onArrival then
            local cb = Movement._onArrival
            Movement._onArrival = nil
            task.defer(cb)
        end
        return
    end

    local speed = math.clamp(
        Config.Movement.FlightSpeed,
        260,
        Config.Movement.FlightSpeedMax
    )
    -- linear step, capped by dt so we never overshoot
    local step     = math.min(speed * dt, dist)
    local dir      = diff.Unit
    local newPos   = pos + dir * step

    -- Zero out physics to prevent rubberband
    hrp.AssemblyLinearVelocity  = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(newPos, newPos + dir)
end

-- ── Start / Stop ──────────────────────────────────────────────
function Movement.start()
    if Movement._conn then return end
    Movement._conn = RS.Heartbeat:Connect(onHeartbeat)
end

function Movement.stop()
    if Movement._conn then
        Movement._conn:Disconnect()
        Movement._conn = nil
    end
    Movement._flying = false
    Movement._dest   = nil
end

-- ── Public API ───────────────────────────────────────────────

-- Fly to a Vector3; optional callback when arrived.
-- Automatically uses portal for long distances in Sea2/3.
function Movement.flyTo(targetPos, onArrival)
    local travelMode = Adapter.travelTo(targetPos)

    Movement._dest      = targetPos
    Movement._flying    = true
    Movement._onArrival = onArrival
    -- Ensure heartbeat is running
    Movement.start()

    return travelMode
end

-- Fly to a CFrame (uses .Position)
function Movement.flyToCFrame(cf, onArrival)
    return Movement.flyTo(cf.Position, onArrival)
end

-- Synchronous wait until arrived (yields task)
function Movement.flyToAsync(targetPos)
    local done = false
    Movement.flyTo(targetPos, function() done = true end)
    while not done do task.wait(0.05) end
end

-- Instant set (only used in very short hops <15 studs)
function Movement.nudge(pos)
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if (hrp.Position - pos).Magnitude <= 15 then
        hrp.CFrame = CFrame.new(pos)
    end
end

-- Enable / disable noclip
function Movement.setNoclip(state)
    Movement._noclip = state
    if not state then
        -- restore collision
        for _, part in ipairs(Cache.CharParts) do
            if part and part.Parent then
                part.CanCollide = true
            end
        end
    end
end

-- Cancel any in-progress movement
function Movement.cancel()
    Movement._flying    = false
    Movement._dest      = nil
    Movement._onArrival = nil
    local char = LP.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.AssemblyLinearVelocity  = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end
end

-- ── Cleanup ──────────────────────────────────────────────────
function Movement.destroy()
    Movement.stop()
    Movement.setNoclip(false)
end

-- Auto-start on load
Movement.start()
if Config.Movement.NoclipEnabled then Movement.setNoclip(true) end

return Movement
