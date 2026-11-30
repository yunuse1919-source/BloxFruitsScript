-- ============================================================
-- loader.lua  –  BloxFruits Script Entry Point
-- ============================================================
-- Usage in executor:
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/yunuse1919-source/BloxFruitSScript/main/loader.lua?t=" .. os.time()))()
--
-- Re-execute safe: getgenv().BF_CLEANUP() tears down every
-- connection, thread, cache, and UI instance before reloading.
-- ============================================================

local genv = getgenv()

if genv.BF_LOADING then
    warn("[BF] Already loading, please wait...")
    return
end
genv.BF_LOADING = true

-- Clean up any previous execution before resetting loader state
if type(genv.BF_CLEANUP) == "function" then
    pcall(genv.BF_CLEANUP)
end
genv.BF_LOADING = true

local RAW_BASE = "https://raw.githubusercontent.com/yunuse1919-source/BloxFruitSScript/main/"

genv.BF_MODULES     = {}
genv.BF_CONNECTIONS = {}
genv.BF_THREADS     = {}

-- ── Shared Executor Module Loader ────────────────────────────
genv.BF_REQUIRE = function(path)
    local modules = genv.BF_MODULES
    if modules[path] ~= nil then
        return modules[path]
    end

    local url = RAW_BASE .. path .. "?t=" .. tostring(os.time())
    local src = game:HttpGet(url, true)
    if type(src) ~= "string" or #src == 0 then
        error("[BF_REQUIRE] Empty HTTP response for: " .. tostring(path))
    end

    local chunk, compileErr = loadstring(src, "@" .. path)
    if not chunk then
        error("[BF_REQUIRE] Compile error in " .. tostring(path) .. ": " .. tostring(compileErr))
    end

    local mod = chunk()
    if type(mod) ~= "table" then
        error("[BF_REQUIRE] Module " .. tostring(path) .. " must return a table (got " .. type(mod) .. ")")
    end

    modules[path] = mod
    return mod
end

-- ── Global Cleanup Function ──────────────────────────────────
genv.BF_CLEANUP = function()
    local modules = genv.BF_MODULES or {}

    local function safeDestroy(path)
        local mod = modules[path]
        if type(mod) == "table" and type(mod.destroy) == "function" then
            pcall(mod.destroy)
        end
    end

    -- Tear down in reverse dependency order
    safeDestroy("ui/menu.lua")
    safeDestroy("core/scheduler.lua")
    safeDestroy("core/combat.lua")
    safeDestroy("core/movement.lua")
    safeDestroy("core/cache.lua")

    -- Disconnect all tracked RBXScriptConnections
    if type(genv.BF_CONNECTIONS) == "table" then
        for _, conn in ipairs(genv.BF_CONNECTIONS) do
            pcall(function()
                conn:Disconnect()
            end)
        end
        table.clear(genv.BF_CONNECTIONS)
    end

    -- Cancel all tracked spawned threads
    if type(genv.BF_THREADS) == "table" then
        for _, thread in ipairs(genv.BF_THREADS) do
            pcall(task.cancel, thread)
        end
        table.clear(genv.BF_THREADS)
    end

    -- Restore 3D rendering cleanly
    pcall(function()
        game:GetService("RunService"):Set3dRenderingEnabled(true)
    end)

    -- Extra GUI cleanup guard across all possible roots
    pcall(function()
        if type(gethui) == "function" then
            local ok, hui = pcall(gethui)
            if ok and hui then
                local g = hui:FindFirstChild("BF_Menu")
                if g then g:Destroy() end
            end
        end
    end)
    pcall(function()
        local cg = game:GetService("CoreGui")
        local g = cg:FindFirstChild("BF_Menu")
        if g then g:Destroy() end
    end)
    pcall(function()
        local lp = game:GetService("Players").LocalPlayer
        local pg = lp and lp:FindFirstChild("PlayerGui")
        local g = pg and pg:FindFirstChild("BF_Menu")
        if g then g:Destroy() end
    end)

    if type(genv.BF_MODULES) == "table" then
        table.clear(genv.BF_MODULES)
    end
    genv.BF_LOADED  = false
    genv.BF_LOADING = false
end

-- ── Anti-AFK (tracked so re-execute never stacks) ────────────
do
    local ok, idleConn = pcall(function()
        local VU = game:GetService("VirtualUser")
        local LP = game:GetService("Players").LocalPlayer
        return LP.Idled:Connect(function()
            pcall(function()
                VU:CaptureController()
                VU:ClickButton2(Vector2.new(0, 0))
            end)
        end)
    end)
    if ok and idleConn then
        table.insert(genv.BF_CONNECTIONS, idleConn)
    end
end

-- ── Boot Sequence ────────────────────────────────────────────
local bootOk, bootErr = pcall(function()
    -- Core modules (strict dependency order)
    genv.BF_REQUIRE("core/config.lua")
    genv.BF_REQUIRE("core/adapter.lua")
    genv.BF_REQUIRE("core/cache.lua")
    genv.BF_REQUIRE("core/movement.lua")
    genv.BF_REQUIRE("core/combat.lua")
    local Scheduler = genv.BF_REQUIRE("core/scheduler.lua")

    -- Data
    genv.BF_REQUIRE("data/quests.lua")

    -- Feature modules (self-register into Scheduler)
    genv.BF_REQUIRE("modules/world.lua")
    genv.BF_REQUIRE("modules/raid.lua")
    genv.BF_REQUIRE("modules/farm.lua")
    genv.BF_REQUIRE("modules/sea.lua")

    -- UI
    local Menu = genv.BF_REQUIRE("ui/menu.lua")

    Scheduler.start()
    Menu.build()
end)

-- Always reset BF_LOADING even if a module fails to load
pcall(function()
    genv.BF_LOADING = false
end)

if not bootOk then
    pcall(genv.BF_CLEANUP)
    pcall(function()
        genv.BF_LOADING = false
        genv.BF_LOADED  = false
    end)
    warn("[BF] Boot failed:", tostring(bootErr))
    return
end

genv.BF_LOADED = true
print("[BF] Loaded successfully. Press RightShift to toggle the menu.")
