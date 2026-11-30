-- ============================================================
-- loader.lua  –  BloxFruits Script Entry Point
-- ============================================================
-- Usage in executor:
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/loader.lua"))()
--
-- Re-execute safe: BF_CLEANUP() disconnects all old state before
-- rebuilding so stacking/double-loop issues never occur.
-- ============================================================

-- ── Guard: prevent double-load race condition ─────────────────
if getgenv().BF_LOADING then
    warn("[BF] Already loading, please wait...")
    return
end
getgenv().BF_LOADING = true

-- ── Anti-AFK ─────────────────────────────────────────────────
-- Inject before anything else so we never get kicked during load.
do
    local VU  = game:GetService("VirtualUser")
    local LP  = game:GetService("Players").LocalPlayer
    LP.Idled:Connect(function()
        VU:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        task.wait(1)
        VU:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    end)
end

-- ── Cleanup previous session ─────────────────────────────────
if getgenv().BF_CLEANUP then
    pcall(getgenv().BF_CLEANUP)
end

-- ── GitHub raw base URL ───────────────────────────────────────
-- Set this to your own fork's raw URL if you self-host.
local RAW_BASE = "https://raw.githubusercontent.com/yunuse1919-source/BloxFruitsScript/main/"

-- ── Loader state (all tracked for cleanup) ───────────────────
local _loadedModules   = {}  -- name → module table
local _connections     = {}  -- RBXScriptConnections
local _threads         = {}  -- task threads

-- ── Require helper using loadstring (executor context) ────────
-- Falls back to in-place script children if running in Studio.
local function safeRequire(path)
    -- In an executor, game:HttpGet fetches raw source; we eval it.
    local src
    if game:GetService("RunService"):IsStudio() then
        -- Studio: attempt standard require via ModuleScript path
        -- (Paste modules into ReplicatedStorage for studio testing)
        warn("[BF] Studio mode: use ModuleScript hierarchy for", path)
        return nil
    end
    local ok, result = pcall(function()
        src = game:HttpGet(RAW_BASE .. path, true)
        return loadstring(src)()
    end)
    if not ok then
        warn("[BF] Failed to load module:", path, "\n", result)
        return nil
    end
    return result
end

-- ── Load order (dependencies first) ──────────────────────────
local function loadAll()
    -- Core
    _loadedModules.config    = safeRequire("core/config.lua")
    _loadedModules.adapter   = safeRequire("core/adapter.lua")
    _loadedModules.cache     = safeRequire("core/cache.lua")
    _loadedModules.movement  = safeRequire("core/movement.lua")
    _loadedModules.combat    = safeRequire("core/combat.lua")
    _loadedModules.scheduler = safeRequire("core/scheduler.lua")

    -- Data
    _loadedModules.quests    = safeRequire("data/quests.lua")

    -- Feature modules (they self-register into scheduler on load)
    _loadedModules.world     = safeRequire("modules/world.lua")
    _loadedModules.raid      = safeRequire("modules/raid.lua")
    _loadedModules.farm      = safeRequire("modules/farm.lua")
    _loadedModules.sea       = safeRequire("modules/sea.lua")

    -- UI (built last)
    _loadedModules.menu      = safeRequire("ui/menu.lua")
end

-- ── BF_CLEANUP ───────────────────────────────────────────────
getgenv().BF_CLEANUP = function()
    -- Stop scheduler loop
    local sched = _loadedModules.scheduler
    if sched and sched.destroy then pcall(sched.destroy) end

    -- Stop movement/combat
    local mov = _loadedModules.movement
    if mov and mov.destroy then pcall(mov.destroy) end
    local cbt = _loadedModules.combat
    if cbt and cbt.destroy then pcall(cbt.destroy) end

    -- Clear entity caches
    local cache = _loadedModules.cache
    if cache and cache.destroy then pcall(cache.destroy) end

    -- Destroy UI
    local menu = _loadedModules.menu
    if menu and menu.destroy then pcall(menu.destroy) end

    -- Disconnect all tracked connections
    for _, c in ipairs(_connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(_connections)

    -- Cancel all spawned threads
    for _, t in ipairs(_threads) do
        pcall(task.cancel, t)
    end
    table.clear(_threads)

    -- Restore 3D rendering (if disabled by any module)
    pcall(function()
        if settings and settings().Rendering then
            settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
        end
    end)

    table.clear(_loadedModules)
    getgenv().BF_LOADED  = false
    getgenv().BF_LOADING = false
    print("[BF] Cleaned up successfully.")
end

-- ── 3D Rendering guard ───────────────────────────────────────
-- Modules may lower QualityLevel during farming;
-- always restore on cleanup (handled above).

-- ── Boot ─────────────────────────────────────────────────────
local ok, err = pcall(loadAll)
if not ok then
    warn("[BF] Load error:", err)
    getgenv().BF_LOADING = false
    return
end

-- Start scheduler
local sched = _loadedModules.scheduler
if sched then sched.start() end

-- Build UI
local menu = _loadedModules.menu
if menu and menu.build then
    local gui = menu.build()
    print("[BF] UI built:", gui and gui.Name or "nil")
end

getgenv().BF_LOADED  = true
getgenv().BF_LOADING = false

print([[
╔══════════════════════════════════════════╗
║   BloxFruits Script  •  Loaded ✓         ║
║   Press RightShift to toggle the menu    ║
║   getgenv().BF_CLEANUP() to reset        ║
╚══════════════════════════════════════════╝
]])
