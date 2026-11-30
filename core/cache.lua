-- ============================================================
-- core/cache.lua  –  Event-Driven Entity Cache
-- ============================================================
-- NEVER calls GetDescendants() in a loop.
-- Uses ChildAdded / ChildRemoved + CharacterAdded to build
-- live sets of:
--   • Enemies       (Workspace.Enemies children)
--   • SeaBeasts     (Workspace.SeaBeasts children, Sea2/3)
--   • DroppedFruits (Workspace.Fruits children)
--   • BerryBushes   (Workspace.BerryBushes children)
--   • CharParts     (all BaseParts in LocalPlayer.Character)
-- ============================================================

local Players    = game:GetService("Players")
local Workspace  = game:GetService("Workspace")
local LP         = Players.LocalPlayer

local Cache = {}
Cache._connections = {}   -- all RBXScriptConnections tracked for cleanup

-- ── Helper: track a connection ───────────────────────────────
local function track(conn)
    table.insert(Cache._connections, conn)
    return conn
end

-- ── Generic folder watcher ───────────────────────────────────
-- Returns a {entities} table that stays current via events.
local function watchFolder(folderName, filter)
    local set    = {}   -- [instance] = true
    local folder

    local function addChild(child)
        if filter and not filter(child) then return end
        set[child] = true
        track(child.AncestryChanged:Connect(function()
            if not child:IsDescendantOf(Workspace) then
                set[child] = nil
            end
        end))
    end

    local function tryBind(parent)
        folder = parent:FindFirstChild(folderName)
        if not folder then
            track(parent.ChildAdded:Connect(function(c)
                if c.Name == folderName then
                    folder = c
                    for _, v in ipairs(c:GetChildren()) do addChild(v) end
                    track(c.ChildAdded:Connect(addChild))
                    track(c.ChildRemoved:Connect(function(r) set[r] = nil end))
                end
            end))
            return
        end
        for _, v in ipairs(folder:GetChildren()) do addChild(v) end
        track(folder.ChildAdded:Connect(addChild))
        track(folder.ChildRemoved:Connect(function(r) set[r] = nil end))
    end

    tryBind(Workspace)
    return set
end

-- ── Enemies ──────────────────────────────────────────────────
-- Filter: must have Humanoid + HumanoidRootPart
local function isEnemy(v)
    return v:FindFirstChildOfClass("Humanoid") ~= nil
       and v:FindFirstChild("HumanoidRootPart") ~= nil
end

Cache.Enemies      = watchFolder("Enemies",    isEnemy)
Cache.SeaBeasts    = watchFolder("SeaBeasts",  isEnemy)
Cache.DroppedFruits= watchFolder("Fruits",     nil)
Cache.BerryBushes  = watchFolder("BerryBushes",nil)

-- ── Character Parts (cached once, refreshed on CharacterAdded) ─
Cache.CharParts = {}

local function cacheCharParts(char)
    table.wipe(Cache.CharParts)
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            Cache.CharParts[#Cache.CharParts + 1] = v
        end
    end
    -- also watch for new parts (e.g. accessories added late)
    track(char.DescendantAdded:Connect(function(v)
        if v:IsA("BasePart") then
            Cache.CharParts[#Cache.CharParts + 1] = v
        end
    end))
    track(char.DescendantRemoving:Connect(function(v)
        if v:IsA("BasePart") then
            for i, p in ipairs(Cache.CharParts) do
                if p == v then table.remove(Cache.CharParts, i) break end
            end
        end
    end))
end

if LP.Character then cacheCharParts(LP.Character) end
track(LP.CharacterAdded:Connect(cacheCharParts))

-- ── Closest helpers ──────────────────────────────────────────
-- Returns closest enemy model to a given position within maxDist
function Cache.closestEnemy(pos, maxDist)
    local best, bestDist = nil, maxDist or math.huge
    for model in pairs(Cache.Enemies) do
        local hrp = model:FindFirstChild("HumanoidRootPart")
        if hrp then
            local d = (hrp.Position - pos).Magnitude
            if d < bestDist then bestDist = d; best = model end
        end
    end
    return best, bestDist
end

function Cache.closestSeaBeast(pos, maxDist)
    local best, bestDist = nil, maxDist or math.huge
    for model in pairs(Cache.SeaBeasts) do
        local hrp = model:FindFirstChild("HumanoidRootPart")
        if hrp then
            local d = (hrp.Position - pos).Magnitude
            if d < bestDist then bestDist = d; best = model end
        end
    end
    return best, bestDist
end

-- Filter enemies by name substring (case-insensitive)
function Cache.enemiesByName(nameFilter)
    local results = {}
    local lf = nameFilter:lower()
    for model in pairs(Cache.Enemies) do
        if model.Name:lower():find(lf, 1, true) then
            results[#results+1] = model
        end
    end
    return results
end

-- ── Cleanup ──────────────────────────────────────────────────
function Cache.destroy()
    for _, c in ipairs(Cache._connections) do
        pcall(function() c:Disconnect() end)
    end
    table.wipe(Cache._connections)
    table.wipe(Cache.Enemies)
    table.wipe(Cache.SeaBeasts)
    table.wipe(Cache.DroppedFruits)
    table.wipe(Cache.BerryBushes)
    table.wipe(Cache.CharParts)
end

return Cache
