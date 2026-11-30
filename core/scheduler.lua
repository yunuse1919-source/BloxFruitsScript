-- ============================================================
-- core/scheduler.lua  –  Single Priority FSM Loop
-- ============================================================
-- ONE central scheduler drives ALL movement/targeting decisions
-- so features never fight over HumanoidRootPart.CFrame.
-- ============================================================

local Config   = getgenv().BF_REQUIRE("core/config.lua")
local Movement = getgenv().BF_REQUIRE("core/movement.lua")
local Combat   = getgenv().BF_REQUIRE("core/combat.lua")

local Scheduler       = {}
Scheduler._tasks      = {}
Scheduler._bgServices = {}
Scheduler._thread     = nil
Scheduler._running    = false
Scheduler._currentName = nil

local TICK = 0.1

function Scheduler.register(priority, name, step, canRunFn)
    for i = #Scheduler._tasks, 1, -1 do
        if Scheduler._tasks[i].name == name then
            table.remove(Scheduler._tasks, i)
        end
    end
    table.insert(Scheduler._tasks, {
        priority = priority,
        name     = name,
        step     = step,
        canRun   = canRunFn or function()
            return Config.Features[name] == true
        end,
    })
    table.sort(Scheduler._tasks, function(a, b)
        return a.priority < b.priority
    end)
end

function Scheduler.registerBackground(name, step, enabledFn)
    Scheduler._bgServices[name] = {
        step    = step,
        enabled = enabledFn or function()
            return Config.Features[name] == true
        end,
    }
end

function Scheduler.start()
    if Scheduler._running then return end
    Scheduler._running = true
    Scheduler._thread = task.spawn(function()
        while Scheduler._running do
            -- 1) Non-blocking background services
            for name, svc in pairs(Scheduler._bgServices) do
                if svc.enabled() then
                    local ok, err = pcall(svc.step)
                    if not ok then
                        warn("[Scheduler BG]", name, ":", err)
                    end
                end
            end

            -- 2) Pick highest-priority ready FSM task
            local chosen = nil
            for _, t in ipairs(Scheduler._tasks) do
                local ok, ready = pcall(t.canRun)
                if ok and ready then
                    chosen = t
                    break
                end
            end

            local chosenName = chosen and chosen.name or nil
            if chosenName ~= Scheduler._currentName then
                -- Clean preemption: stop previous combat & movement
                Combat.stop()
                Movement.cancel()
                Scheduler._currentName = chosenName
            end

            if chosen then
                local ok, err = pcall(chosen.step)
                if not ok then
                    warn("[Scheduler]", chosen.name, ":", err)
                end
            end

            task.wait(TICK)
        end
    end)
end

function Scheduler.stop()
    Scheduler._running = false
    if Scheduler._thread then
        pcall(task.cancel, Scheduler._thread)
        Scheduler._thread = nil
    end
    Scheduler._currentName = nil
end

function Scheduler.currentTask()
    return Scheduler._currentName
end

function Scheduler.destroy()
    Scheduler.stop()
    table.clear(Scheduler._tasks)
    table.clear(Scheduler._bgServices)
end

return Scheduler
