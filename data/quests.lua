-- ============================================================
-- data/quests.lua  –  Complete Sea 1/2/3 Level → Quest Table
-- ============================================================
-- Fields per entry:
--   Level      : minimum player level to take this quest
--   QuestName  : in-game quest board name
--   QuestId    : CommF_ "acceptQuest" argument
--   MobName    : Workspace.Enemies model name pattern
--   QuestCFrame: CFrame of quest board NPC
--   MobCFrame  : CFrame of recommended farming spot
-- ============================================================

local Quests = {}

-- ── SEA 1 ─────────────────────────────────────────────────────
Quests.Sea1 = {
    -- Starter Island
    { Level=1,   QuestName="Bandit Quest",         QuestId="BanditQuest",        MobName="Bandit",            QuestCFrame=CFrame.new(979,124,1430),          MobCFrame=CFrame.new(979,124,1476)          },
    { Level=15,  QuestName="Warrior Quest",        QuestId="WarriorQuest",       MobName="Monkey",            QuestCFrame=CFrame.new(979,124,1430),          MobCFrame=CFrame.new(1179,124,1250)         },
    { Level=30,  QuestName="Monkeys",              QuestId="MonkeyQuest",        MobName="Monkey",            QuestCFrame=CFrame.new(1200,145,1200),         MobCFrame=CFrame.new(1264,124,1123)         },
    { Level=50,  QuestName="Gorilla King Quest",   QuestId="GorillaKingQuest",   MobName="Gorilla King",      QuestCFrame=CFrame.new(2050,124,1700),         MobCFrame=CFrame.new(2050,124,1800)         },
    { Level=75,  QuestName="Pirate Quest",         QuestId="PirateQuest",        MobName="Pirate",            QuestCFrame=CFrame.new(-975,124,1700),         MobCFrame=CFrame.new(-1066,124,1700)        },
    { Level=100, QuestName="Tough Pirate Quest",   QuestId="ToughPirateQuest",   MobName="Pirate",            QuestCFrame=CFrame.new(-975,124,1700),         MobCFrame=CFrame.new(-1066,124,1700)        },
    { Level=125, QuestName="Pistol Billies Quest", QuestId="PistolBilliesQuest", MobName="Pistol Billies",    QuestCFrame=CFrame.new(-3148,124,-817),        MobCFrame=CFrame.new(-3148,124,-717)        },
    { Level=150, QuestName="Prisoners Quest",      QuestId="PrisonersQuest",     MobName="Prisoner",          QuestCFrame=CFrame.new(2075,124,2975),         MobCFrame=CFrame.new(2075,124,3075)         },
    { Level=175, QuestName="Dangerous Prisoners",  QuestId="DangerousPrisonersQ",MobName="Dangerous Prisoner",QuestCFrame=CFrame.new(2075,124,2975),         MobCFrame=CFrame.new(2075,124,3175)         },
    { Level=200, QuestName="Cultists Quest",       QuestId="CultistsQuest",      MobName="Cultist",           QuestCFrame=CFrame.new(-5500,124,370),         MobCFrame=CFrame.new(-5500,124,470)         },
    { Level=225, QuestName="Dark Master Quest",    QuestId="DarkMasterQuest",    MobName="Dark Master",       QuestCFrame=CFrame.new(-5500,124,370),         MobCFrame=CFrame.new(-5500,124,520)         },
    { Level=250, QuestName="Toga Warrior Quest",   QuestId="TogaWarriorQuest",   MobName="Toga Warrior",      QuestCFrame=CFrame.new(-5100,145,-800),        MobCFrame=CFrame.new(-5100,145,-900)        },
    { Level=275, QuestName="Snow Bandits Quest",   QuestId="SnowBanditsQuest",   MobName="Snow Bandit",       QuestCFrame=CFrame.new(-1300,220,390),         MobCFrame=CFrame.new(-1200,220,390)         },
    { Level=300, QuestName="Yeti Quest",           QuestId="YetiQuest",          MobName="Yeti",              QuestCFrame=CFrame.new(-1300,220,390),         MobCFrame=CFrame.new(-1300,220,500)         },
    { Level=325, QuestName="Cocoa Warriors Quest", QuestId="CocoaWarriorsQuest", MobName="Cocoa Warrior",     QuestCFrame=CFrame.new(-5000,124,-1100),       MobCFrame=CFrame.new(-5000,124,-1000)       },
    { Level=350, QuestName="Chief Beasts Quest",   QuestId="ChiefBeastsQuest",   MobName="Chief Beasts",      QuestCFrame=CFrame.new(-5100,145,-800),        MobCFrame=CFrame.new(-5000,145,-900)        },
    { Level=375, QuestName="Fishman Quest",        QuestId="FishmanQuest",       MobName="Fishman",           QuestCFrame=CFrame.new(-3700,124,-3200),       MobCFrame=CFrame.new(-3800,124,-3200)       },
    { Level=400, QuestName="Fishman Warrior Quest",QuestId="FishmanWarriorQuest",MobName="Fishman Warrior",   QuestCFrame=CFrame.new(-3700,124,-3200),       MobCFrame=CFrame.new(-3700,124,-3300)       },
    { Level=425, QuestName="Fishman Lord Quest",   QuestId="FishmanLordQuest",   MobName="Fishman Lord",      QuestCFrame=CFrame.new(-3700,124,-3200),       MobCFrame=CFrame.new(-3700,124,-3100)       },
    { Level=450, QuestName="Zombie Quest",         QuestId="ZombieQuest",        MobName="Zombie",            QuestCFrame=CFrame.new(-3500,124,-2900),       MobCFrame=CFrame.new(-3400,124,-3000)       },
    { Level=475, QuestName="Vampire Quest",        QuestId="VampireQuest",       MobName="Vampire",           QuestCFrame=CFrame.new(-3500,124,-2900),       MobCFrame=CFrame.new(-3500,124,-2800)       },
    { Level=500, QuestName="Cyborg Quest",         QuestId="CyborgQuest",        MobName="Cyborg",            QuestCFrame=CFrame.new(5900,124,935),          MobCFrame=CFrame.new(5900,124,1035)         },
}

-- ── SEA 2 ─────────────────────────────────────────────────────
Quests.Sea2 = {
    { Level=700,  QuestName="Desert Bandits Quest",  QuestId="DesertBanditsQ",     MobName="Desert Bandit",      QuestCFrame=CFrame.new(-6210,124,2050),  MobCFrame=CFrame.new(-6300,124,2200)  },
    { Level=750,  QuestName="Snow Demons Quest",     QuestId="SnowDemonsQ",        MobName="Snow Demon",         QuestCFrame=CFrame.new(-3400,370,4800),  MobCFrame=CFrame.new(-3400,370,4950)  },
    { Level=800,  QuestName="Jungle Pirates Quest",  QuestId="JunglePiratesQ",     MobName="Jungle Pirate",      QuestCFrame=CFrame.new(-6900,124,2500),  MobCFrame=CFrame.new(-7000,124,2500)  },
    { Level=850,  QuestName="Gorilla King Quest S2", QuestId="GorillaKingS2Q",     MobName="Gorilla King",       QuestCFrame=CFrame.new(-6900,124,2500),  MobCFrame=CFrame.new(-6800,124,2500)  },
    { Level=900,  QuestName="Colosseum Fighters Q",  QuestId="ColosseumFightersQ", MobName="Colosseum Fighter",  QuestCFrame=CFrame.new(-3150,124,320),   MobCFrame=CFrame.new(-3150,124,420)   },
    { Level=950,  QuestName="Gladiator Quest",       QuestId="GladiatorQ",         MobName="Gladiator",          QuestCFrame=CFrame.new(-3150,124,320),   MobCFrame=CFrame.new(-3050,124,320)   },
    { Level=1000, QuestName="Militarist Quest",      QuestId="MilitaristQ",        MobName="Militarist",         QuestCFrame=CFrame.new(-6200,160,1600),  MobCFrame=CFrame.new(-6200,160,1700)  },
    { Level=1050, QuestName="Zombie Pirate Quest",   QuestId="ZombiePirateQ",      MobName="Zombie Pirate",      QuestCFrame=CFrame.new(-3500,124,-2900), MobCFrame=CFrame.new(-3600,124,-2900) },
    { Level=1100, QuestName="Ice Cream Staff Quest", QuestId="IceCreamStaffQ",     MobName="Ice Cream Staff",    QuestCFrame=CFrame.new(-3400,370,4800),  MobCFrame=CFrame.new(-3300,370,4800)  },
    { Level=1150, QuestName="Cocoa Soldier Quest",   QuestId="CocoaSoldierQ",      MobName="Cocoa Warrior",      QuestCFrame=CFrame.new(-5000,124,-1100), MobCFrame=CFrame.new(-4900,124,-1100) },
    { Level=1200, QuestName="Forest Pirate Quest",   QuestId="ForestPirateQ",      MobName="Forest Pirate",      QuestCFrame=CFrame.new(-7200,124,2600),  MobCFrame=CFrame.new(-7300,124,2600)  },
    { Level=1250, QuestName="Bush Pirate Quest",     QuestId="BushPirateQ",        MobName="Bush Pirate",        QuestCFrame=CFrame.new(-7200,124,2600),  MobCFrame=CFrame.new(-7100,124,2600)  },
    { Level=1300, QuestName="Magma Ninja Quest",     QuestId="MagmaNinjaQ",        MobName="Magma Ninja",        QuestCFrame=CFrame.new(900,114,4400),    MobCFrame=CFrame.new(1000,114,4400)   },
    { Level=1350, QuestName="Lava Pirate Quest",     QuestId="LavaPirateQ",        MobName="Lava Pirate",        QuestCFrame=CFrame.new(900,114,4400),    MobCFrame=CFrame.new(900,114,4500)    },
    { Level=1400, QuestName="Pilot Quest",           QuestId="PilotQ",             MobName="Pilot",              QuestCFrame=CFrame.new(2000,114,3700),   MobCFrame=CFrame.new(2000,114,3800)   },
    { Level=1450, QuestName="Engineer Quest",        QuestId="EngineerQ",          MobName="Engineer",           QuestCFrame=CFrame.new(2000,114,3700),   MobCFrame=CFrame.new(2100,114,3700)   },
    { Level=1500, QuestName="Thriller Bark Pirate Q",QuestId="ThrillerBarkPirateQ",MobName="Thriller Bark Pirate",QuestCFrame=CFrame.new(2000,114,3700), MobCFrame=CFrame.new(1900,114,3700)   },
}

-- ── SEA 3 ─────────────────────────────────────────────────────
Quests.Sea3 = {
    { Level=1500, QuestName="Pirate Millionaire Q",  QuestId="PirateMillionaireQ", MobName="Pirate Millionaire", QuestCFrame=CFrame.new(-3870,124,5870),   MobCFrame=CFrame.new(-3900,124,6000)  },
    { Level=1550, QuestName="Drug Bro Quest",         QuestId="DrugBroQ",           MobName="Drug Bro",           QuestCFrame=CFrame.new(-3870,124,5870),   MobCFrame=CFrame.new(-3800,124,5870)  },
    { Level=1575, QuestName="Peanut Scout Quest",     QuestId="PeanutScoutQ",       MobName="Peanut Scout",       QuestCFrame=CFrame.new(-6900,124,5500),   MobCFrame=CFrame.new(-6900,124,5600)  },
    { Level=1600, QuestName="Peanut President Q",     QuestId="PeanutPresidentQ",   MobName="Peanut President",   QuestCFrame=CFrame.new(-6900,124,5500),   MobCFrame=CFrame.new(-6800,124,5500)  },
    { Level=1625, QuestName="Ice Cream Commander Q",  QuestId="IceCreamCommanderQ", MobName="Ice Cream Commander",QuestCFrame=CFrame.new(-6700,370,4950),   MobCFrame=CFrame.new(-6700,370,5050)  },
    { Level=1650, QuestName="Cake Guard Quest",       QuestId="CakeGuardQ",         MobName="Cake Guard",         QuestCFrame=CFrame.new(-6700,370,4950),   MobCFrame=CFrame.new(-6600,370,4950)  },
    { Level=1700, QuestName="Baking Staff Quest",     QuestId="BakingStaffQ",       MobName="Baking Staff",       QuestCFrame=CFrame.new(-6700,370,4950),   MobCFrame=CFrame.new(-6700,370,4850)  },
    { Level=1750, QuestName="Chocolate Bar Battler Q",QuestId="ChocolateBarQ",      MobName="Chocolate Bar Battler",QuestCFrame=CFrame.new(-7200,370,5150), MobCFrame=CFrame.new(-7200,370,5250)  },
    { Level=1800, QuestName="Sweet Thief Quest",      QuestId="SweetThiefQ",        MobName="Sweet Thief",        QuestCFrame=CFrame.new(-7200,370,5150),   MobCFrame=CFrame.new(-7100,370,5150)  },
    { Level=1825, QuestName="Candy Feline Quest",     QuestId="CandyFelineQ",       MobName="Candy Feline",       QuestCFrame=CFrame.new(-7200,370,5150),   MobCFrame=CFrame.new(-7200,370,5050)  },
    { Level=1875, QuestName="Candy Vandal Quest",     QuestId="CandyVandalQ",       MobName="Candy Vandal",       QuestCFrame=CFrame.new(-7200,370,5150),   MobCFrame=CFrame.new(-7300,370,5150)  },
    { Level=1900, QuestName="Cursed Dual Katana Q",   QuestId="CDKDemonQ",          MobName="Cursed Skeleton",    QuestCFrame=CFrame.new(-3400,124,-2900),   MobCFrame=CFrame.new(-3400,124,-2800) },
    { Level=1950, QuestName="Forest Dragon Quest",    QuestId="ForestDragonQ",      MobName="Forest Dragon",      QuestCFrame=CFrame.new(-6000,124,5500),   MobCFrame=CFrame.new(-5900,124,5500)  },
    { Level=2000, QuestName="Leviathan Quest",        QuestId="LeviathanQ",         MobName="Leviathan",          QuestCFrame=CFrame.new(-5000,124,6000),   MobCFrame=CFrame.new(-5100,124,6000)  },
    { Level=2050, QuestName="Pirate of the Sea Q",    QuestId="PirateSeaQ",         MobName="Pirate of the Sea",  QuestCFrame=CFrame.new(-3870,124,5870),   MobCFrame=CFrame.new(-3870,124,5970)  },
    { Level=2100, QuestName="Sea Soldier Quest",      QuestId="SeaSoldierQ",        MobName="Sea Soldier",        QuestCFrame=CFrame.new(-3870,124,5870),   MobCFrame=CFrame.new(-3770,124,5870)  },
    { Level=2150, QuestName="Water Fighter Quest",    QuestId="WaterFighterQ",      MobName="Water Fighter",      QuestCFrame=CFrame.new(-3870,124,5870),   MobCFrame=CFrame.new(-3870,124,5770)  },
    { Level=2200, QuestName="Fishman Raider Quest",   QuestId="FishmanRaiderQ",     MobName="Fishman Raider",     QuestCFrame=CFrame.new(-3700,124,-3200),   MobCFrame=CFrame.new(-3700,124,-3100) },
    { Level=2250, QuestName="Fishman Captain Quest",  QuestId="FishmanCaptainQ",    MobName="Fishman Captain",    QuestCFrame=CFrame.new(-3700,124,-3200),   MobCFrame=CFrame.new(-3600,124,-3200) },
    { Level=2300, QuestName="Titan Quest",            QuestId="TitanQ",             MobName="Titan",              QuestCFrame=CFrame.new(-6900,124,5500),   MobCFrame=CFrame.new(-6900,124,5400)  },
    { Level=2350, QuestName="Beautiful Pirate Quest", QuestId="BeautifulPirateQ",   MobName="Beautiful Pirate",   QuestCFrame=CFrame.new(-3870,124,5870),   MobCFrame=CFrame.new(-4000,124,5870)  },
    { Level=2400, QuestName="Fang Quest",             QuestId="FangQ",              MobName="Fang",               QuestCFrame=CFrame.new(-6900,124,5500),   MobCFrame=CFrame.new(-7000,124,5500)  },
    { Level=2450, QuestName="Dark Master S3 Quest",   QuestId="DarkMasterS3Q",      MobName="Dark Master",        QuestCFrame=CFrame.new(-5500,124,370),    MobCFrame=CFrame.new(-5500,124,470)   },
    { Level=2500, QuestName="Snow Monster Quest",     QuestId="SnowMonsterQ",       MobName="Snow Monster",       QuestCFrame=CFrame.new(-3400,370,4800),   MobCFrame=CFrame.new(-3400,370,4700)  },
}

-- ── Utility: get quest for level in a given sea ───────────────
function Quests.getQuestForLevel(level, sea)
    local list = sea == 3 and Quests.Sea3
              or sea == 2 and Quests.Sea2
              or Quests.Sea1
    local best = nil
    for _, q in ipairs(list) do
        if q.Level <= level then best = q
        else break end
    end
    return best
end

return Quests
