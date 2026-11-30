-- ============================================================
-- core/adapter.lua  –  Throttled Remote Wrapper & Game Helpers
-- ============================================================
-- Isolates ALL Blox Fruits remote paths and enforces a minimum
-- 0.45s cooldown per CommF_ action bucket.
-- ============================================================

local Config = getgenv().BF_REQUIRE("core/config.lua")

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser       = game:GetService("VirtualUser")
local LP                = Players.LocalPlayer

local Adapter = {}

-- ── Sea Detection ────────────────────────────────────────────
local _currentSea = 1
do
    local id = game.PlaceId
    if id == Config.SeaIDs.Sea3 then
        _currentSea = 3
    elseif id == Config.SeaIDs.Sea2 then
        _currentSea = 2
    else
        _currentSea = 1
    end
end

function Adapter.getSea()
    return _currentSea
end

-- ── Portal Coordinates (Sea 2 & Sea 3) ───────────────────────
local PORTALS = {
    [2] = {
        Vector3.new(2284.91, 15.15, 905.48),    -- Swan's Room
        Vector3.new(-288.46, 306.13, 597.99),   -- Mansion
        Vector3.new(923.21, 126.97, 32852.83),  -- Cursed Ship Inside
        Vector3.new(-6508.55, 89.03, -132.83),  -- Cursed Ship Outside
    },
    [3] = {
        Vector3.new(-5075.50, 314.51, -3150.02), -- Castle on the Sea
        Vector3.new(-12471.16, 374.94, -7551.67),-- Floating Turtle Mansion
        Vector3.new(5745.32, 610.44, -276.60),   -- Hydra Island
        Vector3.new(5314.58, 25.41, -125.94),    -- Beautiful Pirate / Portal
        Vector3.new(-16813.44, 58.52, 304.87),   -- Tiki Outpost
    },
}

-- ── Weapon Classification Tables (Turkish/localized fallback) ─
local TOOLTIP_ALIASES = {
    ["melee"]      = { "melee", "yakın dövüş", "yakin dovus", "combat" },
    ["sword"]      = { "sword", "kılıç", "kilic" },
    ["blox fruit"] = { "blox fruit", "bloxfruit", "blox meyvesi", "fruit", "meyve" },
}

local KNOWN_MELEE = {
    "combat", "black leg", "electro", "fishman karate", "water kung fu",
    "dragon breath", "dragon talon", "superhuman", "death step",
    "electric claw", "sharkman karate", "godhuman", "sanguine art",
}

local KNOWN_SWORD = {
    "katana", "cutlass", "dual katana", "triple katana", "iron mace",
    "shark saw", "pipe", "wardens sword", "trident", "bisento", "pole",
    "saber", "rengoku", "shisui", "saddi", "wando", "true triple katana",
    "buddy sword", "canvander", "cavander", "dark blade", "midnight blade",
    "yama", "tushita", "cursed dual katana", "hallow scythe", "spikey trident",
    "twin hooks", "gravity cane", "dragon trident", "fox lamp", "shark anchor",
    "koko", "jitte", "soul cane",
}

local NON_COMBAT_TOOLS = {
    ["special microchip"] = true,
    ["fist of darkness"]  = true,
    ["god's chalice"]     = true,
    ["sweet chalice"]     = true,
    ["hellfire torch"]    = true,
    ["hallow essence"]    = true,
    ["fire essence"]      = true,
    ["relic"]             = true,
    ["torch"]             = true,
    ["cup"]               = true,
}

-- ── Lazy Remote Resolvers ────────────────────────────────────
local _commF
local function getCommF()
    if _commF and _commF.Parent then
        return _commF
    end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    if not remotes then
        remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
    end
    if not remotes then return nil end
    _commF = remotes:FindFirstChild("CommF_") or remotes:WaitForChild("CommF_", 5)
    return _commF
end

local _regAttack, _regHit
local function getNetRemotes()
    if _regAttack and _regAttack.Parent and _regHit and _regHit.Parent then
        return _regAttack, _regHit
    end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net     = modules and modules:FindFirstChild("Net")
    if net then
        _regAttack = net:FindFirstChild("RE/RegisterAttack")
        _regHit    = net:FindFirstChild("RE/RegisterHit")
    end
    return _regAttack, _regHit
end

-- ── Rate Limiter ─────────────────────────────────────────────
local _buckets = {}

local function canFire(bucket, cooldown)
    local now  = tick()
    local cd   = math.max(cooldown or Config.Adapter.GlobalCooldown, Config.Adapter.GlobalCooldown)
    local last = _buckets[bucket] or 0
    return (now - last) >= cd
end

local function markFired(bucket)
    _buckets[bucket] = tick()
end

local _lastAttack = 0
local function canAttack()
    return (tick() - _lastAttack) >= Config.Adapter.AttackCooldown
end

-- ── Core Throttled CommF_ Invoke ─────────────────────────────
function Adapter.invoke(bucket, cooldown, ...)
    if not canFire(bucket, cooldown) then
        return nil, "throttled"
    end
    local cf = getCommF()
    if not cf then
        return nil, "no_remote"
    end
    markFired(bucket)
    local args = { ... }
    local ok, res = pcall(function()
        return cf:InvokeServer(table.unpack(args))
    end)
    if ok then
        return res, nil
    end
    return nil, res
end

-- ── Sea Travel Helper ────────────────────────────────────────
function Adapter.travelSea(targetSea)
    local seaNum = tonumber(targetSea)
    if seaNum == 1 then
        return Adapter.invoke("travel_sea", 1.5, "TravelMain")
    elseif seaNum == 2 then
        return Adapter.invoke("travel_sea", 1.5, "TravelDressrosa")
    elseif seaNum == 3 then
        return Adapter.invoke("travel_sea", 1.5, "TravelZou")
    end
    return nil, "invalid_sea"
end

-- ── Quest Helpers ────────────────────────────────────────────
function Adapter.acceptQuest(questId, questIndex)
    return Adapter.invoke("quest_accept", 0.6, "StartQuest", questId, questIndex or 1)
end

function Adapter.abandonQuest()
    return Adapter.invoke("quest_abandon", 0.6, "AbandonQuest")
end

function Adapter.getEliteQuest()
    return Adapter.invoke("elite_quest", 2.0, "EliteHunter")
end

-- ── Fruit & Inventory Helpers ────────────────────────────────
function Adapter.getInventory()
    return Adapter.invoke("get_inventory", 1.5, "getInventory")
end

function Adapter.loadFruit(fruitName)
    return Adapter.invoke("load_fruit", 0.8, "LoadFruit", fruitName)
end

function Adapter.storeFruit(fruitName, toolInstance)
    if fruitName and toolInstance then
        return Adapter.invoke("store_fruit", 0.8, "StoreFruit", fruitName, toolInstance)
    end
    local char = LP.Character
    local bp   = LP:FindFirstChild("Backpack")
    for _, container in ipairs({ char, bp }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and (item.Name:find("Fruit") or item:FindFirstChild("Fruit")) then
                    local orig = item:GetAttribute("OriginalName") or item.Name
                    return Adapter.invoke("store_fruit", 0.8, "StoreFruit", orig, item)
                end
            end
        end
    end
    return nil, "no_fruit_tool"
end

function Adapter.buyFruit(fruitName)
    return Adapter.invoke("buy_fruit_" .. tostring(fruitName), 1.5, "PurchaseRawFruit", fruitName, false)
end

-- ── Raid Helpers ─────────────────────────────────────────────
function Adapter.buyRaidChip(raidName)
    return Adapter.invoke("buy_chip", 0.6, "RaidsNpc", "Select", raidName)
end

function Adapter.startRaid()
    return Adapter.invoke("start_raid", 1.0, "RaidsNpc", "Start")
end

-- ── Portal Helper ────────────────────────────────────────────
function Adapter.requestEntrance(portalPos)
    return Adapter.invoke("portal", Config.Movement.PortalCooldown, "requestEntrance", portalPos)
end

function Adapter.getBestPortal(originPos, targetPos)
    if _currentSea < 2 then return nil end
    local list = PORTALS[_currentSea]
    if not list then return nil end

    local directDist = (originPos - targetPos).Magnitude
    if directDist <= Config.Movement.PortalThreshold then
        return nil
    end

    local bestPortal, bestDist = nil, directDist - 350
    for _, portalPos in ipairs(list) do
        local distFromPortal = (portalPos - targetPos).Magnitude
        if distFromPortal < bestDist then
            bestDist   = distFromPortal
            bestPortal = portalPos
        end
    end
    return bestPortal
end

function Adapter.travelTo(targetPos)
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return "no_hrp" end

    local portal = Adapter.getBestPortal(hrp.Position, targetPos)
    if portal then
        local _, err = Adapter.requestEntrance(portal)
        if err == nil then
            return "portal"
        end
    end
    return "fly"
end

-- ── Combat Helpers ───────────────────────────────────────────
function Adapter.enableBuso()
    local char = LP.Character
    if not char then return false end
    if char:FindFirstChild("HasBuso") then
        return true
    end
    local _, err = Adapter.invoke("buso", 2.0, "Buso")
    return err == nil
end

local function matchesToolCategory(tool, wantKey)
    local tip  = tostring(tool.ToolTip or ""):lower()
    local name = tostring(tool.Name or ""):lower()

    if NON_COMBAT_TOOLS[name] then
        return false
    end

    -- 1) ToolTip match (English + Turkish aliases)
    local aliases = TOOLTIP_ALIASES[wantKey]
    if aliases then
        for _, alias in ipairs(aliases) do
            if tip:find(alias, 1, true) then
                return true
            end
        end
    end

    -- 2) Known tool name match (works regardless of client language)
    if wantKey == "melee" then
        for _, kw in ipairs(KNOWN_MELEE) do
            if name:find(kw, 1, true) then return true end
        end
    elseif wantKey == "sword" then
        for _, kw in ipairs(KNOWN_SWORD) do
            if name:find(kw, 1, true) then return true end
        end
    elseif wantKey == "blox fruit" then
        if tool:FindFirstChild("Fruit") or name:find("fruit", 1, true) then
            return true
        end
    end

    return false
end

local function isCombatFallbackTool(tool)
    if not tool:IsA("Tool") then return false end
    local name = tostring(tool.Name or ""):lower()
    if NON_COMBAT_TOOLS[name] then return false end
    -- Skip unstored raw dropped fruits unless explicitly requested
    if name:find("fruit", 1, true) and tool:FindFirstChild("Handle") and not tool:FindFirstChild("EatRemote") then
        return true
    end
    return not name:find("fruit", 1, true)
end

function Adapter.equipWeapon(weaponType)
    local char = LP.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end

    local wantKey = tostring(weaponType or "Melee"):lower()
    if wantKey == "bloxfruit" then wantKey = "blox fruit" end

    -- 1) Already equipped matching tool
    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Tool") and matchesToolCategory(item, wantKey) then
            return true
        end
    end

    local bp = LP:FindFirstChild("Backpack")
    if not bp then return false end

    -- 2) Exact category match in Backpack
    for _, item in ipairs(bp:GetChildren()) do
        if item:IsA("Tool") and matchesToolCategory(item, wantKey) then
            pcall(function()
                hum:EquipTool(item)
            end)
            return true
        end
    end

    -- 3) Fallback if ToolTip is localized and name is unfamiliar
    if char:FindFirstChildOfClass("Tool") then
        return true
    end
    for _, item in ipairs(bp:GetChildren()) do
        if isCombatFallbackTool(item) then
            pcall(function()
                hum:EquipTool(item)
            end)
            return true
        end
    end

    return false
end

function Adapter.sendAttack(primaryHRP, hitTargets)
    if not canAttack() then return false, "throttled" end
    _lastAttack = tick()

    local regAtk, regHit = getNetRemotes()
    if regAtk and regHit and primaryHRP and primaryHRP.Parent then
        local targets = (type(hitTargets) == "table" and #hitTargets > 0)
            and hitTargets
            or { { primaryHRP.Parent, primaryHRP } }

        local ok = pcall(function()
            regAtk:FireServer(0)
            regHit:FireServer(primaryHRP, targets)
        end)
        if ok then return true, nil end
    end

    -- Fallback: activate equipped tool directly or click VirtualUser
    local ok = pcall(function()
        local char = LP.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then
            tool:Activate()
        else
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0, 0))
        end
    end)
    return ok, nil
end

return Adapter
