-- VoxCodex - Data\ProfessionsDB.lua (StudioVoxario)
-- Modularni databaze profesii pro WoW Forever (1.60.2, skill 1-300):
--   - Leveling roadmap (1-300) po blocich skillu
--   - Vydelek & AH s presnymi itemId a surovinami pro ZIVY vypocet zisku z Aukce!
--   - Tipy podle classy + hodnoceni vybraneho receptu
-- 100% ciste ASCII

VoxCodexNS = VoxCodexNS or {}
local NS = VoxCodexNS

NS.PROFESSION_ORDER = {
    "alchemy",
    "blacksmithing",
    "engineering",
    "leatherworking",
    "tailoring",
    "enchanting",
    "cooking",
    "firstaid",
}

-- Pevne vendor ceny surovin v medacich (copper), ktere se kupuji u NPC a nehledaji na AH
NS.VENDOR_REAGENT_PRICES = {
    [3371]  = 4,    -- Empty Vial
    [3372]  = 40,   -- Leaded Vial
    [8925]  = 500,  -- Crystal Vial (5s)
    [2321]  = 100,  -- Fine Thread
    [4291]  = 500,  -- Silken Thread
    [8343]  = 2000, -- Heavy Silken Thread
    [14341] = 5000, -- Rune Thread (50s)
    [4289]  = 50,   -- Salt
    [2678]  = 10,   -- Mild Spices
    [159]   = 5,    -- Refreshing Spring Water
    [3713]  = 200,  -- Soothing Spices
    [2880]  = 100,  -- Weak Flux
    [3466]  = 2000, -- Strong Flux
}

NS.ProfessionsDB = {
    alchemy = {
        id = "alchemy",
        name = "Alchemy",
        short = "ALC",
        aliases = { "alchemy", "alchymie" },
        icon = "Interface\\Icons\\Trade_Alchemy",
        summary = "Nejlepsi profese na vlastni raid consumably a staly pasivni prijem z AH (transmuty + elixiry).",
        leveling = {
            { minSkill = 1,   maxSkill = 60,  itemId = 118,   recipe = "Minor Healing Potion",         mats = "~60x Peacebloom, 60x Silverleaf, 60x Empty Vial",       tag = "skillup", note = "Nejlevnejsi start 1-60; potiony rovnou spotrebuj pri levelingu." },
            { minSkill = 60,  maxSkill = 110, itemId = 858,   recipe = "Lesser Healing Potion",        mats = "~50x Minor Healing Potion, 50x Briarthorn",             tag = "skillup", note = "Vyuzijes vyrobene Minor Healing Potiony - prakticky zadne vyhozene goldy!" },
            { minSkill = 110, maxSkill = 140, itemId = 929,   recipe = "Healing Potion",               mats = "~35x Bruiseweed, 35x Briarthorn, 35x Leaded Vial",      tag = "skillup", note = "Rychly a levny skill-up, navic se potiony dobre prodavaji na AH." },
            { minSkill = 140, maxSkill = 155, itemId = 3385,  recipe = "Lesser Mana Potion",           mats = "~20x Mageroyal, 20x Stranglekelp, 20x Leaded Vial",     tag = "skillup", note = "Kratky prechod nez se odemkne Greater Healing Potion." },
            { minSkill = 155, maxSkill = 185, itemId = 1710,  recipe = "Greater Healing Potion",       mats = "~35x Liferoot, 35x Kingsblood, 35x Leaded Vial",        tag = "profit",  note = "Vyborny pomer ceny a poptavky na AH pro levelujici hrace." },
            { minSkill = 185, maxSkill = 210, itemId = 8949,  recipe = "Elixir of Agility",            mats = "~30x Stranglekelp, 30x Goldthorn, 30x Leaded Vial",     tag = "profit",  note = "Jeden z nejprodavanejsich mid-level elixiru (Rogue/Hunter/Warrior)." },
            { minSkill = 210, maxSkill = 215, itemId = 8951,  recipe = "Elixir of Greater Defense",    mats = "~8x Wild Steelbloom, 8x Goldthorn, 8x Leaded Vial",     tag = "skillup", note = "Rychly 5-bodovy skok na 215." },
            { minSkill = 215, maxSkill = 230, itemId = 3928,  recipe = "Superior Healing Potion",      mats = "~20x Sungrass, 20x Khadgar's Whisker, 20x Crystal Vial",tag = "skillup", note = "Levny Sungrass z Hinterlands/Azshary." },
            { minSkill = 230, maxSkill = 250, itemId = 9154,  recipe = "Elixir of Detect Undead",      mats = "~25x Arthas' Tears, 25x Crystal Vial",                  tag = "skillup", note = "Nejlevnejsi recept 230-250 (staci 1x levna Arthas' Tears!)." },
            { minSkill = 250, maxSkill = 265, itemId = 9187,  recipe = "Elixir of Greater Agility",    mats = "~20x Sungrass, 20x Goldthorn, 20x Crystal Vial",        tag = "profit",  note = "Skvele se prodava na AH - caste pouziti v dungeonech." },
            { minSkill = 265, maxSkill = 285, itemId = 13443, recipe = "Superior Mana Potion",         mats = "~25x Sungrass (2x), 25x Blindweed (2x), Crystal Vial",  tag = "profit",  note = "Healer a caster zaklad; vyborne prodejne po staccich po 5." },
            { minSkill = 285, maxSkill = 300, itemId = 13446, recipe = "Major Healing Potion",         mats = "~20x Golden Sansam (2x), 20x Mountain Silversage",      tag = "profit",  note = "Vysoka poptavka v raidech (MC/BWL/Hyjal) - skill-up zdarma s profitem!" },
        },
        profit = {
            {
                name = "Elixir of the Mongoose", itemId = 13452, yield = 1, skill = "280", demand = "EXTREMNI",
                why = "Povinny raid elixir pro vsechny Warriory, Roguy, Huntery a Feral Druidy (+25 Agi, +2% Crit).",
                reagents = {
                    { id = 13465, name = "Mountain Silversage", qty = 2 },
                    { id = 13466, name = "Plaguebloom",         qty = 2 },
                    { id = 8925,  name = "Crystal Vial",        qty = 1 },
                },
            },
            {
                name = "Greater Fire Protection Potion", itemId = 13457, yield = 1, skill = "290", demand = "EXTREMNI",
                why = "Masivni odbyt pred kazdym raidem do Molten Core (Ragnaros) a BWL!",
                reagents = {
                    { id = 7068,  name = "Elemental Fire",      qty = 1 },
                    { id = 13463, name = "Dreamfoil",           qty = 1 },
                    { id = 8925,  name = "Crystal Vial",        qty = 1 },
                },
            },
            {
                name = "Arcanite Bar (Transmute)", itemId = 12360, yield = 1, skill = "275", demand = "VYSOKA",
                why = "Cisty pasivni zisk na 48h cooldownu (Thorium Bar + Arcane Crystal -> Arcanite Bar).",
                reagents = {
                    { id = 12359, name = "Thorium Bar",         qty = 1 },
                    { id = 12363, name = "Arcane Crystal",      qty = 1 },
                },
            },
            {
                name = "Mighty Rage Potion", itemId = 13442, yield = 1, skill = "255", demand = "VYSOKA",
                why = "Kazdy Fury Warrior pali 1-2 na kazdeho bosse; vysoka marze z Gromsbloodu.",
                reagents = {
                    { id = 8846,  name = "Gromsblood",          qty = 3 },
                    { id = 8925,  name = "Crystal Vial",        qty = 1 },
                },
            },
            {
                name = "Major Mana Potion", itemId = 13444, yield = 1, skill = "295", demand = "VYSOKA",
                why = "Neustala spotreba healeru a magu v 60kovych raidech.",
                reagents = {
                    { id = 13463, name = "Dreamfoil",           qty = 3 },
                    { id = 13467, name = "Icecap",              qty = 2 },
                    { id = 8925,  name = "Crystal Vial",        qty = 1 },
                },
            },
            {
                name = "Free Action Potion", itemId = 5634, yield = 1, skill = "150", demand = "STREDNI",
                why = "PvP a raid staly hit - levny Blackmouth Oil + Stranglekelp.",
                reagents = {
                    { id = 6370,  name = "Blackmouth Oil",      qty = 2 },
                    { id = 3820,  name = "Stranglekelp",        qty = 1 },
                    { id = 3372,  name = "Leaded Vial",         qty = 1 },
                },
            },
        },
        classTips = {
            ALL     = { "Vzdy si na 275 kup Transmute: Arcanite (Gadgetzan) - zaplati ti cely leveling profese." },
            WARRIOR = { "Vyrabej si Elixir of the Mongoose, Elixir of Giants (+25 Str), Mighty Rage Potion a Free Action Potion." },
            ROGUE   = { "Elixir of the Mongoose + Thistle Tea (Cooking) + Free Action Potion pro PvP/raidy." },
            HUNTER  = { "Elixir of the Mongoose a Major Mana Potion do delsiho raid fightu." },
            MAGE    = { "Greater Arcane Elixir, Elixir of Frost/Fire Power a Major Mana Potion." },
            WARLOCK = { "Elixir of Shadow Power, Greater Arcane Elixir a Major Mana Potion." },
            PRIEST  = { "Major Mana Potion, Mageblood Potion (+12 MP5) a Flask of Distilled Wisdom." },
            PALADIN = { "Major Mana Potion, Mageblood Potion a Elixir of Superior Defense / Giants pro tank/ret." },
            SHAMAN  = { "Major Mana Potion a Mageblood Potion pro Chain Heal v raidech." },
            DRUID   = { "Elixir of the Mongoose (Feral) nebo Major Mana / Mageblood Potion (Resto)." },
        },
        recipeTips = {
            ["minor healing potion"]          = { tag = "skillup", label = "Doporuceno na skill-up",      note = "Nejlevnejsi 1-60; schovej si je na vyrobu Lesser Healing Potion (60-110)." },
            ["lesser healing potion"]         = { tag = "skillup", label = "Doporuceno na skill-up",      note = "Spotrebuje tve stare Minor Healing Potiony - nulova ztrata." },
            ["healing potion"]                = { tag = "skillup", label = "Doporuceno na skill-up",      note = "Idealni 110-140 a dobre se prodava na AH." },
            ["greater healing potion"]        = { tag = "profit",  label = "Dobre se prodava na AH",      note = "Skvely skill-up 155-185 i solidni prodej na AH." },
            ["elixir of agility"]             = { tag = "profit",  label = "Dobre se prodava na AH",      note = "Melee classy ho kupuji neustale na leveling i dungeony." },
            ["elixir of detect undead"]       = { tag = "skillup", label = "Nejlevnejsi skill-up",        note = "Vyuziva super levnou Arthas' Tears pro 230-250." },
            ["elixir of the mongoose"]        = { tag = "profit",  label = "TOP zisk na AH + Raid BiS",   note = "Jeden z nejvydelecnejsich receptu ve hre; klicovy pro melee DPS.", classes = { "WARRIOR", "ROGUE", "HUNTER", "DRUID" } },
            ["mighty rage potion"]            = { tag = "class",   label = "Uzitecne pro tvou classu",    note = "Povinny raid burst pro Warriory (Execute faze) + vyborny prodej na AH.", classes = { "WARRIOR" } },
            ["greater fire protection potion"]= { tag = "profit",  label = "TOP zisk pred raidem",        note = "Prodej v den resetu raidu (MC / BWL) za nejvyssi cenu." },
            ["transmute: arcanite"]           = { tag = "profit",  label = "Pasivni zisk (CD)",           note = "Vyuzej kazde 2 dny (prodej cooldownu nebo vlastni Lionheart Helm!)." },
            ["elixir of water breathing"]     = { tag = "skip",    label = "Nevyhodne - preskoc",         note = "Mala poptavka a drahy Blackmouth Oil se lepe hodi do Free Action Potionu." },
            ["swim speed potion"]             = { tag = "skip",    label = "Nevyhodne - preskoc",         note = "Swiftthistle setri radsi na Swiftness Potion nebo Thistle Tea." },
        },
    },

    blacksmithing = {
        id = "blacksmithing",
        name = "Blacksmithing",
        short = "BS",
        aliases = { "blacksmithing", "kovarstvi" },
        icon = "Interface\\Icons\\Trade_BlackSmithing",
        summary = "Vyroba epickeho Plate/Mail gearu (Lionheart Helm!), brousku na zbrane a imunity na Fear.",
        leveling = {
            { minSkill = 1,   maxSkill = 25,  itemId = 2862,  recipe = "Rough Sharpening Stone",       mats = "~30x Rough Stone",                                      tag = "skillup", note = "Skoro zadarmo, pouzij primo na vlastni zbran." },
            { minSkill = 25,  maxSkill = 65,  itemId = 3470,  recipe = "Rough Grinding Stone",         mats = "~50x Rough Stone (2x)",                                 tag = "skillup", note = "Schovej si vsechny Grinding Stones pro dalsi recepty!" },
            { minSkill = 65,  maxSkill = 75,  itemId = 2863,  recipe = "Coarse Sharpening Stone",      mats = "~15x Coarse Stone",                                     tag = "skillup", note = "Nejlevnejsi prechod bez plytvani Copper Bary." },
            { minSkill = 75,  maxSkill = 100, itemId = 3478,  recipe = "Coarse Grinding Stone / Runed Copper Belt", mats = "~40x Coarse Stone nebo ~250x Copper Bar",    tag = "skillup", note = "Grinding Stones schovej; Runed Copper Belt ma dobry pomer Copperu." },
            { minSkill = 100, maxSkill = 125, itemId = 15869, recipe = "Silver Skeleton Key / Rough Bronze Leggings", mats = "~120x Bronze Bar",                         tag = "skillup", note = "Vyhni se drahym zbranim, jed jen levne kusy brneni." },
            { minSkill = 125, maxSkill = 150, itemId = 3486,  recipe = "Heavy Grinding Stone",         mats = "~75x Heavy Stone (3x)",                                 tag = "profit",  note = "Heavy Grinding Stone se skvele prodava a usetri ti desitky Iron Baru!" },
            { minSkill = 150, maxSkill = 165, itemId = 6040,  recipe = "Golden Scale Bracers / Green Iron Leggings", mats = "~120x Iron Bar + Heavy Grinding Stone",     tag = "skillup", note = "Nevyrabej predrazene zelene mece na 150-165." },
            { minSkill = 165, maxSkill = 200, itemId = 3835,  recipe = "Green Iron Bracers -> Golden Scale Bracers", mats = "~200x Iron Bar / ~150x Steel Bar",          tag = "skillup", note = "Bracery stoji nejmene baru na 1 skill-up." },
            { minSkill = 200, maxSkill = 215, itemId = 7966,  recipe = "Solid Grinding Stone",         mats = "~80x Solid Stone (4x)",                                 tag = "profit",  note = "Solid Grinding Stones schovej na pozdejsi Mithril recepty." },
            { minSkill = 215, maxSkill = 250, itemId = 7969,  recipe = "Heavy Mithril Gauntlet -> Mithril Spurs", mats = "~240x Mithril Bar + Mageweave Cloth",          tag = "profit",  note = "Mithril Spurs (+4% rychlost mounta) se skvele prodavaji na AH!" },
            { minSkill = 250, maxSkill = 275, itemId = 12404, recipe = "Dense Sharpening Stone -> Thorium Bracers", mats = "~40x Dense Stone + ~200x Thorium Bar",       tag = "profit",  note = "Dense Sharpening Stone (+8 dmg) ma obrovskou poptavku u melee!" },
            { minSkill = 275, maxSkill = 300, itemId = 12424, recipe = "Imperial Plate Belt / Bracers -> Thorium Boots", mats = "~350x Thorium Bar + Rugged Leather",    tag = "skillup", note = "Imperial Plate recepty ziskas za Thorium Bary v Gadgetzanu (Derotain)." },
        },
        profit = {
            {
                name = "Elemental Sharpening Stone", itemId = 18262, yield = 1, skill = "300", demand = "EXTREMNI",
                why = "+2% Crit na zbran na 30 min - povinny raid consumable (drop z MC).",
                reagents = {
                    { id = 7067,  name = "Elemental Earth",     qty = 2 },
                    { id = 12365, name = "Dense Stone",         qty = 3 },
                },
            },
            {
                name = "Dense Sharpening Stone", itemId = 12404, yield = 1, skill = "250", demand = "VYSOKA",
                why = "+8 Melee Damage na zbran - stabilni denni prodej na AH.",
                reagents = {
                    { id = 12365, name = "Dense Stone",         qty = 1 },
                },
            },
            {
                name = "Mithril Spurs", itemId = 7969, yield = 1, skill = "215", demand = "VYSOKA",
                why = "+4% rychlost mounta na boty - kupuje kazdy cerstvy lvl 40 a 60.",
                reagents = {
                    { id = 3860,  name = "Mithril Bar",         qty = 4 },
                    { id = 7966,  name = "Solid Grinding Stone",qty = 3 },
                },
            },
            {
                name = "Lionheart Helm", itemId = 12640, yield = 1, skill = "300", demand = "EXTREMNI",
                why = "Absolutni BiS helma pro Fury Warriory po celou hru - obrovsky prodej / craft fee!",
                reagents = {
                    { id = 12359, name = "Thorium Bar",         qty = 80 },
                    { id = 12360, name = "Arcanite Bar",        qty = 12 },
                    { id = 12364, name = "Huge Emerald",        qty = 4 },
                    { id = 12361, name = "Blue Sapphire",       qty = 4 },
                },
            },
        },
        classTips = {
            ALL     = { "Dense Sharpening Stone / Weightstone a Mithril Spurs jsou uzitecne pro temer kazdeho." },
            WARRIOR = { "Cil c. 1: Armorsmith -> Lionheart Helm (+2% Hit, +2% Crit, +18 Str) a Glimmering Mithril Insignia (30s imunita na Fear!)." },
            PALADIN = { "Armorsmith ti da silny Plate gear na 60 a Mithril Spurs k bezplatnemu mountovi." },
            SHAMAN  = { "Enhancement: Elemental/Dense Weightstone na zbran a silne Mail kusy v mid-game." },
        },
        recipeTips = {
            ["rough sharpening stone"]    = { tag = "skillup", label = "Doporuceno na skill-up",   note = "Skoro zadarmo na start 1-25." },
            ["heavy grinding stone"]      = { tag = "skillup", label = "Doporuceno na skill-up",   note = "Usetri hromadu Iron Baru na 125-150 a schovej si je." },
            ["mithril spurs"]             = { tag = "profit",  label = "Dobre se prodava na AH",   note = "+4% rychlost mounta - velmi rychly prodej na AH." },
            ["dense sharpening stone"]    = { tag = "profit",  label = "Dobre se prodava na AH",   note = "+8 melee dmg; kupuji Warriori a Roguove pred kazdym raidem." },
            ["elemental sharpening stone"]= { tag = "profit",  label = "TOP raidovy vydelek",      note = "+2% Crit na 30 min - extremni poptavka v raidech." },
            ["lionheart helm"]            = { tag = "class",   label = "ABSOLUTE BiS pro Warriora",note = "Nejlepsi DPS helma ve hre (drzi az do Naxxramasu!).", classes = { "WARRIOR" } },
            ["glimmering mithril insignia"] = { tag = "class", label = "Uzitecne pro tvou classu", note = "Trinket davajici 30s imunitu na Fear - zlato v PvP i na Onyxii/Nefarianovi!", classes = { "WARRIOR", "PALADIN" } },
            ["copper claymore"]           = { tag = "skip",    label = "Nevyhodne - preskoc",      note = "Zbytecne zere moc Copper Baru na 1 bod skillu." },
            ["bronze warhammer"]          = { tag = "skip",    label = "Nevyhodne - preskoc",      note = "Drahe suroviny - radsi delej Grinding Stones nebo Bracers." },
        },
    },

    engineering = {
        id = "engineering",
        name = "Engineering",
        short = "ENG",
        aliases = { "engineering", "inzenyrstvi" },
        icon = "Interface\\Icons\\Trade_Engineering",
        summary = "Absolutni #1 PvE i PvP profese! Goblin Sapper Charge, Dense Dynamite, Battle Chicken a Iron Grenades.",
        leveling = {
            { minSkill = 1,   maxSkill = 40,  itemId = 4357,  recipe = "Rough Blasting Powder",        mats = "~60x Rough Stone",                                      tag = "skillup", note = "Schovej si vsechen prach pro Rough Dynamite!" },
            { minSkill = 40,  maxSkill = 50,  itemId = 4359,  recipe = "Handful of Copper Bolts",      mats = "~20x Copper Bar",                                       tag = "skillup", note = "Schovej si Bolts na dalsi soucastky." },
            { minSkill = 50,  maxSkill = 75,  itemId = 6219,  recipe = "Rough Copper Bomb / Arclight Spanner", mats = "~30x Copper Bar + Rough Blasting Powder + Linen", tag = "skillup", note = "Arclight Spanner potrebujes povinne jako nastroj!" },
            { minSkill = 75,  maxSkill = 95,  itemId = 4364,  recipe = "Coarse Blasting Powder",       mats = "~40x Coarse Stone",                                     tag = "skillup", note = "Schovej si prach na pozdejsi vybusniny." },
            { minSkill = 95,  maxSkill = 125, itemId = 4371,  recipe = "Silver Contact -> Bronze Tube",mats = "~20x Silver Bar + ~60x Bronze Bar",                     tag = "profit",  note = "Bronze Tube je questovy item (Duskwood) - dobre se prodava na AH!" },
            { minSkill = 125, maxSkill = 150, itemId = 4377,  recipe = "Heavy Blasting Powder -> Whirring Bronze Gizmo", mats = "~50x Heavy Stone + ~60x Bronze Bar + Wool", tag = "skillup", note = "Schovej Heavy Blasting Powder na Iron Grenades!" },
            { minSkill = 150, maxSkill = 175, itemId = 10558, recipe = "Gold Power Core -> Iron Strut",mats = "~15x Gold Bar + ~40x Iron Bar",                         tag = "skillup", note = "Potrebujes take Gyromatic Micro-Adjustor (175)." },
            { minSkill = 175, maxSkill = 195, itemId = 10505, recipe = "Solid Blasting Powder",        mats = "~60x Solid Stone (2x)",                                 tag = "skillup", note = "Zaklad pro Goblin Sapper Charge i Iron Grenades." },
            { minSkill = 195, maxSkill = 215, itemId = 10560, recipe = "Mithril Tube -> Unstable Trigger", mats = "~90x Mithril Bar + Mageweave + Solid Powder",       tag = "skillup", note = "Vsechny soucastky vyuzijes pri 215-250." },
            { minSkill = 215, maxSkill = 250, itemId = 10562, recipe = "Mithril Casing -> Hi-Explosive Bomb", mats = "~120x Mithril Bar + Solid Blasting Powder",        tag = "skillup", note = "Na 200 si vyber Goblin (Sapper Charge) nebo Gnomish (Battle Chicken)!" },
            { minSkill = 250, maxSkill = 260, itemId = 15992, recipe = "Dense Blasting Powder",        mats = "~40x Dense Stone (2x)",                                 tag = "profit",  note = "Zaklad pro Dense Dynamite." },
            { minSkill = 260, maxSkill = 300, itemId = 15994, recipe = "Thorium Widget -> Thorium Shells / Dense Dynamite", mats = "~240x Thorium Bar + Runecloth",    tag = "profit",  note = "Thorium Shells a Dense Dynamite se prodavaji za zlato!" },
        },
        profit = {
            {
                name = "Goblin Sapper Charge", itemId = 10646, yield = 1, skill = "205", demand = "EXTREMNI",
                why = "Povinny AoE raid burst pro vsechny speedruny a boss fighty (MC/BWL/AQ40).",
                reagents = {
                    { id = 4338,  name = "Mageweave Cloth",       qty = 1 },
                    { id = 10505, name = "Solid Blasting Powder", qty = 3 },
                    { id = 10560, name = "Unstable Trigger",      qty = 1 },
                },
            },
            {
                name = "Dense Dynamite", itemId = 18641, yield = 2, skill = "250", demand = "EXTREMNI",
                why = "Vyrobi 2 ks najednou z levneho Dense Stone + Runecloth - vysoka raidova spotreba.",
                reagents = {
                    { id = 15992, name = "Dense Blasting Powder", qty = 2 },
                    { id = 14047, name = "Runecloth",             qty = 3 },
                },
            },
            {
                name = "Thorium Shells (200x)", itemId = 15997, yield = 200, skill = "285", demand = "VYSOKA",
                why = "Nejlepsi naboje pro Huntery (lze menit za sipy v IF/Orgrimmaru).",
                reagents = {
                    { id = 12359, name = "Thorium Bar",           qty = 2 },
                    { id = 15992, name = "Dense Blasting Powder", qty = 1 },
                },
            },
            {
                name = "Iron Grenade (3x)", itemId = 4390, yield = 3, skill = "175", demand = "VYSOKA",
                why = "3s AoE stun za par stribrnych - stale zadane PvP hraci (vyrobi 3 ks!).",
                reagents = {
                    { id = 3575,  name = "Iron Bar",              qty = 1 },
                    { id = 4377,  name = "Heavy Blasting Powder", qty = 1 },
                    { id = 4306,  name = "Silk Cloth",            qty = 1 },
                },
            },
        },
        classTips = {
            ALL     = { "Pro maximalni PvE DPS: zacni Gnomish (vyrob Gnomish Battle Chicken!), pak preuc na Goblin kvuli Goblin Sapper Charge!" },
            WARRIOR = { "Goblin Sapper Charge + Dense Dynamite + Gnomish Battle Chicken (+5% attack speed cele melee parte!) = povinny endgame standard." },
            ROGUE   = { "Iron Grenade + Goblin Sapper Charge + Gnomish Net-o-Matic v PvP." },
            HUNTER  = { "Vlastni Thorium Shells, Sniper Scope (+7 dmg) a Feign Death + Jumper Cables XL na zachranu raidu!" },
            MAGE    = { "Goblin Sapper Charge pro masivni AoE burst + Ice Reflector v PvP." },
            PRIEST  = { "Goblin Jumper Cables XL a Frost/Shadow Reflector do PvP." },
            PALADIN = { "Goblin Sapper Charge (AoE threat pro Prot!) a Iron Grenade pro stun v PvP." },
            SHAMAN  = { "Iron Grenade + Goblin Rocket Boots na mobilitu v PvP." },
            WARLOCK = { "Shadow/Frost Reflector a Iron Grenade pro kontrolu melee v PvP." },
            DRUID   = { "Dense Dynamite (lze hazet pri powershiftu/pullu) a Battle Chicken pro melee partu." },
        },
        recipeTips = {
            ["goblin sapper charge"]     = { tag = "class",   label = "TOP PvE/PvP povinnost!",     note = "Okamzity AoE burst bez GCD - nejlepsi engineering recept ve hre." },
            ["gnomish battle chicken"]   = { tag = "class",   label = "Raid BiS trinket!",          note = "Squawk buff dava +5% attack speed cele tvoji 5clenne melee skupine!" },
            ["dense dynamite"]           = { tag = "profit",  label = "Dobre se prodava na AH",     note = "Levny Dense Stone + Runecloth -> skvely skill-up 250-285 i vydelek." },
            ["iron grenade"]             = { tag = "class",   label = "Top PvP / solo utility",     note = "3s AoE stun a preruseni castu - nos je vzdy u sebe!" },
            ["bronze tube"]              = { tag = "profit",  label = "Quest item - prodej na AH",  note = "Hraci ho kupuji do questu v Duskwoodu za dobrou cenu." },
            ["thorium shells"]           = { tag = "profit",  label = "Dobre se prodava na AH",     note = "Hunteri je potrebuji kazdy tyden do raidu." },
            ["target dummy"]             = { tag = "skillup", label = "Uzitecne pri levelingu",     note = "Zachrani ti zivot pri spatnem pullu - vytauntuje moby." },
            ["mechanical squirrel box"]  = { tag = "skip",    label = "Nevyhodne - preskoc",        note = "Malachite je zbytecne drahy na 1 skill-up." },
        },
    },

    leatherworking = {
        id = "leatherworking",
        name = "Leatherworking",
        short = "LW",
        aliases = { "leatherworking", "kozeluzstvi" },
        icon = "Interface\\Icons\\Trade_LeatherWorking",
        summary = "Vyroba Devilsaur Pre-Raid BiS setu (+2% Hit!), Hide of the Wild a Cured Rugged Hide cooldownu.",
        leveling = {
            { minSkill = 1,   maxSkill = 55,  itemId = 2304,  recipe = "Light Armor Kit -> Handstitched Leather Cloak", mats = "~70x Light Leather",                   tag = "skillup", note = "Armor Kity pouzij rovnou na svou zbroj (+8 Armor)." },
            { minSkill = 55,  maxSkill = 100, itemId = 4246,  recipe = "Embossed Leather Gloves -> Fine Leather Belt",  mats = "~140x Light Leather + Coarse Thread",  tag = "skillup", note = "Fine Leather Belt se pak recykluje do dalsich receptu." },
            { minSkill = 100, maxSkill = 135, itemId = 4233,  recipe = "Cured Medium Hide -> Dark Leather Boots",       mats = "~90x Medium Leather + Salt",           tag = "skillup", note = "Schovej si Cured Medium Hide na 135-150." },
            { minSkill = 135, maxSkill = 155, itemId = 4265,  recipe = "Dark Leather Pants -> Heavy Armor Kit",         mats = "~80x Heavy Leather",                   tag = "skillup", note = "Heavy Armor Kit je nejlevnejsi vstup do Heavy Leather." },
            { minSkill = 155, maxSkill = 180, itemId = 4250,  recipe = "Cured Heavy Hide -> Hillman's Shoulders",       mats = "~100x Heavy Leather + Salt",           tag = "skillup", note = "Hillman's Shoulders stoji jen 4x Heavy Leather." },
            { minSkill = 180, maxSkill = 205, itemId = 7378,  recipe = "Barbaric Shoulders -> Dusky Bracers",           mats = "~160x Heavy Leather",                  tag = "skillup", note = "Dusky Bracers (16x Heavy) jsou spolehlive az do 205." },
            { minSkill = 205, maxSkill = 235, itemId = 8176,  recipe = "Thick Armor Kit -> Nightscape Headband",        mats = "~180x Thick Leather",                  tag = "skillup", note = "Nightscape Headband / Tunic maji nejlepsi cenu za 1 bod." },
            { minSkill = 235, maxSkill = 265, itemId = 15083, recipe = "Nightscape Pants -> Wicked Leather Gauntlets",  mats = "~240x Thick Leather -> Rugged Leather",tag = "skillup", note = "Na 250 udelej Salt Shaker (Engineering) pro Cured Rugged Hide!" },
            { minSkill = 265, maxSkill = 300, itemId = 15086, recipe = "Wicked Leather Bracers -> Wicked Leather Headband", mats = "~350x Rugged Leather + Rune Thread", tag = "skillup", note = "Wicked Leather Headband (12x Rugged) te vytahne az na 300." },
        },
        profit = {
            {
                name = "Devilsaur Gauntlets", itemId = 15063, yield = 1, skill = "290", demand = "EXTREMNI",
                why = "Tribal LW: povinny Pre-Raid BiS 2-set (+2% Hit!) pro Warriory, Roguy a Huntery!",
                reagents = {
                    { id = 8170,  name = "Rugged Leather",      qty = 30 },
                    { id = 15417, name = "Devilsaur Leather",   qty = 8 },
                    { id = 14341, name = "Rune Thread",         qty = 1 },
                },
            },
            {
                name = "Devilsaur Leggings", itemId = 15062, yield = 1, skill = "300", demand = "EXTREMNI",
                why = "Druhy kus Devilsaur 2-setu - obrovsky prodej na AH po celou hru.",
                reagents = {
                    { id = 8170,  name = "Rugged Leather",      qty = 30 },
                    { id = 15417, name = "Devilsaur Leather",   qty = 14 },
                    { id = 14341, name = "Rune Thread",         qty = 1 },
                },
            },
            {
                name = "Cured Rugged Hide (Salt Shaker)", itemId = 15407, yield = 1, skill = "250", demand = "VYSOKA",
                why = "Cisty pasivni zisk na 3-dennim cooldownu (Rugged Hide + Refined Deeprock Salt)!",
                reagents = {
                    { id = 8171,  name = "Rugged Hide",         qty = 1 },
                    { id = 8150,  name = "Deeprock Salt",       qty = 1 },
                },
            },
            {
                name = "Hide of the Wild", itemId = 18510, yield = 1, skill = "300", demand = "VYSOKA",
                why = "Tribal LW: BiS healersky plast az do BWL/AQ40 - vysoka marze.",
                reagents = {
                    { id = 8170,  name = "Rugged Leather",      qty = 30 },
                    { id = 12803, name = "Living Essence",      qty = 12 },
                    { id = 7080,  name = "Essence of Water",    qty = 10 },
                    { id = 15407, name = "Cured Rugged Hide",   qty = 3 },
                },
            },
        },
        classTips = {
            ALL     = { "Na 250 kup Salt Shaker z AH a kazde 3 dny vyrob Cured Rugged Hide za zlato." },
            WARRIOR = { "Devilsaur 2-set (+2% Hit, +2% Crit) je zakladni Pre-Raid BiS na 60." },
            ROGUE   = { "Tribal LW -> Devilsaur Gauntlets + Leggings (+2% Hit) jsou povinnost na 60!" },
            HUNTER  = { "Devilsaur 2-set + Dragonscale LW pro Mail kusy." },
            DRUID   = { "Tribal LW -> Wolfshead Helm (Feral powershifting BiS celou hru!) a Hide of the Wild (Resto)." },
            SHAMAN  = { "Hide of the Wild (Resto) nebo Dragonscale Mail gear (Enhancement)." },
        },
        recipeTips = {
            ["devilsaur gauntlets"]  = { tag = "profit",  label = "TOP zisk + Pre-Raid BiS",   note = "Jeden z nejziskovejsich craftu v celem Classicu.", classes = { "WARRIOR", "ROGUE", "HUNTER", "DRUID" } },
            ["devilsaur leggings"]   = { tag = "profit",  label = "TOP zisk + Pre-Raid BiS",   note = "S rukavicemi dava +2% Hit set bonus!", classes = { "WARRIOR", "ROGUE", "HUNTER", "DRUID" } },
            ["wolfshead helm"]       = { tag = "class",   label = "ABSOLUTE BiS pro Feral",    note = "+20 Energy pri vstupu do Cat Form - BiS po celou hru pro Feral Druida!", classes = { "DRUID" } },
            ["hide of the wild"]     = { tag = "profit",  label = "TOP Healer BiS na AH",      note = "+42 Healing plast - kazdy healer ho kupuje na 60.", classes = { "PRIEST", "PALADIN", "SHAMAN", "DRUID" } },
            ["heavy armor kit"]      = { tag = "skillup", label = "Doporuceno na skill-up",    note = "Levny a cisty skill-up bez extra prisad." },
            ["nightscape headband"]  = { tag = "skillup", label = "Doporuceno na skill-up",    note = "Nejlepsi pomer Thick Leather / bod na 205-230." },
            ["murloc scale belt"]    = { tag = "skip",    label = "Nevyhodne - preskoc",       note = "Murloc Scales se spatne shaneji - radsi obycejnou kuzi." },
        },
    },

    tailoring = {
        id = "tailoring",
        name = "Tailoring",
        short = "TAI",
        aliases = { "tailoring", "krejcovstvi" },
        icon = "Interface\\Icons\\Trade_Tailoring",
        summary = "Bez zavislosti na sberne profesi! Batohy (Runecloth/Mooncloth Bag), Mooncloth CD a caster BiS roby.",
        leveling = {
            { minSkill = 1,   maxSkill = 50,  itemId = 2996,  recipe = "Bolt of Linen Cloth",          mats = "~160x Linen Cloth",                                     tag = "skillup", note = "Vsechny Bolty schovej na dalsi recepty." },
            { minSkill = 50,  maxSkill = 75,  itemId = 4307,  recipe = "Heavy Linen Gloves -> Reinforced Linen Cape", mats = "~45x Bolt of Linen Cloth",               tag = "skillup", note = "Vyuzijes vyrobene Bolty, zadny odpad." },
            { minSkill = 75,  maxSkill = 105, itemId = 2997,  recipe = "Bolt of Woolen Cloth",         mats = "~140x Wool Cloth",                                      tag = "skillup", note = "Nejlevnejsi skok 75-105." },
            { minSkill = 105, maxSkill = 125, itemId = 10047, recipe = "Simple Kilt / Double-stitched Woolen Shoulders", mats = "~45x Bolt of Woolen Cloth",           tag = "skillup", note = "Rychly skill-up nez otevres Silk." },
            { minSkill = 125, maxSkill = 145, itemId = 4305,  recipe = "Bolt of Silk Cloth",           mats = "~200x Silk Cloth",                                      tag = "skillup", note = "Silk pada vsude v Scarlet Monastery." },
            { minSkill = 145, maxSkill = 175, itemId = 7050,  recipe = "Azure Silk Hood -> Silk Headband", mats = "~90x Bolt of Silk Cloth + Blue Dye",               tag = "skillup", note = "Silk Headband stoji jen 3x Bolt of Silk (bez drahych barviv)." },
            { minSkill = 175, maxSkill = 205, itemId = 4339,  recipe = "Bolt of Mageweave -> Crimson Silk Vest", mats = "~240x Mageweave Cloth + Bolt of Silk",        tag = "skillup", note = "Mageweave pada masove v Tanaris/ZF." },
            { minSkill = 205, maxSkill = 250, itemId = 10024, recipe = "Black Mageweave Vest / Gloves -> Headband", mats = "~160x Bolt of Mageweave",                  tag = "skillup", note = "Black Mageweave Headband stoji jen 3x Bolt az do 250!" },
            { minSkill = 250, maxSkill = 260, itemId = 14048, recipe = "Bolt of Runecloth",            mats = "~160x Runecloth",                                       tag = "skillup", note = "Runecloth je nejlevnejsi latka na 60." },
            { minSkill = 260, maxSkill = 280, itemId = 14046, recipe = "Runecloth Belt -> Runecloth Bag", mats = "~90x Bolt of Runecloth + Rugged Leather",            tag = "profit",  note = "Runecloth Bag (14-slot) se okamzite prodava na AH!" },
            { minSkill = 280, maxSkill = 300, itemId = 13866, recipe = "Runecloth Gloves -> Runecloth Headband", mats = "~120x Bolt of Runecloth",                     tag = "skillup", note = "Na 250 kup recept na Mooncloth (Winterspring) pro pasivni zisk!" },
        },
        profit = {
            {
                name = "Mooncloth (4-denni CD)", itemId = 14342, yield = 1, skill = "250", demand = "EXTREMNI",
                why = "2x Felcloth u Moonwellu = cisty pasivni zisk kazde 4 dny!",
                reagents = {
                    { id = 14256, name = "Felcloth",            qty = 2 },
                },
            },
            {
                name = "Mooncloth Bag (16-slot)", itemId = 14156, yield = 1, skill = "300", demand = "EXTREMNI",
                why = "Nejziskovejsi batoh na 60 - poptavka na kazdem altovi i mainovi.",
                reagents = {
                    { id = 14048, name = "Bolt of Runecloth",   qty = 4 },
                    { id = 14342, name = "Mooncloth",           qty = 1 },
                    { id = 14341, name = "Rune Thread",         qty = 1 },
                },
            },
            {
                name = "Runecloth Bag (14-slot)", itemId = 14046, yield = 1, skill = "260", demand = "VYSOKA",
                why = "Rychly obrat na AH po celou dobu serveru.",
                reagents = {
                    { id = 14048, name = "Bolt of Runecloth",   qty = 5 },
                    { id = 8170,  name = "Rugged Leather",      qty = 2 },
                    { id = 14341, name = "Rune Thread",         qty = 1 },
                },
            },
            {
                name = "Bloodvine Vest", itemId = 19682, yield = 1, skill = "300", demand = "EXTREMNI",
                why = "Nejlepsi caster Spell Hit roba v cele hre (+2% Spell Hit, +27 SP!).",
                reagents = {
                    { id = 19726, name = "Bloodvine",           qty = 3 },
                    { id = 14342, name = "Mooncloth",           qty = 4 },
                    { id = 14048, name = "Bolt of Runecloth",   qty = 4 },
                    { id = 14341, name = "Rune Thread",         qty = 2 },
                },
            },
        },
        classTips = {
            ALL     = { "Vlastni 14-slot a 16-slot batohy + pasivni vydelek z Mooncloth cooldownu." },
            MAGE    = { "Robe of the Archmage (BoP BiS na MC/BWL!) a Bloodvine 3-set (+2% Spell Crit bonus!)." },
            WARLOCK = { "Robe of the Void (BoP) a Bloodvine 3-set (absolutni BiS pro Shadow Bolt spam!)." },
            PRIEST  = { "Truefaith Vestments (BoP Healer BiS az do AQ40!) - nejlepsi duvod mit Tailoring." },
        },
        recipeTips = {
            ["mooncloth"]              = { tag = "profit",  label = "Pasivni zisk (4d CD)",      note = "Vyrob vzdy jakmile vyprsi cooldown u Moonwellu (Darnassus / Ashenvale / Felwood)." },
            ["runecloth bag"]          = { tag = "profit",  label = "Dobre se prodava na AH",    note = "14-slot batoh: vyborny skill-up 260-280 a okamzity prodej." },
            ["mooncloth bag"]          = { tag = "profit",  label = "TOP zisk na AH",            note = "16-slot batoh - stabilni poptavka po celou hru." },
            ["robe of the archmage"]   = { tag = "class",   label = "BoP BiS pro Maga!",         note = "Jedna z nejlepsich rob ve hre (+40 SP, +1% Crit, +mana use).", classes = { "MAGE" } },
            ["truefaith vestments"]    = { tag = "class",   label = "BoP BiS pro Priesta!",      note = "+73 Healing roba, ktera drzi az do AQ40!", classes = { "PRIEST" } },
            ["robe of the void"]       = { tag = "class",   label = "BoP BiS pro Warlocka!",     note = "+46 Shadow Damage + vlastni heal.", classes = { "WARLOCK" } },
            ["black mageweave headband"]= { tag = "skillup", label = "Doporuceno na skill-up",   note = "Nejlevnejsi 230-250 (jen 3x Bolt of Mageweave)." },
            ["spidersilk boots"]       = { tag = "skip",    label = "Nevyhodne - preskoc",       note = "Spider's Silk je zbytecne drahy - radsi Silk Headband." },
        },
    },

    enchanting = {
        id = "enchanting",
        name = "Enchanting",
        short = "ENC",
        aliases = { "enchanting", "okouzlovani" },
        icon = "Interface\\Icons\\Trade_Engraving",
        isCraftFrame = true,
        summary = "Disenchant zelenych dropu za zlato a top endgame enchanty (Crusader, +15 Agility, +30 Spell Power).",
        leveling = {
            { minSkill = 1,   maxSkill = 50,  itemId = 6218,  recipe = "Runed Copper Rod -> Enchant Bracer: Minor Health", mats = "~50x Strange Dust",             tag = "skillup", note = "Prvnich 50 bodu muzes vyexpit ciste pres Disenchanting!" },
            { minSkill = 50,  maxSkill = 90,  itemId = 10940, recipe = "Enchant Bracer: Minor Health / Stamina", mats = "~50x Strange Dust",                         tag = "skillup", note = "Enchantuj dokola jeden a ten samy Bracer v bagu." },
            { minSkill = 90,  maxSkill = 135, itemId = 11288, recipe = "Runed Silver Rod -> Greater Magic Wand", mats = "~60x Strange Dust + 30x Soul Dust",        tag = "profit",  note = "Greater Magic Wand (lvl 13) se prodava na AH za 1-3g!" },
            { minSkill = 135, maxSkill = 155, itemId = 11083, recipe = "Enchant Bracer: Lesser Stamina",     mats = "~45x Soul Dust",                                tag = "skillup", note = "Staci jen Soul Dust - nevyhazuj drahe Essence!" },
            { minSkill = 155, maxSkill = 185, itemId = 11130, recipe = "Runed Golden Rod -> Enchant Bracer: Lesser Strength", mats = "~60x Soul Dust",               tag = "skillup", note = "Vzdy si vyrob novy Rod na 100 / 150 / 200 / 290." },
            { minSkill = 185, maxSkill = 220, itemId = 11137, recipe = "Enchant Bracer: Strength -> Cloak: Greater Defense", mats = "~100x Vision Dust",             tag = "skillup", note = "Vision Dust byva na AH levny z 40kovych dungeonu." },
            { minSkill = 220, maxSkill = 250, itemId = 11176, recipe = "Enchant Gloves: Agility -> Bracer: Greater Stamina", mats = "~140x Vision/Dream Dust",       tag = "skillup", note = "Bracer: Greater Stamina drzi zlute az k 265." },
            { minSkill = 250, maxSkill = 285, itemId = 16204, recipe = "Enchant Shield: Greater Stamina -> Bracer: Superior Stamina", mats = "~160x Dream/Illusion Dust", tag = "skillup", note = "Recept Bracer: Superior Stamina koupis v Moonglade (Lorelae)." },
            { minSkill = 285, maxSkill = 300, itemId = 16207, recipe = "Enchant Cloak: Superior Defense -> Runed Arcanite Rod", mats = "~120x Illusion Dust + Arcanite Rod", tag = "profit", note = "Na 290 vyrob Runed Arcanite Rod - odemkne vsechny raid enchanty!" },
        },
        profit = {
            {
                name = "Greater Magic Wand", itemId = 11288, yield = 1, skill = "70", demand = "VYSOKA",
                why = "Priesti, Magove a Warloci kupuji na lvl 13 okamzite - vyborny zisk uz na nizkem skillu!",
                reagents = {
                    { id = 11291, name = "Star Wood",           qty = 1 },
                    { id = 10939, name = "Greater Magic Essence", qty = 1 },
                },
            },
            {
                name = "Lesser Magic Wand", itemId = 11287, yield = 1, skill = "10", demand = "VYSOKA",
                why = "Koupis za par stribrnych suroviny a prodas na AH casterum na lvl 5.",
                reagents = {
                    { id = 4470,  name = "Simple Wood",         qty = 1 },
                    { id = 10938, name = "Lesser Magic Essence",qty = 1 },
                },
            },
            {
                name = "Enchant Weapon - Crusader (sluzba)", itemId = nil, yield = 1, skill = "300", demand = "EXTREMNI",
                why = "Absolutni BiS melee enchant (+100 Str proc). Sleduj zive naklady surovin + uctuj 10-20g dysko!",
                reagents = {
                    { id = 14344, name = "Large Brilliant Shard", qty = 4 },
                    { id = 12811, name = "Righteous Orb",         qty = 2 },
                },
            },
            {
                name = "Enchant Weapon - Spell Power (+30)", itemId = nil, yield = 1, skill = "300", demand = "EXTREMNI",
                why = "MC drop recept - vysoke poplatky za enchant (+15-30g nad cenu surovin)!",
                reagents = {
                    { id = 14344, name = "Large Brilliant Shard",   qty = 4 },
                    { id = 16203, name = "Greater Eternal Essence", qty = 12 },
                    { id = 7078,  name = "Essence of Fire",         qty = 4 },
                    { id = 7080,  name = "Essence of Water",        qty = 4 },
                    { id = 7082,  name = "Essence of Air",          qty = 4 },
                },
            },
            {
                name = "Enchant Boots - Minor Speed (sluzba)", itemId = nil, yield = 1, skill = "225", demand = "VYSOKA",
                why = "+8% rychlost behu - chce to kazdy hrac pri levelingu i v raidech.",
                reagents = {
                    { id = 11138, name = "Small Radiant Shard", qty = 1 },
                    { id = 7909,  name = "Aquamarine",          qty = 1 },
                    { id = 11134, name = "Lesser Nether Essence", qty = 1 },
                },
            },
        },
        classTips = {
            ALL     = { "Enchant Boots: Minor Speed (+8% rychlost behu) je nejlepsi leveling enchant pro kazdou classu!" },
            WARRIOR = { "Crusader na obe zbrane + Superior Strength (+9 Str) na zapesti." },
            ROGUE   = { "Crusader (MH) + +15 Agility / Crusader (OH) + Greater Agility (+7) na ruce." },
            MAGE    = { "+30 Spell Power na zbran + +4 All Stats na hrud." },
            PRIEST  = { "Na lvl 5 a 13 si vyrob Lesser/Greater Magic Wand; na 60 +55 Healing na zbran." },
        },
        recipeTips = {
            ["enchant weapon - crusader"]       = { tag = "profit",  label = "TOP raidovy vydelek!",     note = "BiS melee enchant (+100 Str proc + heal) - vysoke dysko od hracu." },
            ["enchant boots - minor speed"]     = { tag = "class",   label = "Must-have pro kazdeho!",   note = "+8% rychlost behu usetri hodiny pri levelingu i v raidech." },
            ["lesser magic wand"]               = { tag = "profit",  label = "Dobre se prodava na AH",   note = "Rychly vydelek uz od skillu 10 (Priesti/Magove na lvl 5)." },
            ["greater magic wand"]              = { tag = "profit",  label = "Dobre se prodava na AH",   note = "Skvely zisk na skillu 70 (lvl 13 casteri)." },
            ["enchant bracer - minor health"]   = { tag = "skillup", label = "Doporuceno na skill-up",   note = "Jen 1x Strange Dust - idealni na zacatek." },
            ["enchant bracer - lesser stamina"] = { tag = "skillup", label = "Doporuceno na skill-up",   note = "Cisty Soul Dust bez drahych Essenci." },
            ["enchant bracer - superior stamina"]= { tag = "skillup", label = "Doporuceno na skill-up",  note = "Nejlevnejsi cesta na 265-285 (jen Illusion Dust)." },
            ["enchant weapon - fiery weapon"]   = { tag = "profit",  label = "Dobre se prodava na AH",   note = "Milovany twink a leveling enchant - vyborny zisk." },
            ["enchant weapon - demonslaying"]   = { tag = "skip",    label = "Nevyhodne - preskoc",      note = "Drahy Elixir of Demonslaying + nizka poptavka." },
        },
    },

    cooking = {
        id = "cooking",
        name = "Cooking",
        short = "COO",
        aliases = { "cooking", "vareni" },
        icon = "Interface\\Icons\\INV_Misc_Food_15",
        summary = "Sekundarni profese bez zabrani slotu: +Str/+Sta/+MP5 raid jidlo a Thistle Tea pro Roguy!",
        leveling = {
            { minSkill = 1,   maxSkill = 40,  itemId = 1113,  recipe = "Spice Bread",                  mats = "~45x Simple Flour + Mild Spices (od vendora!)",       tag = "skillup", note = "Vse koupis primo u Cooking vendora za par medaku!" },
            { minSkill = 40,  maxSkill = 85,  itemId = 6890,  recipe = "Smoked Bear Meat / Boiled Clams", mats = "~50x Bear Meat nebo Clam Meat",                    tag = "skillup", note = "Levne maso z bezneho questovani." },
            { minSkill = 85,  maxSkill = 130, itemId = 12209, recipe = "Crab Cake / Lean Wolf Steak",  mats = "~55x Crawler Meat / Lean Wolf Flank",                 tag = "skillup", note = "Lean Wolf Steak ma vybornou dostupnost v Duskwoodu/Ashenvale." },
            { minSkill = 130, maxSkill = 175, itemId = 3665,  recipe = "Curiously Tasty Omelet",       mats = "~50x Raptor Egg (Arathi / Barrens)",                  tag = "skillup", note = "Raptor Eggs padaji hodne a recept je levny." },
            { minSkill = 175, maxSkill = 225, itemId = 12210, recipe = "Roast Raptor / Spider Sausage",mats = "~60x Raptor Flesh nebo White Spider Meat",            tag = "skillup", note = "Na 225 spln rychly quest Clamlette Surprise v Gadgetzanu!" },
            { minSkill = 225, maxSkill = 275, itemId = 18045, recipe = "Monster Omelet / Tender Wolf Steak", mats = "~60x Giant Egg nebo Tender Wolf Meat",          tag = "profit",  note = "Tender Wolf Steak (+12 Sta/Spi) se dobre prodava." },
            { minSkill = 275, maxSkill = 300, itemId = 20452, recipe = "Smoked Desert Dumplings / Nightfin Soup", mats = "~30x Sandworm Meat nebo Raw Nightfin Snapper", tag = "profit", note = "Smoked Desert Dumplings (+20 Strength!) jsou absolutni melee raid BiS!" },
        },
        profit = {
            {
                name = "Smoked Desert Dumplings", itemId = 20452, yield = 1, skill = "285", demand = "EXTREMNI",
                why = "+20 Strength na 15 min - nejlepsi raidove jidlo pro Warriory a Roguy!",
                reagents = {
                    { id = 20424, name = "Sandworm Meat",       qty = 1 },
                    { id = 3713,  name = "Soothing Spices",     qty = 1 },
                },
            },
            {
                name = "Nightfin Soup", itemId = 13931, yield = 1, skill = "250", demand = "VYSOKA",
                why = "+8 MP5 na 10 min - povinne jidlo pro kazdeho healera v raidech.",
                reagents = {
                    { id = 13759, name = "Raw Nightfin Snapper", qty = 1 },
                    { id = 159,   name = "Refreshing Spring Water", qty = 1 },
                },
            },
            {
                name = "Grilled Squid", itemId = 13928, yield = 1, skill = "240", demand = "VYSOKA",
                why = "+10 Agility na 10 min - BiS jidlo pro Huntery a Roguy.",
                reagents = {
                    { id = 13755, name = "Winter Squid",        qty = 1 },
                    { id = 3713,  name = "Soothing Spices",     qty = 1 },
                },
            },
            {
                name = "Savory Deviate Delight", itemId = 6657, yield = 1, skill = "85", demand = "VYSOKA",
                why = "Pirat / Ninja transformace - prodava se na AH za silene ceny!",
                reagents = {
                    { id = 6522,  name = "Deviate Fish",        qty = 1 },
                    { id = 2678,  name = "Mild Spices",         qty = 1 },
                },
            },
        },
        classTips = {
            ALL     = { "Cooking nezabira primarni slot profese - vyplati se uplne kazdemu!" },
            WARRIOR = { "Smoked Desert Dumplings (+20 Str) nebo Blessed Sunfruit (+10 Str)." },
            ROGUE   = { "Thistle Tea (okamzitych +100 Energy!) a Smoked Desert Dumplings (+20 Str)." },
            HUNTER  = { "Grilled Squid (+10 Agi) a levne jidlo pro krmeni peta." },
            PRIEST  = { "Nightfin Soup (+8 MP5) pro dlouhe raid souboje." },
            PALADIN = { "Nightfin Soup (+8 MP5) pro Holy v raidech." },
            SHAMAN  = { "Nightfin Soup (+8 MP5) pro Chain Heal." },
            DRUID   = { "Nightfin Soup (Resto) / Smoked Desert Dumplings (Feral)." },
        },
        recipeTips = {
            ["spice bread"]             = { tag = "skillup", label = "Nejlevnejsi start 1-40",    note = "Suroviny koupis primo u vendora vedle trenera." },
            ["smoked desert dumplings"] = { tag = "profit",  label = "TOP Raid BiS + Zisk!",      note = "+20 Strength! Vysoka poptavka pred kazdym raidem.", classes = { "WARRIOR", "ROGUE", "PALADIN", "DRUID" } },
            ["nightfin soup"]           = { tag = "profit",  label = "TOP Healer BiS na AH",      note = "+8 MP5 pro healery a castery.", classes = { "PRIEST", "PALADIN", "SHAMAN", "DRUID", "MAGE" } },
            ["thistle tea"]             = { tag = "class",   label = "Povinny Rogue burst!",      note = "+100 Energy okamzite (5 min CD) - absolutni zaklad pro Rogue!", classes = { "ROGUE" } },
            ["grilled squid"]           = { tag = "profit",  label = "Dobre se prodava na AH",    note = "+10 Agility pro Huntery a Roguy.", classes = { "HUNTER", "ROGUE" } },
            ["savory deviate delight"]  = { tag = "profit",  label = "Vyborny zisk na AH",        note = "Ziskovy kultovni recept z Barrens (Wailing Caverns)." },
        },
    },

    firstaid = {
        id = "firstaid",
        name = "First Aid",
        short = "FA",
        aliases = { "first aid", "prvni pomoc" },
        icon = "Interface\\Icons\\Spell_Holy_SealOfSacrifice",
        summary = "Absolutni povinnost pro Warriory, Roguy a Huntery! Nulove cekani na HP pri levelingu a zachrana v raidech.",
        leveling = {
            { minSkill = 1,   maxSkill = 40,  itemId = 1251,  recipe = "Linen Bandage",                mats = "~45x Linen Cloth",                                      tag = "skillup", note = "Zacni hned na lvl 5 - usetri ti stovky stribrnych za jidlo." },
            { minSkill = 40,  maxSkill = 80,  itemId = 2581,  recipe = "Heavy Linen Bandage",          mats = "~90x Linen Cloth (2x)",                                 tag = "skillup", note = "Rychly skill-up na 80." },
            { minSkill = 80,  maxSkill = 115, itemId = 3530,  recipe = "Wool Bandage",                 mats = "~40x Wool Cloth",                                       tag = "skillup", note = "Wool pada masove v Deadmines / Wailing Caverns / SFK." },
            { minSkill = 115, maxSkill = 150, itemId = 3531,  recipe = "Heavy Wool Bandage",           mats = "~80x Wool Cloth (2x)",                                  tag = "skillup", note = "Na 125 kup knihu Expert First Aid (Arathi / Dustwallow Marsh)!" },
            { minSkill = 150, maxSkill = 180, itemId = 6450,  recipe = "Silk Bandage",                 mats = "~35x Silk Cloth",                                       tag = "skillup", note = "Silk z Scarlet Monastery a Hillsbradu." },
            { minSkill = 180, maxSkill = 210, itemId = 6451,  recipe = "Heavy Silk Bandage",           mats = "~70x Silk Cloth (2x)",                                  tag = "skillup", note = "Knihu Heavy Silk Bandage kup tamtez (Stromgarde / Brackenwall)." },
            { minSkill = 210, maxSkill = 240, itemId = 8544,  recipe = "Mageweave Bandage",            mats = "~35x Mageweave Cloth",                                  tag = "skillup", note = "Na 225 a lvl 35 spln quest Triage (Theramore / Hammerfall)!" },
            { minSkill = 240, maxSkill = 260, itemId = 8545,  recipe = "Heavy Mageweave Bandage",      mats = "~45x Mageweave Cloth (2x)",                             tag = "skillup", note = "Odemkne se hned po dokonceni questu Triage." },
            { minSkill = 260, maxSkill = 290, itemId = 14529, recipe = "Runecloth Bandage",            mats = "~35x Runecloth",                                        tag = "skillup", note = "Rychla cesta ke 300." },
            { minSkill = 290, maxSkill = 300, itemId = 14530, recipe = "Heavy Runecloth Bandage",      mats = "~25x Runecloth (2x)",                                   tag = "class",   note = "Leci 2000 HP za 8 sekund - povinnost v kazdem raidu i PvP!" },
        },
        profit = {
            {
                name = "Heavy Runecloth Bandage", itemId = 14530, yield = 1, skill = "290", demand = "VYSOKA",
                why = "Pokud je 2x Runecloth levnejsi nez vendor cena 40s (nebo AH cena), vydelavas ciste zlato bez rizika!",
                vendorPrice = 4000,
                reagents = {
                    { id = 14047, name = "Runecloth",           qty = 2 },
                },
            },
            {
                name = "Powerful Anti-Venom", itemId = 19440, yield = 1, skill = "300", demand = "STREDNI",
                why = "Cisti jedy v ZG a AQ40 (Viscidus) - stale zadane pred raidy.",
                reagents = {
                    { id = 19441, name = "Huge Venom Sac",      qty = 1 },
                },
            },
        },
        classTips = {
            ALL     = { "Na 125 kup knihu Expert First Aid (Aliance: Stromgarde Keep, Horda: Brackenwall Village). Na 225 spln quest Triage!" },
            WARRIOR = { "Nezbytna nutnost! Bandaz po kazdem 2. mobovi zrychli tvuj leveling o 30-40%." },
            ROGUE   = { "Gouge / Blind -> Heavy Runecloth Bandage uprostred boje te zachrani v PvE i PvP." },
            HUNTER  = { "Vyleci tebe i peta bez cekani na jidlo." },
        },
        recipeTips = {
            ["linen bandage"]           = { tag = "skillup", label = "Doporuceno na skill-up",   note = "Zaklad 1-40 - pouzivej hned v boji." },
            ["heavy silk bandage"]      = { tag = "skillup", label = "Doporuceno na skill-up",   note = "Skvele leceni na lvl 30-40." },
            ["heavy runecloth bandage"] = { tag = "class",   label = "Povinny endgame standard!",note = "2000 HP za 8s zdarma - nos vzdy minimalne 2 stacky do raidu!" },
            ["powerful anti-venom"]     = { tag = "class",   label = "Uzitecne do ZG / AQ40",    note = "Okamzite cisti jedy bez pomoci healera." },
        },
    },
}
