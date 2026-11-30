-- ============================================================
-- core/movement.lua  –  Single Heartbeat Flight + Noclip + Boat
-- ============================================================
-- One RunService.Heartbeat drives all locomotion.
-- Flight speed clamped 260-295 studs/sec; zero instant map TPs.
-- Zeroes AssemblyLinearVelocity & AssemblyAngularVelocity.
-- Noclip applied exclusively to cached Cache.CharParts.
-- ============================================================

local Config  = getgenv().BF_REQUIRE("core/config.lua")
local Cache   = getgenv().BF_REQUIRE("core/cache.lua")
local Adapter = getgenv().BF_REQUIRE("core/adapter.lua")

local RunService = game:GetService("RunService")
local Players    = game:GetService("Players")
local LP         = Players.LocalPlayer

local Movement      = {}
Movement._conn      = nil
Movement._dest      = nil
Movement._onArrival = nil
Movement._noclip    = Config.Movement.NoclipEnabled
Movement._flying    = false
Movement._boatSeat  = nil
Movement._boatDest  = nil

local ARRIVE_EPS = 4.0

local function applyNoclip()
    for _, part in ipairs(Cache.CharParts) do
        if part and part.Parent and part.CanCollide then
            part.CanCollide = false
        end
    end
end

local function onHeartbeat(dt)
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if Movement._noclip or Movement._flying then
        applyNoclip()
    end

    -- Boat steering helper (only when explicitly active)
    if Movement._boatSeat and Movement._boatSeat.Parent and Movement._boatDest then
        local seat = Movement._boatSeat
        local diff = Movement._boatDest - seat.Position
        local flat = Vector3.new(diff.X, 0, diff.Z)
        if flat.Magnitude > 15 then
            local dir = flat.Unit
            local spd = math.clamp(Config.Movement.FlightSpeed, 150, 260)
            seat.AssemblyLinearVelocity = dir * spd
            seat.CFrame = CFrame.new(seat.Position, seat.Position + dir)
        else
            seat.AssemblyLinearVelocity = Vector3.zero
            Movement._boatDest = nil
        end
        return
    end

    if not Movement._flying or not Movement._dest then return end

    local pos  = hrp.Position
    local dest = Movement._dest
    local diff = dest - pos
    local dist = diff.Magnitude

    if dist <= ARRIVE_EPS then
        Movement._flying = false
        Movement._dest   = nil
        hrp.AssemblyLinearVelocity  = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = CFrame.new(dest)
        if Movement._onArrival then
            local cb = Movement._onArrival
            Movement._onArrival = nil
            task.defer(cb)
        end
        return
    end

    local speed = math.clamp(
        Config.Movement.FlightSpeed,
        Config.Movement.FlightSpeedMin,
        Config.Movement.FlightSpeedMax
    )
    local step   = math.min(speed * dt, dist)
    local dir    = diff.Unit
    local newPos = pos + dir * step

    hrp.AssemblyLinearVelocity  = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(newPos, newPos + dir)
end

function Movement.start()
    if Movement._conn then return end
    Movement._conn = RunService.Heartbeat:Connect(onHeartbeat)
end

function Movement.stop()
    if Movement._conn then
        Movement._conn:Disconnect()
        Movement._conn = nil
    end
    Movement._flying    = false
    Movement._dest      = nil
    Movement._onArrival = nil
    Movement._boatSeat  = nil
    Movement._boatDest  = nil
end

function Movement.isFlying()
    return Movement._flying
end

function Movement.isAt(targetPos, tolerance)
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    return (hrp.Position - targetPos).Magnitude <= (tolerance or ARRIVE_EPS + 4)
end

function Movement.flyTo(targetPos, onArrival)
    local travelMode = "fly"
    if not Movement._flying or not Movement._dest or (Movement._dest - targetPos).Magnitude > 12 then
        travelMode = Adapter.travelTo(targetPos)
    end
    Movement._boatSeat  = nil
    Movement._boatDest  = nil
    Movement._dest      = targetPos
    Movement._flying    = true
    Movement._onArrival = onArrival
    Movement.start()
    return travelMode
end

function Movement.flyToCFrame(cf, onArrival)
    return Movement.flyTo(cf.Position, onArrival)
end

function Movement.flyToAsync(targetPos, timeoutSec)
    local done = false
    Movement.flyTo(targetPos, function()
        done = true
    end)
    local started = tick()
    local limit   = timeoutSec or 45
    while not done and Movement._flying and Movement._dest == targetPos do
        if (tick() - started) > limit then break end
        task.wait(0.05)
    end
end

function Movement.steerBoatTo(boatSeat, targetPos)
    if not boatSeat or not boatSeat:IsA("BasePart") then return end
    Movement._flying   = false
    Movement._dest     = nil
    Movement._boatSeat = boatSeat
    Movement._boatDest = targetPos
    Movement.start()
end

function Movement.setNoclip(state)
    Movement._noclip = state == true
    if not Movement._noclip then
        for _, part in ipairs(Cache.CharParts) do
            if part and part.Parent then
                part.CanCollide = true
            end
        end
    end
end

function Movement.cancel()
    Movement._flying    = false
    Movement._dest      = nil
    Movement._onArrival = nil
    Movement._boatSeat  = nil
    Movement._boatDest  = nil
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.AssemblyLinearVelocity  = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

function Movement.destroy()
    Movement.stop()
    Movement.setNoclip(false)
end

Movement.start()

return Movement
