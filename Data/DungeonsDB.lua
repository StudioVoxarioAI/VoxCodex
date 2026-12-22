-- VoxCodex - Data\DungeonsDB.lua (StudioVoxario)
-- Kompletni databaze dungeonu, bossu a realneho lootu (s itemID) pro vsech 9 class na WoW Forever 1.60.2
-- Serazeno od nejnizsich levelu po endgame. 100% ciste ASCII.

VoxCodexNS = VoxCodexNS or {}
local NS = VoxCodexNS

local ALL_CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
local CASTERS     = { "PRIEST", "MAGE", "WARLOCK", "DRUID", "SHAMAN", "PALADIN" }
local CLOTH       = { "PRIEST", "MAGE", "WARLOCK" }
local LEATHER_AGI = { "ROGUE", "DRUID", "HUNTER", "SHAMAN" }
local MELEE_STR   = { "WARRIOR", "PALADIN", "SHAMAN" }
local MAIL_PLATE  = { "WARRIOR", "PALADIN", "SHAMAN", "HUNTER" }

NS.DungeonsDB = {
    {
        id = "rfc",
        name = "Ragefire Chasm",
        zone = "Orgrimmar",
        zoneId = "horde-start",
        minLvl = 13, maxLvl = 18, minEntry = 8,
        faction = "Horde",
        isForever = false,
        bosses = {
            {
                name = "Oggleflint & Taragaman the Hungerer",
                note = "Prvni dva bossove v jeskyni pod Orgrimmarem.",
                loot = {
                    { id = 14148, name = "Crystalline Cuffs",    slot = "Zapesti (Cloth)",  rarity = "uncommon", classes = CLOTH },
                    { id = 14149, name = "Subterranean Cape",    slot = "Plast",            rarity = "uncommon", classes = ALL_CLASSES },
                    { id = 14145, name = "Cursed Felblade",      slot = "1H Mec",           rarity = "uncommon", classes = { "WARRIOR", "ROGUE", "HUNTER", "WARLOCK", "MAGE" } },
                },
            },
            {
                name = "Jergosh the Invoker & Bazzalan",
                note = "Zaverecni bossove - pred vstupem naber questy v Orgrimmaru a Thunder Bluff!",
                loot = {
                    { id = 14150, name = "Robe of Evocation",    slot = "Hrud (Cloth)",     rarity = "uncommon", classes = CLOTH },
                    { id = 14151, name = "Chanting Blade",       slot = "Dagger",           rarity = "uncommon", classes = { "ROGUE", "MAGE", "WARLOCK", "PRIEST", "SHAMAN", "DRUID" } },
                    { id = 14147, name = "Cavedweller Bracers",  slot = "Zapesti (Mail)",   rarity = "uncommon", classes = MAIL_PLATE },
                },
            },
        },
    },
    {
        id = "deadmines",
        name = "The Deadmines",
        zone = "Westfall",
        zoneId = "westfall-loch-darkshore",
        minLvl = 17, maxLvl = 23, minEntry = 10,
        faction = "Alliance",
        isForever = false,
        bosses = {
            {
                name = "Rhahk'Zor & Sneed's Shredder",
                note = "Prvni dve casti dolu - skvele early zbrane a kozene kusy.",
                loot = {
                    { id = 5187,  name = "Rhahk'Zor's Hammer",   slot = "2H Palice",        rarity = "uncommon", classes = { "WARRIOR", "PALADIN", "SHAMAN", "DRUID" } },
                    { id = 1937,  name = "Buzz Saw",             slot = "1H Mec",           rarity = "uncommon", classes = { "WARRIOR", "ROGUE", "PALADIN", "HUNTER" } },
                    { id = 5195,  name = "Gold-flecked Gloves",  slot = "Ruce (Cloth)",     rarity = "uncommon", classes = CLOTH },
                },
            },
            {
                name = "Mr. Smite & Captain Greenskin",
                note = "Paluba lodi - Mr. Smite dropuje nejsilnejsi 2H palici na lvl 18!",
                loot = {
                    { id = 7230,  name = "Smite's Mighty Hammer",slot = "2H Palice",        rarity = "rare",     classes = { "WARRIOR", "PALADIN", "SHAMAN", "DRUID" } },
                    { id = 5192,  name = "Thief's Blade",        slot = "1H Mec",           rarity = "rare",     classes = { "ROGUE", "WARRIOR", "HUNTER" } },
                    { id = 5201,  name = "Emberstone Staff",     slot = "Hul (Staff)",      rarity = "rare",     classes = CASTERS },
                },
            },
            {
                name = "Edwin VanCleef & Cookie",
                note = "Finalni boss - nezapomen na quest The Defias Brotherhood!",
                loot = {
                    { id = 5191,  name = "Cruel Barb",           slot = "1H Mec",           rarity = "rare",     classes = { "ROGUE", "WARRIOR", "HUNTER", "PALADIN" } },
                    { id = 10399, name = "Blackened Defias Armor",slot = "Hrud (Leather)",  rarity = "rare",     classes = LEATHER_AGI },
                    { id = 5193,  name = "Cape of the Brotherhood",slot = "Plast",          rarity = "rare",     classes = ALL_CLASSES },
                    { id = 5198,  name = "Cookie's Stirring Rod",slot = "Wand",             rarity = "rare",     classes = CLOTH },
                },
            },
        },
    },
    {
        id = "wc",
        name = "Wailing Caverns",
        zone = "The Barrens",
        zoneId = "barrens-silverpine",
        minLvl = 17, maxLvl = 24, minEntry = 10,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Lady Anacondra & Lord Cobrahn",
                note = "Prvni dva Fanglordove - cast setu Embrace of the Viper.",
                loot = {
                    { id = 5404,  name = "Serpent's Shoulders",  slot = "Ramena (Leather)", rarity = "rare",     classes = LEATHER_AGI },
                    { id = 10410, name = "Leggings of the Fang", slot = "Nohy (Leather)",   rarity = "rare",     classes = LEATHER_AGI },
                    { id = 6460,  name = "Cobrahn's Grasp",      slot = "Opasek (Mail)",    rarity = "rare",     classes = MAIL_PLATE },
                },
            },
            {
                name = "Lord Serpentis & Verdan the Everliving",
                note = "Stit, hul i vyborne kozene a mailove vybaveni.",
                loot = {
                    { id = 6473,  name = "Armor of the Fang",    slot = "Hrud (Leather)",   rarity = "rare",     classes = LEATHER_AGI },
                    { id = 6630,  name = "Seedcloud Buckler",    slot = "Stit",             rarity = "rare",     classes = { "WARRIOR", "PALADIN", "SHAMAN" } },
                    { id = 6631,  name = "Living Root",          slot = "Hul (Staff)",      rarity = "rare",     classes = CASTERS },
                },
            },
            {
                name = "Mutanus the Devourer (Final + Quest)",
                note = "Po zabiti 4 Fanglordu doprovod druida u vstupu; quest Leaders of the Fang da Wingblade!",
                loot = {
                    { id = 6469,  name = "Venomstrike",          slot = "Luk (Bow)",        rarity = "rare",     classes = { "HUNTER", "WARRIOR", "ROGUE" } },
                    { id = 6468,  name = "Deep Fathom Ring",     slot = "Prsten",           rarity = "rare",     classes = CASTERS },
                    { id = 6504,  name = "Wingblade (Quest)",    slot = "1H Mec (Quest)",   rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER" } },
                    { id = 6505,  name = "Crescent Staff (Quest)",slot = "Hul (Quest)",     rarity = "rare",     classes = CASTERS },
                },
            },
        },
    },
    {
        id = "sfk",
        name = "Shadowfang Keep",
        zone = "Silverpine Forest",
        zoneId = "barrens-silverpine",
        minLvl = 22, maxLvl = 28, minEntry = 14,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Baron Silverlaine & Commander Springvale",
                note = "Nadvori a kaple hradu - silny prsten i stit pro tanky.",
                loot = {
                    { id = 6321,  name = "Silverlaine's Family Seal", slot = "Prsten",      rarity = "rare",     classes = ALL_CLASSES },
                    { id = 6320,  name = "Commander's Crest",    slot = "Stit",             rarity = "rare",     classes = { "WARRIOR", "PALADIN", "SHAMAN" } },
                    { id = 3191,  name = "Arced War Axe",        slot = "2H Sekera",        rarity = "uncommon", classes = { "WARRIOR", "PALADIN", "SHAMAN", "HUNTER" } },
                },
            },
            {
                name = "Wolf Master Nandos & Archmage Arugal",
                note = "Finalni vez hradu - nejlepsi caster vybaveni na lvl 24-30!",
                loot = {
                    { id = 6324,  name = "Robes of Arugal",      slot = "Hrud (Cloth)",     rarity = "rare",     classes = CLOTH },
                    { id = 6323,  name = "Belt of Arugal",       slot = "Opasek (Cloth)",   rarity = "rare",     classes = CLOTH },
                    { id = 6220,  name = "Meteor Shard",         slot = "Dagger",           rarity = "rare",     classes = { "ROGUE", "WARRIOR", "HUNTER" } },
                    { id = 3748,  name = "Feline Mantle",        slot = "Ramena (Cloth)",   rarity = "rare",     classes = CLOTH },
                },
            },
        },
    },
    {
        id = "bfd",
        name = "Blackfathom Deeps",
        zone = "Ashenvale",
        zoneId = "stonetalon-ashenvale",
        minLvl = 22, maxLvl = 28, minEntry = 15,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Ghamoo-ra & Twilight Lord Kelris",
                note = "Zelva a kultista - vyborny caster staff i kozene nohy.",
                loot = {
                    { id = 6907,  name = "Tortoise Armor",       slot = "Hrud (Mail)",      rarity = "rare",     classes = MAIL_PLATE },
                    { id = 1155,  name = "Rod of the Sleepwalker",slot = "Hul (Staff)",     rarity = "rare",     classes = CASTERS },
                    { id = 6903,  name = "Gaze Dreamer Pants",   slot = "Nohy (Cloth)",     rarity = "rare",     classes = CLOTH },
                },
            },
            {
                name = "Baron Aquanis & Aku'mai",
                note = "Zaverecny hydri boss - Strike of the Hydra a spickovy wand!",
                loot = {
                    { id = 6909,  name = "Strike of the Hydra",  slot = "2H Mec",           rarity = "rare",     classes = { "WARRIOR", "PALADIN", "HUNTER" } },
                    { id = 6910,  name = "Leech Pants",          slot = "Nohy (Leather)",   rarity = "rare",     classes = LEATHER_AGI },
                    { id = 7001,  name = "Gravestone Scepter (Quest)", slot = "Wand",       rarity = "rare",     classes = CLOTH },
                },
            },
        },
    },
    {
        id = "excavation-site",
        name = "Excavation Site [WoW Forever]",
        zone = "Wetlands (rozsirene)",
        zoneId = "wetlands-forever",
        minLvl = 24, maxLvl = 29, minEntry = 20,
        faction = "Both",
        isForever = true,
        bosses = {
            {
                name = "Custom WoW Forever Dungeon (24-29)",
                note = "Novy custom dungeon v rozsirenych Wetlands! Naber vsechny nove Forever questy ve Wetlands pred vstupem.",
                loot = {
                    { id = 6909,  name = "Srovnatelna uroven lootu: Modre Lvl 25-29 zbrane/zbroj", slot = "Custom Drop", rarity = "rare", classes = ALL_CLASSES },
                },
            },
        },
    },
    {
        id = "gnomeregan",
        name = "Gnomeregan",
        zone = "Dun Morogh",
        zoneId = "alliance-start",
        minLvl = 26, maxLvl = 34, minEntry = 19,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Crowd Pummeler 9-60 & Electrocutioner 6000",
                note = "Manual Crowd Pummeler je kultovni zbran pro Feral Druidy!",
                loot = {
                    { id = 9449,  name = "Manual Crowd Pummeler",slot = "2H Palice",        rarity = "rare",     classes = { "DRUID", "WARRIOR", "PALADIN", "SHAMAN" } },
                    { id = 9446,  name = "Electrocutioner Leg",  slot = "1H Mec",           rarity = "rare",     classes = { "ROGUE", "WARRIOR", "HUNTER", "MAGE", "WARLOCK" } },
                    { id = 9448,  name = "Spidertank Oilrag",    slot = "Plast",            rarity = "rare",     classes = ALL_CLASSES },
                },
            },
            {
                name = "Mekgineer Thermaplugg",
                note = "Finalni boss - nezapomen na quest na Triprunner Dungarees (nejlepsi nohy pro melee/huntera do 45)!",
                loot = {
                    { id = 9458,  name = "Thermaplugg's Central Core", slot = "Stit",       rarity = "rare",     classes = { "WARRIOR", "PALADIN", "SHAMAN" } },
                    { id = 9459,  name = "Thermaplugg's Left Arm",     slot = "2H Sekera",  rarity = "rare",     classes = { "WARRIOR", "PALADIN", "SHAMAN", "HUNTER" } },
                    { id = 9624,  name = "Triprunner Dungarees (Quest)",slot = "Nohy (Leather)", rarity = "rare", classes = LEATHER_AGI },
                },
            },
        },
    },
    {
        id = "rfk",
        name = "Razorfen Kraul",
        zone = "The Barrens",
        zoneId = "barrens-silverpine",
        minLvl = 28, maxLvl = 34, minEntry = 20,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Overlord Ramtusk & Agathelos the Raging",
                note = "Corpsemaker je top 2H sekera pro Warriory / Paladiny / Shamany pred 35.",
                loot = {
                    { id = 6687,  name = "Corpsemaker",          slot = "2H Sekera",        rarity = "rare",     classes = MELEE_STR },
                    { id = 6691,  name = "Swinetusk Shank",      slot = "Dagger",           rarity = "rare",     classes = { "ROGUE", "HUNTER", "WARRIOR" } },
                    { id = 6690,  name = "Ferine Leggings",      slot = "Nohy (Leather)",   rarity = "rare",     classes = LEATHER_AGI },
                },
            },
            {
                name = "Charlga Razorflank",
                note = "Finalni boss dungeonu.",
                loot = {
                    { id = 6693,  name = "Agamaggan's Clutch",   slot = "Prsten",           rarity = "rare",     classes = ALL_CLASSES },
                    { id = 6694,  name = "Heart of Agamaggan",   slot = "Stit",             rarity = "rare",     classes = { "WARRIOR", "PALADIN", "SHAMAN" } },
                    { id = 6692,  name = "Pronged Reaver",       slot = "1H Sekera",        rarity = "rare",     classes = { "WARRIOR", "SHAMAN", "HUNTER", "PALADIN" } },
                },
            },
        },
    },
    {
        id = "sm",
        name = "Scarlet Monastery (Lib / Arm / Cath)",
        zone = "Tirisfal Glades",
        zoneId = "hillsbrad-foothills",
        minLvl = 32, maxLvl = 42, minEntry = 25,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Library: Houndmaster Loksey & Arcanist Doan",
                note = "Top caster hul, dagger a odmena z questu (Illusionary Rod!).",
                loot = {
                    { id = 7713,  name = "Illusionary Rod",      slot = "Hul (Staff)",      rarity = "rare",     classes = CASTERS },
                    { id = 7714,  name = "Hypnotic Blade",       slot = "Dagger",           rarity = "rare",     classes = CASTERS },
                    { id = 7711,  name = "Robe of Doan",         slot = "Hrud (Cloth)",     rarity = "rare",     classes = CLOTH },
                },
            },
            {
                name = "Armory: Herod",
                note = "Kultovni melee boss - Ravager, Herod's Shoulder a Raging Berserker's Helm!",
                loot = {
                    { id = 7717,  name = "Ravager",              slot = "2H Sekera",        rarity = "rare",     classes = { "WARRIOR", "PALADIN", "SHAMAN", "HUNTER" } },
                    { id = 7718,  name = "Herod's Shoulder",     slot = "Ramena (Mail)",    rarity = "rare",     classes = MAIL_PLATE },
                    { id = 7719,  name = "Raging Berserker's Helm", slot = "Hlava (Mail)",  rarity = "rare",     classes = MAIL_PLATE },
                    { id = 10330, name = "Scarlet Leggings",     slot = "Nohy (Mail)",      rarity = "rare",     classes = MAIL_PLATE },
                },
            },
            {
                name = "Cathedral: Mograine & High Inquisitor Whitemane",
                note = "Nejlepsi helma pro healery/castery (Whitemane's Chapeau) + Aegis + quest zbrane!",
                loot = {
                    { id = 7720,  name = "Whitemane's Chapeau",  slot = "Hlava (Cloth)",    rarity = "rare",     classes = CASTERS },
                    { id = 7723,  name = "Mograine's Might",     slot = "2H Palice",        rarity = "rare",     classes = MELEE_STR },
                    { id = 7726,  name = "Aegis of the Scarlet Commander", slot = "Stit",   rarity = "rare",     classes = { "WARRIOR", "PALADIN", "SHAMAN" } },
                    { id = 7722,  name = "Triune Amulet",        slot = "Krk",              rarity = "rare",     classes = CASTERS },
                    { id = 6802,  name = "Sword of Omen (Horda Quest)", slot = "1H Mec",    rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER" } },
                    { id = 6830,  name = "Bonebiter (Aliance Quest)",   slot = "2H Sekera", rarity = "rare",     classes = { "WARRIOR", "PALADIN", "HUNTER" } },
                },
            },
        },
    },
    {
        id = "rfd",
        name = "Razorfen Downs",
        zone = "The Barrens",
        zoneId = "thousand-needles-arathi",
        minLvl = 36, maxLvl = 42, minEntry = 30,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Tuten'kash & Mordresh Fire Eye",
                note = "Skvele prsteny, zapesti a caster off-hand.",
                loot = {
                    { id = 10775, name = "Carapace of Tuten'kash", slot = "Hrud (Plate)",   rarity = "rare",     classes = { "WARRIOR", "PALADIN" } },
                    { id = 10777, name = "Arachnid Gloves",      slot = "Ruce (Leather)",   rarity = "rare",     classes = LEATHER_AGI },
                    { id = 10770, name = "Mordresh's Lifeless Skull", slot = "Off-Hand",    rarity = "rare",     classes = CASTERS },
                },
            },
            {
                name = "Amnennar the Coldbringer",
                note = "Finalni lich boss - Coldrage Dagger, Robes of the Lich a quest Vanquisher's Sword!",
                loot = {
                    { id = 10761, name = "Coldrage Dagger",      slot = "Dagger",           rarity = "rare",     classes = { "ROGUE", "WARRIOR", "HUNTER" } },
                    { id = 10762, name = "Robes of the Lich",    slot = "Hrud (Cloth)",     rarity = "rare",     classes = CLOTH },
                    { id = 10764, name = "Deathchill Armor",     slot = "Hrud (Mail)",      rarity = "rare",     classes = MAIL_PLATE },
                    { id = 10823, name = "Vanquisher's Sword (Quest)", slot = "1H Mec",     rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER" } },
                },
            },
        },
    },
    {
        id = "kroldok-stronghold",
        name = "Krol'dok Stronghold [WoW Forever]",
        zone = "Riverglades",
        zoneId = "riverglades",
        minLvl = 40, maxLvl = 45, minEntry = 36,
        faction = "Both",
        isForever = true,
        bosses = {
            {
                name = "Custom WoW Forever Dungeon (40-45)",
                note = "Custom pevnost v zone Riverglades! Doporucena plna 5clenna parta na lvl 40+.",
                loot = {
                    { id = 9418,  name = "Srovnatelna uroven lootu: Modre Lvl 40-45 zbrane a zbroj", slot = "Custom Drop", rarity = "rare", classes = ALL_CLASSES },
                },
            },
        },
    },
    {
        id = "uldaman",
        name = "Uldaman",
        zone = "Badlands",
        zoneId = "stranglethorn-vale",
        minLvl = 40, maxLvl = 46, minEntry = 35,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Ironaya & Grimlok",
                note = "Stredni cast Uldamanu - vyborna 2H zbran i hunter/shaman mail.",
                loot = {
                    { id = 9408,  name = "Ironshod Bludgeon",    slot = "2H Palice",        rarity = "rare",     classes = MELEE_STR },
                    { id = 9415,  name = "Grimlok's Tribal Vestments", slot = "Hrud (Cloth)", rarity = "rare",   classes = CASTERS },
                    { id = 9416,  name = "Grimlok's Charge",     slot = "Polearm",          rarity = "rare",     classes = { "HUNTER", "WARRIOR", "PALADIN" } },
                },
            },
            {
                name = "Archaedas",
                note = "Finalni titansky boss - Stoneslayer 2H mec a prvni kvalitni Plate kusy!",
                loot = {
                    { id = 9418,  name = "Stoneslayer",          slot = "2H Mec",           rarity = "rare",     classes = { "WARRIOR", "PALADIN", "HUNTER" } },
                    { id = 11118, name = "Archaedic Stone",      slot = "Prsten",           rarity = "rare",     classes = ALL_CLASSES },
                    { id = 9419,  name = "Rockshard Pauldrons",  slot = "Ramena (Plate)",   rarity = "rare",     classes = { "WARRIOR", "PALADIN" } },
                },
            },
        },
    },
    {
        id = "zf",
        name = "Zul'Farrak",
        zone = "Tanaris",
        zoneId = "tanaris-ungoro",
        minLvl = 44, maxLvl = 50, minEntry = 39,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Antu'sul & Witch Doctor Zum'rah",
                note = "Schody a hrobky - top caster helma Bad Mojo Mask a Zum'rah's Vexing Cane!",
                loot = {
                    { id = 9470,  name = "Bad Mojo Mask",        slot = "Hlava (Cloth)",    rarity = "rare",     classes = CASTERS },
                    { id = 18082, name = "Zum'rah's Vexing Cane",slot = "Hul (Staff)",      rarity = "rare",     classes = CASTERS },
                    { id = 9640,  name = "Vice Grips",           slot = "Ruce (Plate)",     rarity = "rare",     classes = { "WARRIOR", "PALADIN" } },
                },
            },
            {
                name = "Chief Ukorz Sandscalp & Gahz'rilla",
                note = "Nezapomen na quest Gahz'rilla -> trinket Carrot on a Stick (+3% rychlost mounta)!",
                loot = {
                    { id = 9479,  name = "Embrace of the Lycan", slot = "Hlava (Leather)",  rarity = "rare",     classes = LEATHER_AGI },
                    { id = 9477,  name = "The Chief's Enforcer", slot = "Hul (Staff)",      rarity = "rare",     classes = { "DRUID", "HUNTER" } },
                    { id = 9379,  name = "Sang'thraze the Deflector", slot = "1H Mec",      rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER", "PALADIN" } },
                    { id = 11122, name = "Carrot on a Stick (Quest)", slot = "Trinket",     rarity = "uncommon", classes = ALL_CLASSES },
                },
            },
        },
    },
    {
        id = "maraudon",
        name = "Maraudon",
        zone = "Desolace",
        zoneId = "desolace-forever",
        minLvl = 46, maxLvl = 52, minEntry = 40,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Noxxion & Celebras the Cursed",
                note = "Priprava na Princess run - trinket a prsteny.",
                loot = {
                    { id = 17744, name = "Heart of Noxxion",     slot = "Trinket",          rarity = "rare",     classes = ALL_CLASSES },
                    { id = 17740, name = "Soothsayer's Headdress",slot = "Hlava (Leather)", rarity = "rare",     classes = { "DRUID", "SHAMAN", "PALADIN" } },
                },
            },
            {
                name = "Princess Theradras (Pre-Raid BiS + Quest)",
                note = "Blackstone Ring (+1% Hit) a quest Corruption of Earth and Seed -> Thrash Blade!",
                loot = {
                    { id = 17713, name = "Blackstone Ring",      slot = "Prsten (+1% Hit)", rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER", "DRUID", "SHAMAN", "PALADIN" } },
                    { id = 17705, name = "Thrash Blade (Quest)", slot = "1H Mec (Quest)",   rarity = "rare",     classes = { "WARRIOR", "ROGUE" } },
                    { id = 17710, name = "Charstone Dirk",       slot = "Dagger (+SP)",     rarity = "rare",     classes = CASTERS },
                    { id = 17711, name = "Elemental Rockridge Leggings", slot = "Nohy (Mail)", rarity = "rare",  classes = { "SHAMAN", "HUNTER", "PALADIN" } },
                    { id = 17715, name = "Eye of Theradras",     slot = "Hlava (Cloth)",    rarity = "rare",     classes = CASTERS },
                },
            },
        },
    },
    {
        id = "brd",
        name = "Blackrock Depths (BRD)",
        zone = "Blackrock Mountain",
        zoneId = "searing-blackrock",
        minLvl = 52, maxLvl = 60, minEntry = 48,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Ring of Law (Arena) & General Angerforge",
                note = "Slavne Arena + Angerforge runy - Savage Gladiator Chain a Hand of Justice!",
                loot = {
                    { id = 11726, name = "Savage Gladiator Chain",slot = "Hrud (Mail BiS)", rarity = "epic",     classes = { "WARRIOR", "HUNTER", "SHAMAN", "PALADIN" } },
                    { id = 11815, name = "Hand of Justice",      slot = "Trinket (BiS)",    rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER", "PALADIN", "SHAMAN", "DRUID" } },
                    { id = 11810, name = "Force of Will",        slot = "Trinket (Tank)",   rarity = "rare",     classes = { "WARRIOR", "PALADIN", "DRUID" } },
                    { id = 11820, name = "Royal Decorated Armor",slot = "Hrud (Mail)",      rarity = "rare",     classes = { "SHAMAN", "PALADIN" } },
                },
            },
            {
                name = "Emperor Dagran Thaurissan",
                note = "Finalni boss BRD - Ironfoe, Second Wind a Imperial Jewel!",
                loot = {
                    { id = 11684, name = "Ironfoe",              slot = "1H Palice (BiS)",  rarity = "epic",     classes = { "WARRIOR", "ROGUE", "PALADIN", "SHAMAN" } },
                    { id = 11819, name = "Second Wind",          slot = "Trinket (Healer)", rarity = "rare",     classes = { "PRIEST", "PALADIN", "SHAMAN", "DRUID" } },
                    { id = 11933, name = "Imperial Jewel",       slot = "Krk",              rarity = "rare",     classes = ALL_CLASSES },
                    { id = 11924, name = "Robes of the Royal Crown", slot = "Hrud (Cloth)", rarity = "rare",     classes = CASTERS },
                },
            },
        },
    },
    {
        id = "ubrs",
        name = "Upper Blackrock Spire (UBRS)",
        zone = "Blackrock Mountain",
        zoneId = "searing-blackrock",
        minLvl = 58, maxLvl = 60, minEntry = 55,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Pyroguard Emberseer & Jed Runewatcher",
                note = "Briarwood Reed (+29 SP/Heal) je povinny Pre-Raid BiS trinket pro castery i healery!",
                loot = {
                    { id = 12930, name = "Briarwood Reed",       slot = "Trinket (BiS)",    rarity = "rare",     classes = CASTERS },
                    { id = 12927, name = "Truestrike Shoulders", slot = "Ramena (+2% Hit)", rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER", "DRUID", "SHAMAN" } },
                    { id = 12936, name = "Battleborn Armbraces", slot = "Zapesti (Plate)",  rarity = "rare",     classes = { "WARRIOR", "PALADIN" } },
                },
            },
            {
                name = "Warchief Rend Blackhand",
                note = "Dal'Rend set mecu (+50 AP set bonus) a Blackcrow kuse!",
                loot = {
                    { id = 12940, name = "Dal'Rend's Sacred Charge", slot = "1H Mec (MH)",  rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER" } },
                    { id = 12939, name = "Dal'Rend's Tribal Guardian", slot = "1H Mec (OH)",rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER" } },
                    { id = 12583, name = "Blackblade of Shahram",slot = "2H Mec",           rarity = "epic",     classes = { "WARRIOR", "PALADIN", "HUNTER" } },
                },
            },
            {
                name = "General Drakkisath (Final + Quest)",
                note = "Quest General Drakkisath's Demise -> Blackhand's Breadth (+2% Crit) nebo Eye of the Beast (+2% Spell Crit)!",
                loot = {
                    { id = 13965, name = "Blackhand's Breadth (Quest)", slot = "Trinket (BiS)", rarity = "rare", classes = { "WARRIOR", "ROGUE", "HUNTER", "DRUID", "PALADIN", "SHAMAN" } },
                    { id = 13968, name = "Eye of the Beast (Quest)",    slot = "Trinket (BiS)", rarity = "rare", classes = CASTERS },
                    { id = 12602, name = "Draconian Deflector",  slot = "Stit (Tank)",      rarity = "rare",     classes = { "WARRIOR", "PALADIN", "SHAMAN" } },
                    { id = 13141, name = "Tooth of Gnarr",       slot = "Krk",              rarity = "rare",     classes = ALL_CLASSES },
                },
            },
        },
    },
    {
        id = "diremaul",
        name = "Dire Maul (East / West / North Tribute)",
        zone = "Feralas",
        zoneId = "diremaul-winterspring",
        minLvl = 56, maxLvl = 60, minEntry = 54,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "DM East: Alzzin & Hydrospawn",
                note = "Satyr's Bow (+1% Hit) a skvele healer/caster dropy.",
                loot = {
                    { id = 18323, name = "Satyr's Bow",          slot = "Luk (+1% Hit)",    rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER" } },
                    { id = 18314, name = "Ring of Demonic Guile",slot = "Prsten",           rarity = "rare",     classes = CASTERS },
                    { id = 18322, name = "Waterspout Boots",     slot = "Boty (Leather)",   rarity = "rare",     classes = { "DRUID", "SHAMAN" } },
                },
            },
            {
                name = "DM North: King Gordok (Tribute Chest)",
                note = "Tarnished Elven Ring (+1% Hit) a Barbarous Blade + silne Tribute World Buffy!",
                loot = {
                    { id = 18500, name = "Tarnished Elven Ring", slot = "Prsten (+1% Hit)", rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER", "DRUID" } },
                    { id = 18520, name = "Barbarous Blade",      slot = "2H Mec",           rarity = "rare",     classes = { "HUNTER", "WARRIOR", "PALADIN" } },
                    { id = 18523, name = "Brightly Glowing Stone",slot = "Off-Hand (Heal)", rarity = "rare",     classes = { "PRIEST", "PALADIN", "SHAMAN", "DRUID" } },
                    { id = 18495, name = "Redoubt Cloak",        slot = "Plast (Tank)",     rarity = "rare",     classes = { "WARRIOR", "PALADIN", "DRUID" } },
                },
            },
        },
    },
    {
        id = "scholomance",
        name = "Scholomance",
        zone = "Western Plaguelands",
        zoneId = "plaguelands",
        minLvl = 58, maxLvl = 60, minEntry = 55,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Kirtonos the Herald & Rattlegore",
                note = "Quest na Kirtonose da off-hand mec Mirah's Song (+9 Str/+9 Agi)!",
                loot = {
                    { id = 15806, name = "Mirah's Song (Quest)", slot = "1H Mec (BiS)",     rarity = "rare",     classes = { "WARRIOR", "ROGUE" } },
                    { id = 14624, name = "Deathbone Chestplate", slot = "Hrud (Plate Tank)",rarity = "rare",     classes = { "WARRIOR", "PALADIN" } },
                    { id = 13960, name = "Heart of the Fiend",   slot = "Krk (Tank)",       rarity = "rare",     classes = { "WARRIOR", "PALADIN", "DRUID" } },
                },
            },
            {
                name = "Darkmaster Gandling",
                note = "Finalni boss - Pre-Raid BiS zbrane a spell gear!",
                loot = {
                    { id = 13937, name = "Headmaster's Charge",  slot = "Hul (Staff)",      rarity = "epic",     classes = CASTERS },
                    { id = 13954, name = "Verdant Footpads",     slot = "Boty (Leather)",   rarity = "rare",     classes = { "DRUID", "SHAMAN" } },
                    { id = 13964, name = "Witchblade",           slot = "1H Mec (+SP)",     rarity = "rare",     classes = { "MAGE", "WARLOCK", "PALADIN" } },
                    { id = 13955, name = "Stoneform Shoulders",  slot = "Ramena (Plate)",   rarity = "rare",     classes = { "WARRIOR", "PALADIN" } },
                },
            },
        },
    },
    {
        id = "stratholme",
        name = "Stratholme (Live & Undead)",
        zone = "Eastern Plaguelands",
        zoneId = "plaguelands",
        minLvl = 58, maxLvl = 60, minEntry = 55,
        faction = "Both",
        isForever = false,
        bosses = {
            {
                name = "Live: The Unforgiven & Cannon Master Willey",
                note = "Mask of the Unforgiven (+2% Hit) a farma Righteous Orbu na Crusader enchant!",
                loot = {
                    { id = 13404, name = "Mask of the Unforgiven",slot = "Hlava (+2% Hit)", rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER", "DRUID", "SHAMAN" } },
                    { id = 13380, name = "Willey's Portable Howitzer", slot = "Gun",        rarity = "rare",     classes = { "HUNTER", "WARRIOR", "ROGUE" } },
                    { id = 13397, name = "Stoneskin Gargoyle Cape",slot = "Plast",          rarity = "rare",     classes = ALL_CLASSES },
                },
            },
            {
                name = "Undead: Magistrate Barthilas & Baron Rivendare",
                note = "Cape of the Black Baron, Robes of the Exalted (Healer BiS) a legendarni mount!",
                loot = {
                    { id = 13340, name = "Cape of the Black Baron", slot = "Plast (BiS)",   rarity = "rare",     classes = { "WARRIOR", "ROGUE", "HUNTER", "DRUID", "PALADIN", "SHAMAN" } },
                    { id = 13346, name = "Robes of the Exalted", slot = "Hrud (Healer BiS)",rarity = "rare",     classes = { "PRIEST", "PALADIN", "SHAMAN", "DRUID" } },
                    { id = 13505, name = "Runeblade of Baron Rivendare", slot = "2H Mec",   rarity = "epic",     classes = { "WARRIOR", "PALADIN", "HUNTER" } },
                    { id = 13345, name = "Seal of Rivendare",    slot = "Prsten",           rarity = "rare",     classes = CASTERS },
                },
            },
        },
    },
}
