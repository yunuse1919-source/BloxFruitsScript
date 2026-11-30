-- ============================================================
-- core/adapter.lua  –  Throttled CommF_ Wrapper & Helpers
-- ============================================================
-- ALL Blox Fruits remote calls go through this module.
-- Per-action rate limiting enforces minimum 0.45 s cooldown.
-- ============================================================

local Config  = require(script.Parent.config)
local adapter = {}

-- ── Service refs ─────────────────────────────────────────────
local RS        = game:GetService("RunService")
local Players   = game:GetService("Players")
local LP        = Players.LocalPlayer

-- ── Remote handle (lazy-resolved once) ──────────────────────
local _commF
local function getCommF()
    if _commF and _commF.Parent then return _commF end
    _commF = game:GetService("ReplicatedStorage"):WaitForChild("Remotes", 10)
              :WaitForChild("CommF_", 10)
    return _commF
end

-- ── Sea detection ────────────────────────────────────────────
local _currentSea = 0
local function detectSea()
    local id = game.PlaceId
    if id == Config.SeaIDs.Sea3 then _currentSea = 3
    elseif id == Config.SeaIDs.Sea2 then _currentSea = 2
    else _currentSea = 1 end
    return _currentSea
end
adapter.getSea = function() return _currentSea end

-- initialise immediately
detectSea()

-- ── Rate-limiter ─────────────────────────────────────────────
-- Bucket = string key → last call timestamp
local _buckets  = {}
local _globalTs = 0

local function canFire(bucket, cooldown)
    local now  = tick()
    local cd   = cooldown or Config.Adapter.GlobalCooldown
    if (now - _globalTs) < Config.Adapter.GlobalCooldown then return false end
    local last = _buckets[bucket] or 0
    if (now - last) < cd then return false end
    return true
end

local function markFired(bucket)
    local now       = tick()
    _buckets[bucket] = now
    _globalTs        = now
end

-- ── Core invoke wrapper ──────────────────────────────────────
-- Returns (result, err) or (nil, "throttled") if rate-limited
function adapter.invoke(bucket, cooldown, ...)
    if not canFire(bucket, cooldown) then
        return nil, "throttled"
    end
    local cf = getCommF()
    if not cf then return nil, "no_remote" end
    local ok, res = pcall(function(...)
        return cf:InvokeServer(...)
    end, ...)
    markFired(bucket)
    if ok then return res, nil else return nil, res end
end

-- ── Convenience wrappers ─────────────────────────────────────

-- Quest helpers
function adapter.acceptQuest(questId)
    return adapter.invoke("quest_accept", 1.5, "acceptQuest", questId)
end

function adapter.abandonQuest()
    return adapter.invoke("quest_abandon", 1.5, "abandonQuest")
end

-- Fruit store
function adapter.storeFruit()
    return adapter.invoke("store_fruit", 2.0, "storeFruit")
end

-- Auto-buy raid chip
function adapter.buyRaidChip(chipName)
    return adapter.invoke("buy_chip_"..chipName, 3.0, "BuyRaidChip", chipName)
end

-- Start raid / enter portal
function adapter.requestEntrance(pos)
    return adapter.invoke("portal", Config.Movement.PortalCooldown,
        "requestEntrance", pos)
end

-- Buso Haki
function adapter.enableBuso()
    return adapter.invoke("buso", 5.0, "Buso")
end

-- Fast Attack (called from combat.lua in tight loop — uses separate bucket)
function adapter.sendAttack(mobHRP)
    local cd = Config.Adapter.AttackCooldown
    if not canFire("atk", cd) then return nil, "throttled" end
    local cf = getCommF()
    if not cf then return nil, "no_remote" end
    -- Blox Fruits click-attack remote path
    local ok, res = pcall(function()
        cf:FireServer("Attack", mobHRP)
    end)
    markFired("atk")
    return ok, res
end

-- Equip weapon slot by type name ("Melee","Sword","BloxFruit")
function adapter.equipWeapon(slotType)
    return adapter.invoke("equip_"..slotType, 1.0, "EquipTool", slotType)
end

-- Sea-beast remote (summon / aggro)
function adapter.callSeaEvent(eventType)
    return adapter.invoke("sea_"..eventType, 3.0, eventType)
end

-- ── Portal helper (auto-decide fly vs portal) ────────────────
function adapter.travelTo(targetPos)
    local char = LP.Character
    if not char then return "no_char" end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return "no_hrp" end
    local dist = (hrp.Position - targetPos).Magnitude

    if dist > Config.Movement.PortalThreshold and _currentSea >= 2 then
        -- Try portal first; movement.lua will fly to finalise
        adapter.requestEntrance(targetPos)
        return "portal"
    end
    return "fly"
end

-- ── Fruit buy from shop ──────────────────────────────────────
function adapter.buyFruit(fruitName)
    return adapter.invoke("buy_fruit_"..fruitName, 3.0, "BuyFruit", fruitName)
end

return adapter
