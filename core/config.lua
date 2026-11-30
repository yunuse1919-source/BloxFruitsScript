-- ============================================================
-- core/config.lua  –  BloxFruits Script · Settings & Toggles
-- ============================================================
-- All runtime state lives here so every module shares one table.
-- Do NOT require any Roblox service directly from this file.
-- ============================================================

local Config = {}

-- ── Feature Toggles ─────────────────────────────────────────
Config.Features = {
    FruitSniper     = false,  -- Background service: auto-notify/teleport to spawned fruits
    AutoGrabFruit   = false,  -- Priority 1: grab + optionally store fruits
    AutoRaid        = false,  -- Priority 2: auto clear raids Island 1-5
    AutoBuyChip     = false,  -- Companion to AutoRaid: buy chip before entering
    AutoEliteHunter = false,  -- Priority 3: hunt Elite bosses
    AutoSeaEvent    = false,  -- Priority 4: sea beast / ship events
    BerryFarm       = false,  -- Priority 5: auto collect berry bushes
    AutoMobBoss     = false,  -- Priority 6: mob/boss farming with live selectable target
    AutoLevelFarm   = false,  -- Priority 7: quest-based level farming
}

-- ── Movement ─────────────────────────────────────────────────
Config.Movement = {
    FlightSpeed      = 275,   -- studs/sec  (safe range 260-295)
    FlightSpeedMax   = 295,
    NoclipEnabled    = true,
    PortalThreshold  = 1500,  -- studs: use CommF_ portal if distance > this in Sea2/3
    PortalCooldown   = 6,     -- seconds between portal invokes
}

-- ── Combat ───────────────────────────────────────────────────
Config.Combat = {
    AttackMin        = 0.12,  -- seconds (jitter floor)
    AttackMax        = 0.16,  -- seconds (jitter ceil)
    WeaponType       = "Melee", -- "Melee" | "Sword" | "BloxFruit"
    AutoBuso         = true,
    BringMob         = true,
    BringMobRange    = 250,   -- studs
    AttackRange      = 20,    -- studs from HRP
}

-- ── Fruit Sniper / Grab ───────────────────────────────────────
Config.Fruit = {
    AutoStore        = true,
    SniperList       = {},    -- ["Leopard"] = true, etc.  populated by UI
    GrabAll          = false,
    GrabList         = {},
}

-- ── Berry Farm ───────────────────────────────────────────────
Config.Berry = {
    CollectRadius    = 40,
}

-- ── Raid ─────────────────────────────────────────────────────
Config.Raid = {
    SelectedRaid     = "Flame",  -- name used to find NPC / chip
    ChipCost         = 100,      -- beli; adapter checks inventory first
    AutoNextIsland   = true,
    -- Known raid entrance NPCs (CommF_ portal names fed by adapter)
    RaidNPCs = {
        ["Flame"]   = Vector3.new(914,  127, 1495),
        ["Ice"]     = Vector3.new(-1300, 127, 390),
        ["Sand"]    = Vector3.new(-5200, 125, -790),
        ["Dark"]    = Vector3.new(-5500, 125, 150),
        ["Light"]   = Vector3.new(-5050, 125, -1100),
        ["Rubber"]  = Vector3.new(2070,  114, 3620),
        ["Magma"]   = Vector3.new(950,   114, 4300),
        ["Quake"]   = Vector3.new(2850,  127, 2975),
        ["Buddha"]  = Vector3.new(100,   114, 5500),
        ["Rumble"]  = Vector3.new(-2000, 114, 4950),
        ["Phoenix"] = Vector3.new(-2850, 114, 4600),
        ["Blizzard"]= Vector3.new(-3800, 127, 4800),
        ["Gravity"] = Vector3.new(-3250, 114, 1120),
        ["Dough"]   = Vector3.new(-4850, 114, 3100),
        ["Shadow"]  = Vector3.new(-4500, 114, 1950),
        ["Venom"]   = Vector3.new(-5400, 114, 2800),
        ["Control"] = Vector3.new(-6250, 114, 1900),
        ["Dragon"]  = Vector3.new(-7100, 114, 1900),
        ["Spirit"]  = Vector3.new(-7900, 114, 1900),
        ["Leopard"] = Vector3.new(-8700, 114, 1900),
        ["Kitsune"] = Vector3.new(-9500, 114, 1900),
    },
}

-- ── Auto Level Farm ──────────────────────────────────────────
Config.Farm = {
    AutoQuest        = true,
    AbandonOnComplete= true,
    QuestWaitTimeout = 15,   -- seconds to wait after accepting quest
}

-- ── Elite Hunter ────────────────────────────────────────────
Config.Elite = {
    -- Elite bosses: name → CFrame; expanded in data/quests.lua
    Target = "Darkbeard",
    Targets = {
        ["Darkbeard"]   = CFrame.new(2200, 50, 3800),
        ["Rip_Indra"]   = CFrame.new(-3900, 50, 1600),
        ["Dragon Fang"] = CFrame.new(-6000, 50, 2500),
        ["Stone"]       = CFrame.new(-3200, 50, 300),
        ["Lord of Destruction"] = CFrame.new(-2000, 50, 400),
    },
}

-- ── Sea Event ────────────────────────────────────────────────
Config.Sea = {
    Target = "SeaBeast",   -- "SeaBeast"|"Shark"|"Piranha"|"Terrorshark"|"Ship"|"HauntedShip"
    AutoSwimOff = true,    -- disable swim while fighting sea targets
}

-- ── Mob/Boss Farm ────────────────────────────────────────────
Config.MobBoss = {
    Target = "Monkeys",   -- live-selectable from UI
    UseEliteHunterQuest = false,
}

-- ── Adapter / Remote Safety ──────────────────────────────────
Config.Adapter = {
    GlobalCooldown   = 0.45,  -- minimum seconds between any CommF_ call
    AttackCooldown   = 0.08,  -- separate fast-attack remote bucket
}

-- ── Anti-AFK ────────────────────────────────────────────────
Config.AntiAFK = {
    Enabled = true,
}

-- ── Sea Detection ────────────────────────────────────────────
Config.SeaIDs = {
    Sea1 = 2753915549,
    Sea2 = 4442272183,
    Sea3 = 7449423635,
}

return Config
