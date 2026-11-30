-- ============================================================
-- core/scheduler.lua  –  Single Priority FSM Loop
-- ============================================================
-- ONE central scheduler owns ALL movement/targeting decisions.
-- Features register themselves; the loop picks the highest
-- active priority each tick and runs its step() function.
-- Features must NEVER start their own RunService loops.
-- ============================================================

local Config = require(script.Parent.config)

local Scheduler  = {}
Scheduler._tasks = {}  -- sorted array of {priority, name, step, enabled_fn}
Scheduler._thread = nil
Scheduler._running = false
Scheduler._currentName = nil

-- tick rate: 0.1 s is plenty (10 Hz); sub-tick work done in task.spawn
local TICK = 0.1

-- ── Register a feature step ──────────────────────────────────
-- priority: lower number = higher priority
-- name:     string key matching Config.Features key
-- step:     function() called each scheduler tick when active
-- enabledFn: optional function() -> bool override
function Scheduler.register(priority, name, step, enabledFn)
    -- Remove any existing entry for this name
    for i = #Scheduler._tasks, 1, -1 do
        if Scheduler._tasks[i].name == name then
            table.remove(Scheduler._tasks, i)
        end
    end
    table.insert(Scheduler._tasks, {
        priority  = priority,
        name      = name,
        step      = step,
        enabled   = enabledFn or function()
            return Config.Features[name] == true
        end,
    })
    -- Sort by priority ascending
    table.sort(Scheduler._tasks, function(a, b) return a.priority < b.priority end)
end

-- ── Background service (runs regardless of FSM priority) ─────
Scheduler._bgServices = {}

function Scheduler.registerBackground(name, step, enabledFn)
    Scheduler._bgServices[name] = {
        step    = step,
        enabled = enabledFn or function()
            return Config.Features[name] == true
        end,
    }
end

-- ── Main loop ────────────────────────────────────────────────
function Scheduler.start()
    if Scheduler._running then return end
    Scheduler._running = true

    Scheduler._thread = task.spawn(function()
        while Scheduler._running do
            -- Run background services first (non-blocking, spawned)
            for name, svc in pairs(Scheduler._bgServices) do
                if svc.enabled() then
                    task.spawn(svc.step)
                end
            end

            -- Pick highest-priority enabled FSM task
            local chosen = nil
            for _, t in ipairs(Scheduler._tasks) do
                if t.enabled() then
                    chosen = t
                    break
                end
            end

            if chosen then
                Scheduler._currentName = chosen.name
                -- Run step in a guarded spawn (errors don't kill loop)
                local ok, err = pcall(chosen.step)
                if not ok then
                    warn("[Scheduler] Error in", chosen.name, ":", err)
                end
            else
                Scheduler._currentName = nil
            end

            task.wait(TICK)
        end
    end)
end

-- ── Stop ─────────────────────────────────────────────────────
function Scheduler.stop()
    Scheduler._running = false
    if Scheduler._thread then
        task.cancel(Scheduler._thread)
        Scheduler._thread = nil
    end
    Scheduler._currentName = nil
end

-- ── Current active feature name (for UI display) ─────────────
function Scheduler.currentTask()
    return Scheduler._currentName
end

-- ── Cleanup ──────────────────────────────────────────────────
function Scheduler.destroy()
    Scheduler.stop()
    table.wipe(Scheduler._tasks)
    table.wipe(Scheduler._bgServices)
end

return Scheduler
