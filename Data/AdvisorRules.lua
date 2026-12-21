-- VoxCodex - Data\AdvisorRules.lua (StudioVoxario)
-- Pravidla pro Smart Advisor: tipy v tooltipu itemu, varovani u vendora, rady pri level-upu a zmene zony
-- Ciste ASCII pro WoW Forever (1.60.2)

VoxCodexNS = VoxCodexNS or {}
local NS = VoxCodexNS

NS.AdvisorRules = {}

-- =========================================================================
-- 1. RADY DO TOOLTIPU ITEMU (prida 1 kratky radek na konec GameTooltip)
-- Klic = itemId; fields: text, color ("green"|"gold"|"red"), classes (nil = vsechny)
-- =========================================================================
NS.AdvisorRules.ItemAdvice = {
    -- Leveling & Mid-game zbrane (15-45)
    [7230]  = { text = "TOP leveling 2H zbran (18-28) z Deadmines!", color = "green", classes = { "WARRIOR", "PALADIN", "SHAMAN" } },
    [5191]  = { text = "Vyborny 1H mec (19-28) - skvely pro Rogue i DW leveling.", color = "green", classes = { "WARRIOR", "ROGUE", "HUNTER" } },
    [6504]  = { text = "Jista 1H quest odmena (WC) - drzi pres 10 levelu!", color = "green", classes = { "WARRIOR", "ROGUE", "HUNTER" } },
    [6909]  = { text = "Silny 2H mec z BFD (26-32), idealni pred Whirlwind Axe.", color = "green", classes = { "WARRIOR", "PALADIN" } },
    [6975]  = { text = "BEST-IN-SLOT Warrior zbran na lvl 30-45! Neprodavej!", color = "green", classes = { "WARRIOR" } },
    [7717]  = { text = "Skvela AoE sekera ze Scarlet Monastery - drzi do lvl 45+.", color = "green", classes = { "WARRIOR", "PALADIN", "SHAMAN" } },
    [17705] = { text = "TOP 1H mec pro prechod na Dual-Wield Fury (46-60)!", color = "green", classes = { "WARRIOR", "ROGUE" } },
    [11122] = { text = "Carrot on a Stick: +3% rychlost mounta, schovej v bagu!", color = "gold" },

    -- Endgame Pre-Raid & Raid BiS (Fury Warrior)
    [13404] = { text = "Pre-Raid BiS helma (+2% Hit) pro Fury Warriora / Rogue!", color = "green", classes = { "WARRIOR", "ROGUE" } },
    [12640] = { text = "ABSOLUTE BiS helma pro Fury Warriora po celou hru!", color = "green", classes = { "WARRIOR" } },
    [15411] = { text = "Pre-Raid BiS krk z questu In Dreams (Plaguelands).", color = "green", classes = { "WARRIOR", "ROGUE", "HUNTER" } },
    [12927] = { text = "Pre-Raid BiS ramena (+2% Hit) z UBRS!", color = "green", classes = { "WARRIOR", "ROGUE", "HUNTER" } },
    [11726] = { text = "Savage Gladiator Chain - drzi az do AQ40! Neprodavej!", color = "green", classes = { "WARRIOR" } },
    [15062] = { text = "Devilsaur 2-set (+2% Hit) - povinny Pre-Raid zaklad!", color = "green", classes = { "WARRIOR", "ROGUE", "HUNTER" } },
    [15063] = { text = "Devilsaur 2-set (+2% Hit) - povinny Pre-Raid zaklad!", color = "green", classes = { "WARRIOR", "ROGUE", "HUNTER" } },
    [18500] = { text = "Pre-Raid BiS prsten (+1% Hit) z Dire Maul Tribute.", color = "green", classes = { "WARRIOR", "ROGUE", "HUNTER" } },
    [17713] = { text = "Pre-Raid BiS prsten (+1% Hit) z Maraudonu!", color = "green", classes = { "WARRIOR", "ROGUE", "HUNTER" } },
    [11815] = { text = "Hand of Justice - TOP Pre-Raid trinket az do BWL!", color = "green", classes = { "WARRIOR", "ROGUE", "PALADIN", "SHAMAN", "DRUID" } },
    [13965] = { text = "Pre-Raid BiS trinket (+2% Crit) z questu v UBRS.", color = "green", classes = { "WARRIOR", "ROGUE", "HUNTER", "DRUID" } },
    [12940] = { text = "Pre-Raid BiS Main Hand mec z UBRS (Dal'Rend set).", color = "green", classes = { "WARRIOR", "ROGUE" } },
    [15806] = { text = "Pre-Raid BiS Off Hand mec z questu v Scholomance!", color = "green", classes = { "WARRIOR", "ROGUE" } },
    [18323] = { text = "Pre-Raid BiS luk (+1% Hit) z Dire Maul East.", color = "green", classes = { "WARRIOR", "ROGUE" } },

    -- Priklady predrazenych vendor bilych/zelenych zbrani (varovani v tooltipu i u vendora)
    [2523]  = { text = "Nekupuj u vendora! Lepsi zbran ziskas zdarma z dungeonu/questu.", color = "red" },
    [2528]  = { text = "Nekupuj u vendora! Pockej na Whirlwind Axe / Ravager.", color = "red" },
    [2531]  = { text = "Predrazena vendor zbran - usetri goldy na mounta (lvl 40)!", color = "red" },
}

-- =========================================================================
-- 2. PRAVIDLA U VENDORA (MERCHANT_SHOW)
-- Pokud vendor prodava drahou zbran/zbroj a hrac je v tomto rozsahu,
-- Smart Advisor ho upozorni na lepsi bezplatnou alternativu z questu/dungeonu.
-- =========================================================================
NS.AdvisorRules.VendorWeaponAdvice = {
    {
        minLvl = 15, maxLvl = 22,
        classes = { "WARRIOR", "PALADIN", "ROGUE", "SHAMAN" },
        faction = "Alliance",
        minVendorCopper = 2000, -- >= 20s
        msg = "Nekupuj zde drahou zbran - na lvl 17-20 ziskas v The Deadmines (Westfall) mnohem lepsi [Smite's Mighty Hammer] nebo [Cruel Barb]!",
        wikiId = "wiki-gear-smites-hammer",
    },
    {
        minLvl = 15, maxLvl = 22,
        classes = { "WARRIOR", "ROGUE", "HUNTER" },
        faction = "Horde",
        minVendorCopper = 2000,
        msg = "Nekupuj zde drahou zbran - na lvl 18 ziskas ZDARMA lepsi [Wingblade] z questu Leaders of the Fang (Wailing Caverns, The Barrens)!",
        wikiId = "wiki-gear-wingblade",
    },
    {
        minLvl = 23, maxLvl = 27,
        classes = { "WARRIOR", "PALADIN", "SHAMAN" },
        faction = "Both",
        minVendorCopper = 4000,
        msg = "Setri goldy! Misto vendor zbrane zkus [Strike of the Hydra] (BFD) nebo dropy z Forever dungeonu Excavation Site (Wetlands 24-29).",
        wikiId = "wiki-gear-strike-hydra",
    },
    {
        minLvl = 28, maxLvl = 35,
        classes = { "WARRIOR" },
        faction = "Both",
        minVendorCopper = 4000,
        msg = "Nekupuj zde zbran - na levelu 30 ziskas ZDARMA legendarni [Whirlwind Axe] z class questu Cyclonian v Hillsbradu!",
        wikiId = "wiki-gear-whirlwind-axe",
    },
    {
        minLvl = 32, maxLvl = 40,
        classes = { "WARRIOR", "PALADIN", "SHAMAN", "ROGUE" },
        faction = "Both",
        minVendorCopper = 6000,
        msg = "Setri zlato na 60% mounta (lvl 40)! Lepsi zbrane nez u vendora padaji ve Scarlet Monastery ([Ravager] / [Sword of Omen]) nebo levne na AH.",
        wikiId = "wiki-gear-ravager",
    },
    {
        minLvl = 44, maxLvl = 54,
        classes = { "WARRIOR", "ROGUE" },
        faction = "Both",
        minVendorCopper = 10000,
        msg = "Nekupuj vendor zbrane - na lvl 46+ ziskas ZDARMA [Thrash Blade] z questu v Maraudonu (Desolace), ktery drzi az do 60!",
        wikiId = "wiki-gear-thrash-blade",
    },
}

-- =========================================================================
-- 3. MILNIKY PRI LEVEL-UPU (PLAYER_LEVEL_UP)
-- =========================================================================
NS.AdvisorRules.LevelUpTips = {
    [10] = {
        title = "Gratulace k Lvl 10! Prvni talenty & Class Quest",
        text = "Odemkl jsi talentovy strom a class quest (Defensive Stance / Pet / Voidwalker). Navstiv trenera ve meste!",
        openTab = "builds",
    },
    [17] = {
        title = "Lvl 17: Cas na prvni modre zbrane!",
        text = "Muzes vyrazit do The Deadmines (Aliance) nebo Wailing Caverns (Horda) pro top zbrane do lvl 28.",
        openTab = "map",
    },
    [20] = {
        title = "Lvl 20: Nove zony a dungeony!",
        text = "Oteviraji se stredni zony (Aliance: Duskwood / rozsirene Wetlands 20-30; Horda: Hillsbrad / Ashenvale). Podivej se na Mapu!",
        openTab = "map",
    },
    [24] = {
        title = "Lvl 24: Forever Dungeon Excavation Site!",
        text = "V rozsirenych Wetlands (20-30) muzes vyrazit do noveho WoW Forever dungeonu Excavation Site (24-29).",
        openTab = "wiki",
        wikiId = "wiki-forever-excavation",
    },
    [30] = {
        title = "Lvl 30: Whirlwind Axe, STV & Scarlet Monastery!",
        text = "Warriori: spln class quest Cyclonian na Whirlwind Axe! Vsem se otevira Stranglethorn Vale, Arathi a brzy Scarlet Monastery (Desolace je jen kratka zastavka s Centaury 40+).",
        openTab = "wiki",
        wikiId = "wiki-gear-whirlwind-axe",
    },
    [38] = {
        title = "Lvl 38: Idealni cas na Riverglades!",
        text = "Vyraz do WoW Forever zony Riverglades (36-44, idealne od 38) a priprav se na dungeon Krol'dok Stronghold (40-45).",
        openTab = "map",
    },
    [40] = {
        title = "Lvl 40: Prvni Mount, Plate/Mail & Shen'dralas!",
        text = "Kup 60% mounta, odemkni novou zbroj a vyraz do Krol'dok Stronghold (40-45) nebo Shen'dralas (40-45)!",
        openTab = "map",
    },
    [46] = {
        title = "Lvl 46: Maraudon (Thrash Blade) & Barrow Deeps",
        text = "Melee classy: spln v Maraudonu quest na Thrash Blade! Otevira se take Forever lokace Barrow Deeps (45-56).",
        openTab = "wiki",
        wikiId = "wiki-gear-thrash-blade",
    },
    [54] = {
        title = "Lvl 54: Otevira se Mount Hyjal & BRD BiS!",
        text = "Vstup do endgame WoW Forever zony Mount Hyjal (54-60) a zacni farmit Hand of Justice v Blackrock Depths!",
        openTab = "map",
    },
    [60] = {
        title = "MAX LEVEL 60! Pre-Raid BiS & Endgame Raidy",
        text = "Otevri BiS Gear Checklist a zkontroluj Hit Cap (6% s 305+ WS, jinak 9%). Cekaji Mount Hyjal, MC, Onyxia, ZG a BWL!",
        openTab = "gear",
    },
}
