-- ============================================================
-- data/quests.lua  –  Complete Sea 1/2/3 Level -> Quest Table
-- ============================================================
-- Fields per entry:
--   Level      : minimum player level for this quest
--   QuestName  : readable quest name
--   QuestId    : CommF_ "StartQuest" quest identifier
--   QuestIndex : CommF_ "StartQuest" quest sub-index (1, 2, or 3)
--   MobName    : Workspace.Enemies mob name pattern
--   QuestCFrame: CFrame of the quest giver NPC
--   MobCFrame  : CFrame of the mob spawn center
-- ============================================================

local Quests = {}

-- ── SEA 1 (Levels 1 - 699) ──────────────────────────────────
Quests.Sea1 = {
    { Level=1,   QuestName="Bandits",              QuestId="BanditQuest1",     QuestIndex=1, MobName="Bandit",              QuestCFrame=CFrame.new(1059, 17, 1545),    MobCFrame=CFrame.new(1145, 17, 1634)    },
    { Level=10,  QuestName="Monkeys",              QuestId="JungleQuest",      QuestIndex=1, MobName="Monkey",              QuestCFrame=CFrame.new(-1598, 37, 153),    MobCFrame=CFrame.new(-1448, 67, 11)     },
    { Level=15,  QuestName="Gorillas",             QuestId="JungleQuest",      QuestIndex=2, MobName="Gorilla",             QuestCFrame=CFrame.new(-1598, 37, 153),    MobCFrame=CFrame.new(-1142, 40, -515)   },
    { Level=30,  QuestName="Pirates",              QuestId="BuggyQuest1",      QuestIndex=1, MobName="Pirate",              QuestCFrame=CFrame.new(-1141, 5, 3831),    MobCFrame=CFrame.new(-1103, 13, 3896)   },
    { Level=40,  QuestName="Brutes",               QuestId="BuggyQuest1",      QuestIndex=2, MobName="Brute",               QuestCFrame=CFrame.new(-1141, 5, 3831),    MobCFrame=CFrame.new(-1140, 14, 4322)   },
    { Level=60,  QuestName="Desert Bandits",       QuestId="DesertQuest",      QuestIndex=1, MobName="Desert Bandit",       QuestCFrame=CFrame.new(894, 7, 4390),      MobCFrame=CFrame.new(924, 7, 4481)      },
    { Level=75,  QuestName="Desert Officers",      QuestId="DesertQuest",      QuestIndex=2, MobName="Desert Officer",      QuestCFrame=CFrame.new(894, 7, 4390),      MobCFrame=CFrame.new(1608, 9, 4371)     },
    { Level=90,  QuestName="Snow Bandits",         QuestId="SnowQuest",        QuestIndex=1, MobName="Snow Bandit",         QuestCFrame=CFrame.new(1389, 88, -1298),   MobCFrame=CFrame.new(1354, 87, -1393)   },
    { Level=100, QuestName="Snowmen",              QuestId="SnowQuest",        QuestIndex=2, MobName="Snowman",             QuestCFrame=CFrame.new(1389, 88, -1298),   MobCFrame=CFrame.new(1201, 144, -1550)  },
    { Level=120, QuestName="Chief Petty Officers", QuestId="MarineQuest2",     QuestIndex=1, MobName="Chief Petty Officer", QuestCFrame=CFrame.new(-5039, 29, 4324),   MobCFrame=CFrame.new(-4881, 22, 4273)   },
    { Level=150, QuestName="Sky Bandits",          QuestId="SkyQuest",         QuestIndex=1, MobName="Sky Bandit",          QuestCFrame=CFrame.new(-4839, 717, -2619), MobCFrame=CFrame.new(-4953, 295, -2899) },
    { Level=175, QuestName="Dark Masters",         QuestId="SkyQuest",         QuestIndex=2, MobName="Dark Master",         QuestCFrame=CFrame.new(-4839, 717, -2619), MobCFrame=CFrame.new(-5259, 391, -2229) },
    { Level=190, QuestName="Prisoners",            QuestId="PrisonerQuest",    QuestIndex=1, MobName="Prisoner",            QuestCFrame=CFrame.new(5308, 2, 475),      MobCFrame=CFrame.new(5098, 2, 474)      },
    { Level=210, QuestName="Dangerous Prisoners",  QuestId="PrisonerQuest",    QuestIndex=2, MobName="Dangerous Prisoner",  QuestCFrame=CFrame.new(5308, 2, 475),      MobCFrame=CFrame.new(5654, 15, 866)     },
    { Level=250, QuestName="Toga Warriors",        QuestId="ColosseumQuest",   QuestIndex=1, MobName="Toga Warrior",        QuestCFrame=CFrame.new(-1580, 7, -2986),   MobCFrame=CFrame.new(-1820, 51, -2740)  },
    { Level=275, QuestName="Gladiators",           QuestId="ColosseumQuest",   QuestIndex=2, MobName="Gladiator",           QuestCFrame=CFrame.new(-1580, 7, -2986),   MobCFrame=CFrame.new(-1292, 56, -3339)  },
    { Level=300, QuestName="Military Soldiers",    QuestId="MagmaQuest",       QuestIndex=1, MobName="Military Soldier",    QuestCFrame=CFrame.new(-5313, 12, 8515),   MobCFrame=CFrame.new(-5411, 11, 8454)   },
    { Level=325, QuestName="Military Spies",       QuestId="MagmaQuest",       QuestIndex=2, MobName="Military Spy",        QuestCFrame=CFrame.new(-5313, 12, 8515),   MobCFrame=CFrame.new(-5802, 86, 8828)   },
    { Level=375, QuestName="Fishman Warriors",     QuestId="FishmanQuest",     QuestIndex=1, MobName="Fishman Warrior",     QuestCFrame=CFrame.new(61122, 18, 1569),   MobCFrame=CFrame.new(60878, 18, 1543)   },
    { Level=400, QuestName="Fishman Commandos",    QuestId="FishmanQuest",     QuestIndex=2, MobName="Fishman Commando",    QuestCFrame=CFrame.new(61122, 18, 1569),   MobCFrame=CFrame.new(61922, 18, 1493)   },
    { Level=450, QuestName="God's Guards",         QuestId="SkyExp1Quest",     QuestIndex=1, MobName="God's Guard",         QuestCFrame=CFrame.new(-4721, 845, -1953), MobCFrame=CFrame.new(-4710, 845, -1927) },
    { Level=475, QuestName="Shandas",              QuestId="SkyExp1Quest",     QuestIndex=2, MobName="Shanda",              QuestCFrame=CFrame.new(-7859, 5545, -381), MobCFrame=CFrame.new(-7678, 5566, -497) },
    { Level=525, QuestName="Royal Squad",          QuestId="SkyExp2Quest",     QuestIndex=1, MobName="Royal Squad",         QuestCFrame=CFrame.new(-7906, 5635, -1411),MobCFrame=CFrame.new(-7624, 5637, -1465)},
    { Level=550, QuestName="Royal Soldiers",       QuestId="SkyExp2Quest",     QuestIndex=2, MobName="Royal Soldier",       QuestCFrame=CFrame.new(-7906, 5635, -1411),MobCFrame=CFrame.new(-7836, 5645, -1790)},
    { Level=625, QuestName="Galley Pirates",       QuestId="FountainQuest",    QuestIndex=1, MobName="Galley Pirate",       QuestCFrame=CFrame.new(5259, 39, 4050),    MobCFrame=CFrame.new(5551, 78, 3930)    },
    { Level=650, QuestName="Galley Captains",      QuestId="FountainQuest",    QuestIndex=2, MobName="Galley Captain",      QuestCFrame=CFrame.new(5259, 39, 4050),    MobCFrame=CFrame.new(5441, 42, 4950)    },
}

-- ── SEA 2 (Levels 700 - 1499) ────────────────────────────────
Quests.Sea2 = {
    { Level=700,  QuestName="Raiders",             QuestId="Area1Quest",       QuestIndex=1, MobName="Raider",              QuestCFrame=CFrame.new(-429, 73, 1836),    MobCFrame=CFrame.new(-728, 52, 2345)    },
    { Level=725,  QuestName="Mercenaries",         QuestId="Area1Quest",       QuestIndex=2, MobName="Mercenary",           QuestCFrame=CFrame.new(-429, 73, 1836),    MobCFrame=CFrame.new(-1004, 80, 1496)   },
    { Level=775,  QuestName="Swan Pirates",        QuestId="Area2Quest",       QuestIndex=1, MobName="Swan Pirate",         QuestCFrame=CFrame.new(638, 73, 918),      MobCFrame=CFrame.new(1068, 137, 1322)   },
    { Level=800,  QuestName="Factory Staff",       QuestId="Area2Quest",       QuestIndex=2, MobName="Factory Staff",       QuestCFrame=CFrame.new(638, 73, 918),      MobCFrame=CFrame.new(73, 81, -27)       },
    { Level=875,  QuestName="Marine Lieutenants",  QuestId="MarineQuest3",     QuestIndex=1, MobName="Marine Lieutenant",   QuestCFrame=CFrame.new(-2440, 73, -3216),  MobCFrame=CFrame.new(-2821, 75, -3070)  },
    { Level=900,  QuestName="Marine Captains",     QuestId="MarineQuest3",     QuestIndex=2, MobName="Marine Captain",      QuestCFrame=CFrame.new(-2440, 73, -3216),  MobCFrame=CFrame.new(-1861, 80, -3254)  },
    { Level=950,  QuestName="Zombies",             QuestId="ZombieQuest",      QuestIndex=1, MobName="Zombie",              QuestCFrame=CFrame.new(-5497, 48, -795),   MobCFrame=CFrame.new(-5657, 78, -928)   },
    { Level=975,  QuestName="Vampires",            QuestId="ZombieQuest",      QuestIndex=2, MobName="Vampire",             QuestCFrame=CFrame.new(-5497, 48, -795),   MobCFrame=CFrame.new(-6037, 32, -1340)  },
    { Level=1000, QuestName="Snow Troopers",       QuestId="SnowMountainQuest",QuestIndex=1, MobName="Snow Trooper",        QuestCFrame=CFrame.new(609, 401, -5372),   MobCFrame=CFrame.new(549, 427, -5563)   },
    { Level=1050, QuestName="Winter Warriors",     QuestId="SnowMountainQuest",QuestIndex=2, MobName="Winter Warrior",      QuestCFrame=CFrame.new(609, 401, -5372),   MobCFrame=CFrame.new(1142, 479, -5154)  },
    { Level=1100, QuestName="Lab Subordinates",    QuestId="IceSideQuest",     QuestIndex=1, MobName="Lab Subordinate",     QuestCFrame=CFrame.new(-6064, 15, -4902),  MobCFrame=CFrame.new(-5707, 15, -4513)  },
    { Level=1125, QuestName="Horned Warriors",     QuestId="IceSideQuest",     QuestIndex=2, MobName="Horned Warrior",      QuestCFrame=CFrame.new(-6064, 15, -4902),  MobCFrame=CFrame.new(-6341, 15, -5723)  },
    { Level=1175, QuestName="Magma Ninjas",        QuestId="FireSideQuest",    QuestIndex=1, MobName="Magma Ninja",         QuestCFrame=CFrame.new(-5428, 16, -5299),  MobCFrame=CFrame.new(-5449, 76, -5808)  },
    { Level=1200, QuestName="Lava Pirates",        QuestId="FireSideQuest",    QuestIndex=2, MobName="Lava Pirate",         QuestCFrame=CFrame.new(-5428, 16, -5299),  MobCFrame=CFrame.new(-5213, 49, -4701)  },
    { Level=1250, QuestName="Ship Deckhands",      QuestId="ShipQuest1",       QuestIndex=1, MobName="Ship Deckhand",       QuestCFrame=CFrame.new(1037, 125, 32911),  MobCFrame=CFrame.new(1212, 150, 33059)  },
    { Level=1275, QuestName="Ship Engineers",      QuestId="ShipQuest1",       QuestIndex=2, MobName="Ship Engineer",       QuestCFrame=CFrame.new(1037, 125, 32911),  MobCFrame=CFrame.new(919, 43, 32777)    },
    { Level=1300, QuestName="Ship Stewards",       QuestId="ShipQuest2",       QuestIndex=1, MobName="Ship Steward",        QuestCFrame=CFrame.new(968, 125, 33244),   MobCFrame=CFrame.new(919, 129, 33436)   },
    { Level=1325, QuestName="Ship Officers",       QuestId="ShipQuest2",       QuestIndex=2, MobName="Ship Officer",        QuestCFrame=CFrame.new(968, 125, 33244),   MobCFrame=CFrame.new(1036, 181, 33315)  },
    { Level=1350, QuestName="Arctic Warriors",     QuestId="FrostQuest",       QuestIndex=1, MobName="Arctic Warrior",      QuestCFrame=CFrame.new(5667, 26, -6486),   MobCFrame=CFrame.new(5966, 62, -6179)   },
    { Level=1375, QuestName="Snow Lurkers",        QuestId="FrostQuest",       QuestIndex=2, MobName="Snow Lurker",         QuestCFrame=CFrame.new(5667, 26, -6486),   MobCFrame=CFrame.new(5407, 69, -6880)   },
    { Level=1425, QuestName="Sea Soldiers",        QuestId="ForgottenQuest",   QuestIndex=1, MobName="Sea Soldier",         QuestCFrame=CFrame.new(-3054, 240, -10142),MobCFrame=CFrame.new(-3028, 64, -9775)  },
    { Level=1450, QuestName="Water Fighters",      QuestId="ForgottenQuest",   QuestIndex=2, MobName="Water Fighter",       QuestCFrame=CFrame.new(-3054, 240, -10142),MobCFrame=CFrame.new(-3352, 285, -10534)},
}

-- ── SEA 3 (Levels 1500 - 2550) ───────────────────────────────
Quests.Sea3 = {
    { Level=1500, QuestName="Pirate Millionaires", QuestId="PiratePortQuest",     QuestIndex=1, MobName="Pirate Millionaire",   QuestCFrame=CFrame.new(-290, 44, 5580),     MobCFrame=CFrame.new(-245, 47, 5584)     },
    { Level=1525, QuestName="Pistol Billionaires", QuestId="PiratePortQuest",     QuestIndex=2, MobName="Pistol Billionaire",   QuestCFrame=CFrame.new(-290, 44, 5580),     MobCFrame=CFrame.new(-54, 106, 5941)     },
    { Level=1575, QuestName="Dragon Crew Warriors",QuestId="AmazonQuest",         QuestIndex=1, MobName="Dragon Crew Warrior",  QuestCFrame=CFrame.new(5832, 51, -1101),    MobCFrame=CFrame.new(6141, 51, -1340)    },
    { Level=1600, QuestName="Dragon Crew Archers", QuestId="AmazonQuest",         QuestIndex=2, MobName="Dragon Crew Archer",   QuestCFrame=CFrame.new(5832, 51, -1101),    MobCFrame=CFrame.new(6616, 441, 446)     },
    { Level=1625, QuestName="Female Islanders",    QuestId="AmazonQuest2",        QuestIndex=1, MobName="Female Islander",      QuestCFrame=CFrame.new(5446, 601, 749),     MobCFrame=CFrame.new(4685, 778, 813)     },
    { Level=1650, QuestName="Giant Islanders",     QuestId="AmazonQuest2",        QuestIndex=2, MobName="Giant Islander",       QuestCFrame=CFrame.new(5446, 601, 749),     MobCFrame=CFrame.new(4729, 590, -36)     },
    { Level=1700, QuestName="Marine Commodores",   QuestId="MarineTreeIsland",    QuestIndex=1, MobName="Marine Commodore",     QuestCFrame=CFrame.new(2180, 29, -6737),    MobCFrame=CFrame.new(2286, 73, -7159)    },
    { Level=1725, QuestName="Marine Rear Admirals",QuestId="MarineTreeIsland",    QuestIndex=2, MobName="Marine Rear Admiral",  QuestCFrame=CFrame.new(2180, 29, -6737),    MobCFrame=CFrame.new(3656, 160, -7001)   },
    { Level=1775, QuestName="Fishman Raiders",     QuestId="DeepForestIsland3",   QuestIndex=1, MobName="Fishman Raider",       QuestCFrame=CFrame.new(-10581, 331, -8757),MobCFrame=CFrame.new(-10407, 331, -8368)},
    { Level=1800, QuestName="Fishman Captains",    QuestId="DeepForestIsland3",   QuestIndex=2, MobName="Fishman Captain",      QuestCFrame=CFrame.new(-10581, 331, -8757),MobCFrame=CFrame.new(-10993, 332, -8940)},
    { Level=1825, QuestName="Forest Pirates",      QuestId="DeepForestIsland",    QuestIndex=1, MobName="Forest Pirate",        QuestCFrame=CFrame.new(-13234, 332, -7626),MobCFrame=CFrame.new(-13274, 332, -7769)},
    { Level=1850, QuestName="Mythological Pirates",QuestId="DeepForestIsland",    QuestIndex=2, MobName="Mythological Pirate",  QuestCFrame=CFrame.new(-13234, 332, -7626),MobCFrame=CFrame.new(-13680, 501, -6991)},
    { Level=1900, QuestName="Jungle Pirates",      QuestId="DeepForestIsland2",   QuestIndex=1, MobName="Jungle Pirate",        QuestCFrame=CFrame.new(-12680, 389, -9902),MobCFrame=CFrame.new(-12256, 331, -10485)},
    { Level=1925, QuestName="Musketeer Pirates",   QuestId="DeepForestIsland2",   QuestIndex=2, MobName="Musketeer Pirate",     QuestCFrame=CFrame.new(-12680, 389, -9902),MobCFrame=CFrame.new(-13457, 391, -9859)},
    { Level=1975, QuestName="Reborn Skeletons",    QuestId="HauntedQuest1",       QuestIndex=1, MobName="Reborn Skeleton",      QuestCFrame=CFrame.new(-9479, 142, 5566),   MobCFrame=CFrame.new(-8763, 165, 6159)   },
    { Level=2000, QuestName="Living Zombies",      QuestId="HauntedQuest1",       QuestIndex=2, MobName="Living Zombie",        QuestCFrame=CFrame.new(-9479, 142, 5566),   MobCFrame=CFrame.new(-10144, 138, 5855)  },
    { Level=2025, QuestName="Demonic Souls",       QuestId="HauntedQuest2",       QuestIndex=1, MobName="Demonic Soul",         QuestCFrame=CFrame.new(-9516, 172, 6078),   MobCFrame=CFrame.new(-9505, 172, 6158)   },
    { Level=2050, QuestName="Posessed Mummies",    QuestId="HauntedQuest2",       QuestIndex=2, MobName="Posessed Mummy",       QuestCFrame=CFrame.new(-9516, 172, 6078),   MobCFrame=CFrame.new(-9582, 6, 6205)     },
    { Level=2075, QuestName="Peanut Scouts",       QuestId="NutsIslandQuest",     QuestIndex=1, MobName="Peanut Scout",         QuestCFrame=CFrame.new(-2104, 38, -10194),  MobCFrame=CFrame.new(-2143, 47, -10029)  },
    { Level=2100, QuestName="Peanut Presidents",   QuestId="NutsIslandQuest",     QuestIndex=2, MobName="Peanut President",     QuestCFrame=CFrame.new(-2104, 38, -10194),  MobCFrame=CFrame.new(-1859, 38, -10422)  },
    { Level=2125, QuestName="Ice Cream Chefs",     QuestId="IceCreamIslandQuest", QuestIndex=1, MobName="Ice Cream Chef",       QuestCFrame=CFrame.new(-820, 65, -10965),   MobCFrame=CFrame.new(-872, 65, -10919)   },
    { Level=2150, QuestName="Ice Cream Commanders",QuestId="IceCreamIslandQuest", QuestIndex=2, MobName="Ice Cream Commander",  QuestCFrame=CFrame.new(-820, 65, -10965),   MobCFrame=CFrame.new(-558, 112, -11290)  },
    { Level=2200, QuestName="Cookie Crafters",     QuestId="CakeQuest1",          QuestIndex=1, MobName="Cookie Crafter",       QuestCFrame=CFrame.new(-2021, 37, -12028),  MobCFrame=CFrame.new(-2374, 37, -12125)  },
    { Level=2225, QuestName="Cake Guards",         QuestId="CakeQuest1",          QuestIndex=2, MobName="Cake Guard",           QuestCFrame=CFrame.new(-2021, 37, -12028),  MobCFrame=CFrame.new(-1598, 43, -12244)  },
    { Level=2250, QuestName="Baking Staff",        QuestId="CakeQuest2",          QuestIndex=1, MobName="Baking Staff",         QuestCFrame=CFrame.new(-1927, 37, -12842),  MobCFrame=CFrame.new(-1887, 77, -12998)  },
    { Level=2275, QuestName="Head Bakers",         QuestId="CakeQuest2",          QuestIndex=2, MobName="Head Baker",           QuestCFrame=CFrame.new(-1927, 37, -12842),  MobCFrame=CFrame.new(-2216, 82, -12860)  },
    { Level=2300, QuestName="Cocoa Warriors",      QuestId="ChocQuest1",          QuestIndex=1, MobName="Cocoa Warrior",        QuestCFrame=CFrame.new(233, 29, -12201),    MobCFrame=CFrame.new(-21, 80, -12352)    },
    { Level=2325, QuestName="Chocolate Bar Battlers",QuestId="ChocQuest1",        QuestIndex=2, MobName="Chocolate Bar Battler",QuestCFrame=CFrame.new(233, 29, -12201),    MobCFrame=CFrame.new(647, 42, -12401)    },
    { Level=2350, QuestName="Sweet Thieves",       QuestId="ChocQuest2",          QuestIndex=1, MobName="Sweet Thief",          QuestCFrame=CFrame.new(150, 30, -12774),    MobCFrame=CFrame.new(165, 76, -12600)    },
    { Level=2375, QuestName="Candy Rebels",        QuestId="ChocQuest2",          QuestIndex=2, MobName="Candy Rebel",          QuestCFrame=CFrame.new(150, 30, -12774),    MobCFrame=CFrame.new(134, 77, -12876)    },
    { Level=2400, QuestName="Candy Pirates",       QuestId="CandyQuest1",         QuestIndex=1, MobName="Candy Pirate",         QuestCFrame=CFrame.new(-1150, 20, -14446),  MobCFrame=CFrame.new(-1310, 20, -14500)  },
    { Level=2425, QuestName="Snow Demons",         QuestId="CandyQuest1",         QuestIndex=2, MobName="Snow Demon",           QuestCFrame=CFrame.new(-1150, 20, -14446),  MobCFrame=CFrame.new(-836, 71, -14548)   },
    { Level=2450, QuestName="Isle Outlaws",        QuestId="TikiQuest1",          QuestIndex=1, MobName="Isle Outlaw",          QuestCFrame=CFrame.new(-16547, 55, -173),   MobCFrame=CFrame.new(-16442, 116, -264)  },
    { Level=2475, QuestName="Island Boy",          QuestId="TikiQuest1",          QuestIndex=2, MobName="Island Boy",           QuestCFrame=CFrame.new(-16547, 55, -173),   MobCFrame=CFrame.new(-16901, 84, -192)   },
    { Level=2500, QuestName="Sun-kissed Warriors", QuestId="TikiQuest2",          QuestIndex=1, MobName="Sun-kissed Warrior",   QuestCFrame=CFrame.new(-16539, 55, 1051),   MobCFrame=CFrame.new(-16349, 86, 1004)   },
    { Level=2525, QuestName="Isle Champions",      QuestId="TikiQuest2",          QuestIndex=2, MobName="Isle Champion",        QuestCFrame=CFrame.new(-16539, 55, 1051),   MobCFrame=CFrame.new(-16641, 235, 1031)  },
}

function Quests.getQuestForLevel(level, sea)
    local list = (sea == 3 and Quests.Sea3)
              or (sea == 2 and Quests.Sea2)
              or Quests.Sea1
    local best = list[1]
    for _, q in ipairs(list) do
        if q.Level <= level then
            best = q
        else
            break
        end
    end
    return best
end

return Quests
