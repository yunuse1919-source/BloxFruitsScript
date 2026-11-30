-- ============================================================
-- core/cache.lua  –  Event-Driven Entity Cache
-- ============================================================
-- Zero GetDescendants() in loops.
-- Uses ChildAdded / ChildRemoved / CharacterAdded events for:
--   • Enemies       (Workspace.Enemies)
--   • SeaBeasts     (Workspace.SeaBeasts)
--   • Boats         (Workspace.Boats)
--   • DroppedFruits (Workspace.Fruits + Workspace direct drops)
--   • BerryBushes   (Workspace.BerryBushes + CollectionService tag)
--   • CharParts     (cached once on CharacterAdded)
-- ============================================================

local Players           = game:GetService("Players")
local Workspace         = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local LP                = Players.LocalPlayer

local Cache = {}
Cache._connections = {}

local function track(conn)
    table.insert(Cache._connections, conn)
    return conn
end

-- ── Generic Folder Watcher ───────────────────────────────────
local function watchFolder(folderName, filter)
    local set = {}

    local function addChild(child)
        if filter and not filter(child) then return end
        set[child] = true
        track(child.AncestryChanged:Connect(function()
            if not child:IsDescendantOf(Workspace) then
                set[child] = nil
            end
        end))
    end

    local function bindFolder(folder)
        for _, v in ipairs(folder:GetChildren()) do
            addChild(v)
        end
        track(folder.ChildAdded:Connect(addChild))
        track(folder.ChildRemoved:Connect(function(r)
            set[r] = nil
        end))
    end

    local folder = Workspace:FindFirstChild(folderName)
    if folder then
        bindFolder(folder)
    else
        track(Workspace.ChildAdded:Connect(function(c)
            if c.Name == folderName then
                bindFolder(c)
            end
        end))
    end

    return set
end

-- ── Entity Sets ──────────────────────────────────────────────
local function isModel(v)
    return v:IsA("Model")
end

Cache.Enemies   = watchFolder("Enemies",   isModel)
Cache.SeaBeasts = watchFolder("SeaBeasts", isModel)
Cache.Boats     = watchFolder("Boats",     isModel)

-- Dropped Fruits: watch Workspace.Fruits AND direct dropped fruit tools/models in Workspace
Cache.DroppedFruits = watchFolder("Fruits", nil)

local function isDroppedFruit(inst)
    if inst:IsA("Tool") and (inst.Name:find("Fruit") or inst:FindFirstChild("Fruit")) then
        return true
    end
    if inst:IsA("Model") and (inst.Name:find("Fruit") or inst:FindFirstChild("Fruit")) and inst:FindFirstChild("Handle") then
        return true
    end
    return false
end

for _, child in ipairs(Workspace:GetChildren()) do
    if isDroppedFruit(child) then
        Cache.DroppedFruits[child] = true
    end
end
track(Workspace.ChildAdded:Connect(function(child)
    if isDroppedFruit(child) then
        Cache.DroppedFruits[child] = true
    end
end))
track(Workspace.ChildRemoved:Connect(function(child)
    Cache.DroppedFruits[child] = nil
end))

-- Berry Bushes: folder watcher + CollectionService event fallback
Cache.BerryBushes = watchFolder("BerryBushes", nil)
pcall(function()
    for _, inst in ipairs(CollectionService:GetTagged("BerryBush")) do
        if inst:IsDescendantOf(Workspace) then
            Cache.BerryBushes[inst] = true
        end
    end
    track(CollectionService:GetInstanceAddedSignal("BerryBush"):Connect(function(inst)
        if inst:IsDescendantOf(Workspace) then
            Cache.BerryBushes[inst] = true
        end
    end))
    track(CollectionService:GetInstanceRemovedSignal("BerryBush"):Connect(function(inst)
        Cache.BerryBushes[inst] = nil
    end))
end)

-- ── Character BasePart Cache ─────────────────────────────────
Cache.CharParts = {}

local function cacheCharParts(char)
    table.clear(Cache.CharParts)
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            table.insert(Cache.CharParts, v)
        end
    end
    track(char.DescendantAdded:Connect(function(v)
        if v:IsA("BasePart") then
            table.insert(Cache.CharParts, v)
        end
    end))
    track(char.DescendantRemoving:Connect(function(v)
        if v:IsA("BasePart") then
            for i, p in ipairs(Cache.CharParts) do
                if p == v then
                    table.remove(Cache.CharParts, i)
                    break
                end
            end
        end
    end))
end

if LP.Character then
    cacheCharParts(LP.Character)
end
track(LP.CharacterAdded:Connect(cacheCharParts))

-- ── Query Helpers ────────────────────────────────────────────
local function isAliveEnemy(model)
    if not model or not model.Parent then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local hrp = model:FindFirstChild("HumanoidRootPart")
    return hum ~= nil and hum.Health > 0 and hrp ~= nil
end

function Cache.closestEnemy(pos, maxDist, nameFilter)
    local best, bestDist = nil, maxDist or math.huge
    local lf = nameFilter and nameFilter:lower() or nil
    for model in pairs(Cache.Enemies) do
        if isAliveEnemy(model) then
            if not lf or model.Name:lower():find(lf, 1, true) then
                local hrp = model:FindFirstChild("HumanoidRootPart")
                local d = (hrp.Position - pos).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = model
                end
            end
        end
    end
    return best, bestDist
end

function Cache.closestSeaBeast(pos, maxDist)
    local best, bestDist = nil, maxDist or math.huge
    for model in pairs(Cache.SeaBeasts) do
        if model and model.Parent then
            local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            local hum = model:FindFirstChildOfClass("Humanoid")
            if hrp and (not hum or hum.Health > 0) then
                local d = (hrp.Position - pos).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = model
                end
            end
        end
    end
    return best, bestDist
end

function Cache.closestBoat(pos, maxDist)
    local best, bestDist = nil, maxDist or math.huge
    for boat in pairs(Cache.Boats) do
        if boat and boat.Parent then
            local seat = boat:FindFirstChildOfClass("VehicleSeat") or boat.PrimaryPart
            if seat then
                local d = (seat.Position - pos).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = boat
                end
            end
        end
    end
    return best, bestDist
end

function Cache.enemiesByName(nameFilter)
    local results = {}
    local lf = (nameFilter and nameFilter ~= "") and nameFilter:lower() or nil
    for model in pairs(Cache.Enemies) do
        if isAliveEnemy(model) then
            if not lf or model.Name:lower():find(lf, 1, true) then
                table.insert(results, model)
            end
        end
    end
    return results
end

function Cache.getUniqueEnemyNames()
    local seen, names = {}, {}
    for model in pairs(Cache.Enemies) do
        if isAliveEnemy(model) and not seen[model.Name] then
            seen[model.Name] = true
            table.insert(names, model.Name)
        end
    end
    table.sort(names)
    return names
end

-- ── Cleanup ──────────────────────────────────────────────────
function Cache.destroy()
    for _, c in ipairs(Cache._connections) do
        pcall(function()
            c:Disconnect()
        end)
    end
    table.clear(Cache._connections)
    table.clear(Cache.Enemies)
    table.clear(Cache.SeaBeasts)
    table.clear(Cache.Boats)
    table.clear(Cache.DroppedFruits)
    table.clear(Cache.BerryBushes)
    table.clear(Cache.CharParts)
end

return Cache
