-- ============================================================
-- core/config.lua  –  BloxFruits Script · Settings & Toggles
-- ============================================================
-- Pure configuration table. Zero Roblox service calls on load.
-- ============================================================

local Config = {}

-- ── Feature Toggles (strictly the 9 requested features) ──────
Config.Features = {
    FruitSniper     = false,  -- Background service (non-blocking)
    AutoGrabFruit   = false,  -- Priority 1
    AutoRaid        = false,  -- Priority 2
    AutoBuyChip     = false,  -- Companion / standalone Raid Chip buyer
    AutoEliteHunter = false,  -- Priority 3
    AutoSeaEvent    = false,  -- Priority 4
    BerryFarm       = false,  -- Priority 5
    AutoMobBoss     = false,  -- Priority 6
    AutoLevelFarm   = false,  -- Priority 7
}

-- ── Movement ─────────────────────────────────────────────────
Config.Movement = {
    FlightSpeed     = 275,    -- studs/sec (clamped 260-295)
    FlightSpeedMin  = 260,
    FlightSpeedMax  = 295,
    NoclipEnabled   = true,
    PortalThreshold = 1500,   -- studs
    PortalCooldown  = 6,      -- seconds
}

-- ── Combat ───────────────────────────────────────────────────
Config.Combat = {
    AttackMin     = 0.12,     -- seconds (jitter floor)
    AttackMax     = 0.16,     -- seconds (jitter ceil)
    WeaponType    = "Melee",  -- "Melee" | "Sword" | "Blox Fruit"
    AutoBuso      = true,
    BringMob      = true,
    BringMobRange = 250,      -- studs
    HitRadius     = 65,       -- studs for RE/RegisterHit multi-target capture
    AttackRange   = 18,       -- studs
    AttackOffset  = Vector3.new(0, 14, 0), -- 12-16 studs directly above target
}

-- ── Fruit Sniper / Auto Grab ─────────────────────────────────
Config.Fruit = {
    AutoStore  = true,
    GrabAll    = true,
    SniperList = {
        ["Kitsune"]  = true,
        ["Dragon"]   = true,
        ["Leopard"]  = true,
        ["Dough"]    = true,
        ["Venom"]    = true,
        ["Spirit"]   = true,
        ["Control"]  = true,
        ["T-Rex"]    = true,
        ["Mammoth"]  = true,
    },
    GrabList   = {},
}

-- ── Berry Farm ───────────────────────────────────────────────
Config.Berry = {
    CollectRadius = 40,
    RespawnWait   = 62,
}

-- ── Raid ─────────────────────────────────────────────────────
Config.Raid = {
    SelectedRaid      = "Flame",
    AutoNextIsland    = true,
    TradeFruitForChip = false, -- if Beli chip purchase is on cooldown, trade cheap inventory fruit
    List = {
        "Flame", "Ice", "Quake", "Light", "Dark",
        "Spider", "Rumble", "Magma", "Buddha", "Sand",
        "Phoenix", "Dough",
    },
    CheapFruits = {
        "Rocket-Rocket", "Spin-Spin", "Chop-Chop", "Spring-Spring",
        "Bomb-Bomb", "Smoke-Smoke", "Spike-Spike", "Flame-Flame",
        "Falcon-Falcon", "Ice-Ice", "Sand-Sand", "Dark-Dark",
        "Diamond-Diamond", "Light-Light", "Rubber-Rubber", "Barrier-Barrier",
        "Ghost-Ghost", "Magma-Magma", "Quake-Quake",
    },
    -- Sea 2 Hot & Cold / Sea 3 Castle on the Sea Raid Lab centers
    LabEntrance = {
        Sea2 = Vector3.new(-6438.7, 250.6, -4501.5),
        Sea3 = Vector3.new(-5057.1, 314.5, -2823.4),
    },
}

-- ── Auto Level Farm ──────────────────────────────────────────
Config.Farm = {
    AutoQuest         = true,
    AbandonOnComplete = false,
    QuestWaitTimeout  = 120,
}

-- ── Elite Hunter ─────────────────────────────────────────────
Config.Elite = {
    Target      = "Any (Auto)",
    EliteNames  = { "Diablo", "Deandre", "Urban" },
    Options     = { "Any (Auto)", "Diablo", "Deandre", "Urban" },
    NpcCFrame   = CFrame.new(-5418.9, 313.7, -2824.9),
}

-- ── Sea Event ────────────────────────────────────────────────
Config.Sea = {
    Target      = "SeaBeast",
    Targets     = { "SeaBeast", "Shark", "Piranha", "Terrorshark", "Ship", "HauntedShip" },
    AutoSwimOff = true,
    HoverHeight = 28,
}

-- ── Mob/Boss Farm ────────────────────────────────────────────
Config.MobBoss = {
    Target = "Bandit",
}

-- ── Adapter / Remote Safety ──────────────────────────────────
Config.Adapter = {
    GlobalCooldown = 0.45,  -- minimum seconds between CommF_ calls
    AttackCooldown = 0.08,  -- fast attack bucket floor
}

-- ── Sea Place IDs ────────────────────────────────────────────
Config.SeaIDs = {
    Sea1 = 2753915549,
    Sea2 = 4442272183,
    Sea3 = 7449423635,
}

return Config
