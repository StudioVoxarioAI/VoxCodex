-- VoxCodex - Data\ClassBuilds.lua (StudioVoxario)
-- Kompletni buildy, Talent Roadmapy (10-60), Leveling upgrady (1-50), BiS Gear (60)
-- a Tahaky pro VSECHNY tridy Classic / WoW Forever (1.60.1 / 1.60.2)
-- 100% ciste ASCII

VoxCodexNS = VoxCodexNS or {}
local NS = VoxCodexNS
NS.Data = NS.Data or {}
NS.Data.Builds = NS.Data.Builds or {}

-- Doplneni metadat pro Warriora (definovaneho v Data.lua)
if NS.Data.Builds["WARRIOR"] then
    local w = NS.Data.Builds["WARRIOR"]
    w.modeOrder = {
        { id = "arms_lvl", label = "2H Arms Leveling", width = 132 },
        { id = "fury_lvl", label = "DW Fury Leveling", width = 132 },
        { id = "pve_60",   label = "PvE Raid 60",      width = 104 },
        { id = "pvp_60",   label = "PvP Fury",         width = 88 },
    }
    w.defaultLevelingMode = "arms_lvl"
    w.defaultEndgameMode = "pve_60"
    w.levelingUpgrades = {
        { minLvl = 1,  maxLvl = 17, slotCs = "Zbran",  id = 2520,  name = "Zelena pomala 2H zbran (AH/Quest)", src = "Questy ve startovni zone nebo levne na AH", reason = "Warrior skaluje temer ciste ze zbrane - men 2H zbran kazdych 4-5 levelu!" },
        { minLvl = 18, maxLvl = 25, slotCs = "2H Zbran", id = 7230, name = "Smite's Mighty Hammer / Wingblade", src = "The Deadmines (Aliance) / Wailing Caverns quest (Horda)", reason = "Prvni velky modry upgrade zbrane, ktery te potahne az k levelu 28." },
        { minLvl = 26, maxLvl = 29, slotCs = "2H Zbran", id = 6909, name = "Strike of the Hydra / Corpsemaker", src = "Blackfathom Deeps / Razorfen Kraul / Excavation Site", reason = "Silna 2H zbran nez na levelu 30 splnis legendarni Whirlwind quest." },
        { minLvl = 30, maxLvl = 44, slotCs = "2H Zbran", id = 6975, name = "Whirlwind Axe", src = "Warrior Class Quest: Cyclonian (Hillsbrad Foothills, lvl 30)", reason = "Absolutni BiS leveling sekera - vydrzi ti bez problemu az do lvl 44-46!" },
        { minLvl = 45, maxLvl = 54, slotCs = "1H Zbran", id = 17705, name = "Thrash Blade", src = "Quest: Corruption of Earth and Seed (Maraudon, Desolace)", reason = "Nejlepsi prechod na Dual-Wield Fury - extra utok proc drzi az do 60!" },
    }
end

-- =========================================================================
-- 1. PALADIN
-- =========================================================================
NS.Data.Builds["PALADIN"] = {
    id = "paladin",
    title = "Paladin (Classic 60)",
    defaultLevelingMode = "ret_lvl",
    defaultEndgameMode = "holy_60",
    modeOrder = {
        { id = "ret_lvl", label = "Retribution Leveling", width = 148 },
        { id = "holy_60", label = "Holy Raid Healer",     width = 132 },
        { id = "prot_aoe",label = "Prot AoE Tank",        width = 114 },
        { id = "pvp_ret", label = "PvP Ret / Reckoning",  width = 136 },
    },
    levelingUpgrades = {
        { minLvl = 1,  maxLvl = 19, slotCs = "2H Zbran", id = 7230,  name = "Smite's Mighty Hammer", src = "The Deadmines - Mr. Smite (Westfall)", reason = "Pomala 2H zbran s vysokym dmg - idealni na Seal of Righteousness/Command." },
        { minLvl = 20, maxLvl = 31, slotCs = "2H Zbran", id = 6953,  name = "Verigan's Fist", src = "Paladin Class Quest: The Tome of Valor (lvl 20)", reason = "Legendarni paladinska palice - vydrzi ti pres 12 levelu!" },
        { minLvl = 32, maxLvl = 44, slotCs = "2H Zbran", id = 7717,  name = "Ravager / Bonebiter", src = "Scarlet Monastery Armory (Herod) / Quest SM", reason = "Pomaly 2H upgrade pro masivni procy Seal of Command." },
        { minLvl = 45, maxLvl = 54, slotCs = "2H Zbran", id = 17705, name = "Stoneslayer / Princess Theradras Scepter", src = "Uldaman / Maraudon (Princess)", reason = "Silna 2H zbran na dokonceni levelingu nebo zacatek sbirani +Healing gearu na 60." },
    },
    modes = {
        ret_lvl = {
            label = "Retribution Leveling (2H)",
            split = "11 / 0 / 40",
            desc = "Pohodovy a bezpecny solo leveling se Seal of Command, pomalou 2H zbrani a rychlym behem (Pursuit of Justice).",
            roadmap = {
                { lvlFrom = 10, lvlTo = 14, tree = "Retribution", name = "Benediction", pts = "5/5", icon = "Interface\\Icons\\Spell_Frost_WindWalkOn", why = "-15% cena many na Sealy a Judgementy - mene piti vody." },
                { lvlFrom = 15, lvlTo = 19, tree = "Retribution", name = "Improved Judgement (2/2) + Deflection (3/5)", pts = "5 bodu", icon = "Interface\\Icons\\Spell_Holy_RighteousFury", why = "Kratsi CD na Judgement a vyssi prezitelnost." },
                { lvlFrom = 20, lvlTo = 20, tree = "Retribution", name = "Seal of Command", pts = "1/1", icon = "Interface\\Icons\\Ability_Warrior_InnerRage", why = "Hlavni leveling kouzlo! S pomalou 2H zbrani (3.5+) dava obrovske procy." },
                { lvlFrom = 21, lvlTo = 22, tree = "Retribution", name = "Pursuit of Justice", pts = "2/2", icon = "Interface\\Icons\\Spell_Holy_PersuitofJustice", why = "+8% rychlost behu a mounta - usetri hodiny cestovani!" },
                { lvlFrom = 23, lvlTo = 27, tree = "Retribution", name = "Conviction", pts = "5/5", icon = "Interface\\Icons\\Spell_Holy_RetributionAura", why = "+5% Melee Crit spousti Vengeance." },
                { lvlFrom = 28, lvlTo = 30, tree = "Retribution", name = "Two-Handed Weapon Specialization", pts = "3/3", icon = "Interface\\Icons\\INV_Hammer_04", why = "+6% cisteho poskozeni s 2H zbrani." },
                { lvlFrom = 31, lvlTo = 35, tree = "Retribution", name = "Vengeance", pts = "5/5", icon = "Interface\\Icons\\Ability_Racial_Avatar", why = "+15% physical i holy damage po kazdem critu!" },
                { lvlFrom = 36, lvlTo = 45, tree = "Holy", name = "Divine Intellect (5) + Spiritual Focus (5)", pts = "10 bodu", icon = "Interface\\Icons\\Spell_Arcane_Blink", why = "Vetsi mana a 70% odolnost proti preruseni leceni v boji." },
                { lvlFrom = 46, lvlTo = 60, tree = "Holy", name = "Consecration (1/1) + Illumination (5/5)", pts = "11 bodu", icon = "Interface\\Icons\\Spell_Holy_InnerFire", why = "Consecration na AoE a Illumination na nekonecnou manu v dungeonech." },
            },
        },
        holy_60 = {
            label = "Holy Raid Healer (31/20/0)",
            split = "31 / 20 / 0",
            desc = "Absolutni raidovy standard: nekonecna mana pres Illumination (100% navrat many pri critu Flash of Light) + Blessing of Kings.",
            roadmap = {
                { lvlFrom = 10, lvlTo = 19, tree = "Holy", name = "Divine Intellect (5) + Spiritual Focus (5)", pts = "10 bodu", icon = "Interface\\Icons\\Spell_Nature_Sleep", why = "+10% Intellect a neprerusitelne leceni." },
                { lvlFrom = 20, lvlTo = 24, tree = "Holy", name = "Illumination", pts = "5/5", icon = "Interface\\Icons\\Spell_Holy_GreaterHeal", why = "Srdce Holy Paladina: kazdy crit Flash of Light vrati 100% ceny many!" },
                { lvlFrom = 25, lvlTo = 29, tree = "Holy", name = "Holy Power", pts = "5/5", icon = "Interface\\Icons\\Spell_Holy_Power", why = "+5% Spell Crit primo posiluje Illumination." },
                { lvlFrom = 30, lvlTo = 35, tree = "Holy", name = "Divine Favor (1) + Healing Light (3) + Consecration (1)", pts = "5 bodu", icon = "Interface\\Icons\\Spell_Holy_Heal", why = "100% garantovany crit na Holy Light + 12% silnejsi leceni." },
                { lvlFrom = 36, lvlTo = 40, tree = "Holy", name = "Holy Shock (1/1) + Improved Lay on Hands", pts = "6 bodu", icon = "Interface\\Icons\\Spell_Holy_SearingLight", why = "Instantni zachranny heal a armor buff na tanka." },
                { lvlFrom = 41, lvlTo = 60, tree = "Protection", name = "Improved Devotion Aura + Blessing of Kings (1/1)", pts = "20 bodu", icon = "Interface\\Icons\\Spell_Magic_MageArmor", why = "Blessing of Kings (+10% vsechny staty celemu raidu!)." },
            },
        },
        prot_aoe = {
            label = "Protection AoE Tank",
            split = "11 / 31 / 9",
            desc = "Kral 5-man dungeonu a AoE farmeni diky Consecration, Blessing of Sanctuary a Holy Shield.",
            roadmap = {
                { lvlFrom = 10, lvlTo = 20, tree = "Holy", name = "Divine Intellect (5) + Spiritual Focus (5) + Consecration (1)", pts = "11 bodu", icon = "Interface\\Icons\\Spell_Holy_InnerFire", why = "Consecration je povinny zaklad pro AoE drzeni aggra!" },
                { lvlFrom = 21, lvlTo = 30, tree = "Protection", name = "Redoubt (5) + Precision (3) + Improved Righteous Fury (3)", pts = "11 bodu", icon = "Interface\\Icons\\Spell_Holy_SealOfFury", why = "+50% bonus k threatu ze vsech Holy kouzel." },
                { lvlFrom = 31, lvlTo = 41, tree = "Protection", name = "Shield Spec (3) + Blessing of Sanctuary (1) + Reckoning (5)", pts = "12 bodu", icon = "Interface\\Icons\\Spell_Nature_LightningShield", why = "Snizuje dmg od velkych skupin mobu a vraci Holy dmg pri bloku." },
                { lvlFrom = 42, lvlTo = 60, tree = "Protection", name = "One-Handed Spec (5) + Holy Shield (1/1) + Retribution utility", pts = "17 bodu", icon = "Interface\\Icons\\Spell_Holy_BlessingOfProtection", why = "Holy Shield (+30% Block + Holy threat) je finalni tankovaci schopnost." },
            },
        },
        pvp_ret = {
            label = "PvP Retribution / Repentance",
            split = "20 / 0 / 31",
            desc = "Burst se Seal of Command, Repentance (6s incapacitate) a silna sebezachrana v Battlegroundech.",
            roadmap = {
                { lvlFrom = 10, lvlTo = 25, tree = "Retribution", name = "Benediction (5) + Seal of Command (1) + Pursuit of Justice (2)", pts = "16 bodu", icon = "Interface\\Icons\\Ability_Warrior_InnerRage", why = "Mobilita a burst." },
                { lvlFrom = 26, lvlTo = 40, tree = "Retribution", name = "Conviction (5) + Vengeance (5) + Repentance (1/1)", pts = "15 bodu", icon = "Interface\\Icons\\Spell_Holy_PrayerOfHealing", why = "6s CC na healery a masivni crit burst." },
                { lvlFrom = 41, lvlTo = 60, tree = "Holy", name = "Spiritual Focus (5) + Illumination (5) + Divine Favor (1)", pts = "20 bodu", icon = "Interface\\Icons\\Spell_Holy_Heal", why = "Garantovany crit Holy Light pod tlakem v PvP." },
            },
        },
    },
    gear = {
        { slot = 1,  slotCs = "Hlava",    prio = 3, pre = { id = 18490, name = "Insightful Hood",           rarity = "rare", src = "Dire Maul North - Cho'Rush (+Healing, Int)" },          bis = { id = 19132, name = "Crystal Adorned Crown",      rarity = "epic", src = "Azuregos / T2 Judgement Crown (Onyxia)" } },
        { slot = 2,  slotCs = "Krk",      prio = 2, pre = { id = 18723, name = "Animated Chain Necklace",   rarity = "rare", src = "Stratholme UD - Ramstein (+33 Healing)" },              bis = { id = 19885, name = "Jin'do's Evil Eye",          rarity = "epic", src = "Zul'Gurub - Jin'do (+44 Healing, +1% Crit)" } },
        { slot = 3,  slotCs = "Ramena",   prio = 3, pre = { id = 15061, name = "Living Shoulders",          rarity = "rare", src = "Leatherworking BoE (+53 Healing!)" },                   bis = { id = 18810, name = "Wild Growth Spaulders",      rarity = "epic", src = "Molten Core - Majordomo (+62 Healing!)" } },
        { slot = 5,  slotCs = "Hrud",     prio = 4, pre = { id = 13346, name = "Robes of the Exalted",      rarity = "rare", src = "Stratholme UD - Baron Rivendare (+68 Healing!)" },      bis = { id = 13346, name = "Robes of the Exalted",       rarity = "rare", src = "Stratholme UD (drzi az do AQ40!)" } },
        { slot = 6,  slotCs = "Opasek",   prio = 2, pre = { id = 18327, name = "Whipvine Cord",             rarity = "rare", src = "Dire Maul East - Alzzin (+31 Healing)" },               bis = { id = 19162, name = "Corehound Belt",             rarity = "epic", src = "Leatherworking (MC - +62 Healing!)" } },
        { slot = 7,  slotCs = "Nohy",     prio = 3, pre = { id = 18386, name = "Padre's Trousers",          rarity = "rare", src = "Dire Maul West - Illyanna (+42 Healing)" },             bis = { id = 19385, name = "Empowered Leggings",         rarity = "epic", src = "Blackwing Lair - Chromaggus (+77 Healing!)" } },
        { slot = 8,  slotCs = "Boty",     prio = 2, pre = { id = 13954, name = "Verdant Footpads",          rarity = "rare", src = "Scholomance - Rattlegore (+31 Healing)" },              bis = { id = 19437, name = "Boots of Pure Thought",      rarity = "epic", src = "Blackwing Lair - Trash (+62 Healing!)" } },
        { slot = 9,  slotCs = "Zapesti",  prio = 1, pre = { id = 18525, name = "Bracers of Prosperity",     rarity = "rare", src = "Dire Maul North - Tribute Chest" },                     bis = { id = 19135, name = "Salamander Scale / Lawbringer", rarity = "epic", src = "Molten Core - Bossove" } },
        { slot = 10, slotCs = "Ruce",     prio = 3, pre = { id = 18527, name = "Harmonious Gauntlets",      rarity = "rare", src = "Dire Maul North - King Gordok (+51 Healing!)" },        bis = { id = 18527, name = "Harmonious Gauntlets",       rarity = "rare", src = "Dire Maul North (top Plate healing!)" } },
        { slot = 11, slotCs = "Prsten 1", prio = 3, pre = { id = 16058, name = "Fordring's Seal",           rarity = "rare", src = "Quest: In Dreams (Eastern Plaguelands)" },              bis = { id = 19140, name = "Cauterizing Band",           rarity = "epic", src = "Molten Core - Majordomo (+46 Healing!)" } },
        { slot = 12, slotCs = "Prsten 2", prio = 2, pre = { id = 18395, name = "Emerald Flame Ring",        rarity = "rare", src = "Dire Maul West - Prince Tortheldrin" },                 bis = { id = 19382, name = "Pure Elementium Band",       rarity = "epic", src = "Blackwing Lair - Nefarian (+53 Healing!)" } },
        { slot = 13, slotCs = "Trinket 1",prio = 4, pre = { id = 12930, name = "Briarwood Reed",            rarity = "rare", src = "UBRS - Jed Runewatcher (+29 Spell/Healing)" },          bis = { id = 19395, name = "Rejuvenating Gem",           rarity = "epic", src = "Blackwing Lair - Draci (+66 Healing, 9 MP5!)" } },
        { slot = 14, slotCs = "Trinket 2",prio = 3, pre = { id = 18470, name = "Royal Seal of Eldre'Thalas",rarity = "rare", src = "Paladin Quest Book (Dire Maul)" },                      bis = { id = 18470, name = "Royal Seal / Zandalarian Charm", rarity = "epic", src = "Dire Maul / Zul'Gurub" } },
        { slot = 15, slotCs = "Plast",    prio = 3, pre = { id = 18510, name = "Hide of the Wild",          rarity = "epic", src = "Leatherworking Craft (+42 Healing!)" },                 bis = { id = 19430, name = "Shroud of Pure Thought",     rarity = "epic", src = "Blackwing Lair - Firemaw (+33 Heal, 6 MP5)" } },
        { slot = 16, slotCs = "Zbran",    prio = 4, pre = { id = 11923, name = "Hammer of Grace",           rarity = "rare", src = "BRD - Chest of the Seven (+31 Healing)" },              bis = { id = 19360, name = "Lok'amir il Romathis",       rarity = "epic", src = "Blackwing Lair - Nefarian (+84 Spell/Heal!)" } },
        { slot = 17, slotCs = "Off-Hand", prio = 3, pre = { id = 18523, name = "Brightly Glowing Stone",    rarity = "rare", src = "Dire Maul North - King Gordok (+37 Healing)" },         bis = { id = 19312, name = "Lei of the Lifegiver",       rarity = "epic", src = "Alterac Valley Exalted (+53 Healing!)" } },
    },
    cheatSheet = {
        stats = {
            { name = "1. Healing Power (+Healing)", note = "Hlavni stat Holy Paladina - umoznuje pouzivat levne ranky Flash of Light." },
            { name = "2. Spell Critical Strike", note = "Spousti Illumination (100% navrat many z kouzla!)." },
            { name = "3. Intellect", note = "59.5 Intellect = 1% Spell Crit + vetsi mana pool." },
            { name = "4. MP5 (Mana per 5s)", note = "Dulezite pro dlouhe raid souboje." },
        },
        rotation = {
            { name = "1. Flash of Light (Rank 1 / 4 / 6)", note = "Hlavni rychle 1.5s leceni s nejnizsi cenou many." },
            { name = "2. Holy Light + Divine Favor", note = "Garantovany velky crit pri propadu tanka." },
            { name = "3. Cleanse", note = "Okamzite cisti Magic, Poison i Disease z celeho raidu!" },
            { name = "4. Blessings", note = "Blessing of Salvation na DPS, Kings / Wisdom / Might dle domluvy." },
        },
        enchants = {
            { name = "Zbran", note = "Healing Power (+55 Healing)" },
            { name = "Zapesti & Ruce", note = "Healing Power (+24 Healing) * +15 Intellect / Healing" },
            { name = "Hrud & Boty", note = "Major Mana (+100 Mana) nebo +4 Stats * Minor Speed" },
        },
        consumables = {
            { name = "Major Mana Potion & Dark Rune", note = "Zakladni obnova many uprostred boss fightu." },
            { name = "Mageblood Potion & Nightfin Soup", note = "+12 MP5 + +8 MP5 = nonstop regenerace many." },
            { name = "Brilliant Mana Oil", note = "+12 MP5 a +25 Healing na zbran (30 min)." },
        },
        professions = {
            { name = "Engineering / Alchemy", note = "Sapper Charge / Reflectory nebo vlastni Major Mana & Mageblood potiony." },
            { name = "Herbalism / Enchanting", note = "Zdroj zlata na raid consumably." },
        },
    },
}

-- =========================================================================
-- 2. HUNTER
-- =========================================================================
NS.Data.Builds["HUNTER"] = {
    id = "hunter",
    title = "Hunter (Classic 60)",
    defaultLevelingMode = "bm_lvl",
    defaultEndgameMode = "mm_60",
    modeOrder = {
        { id = "bm_lvl", label = "BM Solo Leveling", width = 132 },
        { id = "mm_60",  label = "MM Raid 60 (BiS)", width = 132 },
        { id = "sv_pvp", label = "Survival PvP",     width = 112 },
    },
    levelingUpgrades = {
        { minLvl = 1,  maxLvl = 18, slotCs = "Luk/Puska", id = 2504,  name = "Zeleny luk / puska z AH", src = "Craft Engineering / AH / Questy", reason = "Hunter skaluje primarne z DPS strelne zbrane - vzdy drz aktualni luk/pusku!" },
        { minLvl = 19, maxLvl = 28, slotCs = "Luk",       id = 6469,  name = "Venomstrike", src = "Wailing Caverns - Lord Serpentis (The Barrens)", reason = "Vyborny modry luk s jedem, drzi pres 10 levelu." },
        { minLvl = 29, maxLvl = 40, slotCs = "Luk",       id = 2825,  name = "Bow of Searing Arrows / Master Hunter's Bow", src = "Stranglethorn Vale (Nesingwary quest) / World BoE", reason = "Rychly a bezplatny modry upgrade ze STV questu!" },
        { minLvl = 41, maxLvl = 54, slotCs = "Kuse/Luk",  id = 17753, name = "Verdant Keeper's Aim / Warmonger", src = "Maraudon quest (Princess) / AH", reason = "Obrovsky skok v DPS na cestu ke 60ce!" },
    },
    modes = {
        bm_lvl = {
            label = "Beast Mastery Leveling (31/20/0)",
            split = "31 / 20 / 0",
            desc = "Nejrychlejsi solo leveling 1-60. Tvuj pet tankuje vse bez ztraty aggra a s Bestial Wrath drti i elity solo!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 14, tree = "Beast Mastery", name = "Endurance Training (5/5)", pts = "5/5", icon = "Interface\\Icons\\Spell_Nature_Reincarnation", why = "+15% HP pro peta - udrzi i vice mobu." },
                { lvlFrom = 15, lvlTo = 19, tree = "Beast Mastery", name = "Improved Aspect of the Hawk (5/5)", pts = "5/5", icon = "Interface\\Icons\\Spell_Nature_RavenForm", why = "Proc +30% rychlost strelby na 12 sekund!" },
                { lvlFrom = 20, lvlTo = 24, tree = "Beast Mastery", name = "Unleashed Fury (5/5)", pts = "5/5", icon = "Interface\\Icons\\Ability_BullRush", why = "+20% cisteho poskozeni peta -> lepsi threat i rychlejsi killy." },
                { lvlFrom = 25, lvlTo = 29, tree = "Beast Mastery", name = "Ferocity (5/5)", pts = "5/5", icon = "Interface\\Icons\\INV_Misc_MonsterClaw_04", why = "+15% Crit pro peta spousti Frenzy." },
                { lvlFrom = 30, lvlTo = 30, tree = "Beast Mastery", name = "Intimidation (1/1)", pts = "1/1", icon = "Interface\\Icons\\Ability_Devour", why = "Okamzity 3s stun a masivni threat pro peta!" },
                { lvlFrom = 31, lvlTo = 35, tree = "Beast Mastery", name = "Frenzy (5/5)", pts = "5/5", icon = "Interface\\Icons\\INV_Misc_MonsterClaw_03", why = "+30% attack speed peta po kazdem critu." },
                { lvlFrom = 36, lvlTo = 40, tree = "Beast Mastery", name = "Bestial Discipline (2) + Pathfinding (2) + Bestial Wrath (1)", pts = "5 bodu", icon = "Interface\\Icons\\Ability_Druid_FerociousBite", why = "Bestial Wrath (+50% dmg a imunita na CC pro peta) + rychlejsi Cheetah!" },
                { lvlFrom = 41, lvlTo = 50, tree = "Marksmanship", name = "Efficiency (5) + Lethal Shots (5)", pts = "10 bodu", icon = "Interface\\Icons\\Ability_SearingArrow", why = "Mene spotrebovane many a +5% Ranged Crit." },
                { lvlFrom = 51, lvlTo = 60, tree = "Marksmanship", name = "Aimed Shot (1) + Hawk Eye (3) + Mortal Shots (5)", pts = "10 bodu", icon = "Interface\\Icons\\INV_Spear_07", why = "+30% crit damage a delsi dosah strelby." },
            },
        },
        mm_60 = {
            label = "Marksmanship Raid 60 (2/31/18)",
            split = "2 / 31 / 18",
            desc = "Endgame raid build s Trueshot Aurou (+100 AP pro celou melee skupinu!), Aimed Shotem a +3% Hit ze Surefooted.",
            roadmap = {
                { lvlFrom = 10, lvlTo = 19, tree = "Marksmanship", name = "Efficiency (5) + Lethal Shots (5)", pts = "10 bodu", icon = "Interface\\Icons\\Ability_SearingArrow", why = "+5% Crit a nizsi spotreba many." },
                { lvlFrom = 20, lvlTo = 26, tree = "Marksmanship", name = "Aimed Shot (1) + Hawk Eye (3) + Improved Hunter's Mark (3)", pts = "7 bodu", icon = "Interface\\Icons\\INV_Spear_07", why = "Hlavni raidovy utok (castuj ihned po Auto Shotu)." },
                { lvlFrom = 27, lvlTo = 35, tree = "Marksmanship", name = "Mortal Shots (5) + Barrage (3) + Scatter Shot (1)", pts = "9 bodu", icon = "Interface\\Icons\\Ability_PierceDamage", why = "+30% crit damage a +15% Multi-Shot." },
                { lvlFrom = 36, lvlTo = 40, tree = "Marksmanship", name = "Ranged Weapon Spec (5) + Trueshot Aura (1/1)", pts = "6 bodu", icon = "Interface\\Icons\\Ability_TrueShot", why = "+5% Ranged DPS a +100 AP pro tvou 5clennou skupinu!" },
                { lvlFrom = 41, lvlTo = 60, tree = "Survival", name = "Monster/Humanoid Slaying (6) + Savage Strikes + Surefooted (3/3)", pts = "18 bodu", icon = "Interface\\Icons\\Ability_Kick", why = "Surefooted dava +3% Hit zdarma -> snadny 9% Hit Cap!" },
            },
        },
        sv_pvp = {
            label = "Survival / MM PvP (0/21/30)",
            split = "0 / 21 / 30",
            desc = "Kontrola a burst v Battlegroundech: Scatter Shot -> Freezing Trap + Wyvern Sting a vysoke HP.",
            roadmap = {
                { lvlFrom = 10, lvlTo = 30, tree = "Marksmanship", name = "Lethal Shots (5) + Aimed Shot (1) + Mortal Shots (5) + Scatter Shot (1)", pts = "21 bodu", icon = "Interface\\Icons\\Ability_GolemStormBolt", why = "Scatter Shot -> Feign Death -> Freezing Trap kombo!" },
                { lvlFrom = 31, lvlTo = 48, tree = "Survival", name = "Survivalist (5) + Entrapment (5) + Surefooted (3) + Counterattack (1)", pts = "18 bodu", icon = "Interface\\Icons\\Spell_Nature_StrangleVines", why = "Root z pasti a vysoka prezitelnost proti melee." },
                { lvlFrom = 49, lvlTo = 60, tree = "Survival", name = "Killer Instinct (3) + Lightning Reflexes (5) + Wyvern Sting (1)", pts = "12 bodu", icon = "Interface\\Icons\\INV_Spear_02", why = "+15% Agility a 12s Sleep na nepritele." },
            },
        },
    },
    gear = {
        { slot = 1,  slotCs = "Hlava",    prio = 3, pre = { id = 13404, name = "Mask of the Unforgiven",     rarity = "rare", src = "Stratholme Live - The Unforgiven (+2% Hit)" },        bis = { id = 16939, name = "Dragonstalker's Helm",       rarity = "epic", src = "Onyxia's Lair (T2)" } },
        { slot = 2,  slotCs = "Krk",      prio = 3, pre = { id = 15411, name = "Mark of Fordring",           rarity = "rare", src = "Quest: In Dreams (Eastern Plaguelands)" },            bis = { id = 18404, name = "Onyxia Tooth Pendant",       rarity = "epic", src = "Onyxia's Lair Quest (+1% Hit, +1% Crit)" } },
        { slot = 3,  slotCs = "Ramena",   prio = 3, pre = { id = 12927, name = "Truestrike Shoulders",       rarity = "rare", src = "UBRS - Pyroguard Emberseer (+2% Hit)" },              bis = { id = 16937, name = "Dragonstalker's Spaulders",  rarity = "epic", src = "Blackwing Lair - Chromaggus (T2)" } },
        { slot = 5,  slotCs = "Hrud",     prio = 3, pre = { id = 11726, name = "Savage Gladiator / Ogre Forged", rarity = "rare", src = "BRD Arena / Dire Maul North Tribute" },           bis = { id = 16942, name = "Dragonstalker's Breastplate",rarity = "epic", src = "Blackwing Lair - Nefarian (T2)" } },
        { slot = 6,  slotCs = "Opasek",   prio = 2, pre = { id = 18393, name = "Warpwood Binding",           rarity = "rare", src = "Dire Maul West - Tendris Warpwood" },                 bis = { id = 16936, name = "Dragonstalker's Belt",       rarity = "epic", src = "Blackwing Lair - Vaelastrasz (T2)" } },
        { slot = 7,  slotCs = "Nohy",     prio = 4, pre = { id = 15062, name = "Devilsaur Leggings",         rarity = "rare", src = "Leatherworking (+2% Hit 2-set!)" },                   bis = { id = 16938, name = "Dragonstalker's Legguards",  rarity = "epic", src = "Molten Core - Ragnaros (T2)" } },
        { slot = 8,  slotCs = "Boty",     prio = 2, pre = { id = 13967, name = "Windreaver Greaves",         rarity = "rare", src = "Scholomance - Kirtonos (+1% Hit)" },                  bis = { id = 16941, name = "Dragonstalker's Greaves",    rarity = "epic", src = "Blackwing Lair - Broodlord (T2)" } },
        { slot = 9,  slotCs = "Zapesti",  prio = 1, pre = { id = 18375, name = "Bracers of the Eclipse",     rarity = "rare", src = "Dire Maul West - Prince Tortheldrin" },               bis = { id = 16935, name = "Dragonstalker's Bracers",    rarity = "epic", src = "Blackwing Lair - Razorgore (T2)" } },
        { slot = 10, slotCs = "Ruce",     prio = 4, pre = { id = 15063, name = "Devilsaur Gauntlets",        rarity = "rare", src = "Leatherworking (+2% Hit 2-set!)" },                   bis = { id = 16940, name = "Dragonstalker's Gauntlets",  rarity = "epic", src = "Blackwing Lair - Draci (T2)" } },
        { slot = 11, slotCs = "Prsten 1", prio = 4, pre = { id = 18500, name = "Tarnished Elven Ring",       rarity = "rare", src = "Dire Maul North - Tribute (+1% Hit, +15 Agi)" },      bis = { id = 17063, name = "Band of Accuria",            rarity = "epic", src = "Molten Core - Ragnaros (+2% Hit)" } },
        { slot = 12, slotCs = "Prsten 2", prio = 3, pre = { id = 18500, name = "Tarnished Elven Ring / Blackstone", rarity = "rare", src = "Dire Maul Tribute / Maraudon (+1% Hit)" },     bis = { id = 19384, name = "Master Dragonslayer's Ring", rarity = "epic", src = "BWL Head of Nefarian (+1% Hit)" } },
        { slot = 13, slotCs = "Trinket 1",prio = 4, pre = { id = 13965, name = "Blackhand's Breadth",        rarity = "rare", src = "Quest UBRS (+2% Crit!)" },                            bis = { id = 19406, name = "Drake Fang Talisman",        rarity = "epic", src = "Blackwing Lair - Ebonroc (+2% Hit)" } },
        { slot = 14, slotCs = "Trinket 2",prio = 3, pre = { id = 18473, name = "Royal Seal of Eldre'Thalas", rarity = "rare", src = "Hunter Quest Book (Dire Maul)" },                     bis = { id = 13965, name = "Blackhand's Breadth",        rarity = "rare", src = "UBRS Quest" } },
        { slot = 15, slotCs = "Plast",    prio = 2, pre = { id = 13340, name = "Cape of the Black Baron",    rarity = "rare", src = "Stratholme UD - Baron Rivendare" },                   bis = { id = 19436, name = "Cloak of Draconic Might",    rarity = "epic", src = "Blackwing Lair - Trash" } },
        { slot = 16, slotCs = "Melee",    prio = 3, pre = { id = 18520, name = "Barbarous Blade",            rarity = "rare", src = "Dire Maul North - King Gordok (+1% Crit, +60 AP)" },  bis = { id = 18715, name = "Lok'delar / Ashkandi",       rarity = "epic", src = "Hunter Epic Quest (MC) / BWL" } },
        { slot = 18, slotCs = "Strelna",  prio = 4, pre = { id = 12651, name = "Blackcrow / Carapace Spine", rarity = "rare", src = "LBRS - Shadow Hunter Vosh'gajin (+1% Hit!)" },        bis = { id = 18713, name = "Rhok'delar / Ashjre'thul",   rarity = "epic", src = "Hunter Epic Quest (MC) / BWL Chromaggus" } },
    },
    cheatSheet = {
        stats = {
            { name = "1. Hit Chance (9% Cap)", note = "Povinnych 9% Hit (6% se Surefooted 3/3 nebo Biznicks Scope +3% Hit)!" },
            { name = "2. Agility", note = "1 Agi = 2 Ranged AP + Crit (53 Agi = 1% Crit)." },
            { name = "3. Ranged Critical Strike & Weapon DPS", note = "Pomalejsi kuse/luky (3.0+) delaji nejvetsi Aimed Shot." },
            { name = "4. Attack Power / Intellect", note = "Udrzuj dost many na celou rotaci." },
        },
        rotation = {
            { name = "1. Auto Shot (NEPRERUSUJ!)", note = "Pouzivej Swing Timer - kouzli Aimed Shot a Multi-Shot hned PO vystrelu!" },
            { name = "2. Aimed Shot (CD 6s)", note = "Hlavni velky zasah mezi dvema Auto Shoty." },
            { name = "3. Multi-Shot (CD 10s)", note = "Priorita i na single target hned za Aimed Shotem." },
            { name = "4. Feign Death", note = "Reset threatu na bossech nebo rychly drink mimo boj." },
        },
        enchants = {
            { name = "Strelna zbran", note = "Biznicks 247x128 Accurascope (+3% Hit!) nebo Sniper Scope (+7 Dmg)" },
            { name = "Zbran (2H / 2x1H)", note = "+25 Agility (2H) nebo 2x +15 Agility (1H)" },
            { name = "Ruce & Boty", note = "+7/+15 Agility * Minor Speed nebo +7 Agility" },
        },
        consumables = {
            { name = "Elixir of the Mongoose", note = "+25 Agility & +2% Crit" },
            { name = "Grilled Squid & Major Mana Potion", note = "+10 Agility jidlo + mana do dlouhych fightu" },
            { name = "Thorium Arrows / Shells", note = "Vzdy nejvyssi DPS munice + rychly toulec (15% speed)!" },
        },
        professions = {
            { name = "Engineering (TOP)", note = "Vlastni Thorium Shells, Scope, Jumper Cables XL (s Feign Death zachranis wipe!) a Sapper Charge." },
            { name = "Leatherworking / Herbalism", note = "Devilsaur set nebo farma zlata v Dire Maul Tribute solo!" },
        },
    },
}

-- =========================================================================
-- 3. ROGUE
-- =========================================================================
NS.Data.Builds["ROGUE"] = {
    id = "rogue",
    title = "Rogue (Classic 60)",
    defaultLevelingMode = "combat_lvl",
    defaultEndgameMode = "combat_60",
    modeOrder = {
        { id = "combat_lvl", label = "Combat Swords Leveling", width = 152 },
        { id = "combat_60",  label = "Combat Raid 60 (BiS)",   width = 142 },
        { id = "dagger_60",  label = "Dagger Raid (Backstab)", width = 148 },
        { id = "sub_pvp",    label = "Subtlety PvP",           width = 104 },
    },
    levelingUpgrades = {
        { minLvl = 1,  maxLvl = 18, slotCs = "1H Mec", id = 2078,  name = "Pomaly zeleny 1H mec (Main Hand)", src = "Questy / AH", reason = "Sinister Strike skaluje z max dmg Main Hand mece - vyber pomaly mec!" },
        { minLvl = 19, maxLvl = 28, slotCs = "1H Mec", id = 5191,  name = "Cruel Barb / Wingblade", src = "The Deadmines (Aliance) / Wailing Caverns quest (Horda)", reason = "Legendarni modry mec na 10+ levelu dopredu!" },
        { minLvl = 29, maxLvl = 43, slotCs = "1H Mec", id = 6802,  name = "Sword of Omen / Vanquisher's Sword", src = "Scarlet Monastery Quest (Into the Scarlet Monastery / RFD)", reason = "Dva bezplatne modre mece ze SM + RFD te vystreli az k Maraudonu!" },
        { minLvl = 44, maxLvl = 54, slotCs = "1H Mec", id = 17705, name = "Thrash Blade", src = "Quest: Corruption of Earth and Seed (Maraudon)", reason = "TOP Main Hand mec s extra utokem - drzi az do Dal'Rend / Vis'kag!" },
    },
    modes = {
        combat_lvl = {
            label = "Combat Swords Leveling (19/32/0)",
            split = "19 / 32 / 0",
            desc = "Nejrychlejsi leveling pro Rogue: Riposte odzbroji moby, Blade Flurry zabiji 2 moby naraz a Adrenaline Rush drti elity!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 14, tree = "Assassination", name = "Malice (5/5)", pts = "5/5", icon = "Interface\\Icons\\Ability_Racial_BloodRage", why = "+5% Melee Crit od levelu 10!" },
                { lvlFrom = 15, lvlTo = 19, tree = "Combat", name = "Improved Sinister Strike (2) + Lightning Reflexes (3)", pts = "5 bodu", icon = "Interface\\Icons\\Spell_Shadow_RitualOfSacrifice", why = "Sinister Strike za 40 Energy misto 45 - obrovsky narust tempa." },
                { lvlFrom = 20, lvlTo = 24, tree = "Combat", name = "Precision (5/5)", pts = "5/5", icon = "Interface\\Icons\\Ability_Marksmanship", why = "+5% Hit ZDARMA! Drasticky snizi missy pri Dual-Wield." },
                { lvlFrom = 25, lvlTo = 30, tree = "Combat", name = "Deflection (5) + Riposte (1/1)", pts = "6 bodu", icon = "Interface\\Icons\\Ability_Warrior_Challange", why = "Riposte za 10 Energy dava 150% dmg a odzbroji moba na 6s!" },
                { lvlFrom = 31, lvlTo = 35, tree = "Combat", name = "Dual Wield Specialization (5/5)", pts = "5/5", icon = "Interface\\Icons\\Ability_DualWield", why = "+50% dmg pro off-hand zbran." },
                { lvlFrom = 36, lvlTo = 36, tree = "Combat", name = "Blade Flurry (1/1)", pts = "1/1", icon = "Interface\\Icons\\Ability_Warrior_PunishingBlow", why = "+20% rychlost utoku a zasahujes 2 cile najednou!" },
                { lvlFrom = 37, lvlTo = 41, tree = "Combat", name = "Sword Specialization (5/5)", pts = "5/5", icon = "Interface\\Icons\\INV_Sword_27", why = "5% sance na okamzity extra utok pri kazdem zasahu mecem!" },
                { lvlFrom = 42, lvlTo = 46, tree = "Combat", name = "Weapon Expertise (2) + Aggression (3) + Adrenaline Rush (1)", pts = "6 bodu", icon = "Interface\\Icons\\Spell_Shadow_ShadowWordDominate", why = "+5 Weapon Skill a +100% regenerace Energy na 15s!" },
                { lvlFrom = 47, lvlTo = 60, tree = "Assassination", name = "Ruthlessness (3) + Imp. Slice and Dice (3) + Lethality (5)", pts = "14 bodu", icon = "Interface\\Icons\\Ability_Rogue_SliceDice", why = "+30% crit damage na Sinister Strike a delsi Slice and Dice." },
            },
        },
        combat_60 = {
            label = "Combat Swords Raid 60 (19/32/0)",
            split = "19 / 32 / 0",
            desc = "Cisty endgame raid build: +5 Weapon Skill z Weapon Expertise, 100% uptime Slice and Dice, Sword Spec a Adrenaline Rush.",
            roadmap = {
                { lvlFrom = 10, lvlTo = 28, tree = "Assassination", name = "Malice (5) + Ruthlessness (3) + Murder (2) + Imp. SnD (3) + Relentless (1) + Lethality (5)", pts = "19 bodu", icon = "Interface\\Icons\\Ability_CriticalStrike", why = "Kompletni Assassination jadro pro raidy." },
                { lvlFrom = 29, lvlTo = 42, tree = "Combat", name = "Imp. SS (2) + Precision (5) + Imp. Backstab/Gouge + Dual Wield (5)", pts = "15 bodu", icon = "Interface\\Icons\\Ability_Marksmanship", why = "+5% Hit a +50% off-hand damage." },
                { lvlFrom = 43, lvlTo = 60, tree = "Combat", name = "Blade Flurry (1) + Sword Spec (5) + Weapon Expertise (2) + Aggression (3) + Adrenaline Rush (1)", pts = "17 bodu", icon = "Interface\\Icons\\Spell_Shadow_ShadowWordDominate", why = "Weapon Expertise snizi Glancing Blows a Hit Cap na 6%!" },
            },
        },
        dagger_60 = {
            label = "Combat Daggers Raid (15/31/5)",
            split = "15 / 31 / 5",
            desc = "Brutalni Backstab crity s Perdition's Blade / Core Hound Tooth (+30% crit na Backstab + Opportunity).",
            roadmap = {
                { lvlFrom = 10, lvlTo = 24, tree = "Assassination", name = "Malice (5) + Ruthlessness (3) + Imp. SnD (2) + Lethality (5)", pts = "15 bodu", icon = "Interface\\Icons\\Ability_CriticalStrike", why = "+30% crit damage na Backstab." },
                { lvlFrom = 25, lvlTo = 55, tree = "Combat", name = "Imp. Backstab (3) + Precision (5) + Dual Wield (5) + Dagger Spec (5) + Weapon Expertise (2) + Adrenaline Rush (1)", pts = "31 bodu", icon = "Interface\\Icons\\Ability_BackStab", why = "+30% crit Backstab + 5% Dagger Crit + Weapon Skill." },
                { lvlFrom = 56, lvlTo = 60, tree = "Subtlety", name = "Opportunity (5/5)", pts = "5/5", icon = "Interface\\Icons\\Ability_Warrior_WarCry", why = "+20% cisteho poskozeni pro Backstab zezadu!" },
            },
        },
        sub_pvp = {
            label = "Subtlety / Cold Blood PvP (21/8/22)",
            split = "21 / 8 / 22",
            desc = "Kral 1v1 a Battlegroundu: Preparation resetuje vsechny CD + Cold Blood 100% crit Eviscerate!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 30, tree = "Assassination", name = "Malice (5) + Lethality (5) + Cold Blood (1/1)", pts = "21 bodu", icon = "Interface\\Icons\\Spell_Ice_Lament", why = "100% garantovany crit na 5-combo Eviscerate!" },
                { lvlFrom = 31, lvlTo = 52, tree = "Subtlety", name = "Master of Deception + Opportunity (5) + Dirty Deeds + Preparation (1/1)", pts = "22 bodu", icon = "Interface\\Icons\\Spell_Shadow_AntiShadow", why = "Preparation okamzite resetuje Vanish, Blind, Sprint a Cold Blood!" },
                { lvlFrom = 53, lvlTo = 60, tree = "Combat", name = "Improved Gouge (3) + Improved Backstab (3) + Imp. Sprint (2)", pts = "8 bodu", icon = "Interface\\Icons\\Ability_Rogue_Sprint", why = "Delsi Gouge na bandaz a Sprint proti rootum." },
            },
        },
    },
    gear = {
        { slot = 1,  slotCs = "Hlava",       prio = 4, pre = { id = 13404, name = "Mask of the Unforgiven",     rarity = "rare", src = "Stratholme Live - The Unforgiven (+2% Hit)" },      bis = { id = 16908, name = "Bloodfang Hood",            rarity = "epic", src = "Onyxia's Lair (T2)" } },
        { slot = 2,  slotCs = "Krk",         prio = 3, pre = { id = 15411, name = "Mark of Fordring",           rarity = "rare", src = "Quest: In Dreams (Eastern Plaguelands)" },          bis = { id = 18404, name = "Onyxia Tooth Pendant",      rarity = "epic", src = "Onyxia's Lair Quest" } },
        { slot = 3,  slotCs = "Ramena",      prio = 3, pre = { id = 12927, name = "Truestrike Shoulders",       rarity = "rare", src = "UBRS - Pyroguard Emberseer (+2% Hit)" },            bis = { id = 16832, name = "Nightslayer / Bloodfang",   rarity = "epic", src = "Molten Core / BWL" } },
        { slot = 5,  slotCs = "Hrud",        prio = 3, pre = { id = 14637, name = "Cadaverous Armor",           rarity = "rare", src = "Scholomance - Mini-bossove (+60 AP!)" },            bis = { id = 16905, name = "Bloodfang Chestpiece",      rarity = "epic", src = "Blackwing Lair - Nefarian (T2)" } },
        { slot = 6,  slotCs = "Opasek",      prio = 2, pre = { id = 16713, name = "Shadowcraft Belt",           rarity = "rare", src = "Scholomance / Stratholme BoE" },                    bis = { id = 16910, name = "Bloodfang Belt",            rarity = "epic", src = "Blackwing Lair - Vaelastrasz (T2)" } },
        { slot = 7,  slotCs = "Nohy",        prio = 4, pre = { id = 15062, name = "Devilsaur Leggings",         rarity = "rare", src = "Leatherworking (+2% Hit 2-set!)" },                 bis = { id = 16909, name = "Bloodfang Pants",           rarity = "epic", src = "Molten Core - Ragnaros (T2)" } },
        { slot = 8,  slotCs = "Boty",        prio = 2, pre = { id = 18506, name = "Mongoose Boots",             rarity = "rare", src = "Dire Maul North - Guard Slip'kik" },                bis = { id = 19381, name = "Boots of the Shadow Flame", rarity = "epic", src = "Blackwing Lair - Nefarian (+2% Hit!)" } },
        { slot = 9,  slotCs = "Zapesti",     prio = 2, pre = { id = 16710, name = "Shadowcraft Bracers",        rarity = "rare", src = "Scholomance BoE" },                                 bis = { id = 16911, name = "Bloodfang Bracers",         rarity = "epic", src = "Blackwing Lair - Razorgore (T2)" } },
        { slot = 10, slotCs = "Ruce",        prio = 4, pre = { id = 15063, name = "Devilsaur Gauntlets",        rarity = "rare", src = "Leatherworking (+2% Hit 2-set!)" },                 bis = { id = 16907, name = "Bloodfang Gloves",          rarity = "epic", src = "Blackwing Lair - Draci (T2)" } },
        { slot = 11, slotCs = "Prsten 1",    prio = 3, pre = { id = 18500, name = "Tarnished Elven Ring",       rarity = "rare", src = "Dire Maul North Tribute (+1% Hit)" },               bis = { id = 17063, name = "Band of Accuria",           rarity = "epic", src = "Molten Core - Ragnaros (+2% Hit)" } },
        { slot = 12, slotCs = "Prsten 2",    prio = 2, pre = { id = 17713, name = "Blackstone Ring",            rarity = "rare", src = "Maraudon - Princess (+1% Hit)" },                   bis = { id = 19384, name = "Master Dragonslayer's Ring",rarity = "epic", src = "BWL Head of Nefarian" } },
        { slot = 13, slotCs = "Trinket 1",   prio = 4, pre = { id = 11815, name = "Hand of Justice",            rarity = "rare", src = "BRD - Angerforge / Emperor" },                      bis = { id = 19406, name = "Drake Fang Talisman",       rarity = "epic", src = "Blackwing Lair - Ebonroc (+2% Hit)" } },
        { slot = 14, slotCs = "Trinket 2",   prio = 4, pre = { id = 13965, name = "Blackhand's Breadth",        rarity = "rare", src = "Quest UBRS (+2% Crit)" },                           bis = { id = 11815, name = "Hand of Justice",           rarity = "rare", src = "BRD" } },
        { slot = 15, slotCs = "Plast",       prio = 2, pre = { id = 13340, name = "Cape of the Black Baron",    rarity = "rare", src = "Stratholme UD - Baron Rivendare" },                 bis = { id = 19436, name = "Cloak of Draconic Might",   rarity = "epic", src = "Blackwing Lair - Trash" } },
        { slot = 16, slotCs = "Hlavni zbran",prio = 4, pre = { id = 12940, name = "Dal'Rend's Sacred Charge",   rarity = "rare", src = "UBRS - Rend (nebo Thrash Blade)" },                 bis = { id = 19352, name = "Chromatically Tempered Sword", rarity = "epic", src = "BWL Chromaggus (Dagger: Perdition's Blade)" } },
        { slot = 17, slotCs = "Druha zbran", prio = 4, pre = { id = 15806, name = "Mirah's Song",               rarity = "rare", src = "Quest Scholomance - Kirtonos" },                    bis = { id = 19351, name = "Maladath, Runed Blade",     rarity = "epic", src = "BWL Broodlord (+4 Swords!)" } },
        { slot = 18, slotCs = "Strelna",     prio = 2, pre = { id = 18323, name = "Satyr's Bow",                rarity = "rare", src = "Dire Maul East (+1% Hit)" },                        bis = { id = 17069, name = "Striker's Mark",            rarity = "epic", src = "Molten Core - Magmadar (+1% Hit)" } },
    },
    cheatSheet = {
        stats = {
            { name = "1. Hit Chance (6% s Weapon Expertise)", note = "S Precision (5%) + Weapon Expertise (305+) ti staci uz jen 1% Hit z gearu pro specialni utoky, ale vice Hitu stale zveda bile zasahy!" },
            { name = "2. Agility", note = "1 Agi = 1 AP + Crit (29 Agi = 1% Crit) + Dodge." },
            { name = "3. Critical Strike & Attack Power", note = "Silne skalovani s World Buffy a Slice and Dice." },
        },
        rotation = {
            { name = "1. Slice and Dice (100% UPTIME!)", note = "Nejvetsi zdroj DPS - obnovuj s 2-5 combo body nez spadne!" },
            { name = "2. Sinister Strike (nebo Backstab)", note = "Hlavni generator combo bodu." },
            { name = "3. Eviscerate (5 combo)", note = "Pouzij jen pokud ma Slice and Dice jeste dost casu." },
            { name = "4. Burst CDs + Thistle Tea", note = "Blade Flurry + Adrenaline Rush + Thistle Tea (+100 Energy!)." },
        },
        enchants = {
            { name = "Zbrane (obe)", note = "Crusader (MH) + Crusader nebo +15 Agility (OH)" },
            { name = "Ruce & Boty", note = "+7/+15 Agility * Minor Speed nebo +7 Agility" },
            { name = "Hrud & Zapesti", note = "+4 All Stats * +9 Strength" },
        },
        consumables = {
            { name = "Instant Poison VI (obe zbrane)", note = "Nebo Windfury Totem na MH (Horda) + Instant Poison na OH!" },
            { name = "Thistle Tea & Elixir of the Mongoose", note = "+100 Energy okamzite + 25 Agi & 2% Crit." },
            { name = "Smoked Desert Dumplings", note = "+20 Strength raid jidlo." },
        },
        professions = {
            { name = "Engineering (TOP)", note = "Goblin Sapper Charge, Dense Dynamite a Iron Grenade." },
            { name = "Leatherworking / Herbalism", note = "Devilsaur set nebo solo Stealth farmeni v dungeonech." },
        },
    },
}

-- =========================================================================
-- 4. PRIEST
-- =========================================================================
NS.Data.Builds["PRIEST"] = {
    id = "priest",
    title = "Priest (Classic 60)",
    defaultLevelingMode = "wand_lvl",
    defaultEndgameMode = "holy_60",
    modeOrder = {
        { id = "wand_lvl",  label = "Wand / Shadow Leveling", width = 152 },
        { id = "holy_60",   label = "Holy Raid Healer",       width = 132 },
        { id = "disc_pi",   label = "Disc Power Infusion",    width = 142 },
        { id = "shadow_60", label = "Shadow DPS / PvP",       width = 128 },
    },
    levelingUpgrades = {
        { minLvl = 1,  maxLvl = 12, slotCs = "Hulka (Wand)", id = 11287, name = "Lesser Magic Wand", src = "Enchanting / Aukce (od lvl 5!)", reason = "Nejduluzitejsi item v celem levelingu - strili rychleji nez kouzla a nestoji manu!" },
        { minLvl = 13, maxLvl = 25, slotCs = "Hulka (Wand)", id = 11288, name = "Greater Magic Wand", src = "Enchanting / Aukce (od lvl 13!)", reason = "Vydrzi ti az k levelu 26 - s Wand Spec (5/5) + Spirit Tap nikdy nepijes vodu!" },
        { minLvl = 26, maxLvl = 39, slotCs = "Hulka (Wand)", id = 7001,  name = "Gravestone Scepter", src = "Quest: Blackfathom Villainy (BFD, Ashenvale)", reason = "Brutalni modra hulka zadarmo z BFD questu!" },
        { minLvl = 40, maxLvl = 54, slotCs = "Hul / Zbran",  id = 7714,  name = "Hypnotic Blade / Zum'rah's Vexing Cane", src = "Scarlet Monastery Library / Zul'Farrak", reason = "Silny +Spell Power zaklad pro Shadowform na lvl 40+." },
    },
    modes = {
        wand_lvl = {
            label = "Wand & Shadow Leveling (13/0/38)",
            split = "13 / 0 / 38",
            desc = "Nulove pauzy na piti: Prvnich 5 bodu Wand Spec + 5 bodu Spirit Tap, dorazej moby hulkou a od lvl 40 rozjed Shadowform!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 14, tree = "Discipline", name = "Wand Specialization", pts = "5/5", icon = "Interface\\Icons\\INV_Wand_01", why = "+25% damage hulky! Absolutni povinnost od lvl 10." },
                { lvlFrom = 15, lvlTo = 19, tree = "Shadow", name = "Spirit Tap", pts = "5/5", icon = "Interface\\Icons\\Spell_Shadow_Requiem", why = "+100% Spirit a 50% regenerace many v boji po kazdem zabiti moba!" },
                { lvlFrom = 20, lvlTo = 24, tree = "Shadow", name = "Blackout (3) + Improved SW: Pain (2/2)", pts = "5 bodu", icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain", why = "Delsi Shadow Word: Pain." },
                { lvlFrom = 25, lvlTo = 29, tree = "Shadow", name = "Shadow Focus (4) + Mind Flay (1/1)", pts = "5 bodu", icon = "Interface\\Icons\\Spell_Shadow_SiphonMana", why = "Levny zpomalujici channel utok + Spell Hit." },
                { lvlFrom = 30, lvlTo = 35, tree = "Shadow", name = "Shadow Reach (3) + Shadow Weaving (3)", pts = "6 bodu", icon = "Interface\\Icons\\Spell_Shadow_BlackPlague", why = "Vetsi dosah a +15% Shadow Damage." },
                { lvlFrom = 36, lvlTo = 44, tree = "Shadow", name = "Vampiric Embrace (1) + Darkness (5) + Shadowform (1/1)", pts = "10 bodu", icon = "Interface\\Icons\\Spell_Shadow_Shadowform", why = "Na 40+ Shadowform (+15% Shadow dmg, -15% prijaty physical dmg)!" },
                { lvlFrom = 45, lvlTo = 60, tree = "Discipline", name = "Imp. PW: Shield (3) + Meditation (3) + Inner Focus (1)", pts = "8 bodu", icon = "Interface\\Icons\\Spell_Holy_PowerWordShield", why = "Silnejsi stit a regenerace many pri casteni." },
            },
        },
        holy_60 = {
            label = "Holy Raid Healer (21/30/0)",
            split = "21 / 30 / 0",
            desc = "Nejvsestrannejsi raid healer: silny Greater Heal, Flash Heal, Prayer of Healing a Divine Spirit buff.",
            roadmap = {
                { lvlFrom = 10, lvlTo = 24, tree = "Discipline", name = "Imp. Fortitude (2) + Imp. Shield (3) + Meditation (3) + Inner Focus (1)", pts = "15 bodu", icon = "Interface\\Icons\\Spell_Holy_WordFortitude", why = "15% regenerace many behem boje + bezplatny crit heal." },
                { lvlFrom = 25, lvlTo = 30, tree = "Discipline", name = "Mental Agility (5) + Divine Spirit (1/1)", pts = "6 bodu", icon = "Interface\\Icons\\Spell_Holy_DivineSpirit", why = "Raidovy +Spirit buff a levnejsi Renew/Shield." },
                { lvlFrom = 31, lvlTo = 45, tree = "Holy", name = "Healing Focus (2) + Imp. Renew (3) + Divine Fury (5) + Inspiration (3)", pts = "15 bodu", icon = "Interface\\Icons\\Spell_Holy_GreaterHeal", why = "Rychlejsi Greater Heal a +25% Armor na tanka po critu!" },
                { lvlFrom = 46, lvlTo = 60, tree = "Holy", name = "Spiritual Guidance (5) + Spiritual Healing (5) + Holy Nova / Imp. Healing", pts = "15 bodu", icon = "Interface\\Icons\\Spell_Nature_MoonGlow", why = "+10% vsechno leceni + prevod 25% Spiritu na +Healing!" },
            },
        },
        disc_pi = {
            label = "Discipline Power Infusion (31/20/0)",
            split = "31 / 20 / 0",
            desc = "Milovany raidovy build: Power Infusion dava tvemu top Magovi/Warlockovi +20% Spell Damage na 15s!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 40, tree = "Discipline", name = "Meditation (3) + Inner Focus (1) + Divine Spirit (1) + Force of Will (5) + Power Infusion (1/1)", pts = "31 bodu", icon = "Interface\\Icons\\Spell_Holy_PowerInfusion", why = "Power Infusion je nejzadanejsi raidovy caster cooldown!" },
                { lvlFrom = 41, lvlTo = 60, tree = "Holy", name = "Healing Focus (2) + Divine Fury (5) + Inspiration (3) + Imp. Healing (3)", pts = "20 bodu", icon = "Interface\\Icons\\Spell_Holy_GreaterHeal", why = "Kvalitni zakladni raid leceni k Power Infusion." },
            },
        },
        shadow_60 = {
            label = "Shadow DPS / PvP (13/0/38)",
            split = "13 / 0 / 38",
            desc = "Shadow Weaving (+15% Shadow Damage pro vsechny Warlocky v raidu) + drtivy 1v1 PvP spec.",
            roadmap = {
                { lvlFrom = 10, lvlTo = 22, tree = "Discipline", name = "Imp. PW: Shield (3) + Martyrdom (2) + Inner Focus (1)", pts = "13 bodu", icon = "Interface\\Icons\\Spell_Frost_WindWalkOn", why = "Prezitelnost a free Mind Blast crit." },
                { lvlFrom = 23, lvlTo = 60, tree = "Shadow", name = "Shadow Focus (5) + Mind Flay (1) + Shadow Weaving (5) + Silence (1) + Darkness (5) + Shadowform (1)", pts = "38 bodu", icon = "Interface\\Icons\\Spell_Shadow_Shadowform", why = "Kompletni Shadow DPS & Silence na nepratelske healery." },
            },
        },
    },
    gear = {
        { slot = 1,  slotCs = "Hlava",    prio = 3, pre = { id = 13102, name = "Cassandra's Grace / Devout Crown", rarity = "rare", src = "World BoE / UBRS (+Healing)" },        bis = { id = 16921, name = "Halo of Transcendence",     rarity = "epic", src = "Onyxia's Lair (T2)" } },
        { slot = 2,  slotCs = "Krk",      prio = 2, pre = { id = 18723, name = "Animated Chain Necklace",          rarity = "rare", src = "Stratholme UD - Ramstein (+33 Heal)" },bis = { id = 19885, name = "Jin'do's Evil Eye",         rarity = "epic", src = "Zul'Gurub - Jin'do" } },
        { slot = 3,  slotCs = "Ramena",   prio = 3, pre = { id = 22234, name = "Mantle of Lost Hope",              rarity = "rare", src = "BRD - Roccor (+26 Heal, 3 MP5)" },     bis = { id = 16924, name = "Pauldrons of Transcendence",rarity = "epic", src = "BWL Chromaggus (T2 3-set bonus!)" } },
        { slot = 5,  slotCs = "Hrud",     prio = 4, pre = { id = 14154, name = "Truefaith Vestments",              rarity = "epic", src = "Tailoring BoP (+73 Healing! BiS do AQ40!)" }, bis = { id = 14154, name = "Truefaith Vestments", rarity = "epic", src = "Tailoring BoP (+73 Healing!)" } },
        { slot = 6,  slotCs = "Opasek",   prio = 2, pre = { id = 18327, name = "Whipvine Cord",                    rarity = "rare", src = "Dire Maul East (+31 Healing)" },       bis = { id = 16925, name = "Belt of Transcendence",     rarity = "epic", src = "BWL Vaelastrasz (T2)" } },
        { slot = 7,  slotCs = "Nohy",     prio = 3, pre = { id = 18386, name = "Padre's Trousers",                 rarity = "rare", src = "Dire Maul West (+42 Healing)" },       bis = { id = 19385, name = "Empowered Leggings",        rarity = "epic", src = "BWL Chromaggus (+77 Healing!)" } },
        { slot = 8,  slotCs = "Boty",     prio = 2, pre = { id = 11822, name = "Omnicast Boots / Verdant",         rarity = "rare", src = "BRD / Scholomance" },                  bis = { id = 19437, name = "Boots of Pure Thought",     rarity = "epic", src = "BWL Trash (+62 Healing!)" } },
        { slot = 9,  slotCs = "Zapesti",  prio = 2, pre = { id = 18497, name = "Sublime Wristguards",              rarity = "rare", src = "Dire Maul North" },                    bis = { id = 16926, name = "Bindings of Transcendence", rarity = "epic", src = "BWL Razorgore (T2)" } },
        { slot = 10, slotCs = "Ruce",     prio = 3, pre = { id = 12554, name = "Hands of the Exalted Herald",      rarity = "rare", src = "BRD - Princess Moira (+33 Healing)" }, bis = { id = 16920, name = "Handguards of Transcendence", rarity = "epic", src = "BWL Draci (T2)" } },
        { slot = 11, slotCs = "Prsten 1", prio = 3, pre = { id = 16058, name = "Fordring's Seal",                  rarity = "rare", src = "Quest: In Dreams (EPL)" },             bis = { id = 19140, name = "Cauterizing Band",          rarity = "epic", src = "Molten Core - Majordomo" } },
        { slot = 12, slotCs = "Prsten 2", prio = 2, pre = { id = 18395, name = "Emerald Flame / Rosewine Circle",  rarity = "rare", src = "Dire Maul / LBRS" },                   bis = { id = 19382, name = "Pure Elementium Band",      rarity = "epic", src = "BWL Nefarian" } },
        { slot = 13, slotCs = "Trinket 1",prio = 4, pre = { id = 12930, name = "Briarwood Reed",                   rarity = "rare", src = "UBRS - Jed Runewatcher (+29 Heal)" },  bis = { id = 19395, name = "Rejuvenating Gem",          rarity = "epic", src = "BWL Draci (+66 Heal, 9 MP5!)" } },
        { slot = 14, slotCs = "Trinket 2",prio = 3, pre = { id = 18469, name = "Royal Seal of Eldre'Thalas",       rarity = "rare", src = "Priest Quest Book (Dire Maul)" },      bis = { id = 19288, name = "Darkmoon Card: Blue Dragon",rarity = "epic", src = "Darkmoon Faire" } },
        { slot = 15, slotCs = "Plast",    prio = 3, pre = { id = 18510, name = "Hide of the Wild",                 rarity = "epic", src = "Leatherworking (+42 Healing!)" },      bis = { id = 19430, name = "Shroud of Pure Thought",    rarity = "epic", src = "BWL Firemaw" } },
        { slot = 16, slotCs = "Zbran",    prio = 4, pre = { id = 11923, name = "Hammer of Grace / Benediction",    rarity = "rare", src = "BRD / Molten Core Eye of Divinity" },  bis = { id = 18608, name = "Benediction",               rarity = "epic", src = "Priest Epic Quest (MC +106 Healing!)" } },
        { slot = 18, slotCs = "Hulka",    prio = 2, pre = { id = 13938, name = "Bonecreeper Stylus",               rarity = "rare", src = "Scholomance - Darkmaster Gandling" },  bis = { id = 19435, name = "Essence Gatherer",          rarity = "epic", src = "BWL Broodlord" } },
    },
    cheatSheet = {
        stats = {
            { name = "1. Healing Power (+Healing)", note = "Umoznuje efektivni downranking Heal Rank 2 / Greater Heal Rank 1." },
            { name = "2. Spirit & MP5", note = "S T2 3-set bonusem + Meditation mas 30% regenerace many ze Spiritu i pri casteni!" },
            { name = "3. Intellect & Stamina", note = "Vetsi mana pool a preziti raidoveho AoE." },
        },
        rotation = {
            { name = "1. Heal Rank 2 / Greater Heal Rank 1", note = "Nejefektivnejsi leceni tanka za minimum many." },
            { name = "2. Flash Heal (Rank 4 / 7)", note = "Rychla zachrana pri nahlem propadu HP." },
            { name = "3. Prayer of Healing & Dispel Magic", note = "Skupinove leceni + okamzite cisteni debuffu!" },
            { name = "4. Inner Focus + Greater Heal", note = "Bezplatny crit heal s +25% Armor (Inspiration)." },
        },
        enchants = {
            { name = "Zbran", note = "Healing Power (+55 Healing)" },
            { name = "Zapesti & Hrud", note = "+24 Healing * +100 Mana / +4 All Stats" },
            { name = "Boty", note = "Minor Speed (+8% beh)" },
        },
        consumables = {
            { name = "Major Mana Potion & Dark/Demonic Rune", note = "Povinny standard pro 60kove raidy." },
            { name = "Mageblood Potion & Nightfin Soup", note = "+20 MP5 dohromady." },
        },
        professions = {
            { name = "Tailoring (TOP pro Priesta)", note = "Truefaith Vestments (BoP BiS roba az do AQ40!)." },
            { name = "Herbalism / Alchemy / Engineering", note = "Vlastni mana potiony nebo PvP utility." },
        },
    },
}

-- =========================================================================
-- 5. SHAMAN
-- =========================================================================
NS.Data.Builds["SHAMAN"] = {
    id = "shaman",
    title = "Shaman (Classic 60)",
    defaultLevelingMode = "enh_lvl",
    defaultEndgameMode = "resto_60",
    modeOrder = {
        { id = "enh_lvl",  label = "Enhancement Leveling", width = 148 },
        { id = "resto_60", label = "Resto Raid Healer",    width = 134 },
        { id = "ele_pvp",  label = "Elemental DPS / PvP",  width = 136 },
    },
    levelingUpgrades = {
        { minLvl = 1,  maxLvl = 17, slotCs = "Zbran",    id = 6505,  name = "Crescent Staff", src = "Quest: Leaders of the Fang (Wailing Caverns, The Barrens)", reason = "Obrovsky upgrade zbrane na lvl 17-28 + Intellect a Spirit!" },
        { minLvl = 18, maxLvl = 29, slotCs = "2H Zbran", id = 6687,  name = "Corpsemaker", src = "Razorfen Kraul - Overlord Ramtusk", reason = "Pomala modra 2H sekera - od lvl 30 drti s Windfury Weapon!" },
        { minLvl = 30, maxLvl = 43, slotCs = "2H Zbran", id = 7717,  name = "Ravager", src = "Scarlet Monastery Armory - Herod", reason = "Pomaly 2H upgrade pro masivni Windfury procy a AoE!" },
        { minLvl = 44, maxLvl = 54, slotCs = "Zbran/Stit", id = 11923, name = "The Rockpounder / Hammer of Grace", src = "Uldaman / BRD (zacni sbirat +Healing gear)", reason = "Priprava na 60kove dungeony a Resto raidy." },
    },
    modes = {
        enh_lvl = {
            label = "Enhancement Leveling (0/31/20)",
            split = "0 / 31 / 20",
            desc = "Plynuly solo leveling: Ghost Wolf na 20, 2H sekery/palice s Windfury Weapon, Flurry a Stormstrike!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 14, tree = "Enhancement", name = "Ancestral Knowledge (5/5)", pts = "5/5", icon = "Interface\\Icons\\Spell_Shadow_GrimWard", why = "+5% max Mana pro mene prestavek." },
                { lvlFrom = 15, lvlTo = 19, tree = "Enhancement", name = "Thundering Strikes (5/5)", pts = "5/5", icon = "Interface\\Icons\\Ability_ThunderBolt", why = "+5% Melee Crit spousti Flurry!" },
                { lvlFrom = 20, lvlTo = 21, tree = "Enhancement", name = "Improved Ghost Wolf (2/2)", pts = "2/2", icon = "Interface\\Icons\\Spell_Nature_SpiritWolf", why = "1s cast Ghost Wolf (+40% rychlost behu od lvl 20!) - absolutni zlato." },
                { lvlFrom = 22, lvlTo = 24, tree = "Enhancement", name = "Two-Handed Axes and Maces (1) + Anticipation (2)", pts = "3 body", icon = "Interface\\Icons\\INV_Axe_10", why = "Odemyka pomale 2H sekery a palice pro brutalni Windfury!" },
                { lvlFrom = 25, lvlTo = 29, tree = "Enhancement", name = "Flurry (5/5)", pts = "5/5", icon = "Interface\\Icons\\Ability_GhoulFrenzy", why = "+30% attack speed po kazdem melee critu!" },
                { lvlFrom = 30, lvlTo = 35, tree = "Enhancement", name = "Elemental Weapons (3) + Weapon Mastery (3)", pts = "6 bodu", icon = "Interface\\Icons\\Spell_Fire_FlameTounge", why = "Silnejsi Rockbiter/Windfury a +6% dmg zbrani." },
                { lvlFrom = 36, lvlTo = 40, tree = "Enhancement", name = "Parry (1) + Weapon Mastery (5) + Stormstrike (1/1)", pts = "5 bodu", icon = "Interface\\Icons\\Spell_Holy_SealOfMight", why = "Okamzity extra melee utok +20% Nature dmg pro Earth Shock!" },
                { lvlFrom = 41, lvlTo = 60, tree = "Restoration", name = "Improved Healing Wave (5) + Tidal Focus (5) + Nature's Guidance (3)", pts = "20 bodu", icon = "Interface\\Icons\\Spell_Nature_MagicImmunity", why = "+3% Hit a pohodlne leceni dungeonu." },
            },
        },
        resto_60 = {
            label = "Restoration Raid Healer (0/5/46)",
            split = "0 / 5 / 46",
            desc = "Nejzadanjsi classa Hordy: spam Chain Heal + Windfury Totem pro melee skupinu + Mana Tide Totem!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 24, tree = "Restoration", name = "Improved Healing Wave (5) + Tidal Focus (5) + Ancestral Healing (3)", pts = "15 bodu", icon = "Interface\\Icons\\Spell_Nature_HealingWaveGreater", why = "-5% cena leceni a +25% Armor na tanka po critu." },
                { lvlFrom = 25, lvlTo = 34, tree = "Restoration", name = "Totemic Mastery (1) + Tidal Mastery (5) + Nature's Swiftness (1)", pts = "10 bodu", icon = "Interface\\Icons\\Spell_Nature_RavenForm", why = "Instantni zachranny Healing Wave a +5% Crit!" },
                { lvlFrom = 35, lvlTo = 55, tree = "Restoration", name = "Purification (5) + Mana Tide Totem (1/1) + Restorative Totems (5)", pts = "21 bodu", icon = "Interface\\Icons\\Spell_Frost_SummonWaterElemental", why = "+10% leceni a skupinova obnova many pres Mana Tide Totem!" },
                { lvlFrom = 56, lvlTo = 60, tree = "Enhancement", name = "Ancestral Knowledge (5/5)", pts = "5/5", icon = "Interface\\Icons\\Spell_Shadow_GrimWard", why = "+5% max Mana." },
            },
        },
        ele_pvp = {
            label = "Elemental Burst / PvP (31/0/20)",
            split = "31 / 0 / 20",
            desc = "Legendarni PvP burst: Elemental Mastery -> garantovany crit Chain Lightning + Earth Shock za 3000+ dmg!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 25, tree = "Elemental", name = "Concussion (5) + Call of Flame + Elemental Focus (1) + Elemental Fury (1)", pts = "16 bodu", icon = "Interface\\Icons\\Spell_Fire_Volcano", why = "+100% crit damage na blesky a Clearcasting!" },
                { lvlFrom = 26, lvlTo = 40, tree = "Elemental", name = "Lightning Mastery (5) + Elemental Mastery (1/1)", pts = "15 bodu", icon = "Interface\\Icons\\Spell_Nature_WispHeal", why = "-1s cast na Lightning Bolt / Chain Lightning + 100% crit CD!" },
                { lvlFrom = 41, lvlTo = 60, tree = "Restoration", name = "Tidal Focus (5) + Nature's Guidance (3) + Nature's Swiftness (1/1)", pts = "20 bodu", icon = "Interface\\Icons\\Spell_Nature_RavenForm", why = "Instantni druhy Chain Lightning nebo zachranny heal!" },
            },
        },
    },
    gear = {
        { slot = 1,  slotCs = "Hlava",    prio = 3, pre = { id = 18490, name = "Insightful Hood",            rarity = "rare", src = "Dire Maul North (+Healing, Int)" },         bis = { id = 16947, name = "Helmet of Ten Storms",      rarity = "epic", src = "Onyxia's Lair (T2)" } },
        { slot = 2,  slotCs = "Krk",      prio = 2, pre = { id = 18723, name = "Animated Chain Necklace",    rarity = "rare", src = "Stratholme UD (+33 Healing)" },             bis = { id = 19885, name = "Jin'do's Evil Eye",         rarity = "epic", src = "Zul'Gurub - Jin'do" } },
        { slot = 3,  slotCs = "Ramena",   prio = 3, pre = { id = 15061, name = "Living Shoulders",           rarity = "rare", src = "Leatherworking (+53 Healing!)" },           bis = { id = 18810, name = "Wild Growth Spaulders",     rarity = "epic", src = "Molten Core - Majordomo (+62 Heal!)" } },
        { slot = 5,  slotCs = "Hrud",     prio = 4, pre = { id = 13346, name = "Robes of the Exalted",       rarity = "rare", src = "Stratholme UD - Baron (+68 Healing!)" },    bis = { id = 16950, name = "Breastplate of Ten Storms", rarity = "epic", src = "BWL Nefarian (T2 3-set = +25% Chain Heal!)" } },
        { slot = 6,  slotCs = "Opasek",   prio = 2, pre = { id = 18327, name = "Whipvine Cord",              rarity = "rare", src = "Dire Maul East (+31 Healing)" },            bis = { id = 19162, name = "Corehound Belt",            rarity = "epic", src = "Leatherworking (+62 Healing)" } },
        { slot = 7,  slotCs = "Nohy",     prio = 3, pre = { id = 18386, name = "Padre's Trousers",           rarity = "rare", src = "Dire Maul West (+42 Healing)" },            bis = { id = 19385, name = "Empowered Leggings",        rarity = "epic", src = "BWL Chromaggus (+77 Healing!)" } },
        { slot = 8,  slotCs = "Boty",     prio = 2, pre = { id = 13954, name = "Verdant Footpads",           rarity = "rare", src = "Scholomance (+31 Healing)" },               bis = { id = 19437, name = "Boots of Pure Thought",     rarity = "epic", src = "BWL Trash (+62 Healing)" } },
        { slot = 9,  slotCs = "Zapesti",  prio = 1, pre = { id = 18525, name = "Bracers of Prosperity",      rarity = "rare", src = "Dire Maul Tribute" },                       bis = { id = 16943, name = "Bracers of Ten Storms",     rarity = "epic", src = "BWL Razorgore (T2)" } },
        { slot = 10, slotCs = "Ruce",     prio = 2, pre = { id = 12554, name = "Hands of the Exalted Herald",rarity = "rare", src = "BRD (+33 Healing)" },                       bis = { id = 16948, name = "Gauntlets of Ten Storms",   rarity = "epic", src = "BWL Draci (T2)" } },
        { slot = 11, slotCs = "Prsten 1", prio = 3, pre = { id = 16058, name = "Fordring's Seal",            rarity = "rare", src = "Quest: In Dreams (EPL)" },                  bis = { id = 19140, name = "Cauterizing Band",          rarity = "epic", src = "Molten Core - Majordomo" } },
        { slot = 12, slotCs = "Prsten 2", prio = 2, pre = { id = 18395, name = "Emerald Flame Ring",         rarity = "rare", src = "Dire Maul West" },                          bis = { id = 19382, name = "Pure Elementium Band",      rarity = "epic", src = "BWL Nefarian" } },
        { slot = 13, slotCs = "Trinket 1",prio = 4, pre = { id = 12930, name = "Briarwood Reed",             rarity = "rare", src = "UBRS - Jed (+29 Healing)" },                bis = { id = 19395, name = "Rejuvenating Gem",          rarity = "epic", src = "BWL Draci (+66 Heal, 9 MP5)" } },
        { slot = 14, slotCs = "Trinket 2",prio = 3, pre = { id = 18371, name = "Mindtap Talisman",           rarity = "rare", src = "Dire Maul West (11 MP5!)" },                bis = { id = 18371, name = "Mindtap / Zandalarian Charm", rarity = "epic", src = "Dire Maul / ZG" } },
        { slot = 15, slotCs = "Plast",    prio = 3, pre = { id = 18510, name = "Hide of the Wild",           rarity = "epic", src = "Leatherworking (+42 Healing!)" },           bis = { id = 19430, name = "Shroud of Pure Thought",    rarity = "epic", src = "BWL Firemaw" } },
        { slot = 16, slotCs = "Zbran",    prio = 4, pre = { id = 11923, name = "Hammer of Grace",            rarity = "rare", src = "BRD (+31 Healing)" },                       bis = { id = 19360, name = "Lok'amir il Romathis",      rarity = "epic", src = "BWL Nefarian (+84 Heal!)" } },
        { slot = 17, slotCs = "Off-Hand", prio = 3, pre = { id = 18523, name = "Brightly Glowing Stone",     rarity = "rare", src = "Dire Maul North (+37 Healing)" },           bis = { id = 19312, name = "Lei of the Lifegiver",      rarity = "epic", src = "AV Exalted (+53 Healing!)" } },
    },
    cheatSheet = {
        stats = {
            { name = "1. Healing Power (+Healing)", note = "Posiluje Chain Heal Rank 1 & Rank 3." },
            { name = "2. MP5 (Mana per 5s)", note = "Shaman nema Spirit regeneraci pri casteni - MP5 je klicove!" },
            { name = "3. Intellect & Spell Crit", note = "Spousti Ancestral Healing (+25% Armor na tanky)." },
        },
        rotation = {
            { name = "1. Windfury Totem + Strength of Earth", note = "Vzdy udrzuj u sve melee skupiny (Warriori/Roguove te budou milovat)!" },
            { name = "2. Chain Heal (Rank 1 & Rank 3)", note = "Hlavni raidove kouzlo - automaticky skace na nejzranenejsi hrace." },
            { name = "3. Mana Tide Totem + Nature's Swiftness", note = "Obnova many a instantni Healing Wave v nouzi." },
        },
        enchants = {
            { name = "Zbran & Zapesti", note = "+55 Healing * +24 Healing" },
            { name = "Hrud & Boty", note = "+100 Mana / +4 Stats * Minor Speed" },
        },
        consumables = {
            { name = "Major Mana Potion & Dark Rune", note = "Povinna zasoba do raidu." },
            { name = "Mageblood Potion & Nightfin Soup & Brilliant Mana Oil", note = "Maximalni MP5 pro nonstop Chain Heal." },
        },
        professions = {
            { name = "Engineering / Alchemy", note = "PvP utility nebo vlastni mana potiony a Mageblood." },
            { name = "Herbalism / Leatherworking", note = "Zdroj zlata a Hide of the Wild." },
        },
    },
}

-- =========================================================================
-- 6. MAGE
-- =========================================================================
NS.Data.Builds["MAGE"] = {
    id = "mage",
    title = "Mage (Classic 60)",
    defaultLevelingMode = "frost_lvl",
    defaultEndgameMode = "frost_60",
    modeOrder = {
        { id = "frost_lvl", label = "Frost Leveling & AoE", width = 148 },
        { id = "frost_60",  label = "Frost Raid (MC/BWL)",  width = 142 },
        { id = "fire_60",   label = "Fire Raid (Endgame)",  width = 136 },
        { id = "pvp_frost", label = "Frost / Arcane PvP",   width = 132 },
    },
    levelingUpgrades = {
        { minLvl = 1,  maxLvl = 16, slotCs = "Hulka (Wand)", id = 11288, name = "Lesser / Greater Magic Wand", src = "Enchanting / Aukce (lvl 5 / 13)", reason = "Dorazej moby hulkou bez ztraty many!" },
        { minLvl = 17, maxLvl = 28, slotCs = "Hul (Staff)",  id = 2042,  name = "Emberstone Staff / Crescent Staff", src = "The Deadmines (Aliance) / Wailing Caverns quest (Horda)", reason = "Vysoky Intellect a Spirit na rychlejsi questovani." },
        { minLvl = 29, maxLvl = 43, slotCs = "Hul (Staff)",  id = 7713,  name = "Illusionary Rod / Hypnotic Blade", src = "Scarlet Monastery Library - Arcanist Doan", reason = "Nejlepsi mid-level caster zbran az k levelu 45!" },
        { minLvl = 44, maxLvl = 54, slotCs = "Hul (Staff)",  id = 18082, name = "Zum'rah's Vexing Cane", src = "Zul'Farrak - Witch Doctor Zum'rah (+21 Spell Power!)", reason = "Prvni silna +Spell Power hul pred Pre-Raid BiS." },
    },
    modes = {
        frost_lvl = {
            label = "Frost Leveling & AoE (0/0/51)",
            split = "0 / 0 / 51",
            desc = "Nejbezpecnejsi a nejrychlejsi caster leveling: zpomalovani mobu, Ice Barrier stit a od lvl 22 moznost Blizzard AoE farmeni!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 14, tree = "Frost", name = "Improved Frostbolt (5/5)", pts = "5/5", icon = "Interface\\Icons\\Spell_Frost_FrostBolt02", why = "-0.5s cast na hlavni kouzlo Frostbolt!" },
                { lvlFrom = 15, lvlTo = 17, tree = "Frost", name = "Elemental Precision (3/3)", pts = "3/3", icon = "Interface\\Icons\\Spell_Ice_MagicDamage", why = "+6% Spell Hit zdarma - temer zadne resisty!" },
                { lvlFrom = 18, lvlTo = 22, tree = "Frost", name = "Frostbite (3) nebo Permafrost (3) + Improved Blizzard (3)", pts = "6 bodu", icon = "Interface\\Icons\\Spell_Frost_IceStorm", why = "S Imp. Blizzard zpomalis celou skupinu mobu na 65% (pokud AoE farmis, neber Frostbite!)." },
                { lvlFrom = 23, lvlTo = 28, tree = "Frost", name = "Piercing Ice (3) + Cold Snap (1) + Ice Shards (5)", pts = "9 bodu", icon = "Interface\\Icons\\Spell_Frost_WizardMark", why = "+100% crit damage pro Frost kouzla a reset vsech Frost CD!" },
                { lvlFrom = 29, lvlTo = 35, tree = "Frost", name = "Shatter (5/5) + Ice Block (1/1)", pts = "6 bodu", icon = "Interface\\Icons\\Spell_Frost_Frost", why = "+50% Crit na zmrazene moby (Frost Nova -> Frostbolt + Cone of Cold)!" },
                { lvlFrom = 36, lvlTo = 40, tree = "Frost", name = "Frost Channeling (3) + Cone of Cold (3) + Ice Barrier (1/1)", pts = "7 bodu", icon = "Interface\\Icons\\Spell_Ice_Lament", why = "Ice Barrier stit te udela nesmrtelnym pri solo questech i AoE!" },
                { lvlFrom = 41, lvlTo = 60, tree = "Arcane", name = "Arcane Subtlety + Arcane Concentration (5/5 Clearcasting) + Evocation", pts = "15 bodu", icon = "Interface\\Icons\\Spell_Shadow_ManaBurn", why = "10% sance na kouzlo zadarmo (Clearcasting) - nekonecna mana!" },
            },
        },
        frost_60 = {
            label = "Arcane Power Frost Raid (31/0/20)",
            split = "31 / 0 / 20",
            desc = "Top raid DPS pro Molten Core a BWL: Arcane Power (+30% Spell Dmg!) + Presence of Mind + Frostbolt spam.",
            roadmap = {
                { lvlFrom = 10, lvlTo = 24, tree = "Arcane", name = "Arcane Subtlety (2) + Arcane Focus (3) + Arcane Concentration (5) + Arcane Meditation (3)", pts = "15 bodu", icon = "Interface\\Icons\\Spell_Shadow_ManaBurn", why = "Clearcasting a 15% regenerace many behem boje." },
                { lvlFrom = 25, lvlTo = 40, tree = "Arcane", name = "Presence of Mind (1) + Arcane Mind (5) + Arcane Instability (3) + Arcane Power (1/1)", pts = "16 bodu", icon = "Interface\\Icons\\Spell_Nature_Lightning", why = "+30% Spell Damage burst + instantni Frostbolt!" },
                { lvlFrom = 41, lvlTo = 60, tree = "Frost", name = "Elemental Precision (3) + Imp. Frostbolt (5) + Ice Shards (5) + Piercing Ice (3) + Frost Channeling (3)", pts = "20 bodu", icon = "Interface\\Icons\\Spell_Frost_FrostBolt02", why = "+6% Hit, +100% crit dmg a -15% cena Frostboltu!" },
            },
        },
        fire_60 = {
            label = "Fire Raid Endgame (17/31/3)",
            split = "17 / 31 / 3",
            desc = "Absolutni #1 caster DPS v ZG, AQ40, Naxxramasu a Mount Hyjal diky Rolling Ignite!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 26, tree = "Arcane", name = "Arcane Subtlety (2) + Arcane Concentration (5) + Arcane Meditation (3)", pts = "17 bodu", icon = "Interface\\Icons\\Spell_Shadow_ManaBurn", why = "Clearcasting a mensi threat." },
                { lvlFrom = 27, lvlTo = 57, tree = "Fire", name = "Imp. Fireball (5) + Ignite (5) + Incinerate (2) + Imp. Scorch (3) + Critical Mass (3) + Fire Power (5) + Combustion (1)", pts = "31 bodu", icon = "Interface\\Icons\\Spell_Fire_FireBolt02", why = "Ignite (+40% crit dmg jako DoT) + +15% Fire vulnerability ze Scorche!" },
                { lvlFrom = 58, lvlTo = 60, tree = "Frost", name = "Elemental Precision (3/3)", pts = "3/3", icon = "Interface\\Icons\\Spell_Ice_MagicDamage", why = "+6% Spell Hit (plati i pro Fire kouzla!)." },
            },
        },
        pvp_frost = {
            label = "Frost PvP Shatter (17/0/34)",
            split = "17 / 0 / 34",
            desc = "Kral World PvP a Battlegroundu: Ice Block, Cold Snap, Ice Barrier a Counterspell silence!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 26, tree = "Arcane", name = "Imp. Counterspell (2/2) + Arcane Concentration (5)", pts = "17 bodu", icon = "Interface\\Icons\\Spell_Frost_IceShock", why = "4s Silence na nepratelske healery a castery!" },
                { lvlFrom = 27, lvlTo = 60, tree = "Frost", name = "Frostbite (3) + Shatter (5) + Cold Snap (1) + Ice Block (1) + Ice Barrier (1)", pts = "34 bodu", icon = "Interface\\Icons\\Spell_Frost_Frost", why = "Dvojity Ice Block, dvojita Nova a obrovske Shatter crity!" },
            },
        },
    },
    gear = {
        { slot = 1,  slotCs = "Hlava",    prio = 3, pre = { id = 10504, name = "Green Lens of Frozen Wrath / Spellweaver", rarity = "rare", src = "Engineering / UBRS (+Spell Power)" }, bis = { id = 19375, name = "Mish'undare, Circlet of the Mind Flayer", rarity = "epic", src = "BWL Nefarian (+35 SP, +2% Crit!)" } },
        { slot = 2,  slotCs = "Krk",      prio = 3, pre = { id = 18691, name = "Dark Advisor's Pendant / Star of Mystaria", rarity = "rare", src = "Scholomance / Stratholme (+1% Hit)" }, bis = { id = 18814, name = "Choker of the Fire Lord", rarity = "epic", src = "Molten Core - Ragnaros (+34 SP!)" } },
        { slot = 3,  slotCs = "Ramena",   prio = 3, pre = { id = 11782, name = "Boreal Mantle",                    rarity = "rare", src = "BRD - Warder Stilgiss (+29 Frost SP)" }, bis = { id = 19370, name = "Mantle of the Blackwing Cabal", rarity = "epic", src = "BWL Razorgore (+34 SP!)" } },
        { slot = 5,  slotCs = "Hrud",     prio = 4, pre = { id = 14152, name = "Robe of the Archmage",             rarity = "epic", src = "Tailoring BoP (+40 SP, +1% Crit!)" },  bis = { id = 19682, name = "Bloodvine Vest",            rarity = "rare", src = "Tailoring ZG (+2% Spell Hit, +27 SP!)" } },
        { slot = 6,  slotCs = "Opasek",   prio = 3, pre = { id = 11662, name = "Ban'thok Sash",                    rarity = "rare", src = "BRD Arena (+1% Spell Hit, +12 SP!)" }, bis = { id = 19136, name = "Mana Igniting Cord",        rarity = "epic", src = "Molten Core (+25 SP, +1% Crit)" } },
        { slot = 7,  slotCs = "Nohy",     prio = 4, pre = { id = 13170, name = "Skyshroud Leggings",               rarity = "rare", src = "LBRS - Highlord Omokk (+34 SP!)" },    bis = { id = 19683, name = "Bloodvine Leggings",        rarity = "rare", src = "Tailoring ZG (+1% Hit, +37 SP!)" } },
        { slot = 8,  slotCs = "Boty",     prio = 3, pre = { id = 11822, name = "Omnicast Boots",                   rarity = "rare", src = "BRD - Golem Lord (+22 SP)" },          bis = { id = 19684, name = "Bloodvine Boots",           rarity = "rare", src = "Tailoring ZG (+1% Hit, +19 SP!)" } },
        { slot = 9,  slotCs = "Zapesti",  prio = 2, pre = { id = 18497, name = "Sublime Wristguards / Tearfall",   rarity = "rare", src = "Dire Maul / Stratholme" },             bis = { id = 19374, name = "Bracers of Arcane Accuracy",rarity = "epic", src = "BWL Broodlord (+1% Hit, +21 SP)" } },
        { slot = 10, slotCs = "Ruce",     prio = 3, pre = { id = 13253, name = "Hands of Power",                   rarity = "rare", src = "LBRS - Quartermaster Zigris (+26 SP)" }, bis = { id = 19407, name = "Ebony Flame / Netherwind",rarity = "epic", src = "BWL Draci" } },
        { slot = 11, slotCs = "Prsten 1", prio = 3, pre = { id = 942,   name = "Freezing Band / Songstone",        rarity = "epic", src = "World BoE (+21 Frost SP) / BRD Quest" }, bis = { id = 19147, name = "Ring of Spell Power",      rarity = "epic", src = "Molten Core (+33 SP!)" } },
        { slot = 12, slotCs = "Prsten 2", prio = 3, pre = { id = 12543, name = "Songstone of Ironforge / Eye of Orgrimmar", rarity = "rare", src = "Quest BRD Princess (+18 SP)" }, bis = { id = 19403, name = "Band of Forced Concentration", rarity = "epic", src = "BWL Ebonroc (+1% Hit, +21 SP)" } },
        { slot = 13, slotCs = "Trinket 1",prio = 4, pre = { id = 12930, name = "Briarwood Reed",                   rarity = "rare", src = "UBRS - Jed (+29 Spell Power!)" },      bis = { id = 19379, name = "Neltharion's Tear",         rarity = "epic", src = "BWL Nefarian (+2% Hit, +44 SP!!)" } },
        { slot = 14, slotCs = "Trinket 2",prio = 3, pre = { id = 13968, name = "Eye of the Beast",                 rarity = "rare", src = "Quest UBRS (+2% Spell Crit!)" },       bis = { id = 18820, name = "Talisman of Ephemeral Power", rarity = "epic", src = "Molten Core (+175 SP use!)" } },
        { slot = 15, slotCs = "Plast",    prio = 2, pre = { id = 13386, name = "Archivist Cape of Frozen Wrath",   rarity = "rare", src = "Stratholme Live" },                    bis = { id = 19378, name = "Cloak of the Brood Lord",   rarity = "epic", src = "BWL Nefarian (+28 SP)" } },
        { slot = 16, slotCs = "Zbran",    prio = 4, pre = { id = 18534, name = "Rod of the Ogre Magi",             rarity = "rare", src = "Dire Maul Tribute (+23 SP, +1% Crit)" }, bis = { id = 19356, name = "Staff of the Shadow Flame", rarity = "epic", src = "BWL Nefarian (+84 SP, +2% Crit!)" } },
        { slot = 18, slotCs = "Hulka",    prio = 2, pre = { id = 13938, name = "Bonecreeper Stylus",               rarity = "rare", src = "Scholomance (+11 SP)" },               bis = { id = 19130, name = "Cold Snap / Touch of Chaos",rarity = "epic", src = "Azuregos / ZG" } },
    },
    cheatSheet = {
        stats = {
            { name = "1. Spell Hit (16% Cap / 10% s Elem. Precision)", note = "1% Spell Hit = nejvyssi DPS narust na raid bossech!" },
            { name = "2. Spell Power (Frost / Fire)", note = "Primo zveda kazdy Frostbolt i Fireball." },
            { name = "3. Spell Critical Strike", note = "Klicove hlavne pro Fire (Ignite!) a Shatter." },
            { name = "4. Intellect", note = "59.5 Int = 1% Spell Crit + vetsi mana." },
        },
        rotation = {
            { name = "1. Frost: Frostbolt spam", note = "Kombinuj s Arcane Power + Presence of Mind + Trinket!" },
            { name = "2. Fire: 5x Scorch -> Fireball spam", note = "Udrzuj 5 stacku Fire Vulnerability (+15% dmg) a Combustion na CD." },
            { name = "3. Evocation & Mana Ruby", note = "Doplnuj manu behem boje bez ztraty DPS." },
        },
        enchants = {
            { name = "Zbran", note = "Spell Power (+30 SP) nebo Winter's Might (+7 Frost)" },
            { name = "Hlava & Nohy", note = "Zul'Gurub Mage Enchant (+18 SP, +1% Hit!)" },
            { name = "Ruce & Boty", note = "Frost/Fire Power (+20 SP) * Minor Speed" },
        },
        consumables = {
            { name = "Greater Arcane Elixir & Elixir of Frost/Fire Power", note = "+35 SP + +15/+40 SP dohromady!" },
            { name = "Flask of Supreme Power & Brilliant Wizard Oil", note = "+150 SP na 2h + +36 SP & +1% Crit na zbran." },
        },
        professions = {
            { name = "Tailoring (TOP pro Maga)", note = "Robe of the Archmage + Bloodvine 3-set (+2% Spell Crit bonus!)." },
            { name = "Engineering", note = "Goblin Sapper Charge pro masivni AoE + PvP reflectory." },
        },
    },
}

-- =========================================================================
-- 7. WARLOCK
-- =========================================================================
NS.Data.Builds["WARLOCK"] = {
    id = "warlock",
    title = "Warlock (Classic 60)",
    defaultLevelingMode = "aff_lvl",
    defaultEndgameMode = "ds_ruin",
    modeOrder = {
        { id = "aff_lvl", label = "Affliction Drain Leveling", width = 160 },
        { id = "ds_ruin", label = "DS/Ruin Raid 60 (BiS)",     width = 144 },
        { id = "sm_ruin", label = "SM/Ruin Raid / Farm",       width = 132 },
        { id = "sl_pvp",  label = "Soul Link PvP",             width = 112 },
    },
    levelingUpgrades = {
        { minLvl = 1,  maxLvl = 17, slotCs = "Hulka (Wand)", id = 11288, name = "Lesser / Greater Magic Wand", src = "Enchanting / Aukce (lvl 5 / 13)", reason = "DoTky + Wand znamena nulove pauzy na piti od lvl 5!" },
        { minLvl = 18, maxLvl = 34, slotCs = "Hulka / Hul",  id = 7001,  name = "Gravestone Scepter / Staff of Orgrimmar", src = "Blackfathom Deeps quest / RFC / WC", reason = "Silny zaklad nez na lvl 38 ziskas Drain Tanking + Dark Pact." },
        { minLvl = 35, maxLvl = 47, slotCs = "Zbran",        id = 7714,  name = "Hypnotic Blade / Shadoweave Set", src = "Scarlet Monastery Library / Tailoring (+Shadow Dmg!)", reason = "Shadoweave set (Tailoring) drasticky zveda Corruption & Drain Life!" },
        { minLvl = 48, maxLvl = 54, slotCs = "Hrud",         id = 14153, name = "Robe of the Void / Felcloth Gloves", src = "Tailoring (+Shadow Damage)", reason = "Obrovsky +Shadow Spell Power na zaver levelingu." },
    },
    modes = {
        aff_lvl = {
            label = "Affliction Drain Tanking (31/20/0)",
            split = "31 / 20 / 0",
            desc = "Nulove prestavky: DoTkujes 2-3 moby naraz, lecis se pres Drain Life a pres Life Tap / Dark Pact mas nekonecnou manu!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 14, tree = "Affliction", name = "Improved Corruption (5/5)", pts = "5/5", icon = "Interface\\Icons\\Spell_Shadow_AbominationExplosion", why = "Instantni Corruption - absolutni zaklad Warlocka!" },
                { lvlFrom = 15, lvlTo = 19, tree = "Affliction", name = "Suppression (3) + Improved Life Tap (2/2)", pts = "5 bodu", icon = "Interface\\Icons\\Spell_Shadow_BurningSpirit", why = "+6% Hit na DoTky a +20% many z Life Tap." },
                { lvlFrom = 20, lvlTo = 24, tree = "Affliction", name = "Improved Drain Life (5/5)", pts = "5/5", icon = "Interface\\Icons\\Spell_Shadow_LifeDrain02", why = "+10% leceni z Drain Life - zacinas tankovat moby sam!" },
                { lvlFrom = 25, lvlTo = 29, tree = "Affliction", name = "Fel Concentration (5/5)", pts = "5/5", icon = "Interface\\Icons\\Spell_Shadow_FingerOfDeath", why = "70% odolnost proti preruseni Drain Life, kdyz te mob bije!" },
                { lvlFrom = 30, lvlTo = 35, tree = "Affliction", name = "Nightfall (2/2) + Grim Reach (2) + Siphon Life (1/1)", pts = "6 bodu", icon = "Interface\\Icons\\Spell_Shadow_Twilight", why = "Instantni Shadow Bolty zadarmo + extra HoT leceni!" },
                { lvlFrom = 36, lvlTo = 40, tree = "Affliction", name = "Shadow Mastery (5/5) + Dark Pact (1/1)", pts = "6 bodu", icon = "Interface\\Icons\\Spell_Shadow_ShadeTrueSight", why = "+10% Shadow Damage a cerpani many ze Succuby/Impa (nulove piti!)." },
                { lvlFrom = 41, lvlTo = 60, tree = "Demonology", name = "Demonic Embrace (5) + Fel Intellect + Master Demonologist", pts = "20 bodu", icon = "Interface\\Icons\\Spell_Shadow_Metamorphosis", why = "+15% Stamina a silnejsi demoni." },
            },
        },
        ds_ruin = {
            label = "DS / Ruin Raid 60 (7/21/23)",
            split = "7 / 21 / 23",
            desc = "Nejvyssi raid DPS pro Shadow Bolt spam: obetuj Succubu (+15% Shadow Dmg) + Ruin (+100% crit damage)!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 16, tree = "Affliction", name = "Improved Corruption (5) + Improved Life Tap (2)", pts = "7 bodu", icon = "Interface\\Icons\\Spell_Shadow_BurningSpirit", why = "Efektivni Life Tap v raidech." },
                { lvlFrom = 17, lvlTo = 37, tree = "Demonology", name = "Demonic Embrace (5) + Improved Imp (3) + Fel Stamina/Int + Demonic Sacrifice (1/1)", pts = "21 bodu", icon = "Interface\\Icons\\Spell_Shadow_PsychicScream", why = "Obetuj Succubu pred pullnutim bosse = trvalych +15% Shadow Damage!" },
                { lvlFrom = 38, lvlTo = 60, tree = "Destruction", name = "Improved Shadow Bolt (5) + Bane (5) + Devastation (5) + Ruin (1/1)", pts = "23 bodu", icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain", why = "Ruin (+100% crit dmg) + ISB (+20% Shadow dmg debuff pro cely raid!)." },
            },
        },
        sm_ruin = {
            label = "SM / Ruin Hybrid (30/0/21)",
            split = "30 / 0 / 21",
            desc = "Univerzalni raid & farm build: silny Shadow Bolt (Ruin) + Nightfall + Imp (Blood Pact pro tank skupinu).",
            roadmap = {
                { lvlFrom = 10, lvlTo = 39, tree = "Affliction", name = "Imp. Corruption (5) + Imp. Life Tap (2) + Nightfall (2) + Shadow Mastery (5/5)", pts = "30 bodu", icon = "Interface\\Icons\\Spell_Shadow_ShadeTrueSight", why = "+10% Shadow Damage + instantni Shadow Bolty." },
                { lvlFrom = 40, lvlTo = 60, tree = "Destruction", name = "Imp. Shadow Bolt (5) + Bane (5) + Devastation (5) + Ruin (1/1)", pts = "21 bodu", icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain", why = "+100% crit damage na Shadow Bolt." },
            },
        },
        sl_pvp = {
            label = "Soul Link Tank PvP (20/31/0)",
            split = "20 / 31 / 0",
            desc = "Nesmrtelny PvP monster: 30% prijateho poskozeni jde do Felhuntera/Voidwalkera + okamzity Spell Lock!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 40, tree = "Demonology", name = "Demonic Embrace (5) + Fel Domination (1) + Master Summoner (2) + Soul Link (1/1)", pts = "31 bodu", icon = "Interface\\Icons\\Spell_Shadow_GatherShadows", why = "Soul Link (-30% damage) + 0.5s resummon demona!" },
                { lvlFrom = 41, lvlTo = 60, tree = "Affliction", name = "Imp. Corruption (5) + Nightfall (2) + Curse of Exhaustion", pts = "20 bodu", icon = "Interface\\Icons\\Spell_Shadow_GrimWard", why = "Instantni DoTky a zpomaleni melee nepratel." },
            },
        },
    },
    gear = {
        { slot = 1,  slotCs = "Hlava",    prio = 3, pre = { id = 14111, name = "Felcloth Hood",             rarity = "rare", src = "Tailoring (+30 Shadow SP!)" },               bis = { id = 19375, name = "Mish'undare, Circlet",      rarity = "epic", src = "BWL Nefarian (+35 SP, +2% Crit)" } },
        { slot = 2,  slotCs = "Krk",      prio = 3, pre = { id = 18691, name = "Dark Advisor's Pendant",    rarity = "rare", src = "Scholomance (+20 Shadow SP)" },              bis = { id = 18814, name = "Choker of the Fire Lord",   rarity = "epic", src = "Molten Core - Ragnaros (+34 SP)" } },
        { slot = 3,  slotCs = "Ramena",   prio = 3, pre = { id = 14112, name = "Felcloth Shoulders",        rarity = "rare", src = "Tailoring (+26 Shadow SP)" },                bis = { id = 19370, name = "Mantle of the Blackwing",   rarity = "epic", src = "BWL Razorgore (+34 SP)" } },
        { slot = 5,  slotCs = "Hrud",     prio = 4, pre = { id = 14153, name = "Robe of the Void",          rarity = "epic", src = "Tailoring BoP (+46 Shadow SP!)" },           bis = { id = 19682, name = "Bloodvine Vest",            rarity = "rare", src = "Tailoring ZG (+2% Hit, +27 SP!)" } },
        { slot = 6,  slotCs = "Opasek",   prio = 3, pre = { id = 11662, name = "Ban'thok Sash",             rarity = "rare", src = "BRD Arena (+1% Spell Hit!)" },               bis = { id = 19136, name = "Mana Igniting Cord",        rarity = "epic", src = "Molten Core (+25 SP, +1% Crit)" } },
        { slot = 7,  slotCs = "Nohy",     prio = 4, pre = { id = 13170, name = "Skyshroud Leggings",        rarity = "rare", src = "LBRS (+34 SP)" },                            bis = { id = 19683, name = "Bloodvine Leggings",        rarity = "rare", src = "Tailoring ZG (+1% Hit, +37 SP!)" } },
        { slot = 8,  slotCs = "Boty",     prio = 3, pre = { id = 11822, name = "Omnicast Boots",            rarity = "rare", src = "BRD (+22 SP)" },                             bis = { id = 19684, name = "Bloodvine Boots",           rarity = "rare", src = "Tailoring ZG (+1% Hit, +19 SP!)" } },
        { slot = 9,  slotCs = "Zapesti",  prio = 2, pre = { id = 18497, name = "Sublime Wristguards",       rarity = "rare", src = "Dire Maul North" },                          bis = { id = 19374, name = "Bracers of Arcane Accuracy",rarity = "epic", src = "BWL Broodlord (+1% Hit, +21 SP)" } },
        { slot = 10, slotCs = "Ruce",     prio = 3, pre = { id = 18407, name = "Felcloth Gloves",           rarity = "rare", src = "Tailoring (+33 Shadow SP!)" },               bis = { id = 19407, name = "Ebony Flame Gloves",        rarity = "epic", src = "BWL Ebonroc (+43 Shadow SP!)" } },
        { slot = 11, slotCs = "Prsten 1", prio = 3, pre = { id = 12543, name = "Songstone / Eye of Orgrimmar", rarity = "rare", src = "BRD Quest (+18 SP)" },                    bis = { id = 19147, name = "Ring of Spell Power",       rarity = "epic", src = "Molten Core (+33 SP)" } },
        { slot = 12, slotCs = "Prsten 2", prio = 3, pre = { id = 13001, name = "Maiden's Circle",           rarity = "rare", src = "World BoE (+18 SP, +1% Crit)" },             bis = { id = 19403, name = "Band of Forced Concentration", rarity = "epic", src = "BWL Ebonroc (+1% Hit, +21 SP)" } },
        { slot = 13, slotCs = "Trinket 1",prio = 4, pre = { id = 12930, name = "Briarwood Reed",            rarity = "rare", src = "UBRS - Jed (+29 SP)" },                      bis = { id = 19379, name = "Neltharion's Tear",         rarity = "epic", src = "BWL Nefarian (+2% Hit, +44 SP!!)" } },
        { slot = 14, slotCs = "Trinket 2",prio = 3, pre = { id = 13968, name = "Eye of the Beast",          rarity = "rare", src = "Quest UBRS (+2% Spell Crit)" },              bis = { id = 18820, name = "Talisman of Ephemeral Power", rarity = "epic", src = "Molten Core (+175 SP use!)" } },
        { slot = 15, slotCs = "Plast",    prio = 2, pre = { id = 18350, name = "Amplifying Cloak",          rarity = "rare", src = "Dire Maul West (+18 SP)" },                  bis = { id = 19378, name = "Cloak of the Brood Lord",   rarity = "epic", src = "BWL Nefarian (+28 SP)" } },
        { slot = 16, slotCs = "Zbran",    prio = 4, pre = { id = 18534, name = "Rod of the Ogre Magi",      rarity = "rare", src = "Dire Maul Tribute (+23 SP, +1% Crit)" },     bis = { id = 19356, name = "Staff of the Shadow Flame", rarity = "epic", src = "BWL Nefarian (+84 SP, +2% Crit!)" } },
        { slot = 18, slotCs = "Hulka",    prio = 2, pre = { id = 13938, name = "Bonecreeper Stylus",        rarity = "rare", src = "Scholomance (+11 SP)" },                     bis = { id = 19927, name = "Mar'li's Touch / Touch of Chaos", rarity = "epic", src = "Zul'Gurub (+18 SP)" } },
    },
    cheatSheet = {
        stats = {
            { name = "1. Spell Hit (16% Cap!)", note = "Warlock nema v Destruction zadny Hit talent -> Bloodvine & Neltharion's Tear jsou ZLATY DUL!" },
            { name = "2. Shadow Spell Power", note = "Primo zveda Shadow Bolt (85.7% koeficient!)." },
            { name = "3. Spell Critical Strike", note = "Spousti Improved Shadow Bolt (+20% Shadow Dmg) a Ruin (+100% crit dmg)." },
            { name = "4. Stamina & Intellect", note = "Vice HP = vice Life Tapu." },
        },
        rotation = {
            { name = "1. Prirazeny Curse (Elements / Shadow / Recklessness)", note = "Vzdy jako prvni kouzlo na bosse dle raid leadera!" },
            { name = "2. Shadow Bolt spam", note = "Hlavni zdroj raid DPS (hlidej si Threat Meter - nemas threat reset!)." },
            { name = "3. Life Tap (pri pohybu)", note = "Doplnuj manu, kdyz se presouvas, at neztracis cast time." },
        },
        enchants = {
            { name = "Zbran & Ruce", note = "+30 Spell Power * +20 Shadow Power" },
            { name = "Hlava & Nohy", note = "Zul'Gurub Warlock Enchant (+18 SP)" },
            { name = "Boty", note = "Minor Speed" },
        },
        consumables = {
            { name = "Elixir of Shadow Power & Greater Arcane Elixir", note = "+40 Shadow SP + +35 SP = +75 SP!" },
            { name = "Flask of Supreme Power & Brilliant Wizard Oil", note = "+150 SP + +36 SP & +1% Crit." },
        },
        professions = {
            { name = "Tailoring (TOP)", note = "Bloodvine 3-set (+2% Spell Crit bonus!) a Robe of the Void." },
            { name = "Engineering / Herbalism", note = "Sapper Charge nebo solo Maraudon/DM East farmeni." },
        },
    },
}

-- =========================================================================
-- 8. DRUID
-- =========================================================================
NS.Data.Builds["DRUID"] = {
    id = "druid",
    title = "Druid (Classic 60)",
    defaultLevelingMode = "feral_lvl",
    defaultEndgameMode = "resto_60",
    modeOrder = {
        { id = "feral_lvl", label = "Feral Cat Leveling", width = 138 },
        { id = "resto_60",  label = "Resto Raid Healer",  width = 134 },
        { id = "bear_tank", label = "Feral Bear Tank",    width = 122 },
        { id = "bal_pvp",   label = "Balance / Moonkin",  width = 128 },
    },
    levelingUpgrades = {
        { minLvl = 1,  maxLvl = 19, slotCs = "Hul",       id = 6505,  name = "Crescent Staff / Staff of Westfall", src = "Wailing Caverns quest / The Deadmines quest", reason = "Vysoky Spirit & Stamina pred odemcenim Cat Form na lvl 20!" },
        { minLvl = 20, maxLvl = 34, slotCs = "2H Palice", id = 9449,  name = "Manual Crowd Pummeler", src = "Gnomeregan - Crowd Pummeler 9-60 (lvl 29+)", reason = "Aktivace +50% Attack Speed (3 nabiti) = nejsilnejsi Feral zbran v celem Classicu!" },
        { minLvl = 35, maxLvl = 49, slotCs = "Hlava",     id = 8345,  name = "Wolfshead Helm", src = "Tribal Leatherworking / AH (lvl 40!)", reason = "ABSOLUTE BiS helma pro Feral Cat az do konce hry (+20 Energy pri vstupu do Cat Form)!" },
        { minLvl = 50, maxLvl = 54, slotCs = "2H Zbran",  id = 943,   name = "Warden Staff / Bonecrusher", src = "World BoE (Bear BiS!) / Dire Maul quest", reason = "Warden Staff (+262 Armor) je BiS Bear Tank hul az do AQ40!" },
    },
    modes = {
        feral_lvl = {
            label = "Feral Cat Leveling (0/30/21)",
            split = "0 / 30 / 21",
            desc = "Jeden z nejplynulejsich leveleru ve hre: od lvl 21 behas o 30% rychleji v kocce, bez pauz na manu, a v Bear Form odtankujes kazdy dungeon!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 14, tree = "Feral Combat", name = "Ferocity (5/5)", pts = "5/5", icon = "Interface\\Icons\\Ability_Hunter_Pet_Hyena", why = "-5 Energy na Claw a Rake -> mnohem rychlejsi killy!" },
                { lvlFrom = 15, lvlTo = 19, tree = "Feral Combat", name = "Feral Instinct (3) + Brutal Impact (2)", pts = "5 bodu", icon = "Interface\\Icons\\Ability_Ambush", why = "Lepsi Stealth a delsi Bash stun." },
                { lvlFrom = 20, lvlTo = 21, tree = "Feral Combat", name = "Feline Swiftness (2/2)", pts = "2/2", icon = "Interface\\Icons\\Spell_Nature_SpiritWolf", why = "+30% rychlost behu v Cat Form uz na lvl 20-21! Brutalni zrychleni levelingu!" },
                { lvlFrom = 22, lvlTo = 26, tree = "Feral Combat", name = "Sharpened Claws (3) + Feral Charge (1) + Blood Frenzy (2)", pts = "6 bodu", icon = "Interface\\Icons\\INV_Misc_MonsterClaw_04", why = "+6% Crit, Charge interrupt a extra combo body pri critu." },
                { lvlFrom = 27, lvlTo = 31, tree = "Feral Combat", name = "Predatory Strikes (3) + Primal Fury (2)", pts = "5 bodu", icon = "Interface\\Icons\\Ability_Hunter_Pet_Cat", why = "Vysoky Attack Power ve forme a Rage pro Bear tankovani." },
                { lvlFrom = 32, lvlTo = 36, tree = "Feral Combat", name = "Savage Fury (2) + Faerie Fire (Feral) (1) + Heart of the Wild (5)", pts = "8 bodu", icon = "Interface\\Icons\\Spell_Holy_BlessingOfAgility", why = "+20% Strength v kocce, +20% Stamina v medvedovi a zdarma Faerie Fire!" },
                { lvlFrom = 37, lvlTo = 45, tree = "Restoration", name = "Furor (5/5) + Naturalist (5/5)", pts = "10 bodu", icon = "Interface\\Icons\\Spell_Holy_BlessingOfStamina", why = "+10% physical damage a 40 Energy okamzite po zmene do Cat Form!" },
                { lvlFrom = 46, lvlTo = 60, tree = "Balance", name = "Natural Weapons (5) + Omen of Clarity (1/1)", pts = "11 bodu", icon = "Interface\\Icons\\Spell_Nature_CrystalBall", why = "Omen of Clarity dava kouzla a Shred zadarmo!" },
            },
        },
        resto_60 = {
            label = "Moonglow / Swiftmend Raid Healer (24/0/27)",
            split = "24 / 0 / 27",
            desc = "Efektivni raid healer s nizkou cenou Healing Touch (Moonglow), Nature's Swiftness, Innervate a Battle Rez!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 29, tree = "Balance", name = "Improved Mark of the Wild (5) + Nature's Grace (1) + Moonglow (3/3)", pts = "24 bodu", icon = "Interface\\Icons\\Spell_Nature_Sentinal", why = "-9% cena leceni a -0.5s cast po critu!" },
                { lvlFrom = 30, lvlTo = 45, tree = "Restoration", name = "Improved Healing Touch (5) + Reflection (3) + Tranquil Spirit (5)", pts = "16 bodu", icon = "Interface\\Icons\\Spell_Nature_HealingTouch", why = "-10% cena a -0.5s cast na Healing Touch (Rank 4 spam!)." },
                { lvlFrom = 46, lvlTo = 60, tree = "Restoration", name = "Nature's Swiftness (1/1) + Gift of Nature (5/5)", pts = "11 bodu", icon = "Interface\\Icons\\Spell_Nature_ProtectionformNature", why = "Instantni velky Healing Touch + +10% vsechno leceni." },
            },
        },
        bear_tank = {
            label = "Feral Bear Tank / Offtank (14/32/5)",
            split = "14 / 32 / 5",
            desc = "Masivni Armor, vysoke HP a brutalni single-target threat s Manual Crowd Pummelerem!",
            roadmap = {
                { lvlFrom = 10, lvlTo = 14, tree = "Restoration", name = "Furor (5/5)", pts = "5/5", icon = "Interface\\Icons\\Spell_Holy_BlessingOfStamina", why = "+10 Rage okamzite pri prepnuti do Bear Form." },
                { lvlFrom = 15, lvlTo = 46, tree = "Feral Combat", name = "Ferocity (5) + Thick Hide (5) + Feral Charge (1) + Primal Fury (2) + Heart of the Wild (5) + Leader of the Pack (1)", pts = "32 bodu", icon = "Interface\\Icons\\Spell_Nature_UnyeildingStamina", why = "+3% Melee Crit aura pro skupinu, +20% Stamina a max Armor." },
                { lvlFrom = 47, lvlTo = 60, tree = "Balance", name = "Natural Weapons (5) + Omen of Clarity (1/1)", pts = "14 bodu", icon = "Interface\\Icons\\Spell_Nature_CrystalBall", why = "+10% melee dmg a bezplatne Mauly!" },
            },
        },
        bal_pvp = {
            label = "Balance Moonkin (31/0/20)",
            split = "31 / 0 / 20",
            desc = "Moonkin Form (+3% Spell Crit aura pro Magy a Warlocky!) + silne Starfire crity.",
            roadmap = {
                { lvlFrom = 10, lvlTo = 40, tree = "Balance", name = "Improved Wrath (5) + Vengeance (5) + Moonglow (3) + Moonfury (5) + Moonkin Form (1/1)", pts = "31 bodu", icon = "Interface\\Icons\\Spell_Nature_ForceOfNature", why = "+360% Armor a +3% Spell Crit aura pro caster skupinu!" },
                { lvlFrom = 41, lvlTo = 60, tree = "Restoration", name = "Reflection (3) + Insect Swarm (1) + Nature's Swiftness (1/1)", pts = "20 bodu", icon = "Interface\\Icons\\Spell_Nature_RavenForm", why = "Mana regenerace v boji a instantni zachranny heal." },
            },
        },
    },
    gear = {
        { slot = 1,  slotCs = "Hlava",    prio = 4, pre = { id = 18490, name = "Insightful Hood (Feral: Wolfshead Helm)", rarity = "rare", src = "Dire Maul North / Leatherworking (8345)" }, bis = { id = 16900, name = "Stormrage Cover",            rarity = "epic", src = "Onyxia's Lair (T2)" } },
        { slot = 2,  slotCs = "Krk",      prio = 2, pre = { id = 18723, name = "Animated Chain Necklace",          rarity = "rare", src = "Stratholme UD (+33 Healing)" },            bis = { id = 19885, name = "Jin'do's Evil Eye",          rarity = "epic", src = "Zul'Gurub - Jin'do" } },
        { slot = 3,  slotCs = "Ramena",   prio = 3, pre = { id = 15061, name = "Living Shoulders",                 rarity = "rare", src = "Leatherworking (+53 Healing!)" },          bis = { id = 18810, name = "Wild Growth Spaulders",      rarity = "epic", src = "Molten Core - Majordomo (+62 Heal!)" } },
        { slot = 5,  slotCs = "Hrud",     prio = 4, pre = { id = 13346, name = "Robes of the Exalted",             rarity = "rare", src = "Stratholme UD - Baron (+68 Healing!)" },   bis = { id = 16897, name = "Stormrage Chestguard",       rarity = "epic", src = "BWL Nefarian (T2)" } },
        { slot = 6,  slotCs = "Opasek",   prio = 2, pre = { id = 18327, name = "Whipvine Cord",                    rarity = "rare", src = "Dire Maul East (+31 Healing)" },           bis = { id = 19162, name = "Corehound Belt",             rarity = "epic", src = "Leatherworking (+62 Healing)" } },
        { slot = 7,  slotCs = "Nohy",     prio = 3, pre = { id = 18386, name = "Padre's Trousers (Feral: Devilsaur)", rarity = "rare", src = "Dire Maul West / Leatherworking" },     bis = { id = 19385, name = "Empowered Leggings",         rarity = "epic", src = "BWL Chromaggus (+77 Healing!)" } },
        { slot = 8,  slotCs = "Boty",     prio = 2, pre = { id = 13954, name = "Verdant Footpads",                 rarity = "rare", src = "Scholomance (+31 Healing)" },              bis = { id = 19437, name = "Boots of Pure Thought",      rarity = "epic", src = "BWL Trash (+62 Healing)" } },
        { slot = 9,  slotCs = "Zapesti",  prio = 1, pre = { id = 18525, name = "Bracers of Prosperity",            rarity = "rare", src = "Dire Maul Tribute" },                      bis = { id = 16904, name = "Stormrage Bracers",          rarity = "epic", src = "BWL Razorgore (T2)" } },
        { slot = 10, slotCs = "Ruce",     prio = 3, pre = { id = 12554, name = "Hands of the Exalted (Feral: Devilsaur)", rarity = "rare", src = "BRD / Leatherworking" },          bis = { id = 16899, name = "Stormrage Handguards",       rarity = "epic", src = "BWL Draci (T2)" } },
        { slot = 11, slotCs = "Prsten 1", prio = 3, pre = { id = 16058, name = "Fordring's Seal",                  rarity = "rare", src = "Quest: In Dreams (EPL)" },                 bis = { id = 19140, name = "Cauterizing Band",           rarity = "epic", src = "Molten Core - Majordomo" } },
        { slot = 12, slotCs = "Prsten 2", prio = 2, pre = { id = 18395, name = "Emerald Flame Ring",               rarity = "rare", src = "Dire Maul West" },                         bis = { id = 19382, name = "Pure Elementium Band",       rarity = "epic", src = "BWL Nefarian" } },
        { slot = 13, slotCs = "Trinket 1",prio = 4, pre = { id = 12930, name = "Briarwood Reed",                   rarity = "rare", src = "UBRS - Jed (+29 Healing)" },               bis = { id = 19395, name = "Rejuvenating Gem",           rarity = "epic", src = "BWL Draci (+66 Heal, 9 MP5)" } },
        { slot = 14, slotCs = "Trinket 2",prio = 3, pre = { id = 18470, name = "Royal Seal of Eldre'Thalas",       rarity = "rare", src = "Druid Quest Book (Dire Maul)" },           bis = { id = 19288, name = "Darkmoon Card: Blue Dragon", rarity = "epic", src = "Darkmoon Faire" } },
        { slot = 15, slotCs = "Plast",    prio = 3, pre = { id = 18510, name = "Hide of the Wild",                 rarity = "epic", src = "Leatherworking (+42 Healing!)" },          bis = { id = 19430, name = "Shroud of Pure Thought",     rarity = "epic", src = "BWL Firemaw" } },
        { slot = 16, slotCs = "Zbran",    prio = 4, pre = { id = 11923, name = "Hammer of Grace (Bear: Warden Staff)", rarity = "rare", src = "BRD / World BoE" },                    bis = { id = 19360, name = "Lok'amir il Romathis",       rarity = "epic", src = "BWL Nefarian (+84 Heal!)" } },
        { slot = 17, slotCs = "Off-Hand", prio = 3, pre = { id = 18523, name = "Brightly Glowing Stone",           rarity = "rare", src = "Dire Maul North (+37 Healing)" },          bis = { id = 19312, name = "Lei of the Lifegiver",       rarity = "epic", src = "AV Exalted (+53 Healing!)" } },
    },
    cheatSheet = {
        stats = {
            { name = "1. Resto: Healing Power > Spirit / MP5 > Intellect", note = "Downranked Healing Touch (Rank 4) drzi manu celou bitvu." },
            { name = "2. Feral Cat: Hit (9%) > Strength > Agility > Crit", note = "Wolfshead Helm + Powershifting zdvojnasobi Cat DPS!" },
            { name = "3. Feral Bear: Armor > Stamina > Hit (9%) > Agility", note = "Manual Crowd Pummeler pro max threat na bossech." },
        },
        rotation = {
            { name = "1. Resto: Healing Touch Rank 4", note = "Hlavni leceni; Nature's Swiftness + max rank HT v nouzi." },
            { name = "2. Innervate & Rebirth (Battle Rez)", note = "Dej Innervate hlavnimu Priestovi a setri Rebirth na tanka!" },
            { name = "3. Feral Cat: Shred -> Ferocious Bite -> Shift", note = "Udrzuj Faerie Fire a powershiftuj na 0-10 Energy s Wolfshead Helm." },
        },
        enchants = {
            { name = "Resto Zbran & Zapesti", note = "+55 Healing * +24 Healing" },
            { name = "Feral Zbran & Boty", note = "+25 Agility (2H) * Minor Speed" },
        },
        consumables = {
            { name = "Resto: Major Mana Potion, Dark Rune, Nightfin Soup", note = "Stabilni mana v dlouhych raidech." },
            { name = "Feral: Elixir of the Mongoose & Smoked Desert Dumplings", note = "+25 Agi, +2% Crit, +20 Strength." },
        },
        professions = {
            { name = "Leatherworking (TOP)", note = "Hide of the Wild (Resto BiS) + Wolfshead Helm (Feral BiS) + Devilsaur!" },
            { name = "Engineering / Herbalism", note = "Sapper Charge nebo bleskove sbirani bylin s Travel Form." },
        },
    },
}
