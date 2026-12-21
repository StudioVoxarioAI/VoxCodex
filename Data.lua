-- VoxCodex - Data.lua (StudioVoxario)
-- Herni data pro World of Warcraft: Forever (klient 1.60.2, max level 60)
-- Snadno rozsiritelne o dalsi classy a buildy

VoxCodexNS = VoxCodexNS or {}
local NS = VoxCodexNS

NS.VERSION = "5.5"
NS.MAX_LEVEL = 60

NS.CLASS_COLORS = {
    WARRIOR = "c79c6e",
    PALADIN = "f58cba",
    HUNTER  = "abd473",
    ROGUE   = "fff569",
    PRIEST  = "ffffff",
    SHAMAN  = "0070de",
    MAGE    = "69ccf0",
    WARLOCK = "9482c9",
    DRUID   = "ff7d0a",
}

NS.RARITY_COLORS = {
    uncommon  = "1eff00",
    rare      = "0070dd",
    epic      = "a335ee",
    legendary = "ff8000",
}

NS.Data = {}

-- =========================================================================
-- 1. ZONY (1-60) jsou definovany v samostatnem souboru Data\ZonesDB.lua
-- =========================================================================
NS.Data.Zones = NS.Data.Zones or {}

-- =========================================================================
-- 2. MILNIKY PRO RADCE "CO TED?" (1-60, frakcne uvedomele)
-- =========================================================================
NS.Data.Milestones = {
    {
        minLvl = 1, maxLvl = 11,
        title = "Start v Azerothu & Zephras Isle (1-11)",
        allianceZoneId = "alliance-start",
        hordeZoneId = "horde-start",
        dungeons = { "Zephras Isle (1-12 Skyborne)", "Class quest na lvl 10", "Prvni profese & First Aid" },
        tips = {
            "Dokonci startovni zonu (Skyborne zacinaji na Zephras Isle 1-12) a na lvl 10 spln class quest.",
            "Nauc se First Aid a 2 sberne profese (Mining + Skinning / Herbalism) na goldy pro mounta.",
            "Pravidelne vylepsuj zbran u vendoru nebo z questu.",
        },
    },
    {
        minLvl = 12, maxLvl = 19,
        title = "Druha vlna questu & prvni dungeony (12-19)",
        allianceZoneId = "westfall-loch-darkshore",
        hordeZoneId = "barrens-silverpine",
        dungeons = { "Ragefire Chasm (13-18 - Horda)", "The Deadmines (17-23 - Aliance)", "Wailing Caverns (17-24)" },
        tips = {
            "Aliance: Westfall / Loch Modan / Darkshore -> The Deadmines (17-23).",
            "Horda: The Barrens (Crossroads) / Silverpine Forest -> RFC (13-18) a Wailing Caverns (17-24).",
            "V prvnich dungeonech ulov modre zbrane, ktere vydrzi pres 10 levelu.",
        },
    },
    {
        minLvl = 20, maxLvl = 29,
        title = "Stredni leveling, Hillsbrad / Wetlands & dungeony (20-29)",
        allianceZoneId = "wetlands-forever",
        hordeZoneId = "hillsbrad-foothills",
        dungeons = { "Excavation Site (24-29 - Forever Wetlands)", "Shadowfang Keep (22-28)", "Blackfathom Deeps / Stockade (22-28)" },
        tips = {
            "Aliance: Duskwood / Redridge nebo rozsirene Wetlands (20-30, nove Forever questy 21-34 + Excavation Site 24-29).",
            "Horda: Hillsbrad Foothills (Tarren Mill), Ashenvale / Stonetalon a Shadowfang Keep (22-28).",
            "Zacni setrit zlato na 60% mounta na levelu 40 a nekupuj zbytecna kouzla.",
        },
    },
    {
        minLvl = 30, maxLvl = 37,
        title = "Thousand Needles, STV & Scarlet Monastery (30-37)",
        allianceZoneId = "thousand-needles-arathi",
        hordeZoneId = "thousand-needles-arathi",
        dungeons = { "Scarlet Monastery Armory & Cathedral (32-42)", "Razorfen Kraul / Downs (30-42)" },
        tips = {
            "Thousand Needles / Arathi / Stranglethorn Vale a Scarlet Monastery jsou hlavni tahouni na lvl 30-37.",
            "Desolace je na WoW Forever jen kratka zastavka (cca 5 hlavnich questu, Centauri maji 40+).",
            "Od lvl 35 si muzes nabrat prvni questy do Shen'dralas, ale mobove tam maji 40-45!",
        },
    },
    {
        minLvl = 38, maxLvl = 45,
        title = "Mount (lvl 40), Riverglades & Shen'dralas (38-45)",
        allianceZoneId = "riverglades",
        hordeZoneId = "riverglades",
        dungeons = { "Krol'dok Stronghold (40-45 - Riverglades!)", "Uldaman (40-46)", "Zul'Farrak (44-50)" },
        tips = {
            "Idealni cas vyrazit do Riverglades (36-44, doporuceno od 38) a pak do dungeonu Krol'dok Stronghold (40-45)!",
            "Na lvl 40 kup 60% mounta a vycisti elitky v Shen'dralas (40-45) a kratkou zastavku v Desolace (Centauri 40+).",
            "V Zul'Farraku od lvl 44 ziskej trinket Carrot on a Stick (+3% rychlost mounta).",
        },
    },
    {
        minLvl = 46, maxLvl = 53,
        title = "Maraudon, Barrow Deeps & priprava na endgame (46-53)",
        allianceZoneId = "tanaris-ungoro",
        hordeZoneId = "tanaris-ungoro",
        dungeons = { "Maraudon (46-52) - Thrash Blade", "Barrow Deeps (48-56)", "Blackrock Depths (52-60)" },
        tips = {
            "V Maraudonu spln quest na Thrash Blade (top 1H do 60) a ulov Blackstone Ring (+1% Hit).",
            "Navstiv Barrow Deeps (45-56) a Tanaris/Un'Goro - setri materialy na Devilsaur set.",
            "Od lvl 52 chod BRD Arena/Angerforge na Hand of Justice.",
        },
    },
    {
        minLvl = 54, maxLvl = 59,
        title = "Mount Hyjal (54-60), Plaguelands & Attunementy",
        allianceZoneId = "mount-hyjal",
        hordeZoneId = "mount-hyjal",
        dungeons = { "Blackrock Depths (52-60)", "Stratholme & Scholomance (58-60)", "UBRS & Dire Maul (56-60)" },
        tips = {
            "Od lvl 54 se ti otevira Mount Hyjal (54-60) - endgame zona s top XP a pripravou na 60kove raidy!",
            "Spln retezec In Dreams (Plaguelands) pro Mark of Fordring a Kirtonos (Scholomance) pro Mirah's Song.",
            "Udelej attunementy do Molten Core, Onyxia's Lair a Blackwing Lair jeste pred 60kou.",
        },
    },
    {
        minLvl = 60, maxLvl = 60,
        title = "Endgame Level 60 - Pre-Raid BiS, Mount Hyjal & Raidy",
        allianceZoneId = "mount-hyjal",
        hordeZoneId = "mount-hyjal",
        dungeons = { "BRD (HoJ & SGC)", "UBRS (Dal'Rend & Blackhand's Breadth)", "Mount Hyjal / MC / Onyxia / ZG / BWL" },
        tips = {
            "Dosahni Hit Capu: 6% Hit pri 305+ Weapon Skill (Human/Orc/Edgemaster's), jinak 9% Hit!",
            "Prioritne farmi Hand of Justice (BRD), Blackhand's Breadth (UBRS) a Lionheart Helm.",
            "Chod level 60 raidy (Mount Hyjal, MC, Onyxia, ZG, BWL) a pred raidem sbirej World Buffy!",
        },
    },
}

-- =========================================================================
-- 3. CLASSY & SPECY (9 Classic class x 3 specy s plusy/minusy, staty a tipy)
-- =========================================================================
NS.Data.Classes = {
    {
        id = "WARRIOR", name = "Warrior", short = "WAR", nameCs = "Valecnik",
        icon = "Interface\\Icons\\INV_Sword_27",
        roles = "Tank / Melee DPS", armor = "Plate (od lvl 40)", difficulty = "Vyssi (3/3)",
        summary = "Kral endgame DPS i hlavni Raid Tank na 60. Leveling vyzaduje dobrou zbran, ale v endgame nema konkurenci.",
        tips = "Vzdy upgraduj zbran prvni * Uc se First Aid * Na lvl 30 spln quest na Whirlwind Axe.",
        specs = {
            {
                id = "arms", name = "Arms", role = "2H DPS / PvP",
                icon = "Interface\\Icons\\Ability_Warrior_SavageBlow",
                style = "Silne pomale obourucni rany (Mortal Strike, Sweeping Strikes). Nejlepsi spec pro PvP a velmi stabilni pro leveling 30-45.",
                pros = { "Masivni burst a cleave na 2 cile (Sweeping Strikes)", "Nejlepsi PvP spec (Mortal Strike -50% leceni)", "Mene zavisly na Hit ratingu nez Dual-Wield" },
                cons = { "V endgame PvE raidech zaostava za Dual-Wield Fury", "Zadny vlastni heal pri solo levelingu" },
                stats = "Weapon DPS > Hit (6%/9%) > Strength > Crit > Stamina",
                tips = {
                    "Vzdy nos co nejpomalejsi 2H zbran (rychlost 3.5+) pro maximalni poskozeni Mortal Strike.",
                    "Na lvl 30 si s pomoci kamarada udelej class quest na Whirlwind Axe.",
                    "Vyuzej Sweeping Strikes + Whirlwind na rychle cisteni 2-3 mobu najednou.",
                },
            },
            {
                id = "fury", name = "Fury", role = "Dual-Wield DPS",
                icon = "Interface\\Icons\\Ability_Warrior_InnerRage",
                style = "Rychle utoky dvema 1H zbranemi, nonstop Flurry (+30% rychlost) a brutalni skalovani v raidech s World Buffy.",
                pros = { "Absolutni #1 PvE DPS na levelu 60 ve vsech raidech", "Bloodthirst ti pri levelingu prubezne vraci HP", "Obrovsky Execute burst pod 20% HP bosse" },
                cons = { "Vysoky narok na Hit Cap (6% s 305 WS, jinak 9%)", "Snadno prebere aggro tankovi bez Salvation/hlidani threatu" },
                stats = "Weapon Skill (305+) > Hit (6%/9%) > Crit > Strength > Agility",
                tips = {
                    "Prejdi na Dual-Wield kolem lvl 45-46 (jakmile ziskas Thrash Blade v Maraudonu).",
                    "Pouzivej Heroic Strike pri >50 Rage - zrusis tim miss penalizaci pro off-hand!",
                    "Pro non-Human/Orc rasu jsou na 60 klicove Edgemaster's Handguards (+7 Weapon Skill).",
                },
            },
            {
                id = "prot", name = "Protection", role = "Tank",
                icon = "Interface\\Icons\\Ability_Warrior_DefensiveStance",
                style = "Odolny stitovy tank s vysokou generaci threatu (Shield Slam, Revenge, Sunder Armor) a obrannymi cooldowny.",
                pros = { "Okamzite najdes partu do kazdeho dungeonu i raidu", "Nejsilnejsi obrana na bossech (Shield Wall, Last Stand)", "Skvela kontrola pres Taunt, Mocking Blow a Disarm" },
                cons = { "Pomale solo questovani mimo dungeony", "Zavisly na znalosti pullu a drzeni aggra" },
                stats = "Hit (6%/9%) > Stamina / Armor > Defense / Block > Strength",
                tips = {
                    "Do lvl 55 v pohode odtankujes vsechny dungeony i v Arms/Fury se stitem v Defensive Stance.",
                    "Na startu pullu vzdy aplikuj Sunder Armor a Revenge - nejlepsi threat za malo Rage.",
                    "Hlidej si Weapon Skill (305+) i jako tank kvuli stabilnimu threatu na bossech.",
                },
            },
        },
    },
    {
        id = "PALADIN", name = "Paladin", short = "PAL", nameCs = "Paladin",
        icon = "Interface\\Icons\\Spell_Holy_HolyBolt",
        roles = "Healer / Tank / Melee DPS", armor = "Plate (od lvl 40)", difficulty = "Velmi snadna (1/3)",
        summary = "Nejbezpecnejsi classa pro novacky (Aliance). Bublina, Lay on Hands, aury a bezplatny mount na lvl 40.",
        tips = "Udrzuj Seal & Blessing * Na lvl 40 mas mounta zdarma * V raidech je Holy Paladin top healer.",
        specs = {
            {
                id = "holy", name = "Holy", role = "Healer",
                icon = "Interface\\Icons\\Spell_Holy_FlashHeal",
                style = "Neunavny single-target raid healer (Flash of Light) s navracenim many pri critech (Illumination) a silnymi Blessings.",
                pros = { "Prakticky nekonecna mana v dlouhych raid soubojich", "Nosi Plate zbroj -> vysoka prezitelnost", "Vysoka poptavka v kazdem raidu i dungeonu" },
                cons = { "Slabsi AoE leceni cele skupiny najednou", "Monotonni styl hrani pri solo farmeni" },
                stats = "Healing Power > Spell Crit > Intellect > MP5 > Stamina",
                tips = {
                    "Pouzivej ruzne ranky Flash of Light (napr. Rank 1/4/6) pro perfektni setreni many.",
                    "Udrzuj v raidu Blessing of Salvation na DPS a Blessing of Kings/Wisdom dle domluvy.",
                    "Cleanse okamzite cisti Magic, Poison i Disease - pouzivej ho aktivne!",
                },
            },
            {
                id = "prot", name = "Protection", role = "AoE Tank",
                icon = "Interface\\Icons\\Spell_Holy_DevotionAura",
                style = "Kral AoE tankovani dungeonu diky Consecration, Blessing of Sanctuary a Holy Shield.",
                pros = { "Bezkonkurencni drzeni aggra na velkych skupinach mobu", "Skvely na rychle cisteni 5-man dungeonu a farmeni zlata" },
                cons = { "Nema klasicky Taunt (v Classic 1.x) a spotrebovava hodne many", "V 40-man raidech mene casty Main Tank nez Warrior" },
                stats = "Stamina > Intellect / Spell Power > Defense / Block",
                tips = {
                    "Vzdy udrzuj Righteous Fury a pouzivej Consecration + Retribution Aura na skupiny.",
                    "Nos zasobu vody a Seal of Wisdom pro doplnovani many behem boje.",
                },
            },
            {
                id = "ret", name = "Retribution", role = "2H Melee DPS",
                icon = "Interface\\Icons\\Spell_Holy_AuraOfLight",
                style = "Pohodovy leveling se Seal of Command, pomalou 2H zbrani a silnou sebezachranou (Divine Shield + Heal).",
                pros = { "Velmi tezko umira pri questovani", "Bezplatny mount na levelu 40", "Skvela podpora party (Blessings, Cleanse, Freedom)" },
                cons = { "Nizsi endgame raid DPS nez Warrior nebo Rogue", "Zavislost na nahodnych procich Seal of Command" },
                stats = "Weapon DPS > Hit (6%/9%) > Strength > Crit > Intellect",
                tips = {
                    "Pro Seal of Command vzdy vybirej co nejpomalejsi 2H zbran (3.5+ rychlost).",
                    "Na lvl 20 spln class quest na Verigan's Fist - vydrzi ti az k levelu 32!",
                },
            },
        },
    },
    {
        id = "HUNTER", name = "Hunter", short = "HUN", nameCs = "Lovec",
        icon = "Interface\\Icons\\INV_Weapon_Bow_07",
        roles = "Ranged DPS", armor = "Mail (od lvl 40)", difficulty = "Velmi snadna (1/3)",
        summary = "Nejrychlejsi solo leveler na 1-60. Pet tankuje moby, zatimco je bezpecne strilis z dalky.",
        tips = "Na lvl 10 ochoc kociciho/medvediho peta * Krm peta * Aspect of the Cheetah na lvl 20.",
        specs = {
            {
                id = "bm", name = "Beast Mastery", role = "Solo Leveling",
                icon = "Interface\\Icons\\Ability_Hunter_BeastTaming",
                style = "Tvuj pet je nezastavitelny tank i DPS tahoun (Intimidation, Bestial Wrath), zatimco strilis z bezpeci.",
                pros = { "Nejrychlejsi a nejbezpecnejsi solo leveling 1-60", "Snadno zvladne elitni questy solo", "Minimalni naklady na jidlo a opravy" },
                cons = { "V endgame raidech pet casto umira na AoE bossu", "Nizsi raid skalovani nez Marksmanship" },
                stats = "Agility > Ranged DPS > Attack Power > Stamina > Intellect",
                tips = {
                    "Krm peta na 100% spokojenost (+25% poskozeni!) a nauc ho Growl + Claw/Bite.",
                    "Aspect of the Cheetah na lvl 20 usetri hodiny behani pred mountem.",
                },
            },
            {
                id = "mm", name = "Marksmanship", role = "Raid Ranged DPS",
                icon = "Interface\\Icons\\Ability_Marksmanship",
                style = "Presna strelba (Aimed Shot, Multi-Shot) a Trueshot Aura (+100 AP pro celou skupinu).",
                pros = { "Nejlepsi endgame PvE raid spec pro Huntera", "Trueshot Aura buffuje Warriory a Roguy v parte", "Tranquilizing Shot je povinny v MC/BWL" },
                cons = { "Vyzaduje hlidani Auto Shot casovace (neprerusovat Aimed Shotem)", "Mrtva zona (deadzone 5-8 yardu) v PvP" },
                stats = "Hit (9%) > Agility > Crit > Attack Power > Ranged DPS",
                tips = {
                    "Sleduj swing timer zbrane - spoustej Aimed Shot a Multi-Shot hned po vystrelu Auto Shotu.",
                    "Pouzivej Feign Death pri vysokem threatu nebo pro vypiti vody mimo boj.",
                },
            },
            {
                id = "sv", name = "Survival", role = "PvP / Utility",
                icon = "Interface\\Icons\\Ability_Hunter_SwiftStrike",
                style = "Kontrola nepratel (Freezing Trap, Scatter Shot, Wyvern Sting) a vysoka agilita v pozdnim gearu.",
                pros = { "Vyborna kontrola v Open World PvP a Battlegroundech", "Lightning Reflexes (+15% Agility) silne skaluje v Naxx gearu" },
                cons = { "Slabsi nez BM na leveling a nizsi DPS nez MM v zacatcich 60" },
                stats = "Agility > Hit (9%) > Stamina > Crit",
                tips = {
                    "Kombinuj Scatter Shot -> Feign Death -> Freezing Trap pro okamzite vyrazeni nepritele.",
                },
            },
        },
    },
    {
        id = "ROGUE", name = "Rogue", short = "ROG", nameCs = "Tulak",
        icon = "Interface\\Icons\\Ability_Stealth",
        roles = "Melee DPS", armor = "Leather", difficulty = "Stredni (2/3)",
        summary = "Mistr plizeni, jedu a obrovske single-target DPS v raidech i Open World PvP.",
        tips = "Na leveling ber Combat s pomalym mecem v MH * Od lvl 20 nos Instant Poison * Vanish te zachrani.",
        specs = {
            {
                id = "combat", name = "Combat", role = "Leveling / Raid DPS",
                icon = "Interface\\Icons\\Ability_BackStab",
                style = "Spolehlive mece/dyky bez nutnosti stat za cilem: Sinister Strike, Slice and Dice, Blade Flurry a Adrenaline Rush.",
                pros = { "Nejlepsi spec pro leveling i 60kove raidy", "Weapon Expertise (+5 Weapon Skill) zdarma v talentu!", "Silny 2-target cleave s Blade Flurry" },
                cons = { "Kratky dosah a zranitelnost pri vice mobech bez CD", "Zavislost na kvalitni Main Hand zbrani" },
                stats = "Hit (6% s Weapon Expertise) > Agility > Crit > Strength / AP",
                tips = {
                    "Vzdy udrzuj aktivni Slice and Dice - tvori nejvetsi cast tveho DPS!",
                    "Pomaly mec do Main Hand, rychly mec/dyka do Off Hand.",
                },
            },
            {
                id = "assassination", name = "Assassination", role = "Dagger / Poison DPS",
                icon = "Interface\\Icons\\Ability_Rogue_Eviscerate",
                style = "Silne kriticke Backstaby, Cold Blood burst a posilene jedy.",
                pros = { "Vysoky single-target burst s dykami", "Skvele synergie v PvP (Cold Blood + Eviscerate)" },
                cons = { "Vyzaduje pozici za cilem (nevhodne na solo questy)" },
                stats = "Hit > Agility > Crit > Attack Power",
                tips = { "Pouzivej Instant Poison na obe dyky a kombinuj Cold Blood s 5-combo Eviscerate." },
            },
            {
                id = "subtlety", name = "Subtlety", role = "PvP / Stealth",
                icon = "Interface\\Icons\\Ability_Stealth",
                style = "Naprosty vladce stinu, Ambush/Hemorrhage a reset vsech cooldownu pres Preparation.",
                pros = { "Nejlepsi kontrola v 1v1 a Open World PvP", "Preparation resetuje Vanish, Sprint, Blind i Evasion" },
                cons = { "Nizke dlouhodobe PvE raid DPS" },
                stats = "Agility > Stamina > Attack Power > Crit",
                tips = { "Otevrej boj pres Cheap Shot -> Hemorrhage -> Kidney Shot a udrzuj nepritele ve stunu." },
            },
        },
    },
    {
        id = "PRIEST", name = "Priest", short = "PRI", nameCs = "Knez",
        icon = "Interface\\Icons\\Spell_Holy_PowerWordShield",
        roles = "Healer / Ranged DPS", armor = "Cloth", difficulty = "Snadna-Stredni (2/3)",
        summary = "Nejlepsi univerzalni healer do dungeonu i raidu. S dobrou hulkou (Wand) a Spirit Tap leveluje bez piti.",
        tips = "Prvnich 5 bodu Wand Spec + 5 bodu Spirit Tap * Kup Lesser/Greater Magic Wand z AH.",
        specs = {
            {
                id = "holy", name = "Holy", role = "Raid Healer",
                icon = "Interface\\Icons\\Spell_Holy_GreaterHeal",
                style = "Nejvsestrannejsi healer ve hre: Greater Heal, Flash Heal, Renew a Prayer of Healing pro celou skupinu.",
                pros = { "Silny na tanky i AoE leceni cele skupiny", "Poptavany v kazdem dungeonu i raidu", "Dispel Magic a Fortitude buff" },
                cons = { "Krehka Cloth zbroj", "Vysoka spotreba many bez spravneho downrankingu" },
                stats = "Healing Power > Spirit / MP5 > Intellect > Stamina",
                tips = { "Pouzij Greater Heal Rank 1/2 pro efektivni leceni s vysokym +Healing." },
            },
            {
                id = "disc", name = "Discipline", role = "Utility Healer / PvP",
                icon = "Interface\\Icons\\Spell_Holy_WordFortitude",
                style = "Power Infusion (+20% spell damage pro maga/warlocka), Divine Spirit a silne stity.",
                pros = { "Power Infusion je milovany v kazdem raidu", "Vyborna prezitelnost v PvP" },
                cons = { "Mirne nizsi ciste leceni nez plny Holy" },
                stats = "Healing Power > Intellect > Spirit > Stamina",
                tips = { "Wand Specialization (5/5) v Discipline je povinny start pro leveling 1-39!" },
            },
            {
                id = "shadow", name = "Shadow", role = "Ranged DPS",
                icon = "Interface\\Icons\\Spell_Shadow_Shadowform",
                style = "Temne DoTky (Shadow Word: Pain), Mind Flay, Vampiric Embrace a Shadowform od levelu 40.",
                pros = { "Bleskovy leveling od lvl 40 se Shadowform", "Shadow Weaving (+15% shadow damage pro Warlocky)", "Silny v 1v1 PvP" },
                cons = { "Vysoka spotreba many v dlouhych raidech", "Omezeny pocet debuff slotu na raid bossech" },
                stats = "Spell Hit (16% / 6% s Shadow Focus) > Spell Damage > Intellect",
                tips = { "Na levelingu vzdy dorazej moby hulkou (Wand), at se spusti Spirit Tap (+100% Spirit)!" },
            },
        },
    },
    {
        id = "SHAMAN", name = "Shaman", short = "SHA", nameCs = "Saman",
        icon = "Interface\\Icons\\Spell_Nature_BloodLust",
        roles = "Healer / Melee / Ranged", armor = "Mail (od lvl 40)", difficulty = "Snadna-Stredni (2/3)",
        summary = "Pilir Hordy diky Windfury Totemu a Chain Healu. Zvladne skvele leveling i vsechny 60kove raidy.",
        tips = "Ghost Wolf na lvl 20 zrychli presuny * Na 1-40 je super Enhancement * Pln questy na totemy.",
        specs = {
            {
                id = "resto", name = "Restoration", role = "Raid Healer",
                icon = "Interface\\Icons\\Spell_Nature_HealingWaveGreater",
                style = "Kral skupinoveho leceni pres Chain Heal + podpora melee skupiny Windfury a Strength of Earth totemy.",
                pros = { "Nejzadanjsi classa Hordy v kazdem raidu", "Chain Heal leci nejzranenejsi cile automaticky", "Windfury Totem drasticky zveda DPS Warrioru" },
                cons = { "Nutnost pravidelne premistovat totemy", "Mensi solo DPS" },
                stats = "Healing Power > MP5 > Intellect > Spell Crit",
                tips = { "Udrzuj v melee parte Windfury Totem a pouzivej Chain Heal Rank 1/3 pro setreni many." },
            },
            {
                id = "enh", name = "Enhancement", role = "Leveling / 2H Melee",
                icon = "Interface\\Icons\\Spell_Nature_LightningShield",
                style = "Silne melee udery s Rockbiter / Windfury Weapon, Stormstrike a Ghost Wolf mobilitou.",
                pros = { "Skvely a plynuly leveling 1-40", "Obrovsky nahodny Windfury burst v PvP", "Nosi Mail zbroj od lvl 40" },
                cons = { "Vysoka zavislost na RNG a nizsi raid DPS nez Warrior" },
                stats = "Weapon DPS > Strength > Agility > Intellect > Stamina",
                tips = { "Do lvl 30 pouzivej Rockbiter Weapon (stabilnejsi nez Windfury); od 30 zkus pomalou 2H s Windfury!" },
            },
            {
                id = "ele", name = "Elemental", role = "Ranged Caster / PvP",
                icon = "Interface\\Icons\\Spell_Nature_Lightning",
                style = "Bleskovy burst (Elemental Mastery + Chain Lightning + Earth Shock) a silny leveling od lvl 40+.",
                pros = { "Jeden z nejvyssich burstu v PvP", "Nosi Mail + Stit -> odolny caster" },
                cons = { "Vysoka spotreba many v dlouhych PvE fightech", "Nature rezistence u nekterych bossu" },
                stats = "Spell Hit > Spell Damage > Spell Crit > Intellect",
                tips = { "Od lvl 40 je Elemental skvela alternativa pro rychle cisteni dungeonu i questu." },
            },
        },
    },
    {
        id = "MAGE", name = "Mage", short = "MAG", nameCs = "Mag",
        icon = "Interface\\Icons\\Spell_Frost_FrostBolt02",
        roles = "Ranged DPS", armor = "Cloth", difficulty = "Snadna (1/3)",
        summary = "Vlastni voda a jidlo zdarma, portaly do mest a obrovsky Frost AoE potencial na leveling i farmeni.",
        tips = "Frost spec na leveling (Ice Barrier + zpomaleni) * Uc se Teleporty od lvl 20.",
        specs = {
            {
                id = "frost", name = "Frost", role = "Leveling / MC-BWL Raid",
                icon = "Interface\\Icons\\Spell_Frost_FrostBolt02",
                style = "Bezpecne zpomalovani nepratel, Ice Barrier, Cold Snap a masivni Blizzard AoE farmeni.",
                pros = { "Nejbezpecnejsi caster leveling + AoE grind", "Portaly a voda zdarma", "Povinny pro Molten Core a BWL (fire imunita)" },
                cons = { "Krehky kdyz dojde mana nebo selze Nova" },
                stats = "Spell Hit (16% / 10% s Elem. Precision) > Spell Damage > Crit > Intellect",
                tips = { "Na lvl 22+ muzes pouzivat Improved Blizzard pro AoE farmeni skupin mobu." },
            },
            {
                id = "fire", name = "Fire", role = "Endgame Raid DPS",
                icon = "Interface\\Icons\\Spell_Fire_FireBolt02",
                style = "Rolling Ignite a obrovsky Fireball/Pyroblast crit v pozdnich raidech (ZG, AQ40, Naxx).",
                pros = { "Nejvyssi caster DPS v AQ40 a Naxxramasu", "Skvely AoE burst (Blast Wave, Flamestrike)" },
                cons = { "Nepouzitelny na Fire-imunni bosse v MC a BWL", "Vysoky threat pri velkem Ignite" },
                stats = "Spell Hit (16%) > Spell Crit > Spell Damage > Intellect",
                tips = { "Prejdi na Fire az po MC/BWL (od ZG a AQ40)." },
            },
            {
                id = "arcane", name = "Arcane", role = "Hybrid / Burst",
                icon = "Interface\\Icons\\Spell_Nature_StarFall",
                style = "Obvykle se kombinuje s Frost/Fire (Arcane Power + Presence of Mind) pro maximalni burst.",
                pros = { "Arcane Power (+30% damage) + instantni kouzlo", "Skvela regenerace many (Evocation, Clearcasting)" },
                cons = { "Nema cisty samostatny spell spam - hraje se jako hybrid" },
                stats = "Spell Hit > Spell Damage > Crit > Intellect",
                tips = { "Arcane Power + Frostbolt je skvely raid build v BWL." },
            },
        },
    },
    {
        id = "WARLOCK", name = "Warlock", short = "WLK", nameCs = "Cernokneznik",
        icon = "Interface\\Icons\\Spell_Shadow_ShadowBolt",
        roles = "Ranged DPS", armor = "Cloth", difficulty = "Snadna (1/3)",
        summary = "Demoni, DoTky, Healthstony, vyvolavani hracu a bezplatny Felsteed mount na lvl 40.",
        tips = "Voidwalker na lvl 10 tankuje questy * Kombinuj Corruption + Life Tap + Drain Life.",
        specs = {
            {
                id = "aff", name = "Affliction", role = "Solo Leveling",
                icon = "Interface\\Icons\\Spell_Shadow_AbominationExplosion",
                style = "Neustale DoTkovani vice mobu naraz, Drain Life samoleceni a nulove pauzy diky Life Tap.",
                pros = { "Temer nulove prestavky na piti (Drain Tanking)", "Bezplatny mount na lvl 40", "Snadno zabiji vice mobu soucasne" },
                cons = { "Pomalejsi burst na kratke souboje" },
                stats = "Spell Damage > Stamina > Intellect > Spell Hit",
                tips = { "Od lvl 38 s Dark Pact / Siphon Life nepotrebujes temer zadnou vodu." },
            },
            {
                id = "demo", name = "Demonology", role = "Raid Utility / PvP",
                icon = "Interface\\Icons\\Spell_Shadow_Metamorphosis",
                style = "Demonic Sacrifice (+15% Shadow Damage) a Soul Link pro extremni prezitelnost v PvP.",
                pros = { "DS/Ruin je nejlepsi raidovy build pro Shadow Bolt spam", "Soul Link dela z Warlocka tanka v PvP" },
                cons = { "V raidu obetujes peta pro +15% damage" },
                stats = "Spell Hit (16%) > Spell Damage > Spell Crit > Stamina",
                tips = { "Na 60 v raidech obetuj Succubu (Demonic Sacrifice) pro trvalych +15% Shadow Damage." },
            },
            {
                id = "destro", name = "Destruction", role = "Raid / PvP Burst",
                icon = "Interface\\Icons\\Spell_Shadow_RainOfFire",
                style = "Obrovske kriticke Shadow Bolty (Ruin +100% crit damage) a Conflagrate burst v PvP.",
                pros = { "Masivni endgame skalovani s Shadow Bolt crity", "Rychly burst v Battlegroundech" },
                cons = { "Vysoky threat (hlidej si aggro!)", "Zavislost na Spell Hitu na bossech" },
                stats = "Spell Hit (16%) > Spell Crit > Spell Damage > Intellect",
                tips = { "Vzdy udrzuj prirazeny Curse (Recklessness / Elements / Shadow) dle domluvy raidu." },
            },
        },
    },
    {
        id = "DRUID", name = "Druid", short = "DRU", nameCs = "Druid",
        icon = "Interface\\Icons\\Ability_Druid_CatForm",
        roles = "Tank / Healer / DPS", armor = "Leather", difficulty = "Snadna-Stredni (2/3)",
        summary = "Vsestranny menavec. Feral Cat od lvl 20 zajisti plynuly leveling bez pauz a Travel Form na lvl 30.",
        tips = "Feral Cat na questy, Bear Form na tankovani dungeonu * Teleport: Moonglade k trenerovi.",
        specs = {
            {
                id = "feral", name = "Feral Combat", role = "Leveling / Tank / Cat",
                icon = "Interface\\Icons\\Ability_Druid_CatForm",
                style = "Bleskove questovani v kocce (Cat Form) a okamzite prepnuti do medveda (Bear Form) pro tankovani dungeonu.",
                pros = { "Jeden z nejplynulejsich leveleru 20-60", "Travel Form (+40% beh) uz na lvl 30!", "Stejny gear casto funguje na tank i DPS" },
                cons = { "Maximalni Cat DPS v raidu vyzaduje powershifting (Wolfshead Helm)" },
                stats = "Agility > Strength > Stamina > Hit > Armor (Bear)",
                tips = { "Prvni body dej do Feline Swiftness (+30% rychlost behu v kocce uz od lvl 20-21!)." },
            },
            {
                id = "resto", name = "Restoration", role = "Raid Healer",
                icon = "Interface\\Icons\\Spell_Nature_HealingTouch",
                style = "Silne Healing Touch ranky, Innervate pro mana boost a Battle Rez (Rebirth) uprostred boje.",
                pros = { "Innervate a Rebirth zachranuji raid wipy", "Mark of the Wild buffuje cely raid", "Rychla pozvanka do raidu" },
                cons = { "HoTky (Rejuvenation) se neprepisuji mezi vice Druidy" },
                stats = "Healing Power > Spirit / MP5 > Intellect > Stamina",
                tips = { "Pouzivej downranked Healing Touch (Rank 4) + Nature's Swiftness jako zachranny instant heal." },
            },
            {
                id = "balance", name = "Balance", role = "Ranged Caster",
                icon = "Interface\\Icons\\Spell_Nature_StarFall",
                style = "Moonkin Form (+3% Spell Crit aura pro magy/warlocky), Starfire a Moonfire.",
                pros = { "Aura +3% Spell Crit pro celou caster skupinu", "Vysoky armor v Moonkin forme" },
                cons = { "Velmi vysoka spotreba many v dlouhych soubojich" },
                stats = "Spell Hit > Spell Damage > Spell Crit > Intellect / MP5",
                tips = { "Nos dostatek mana potionu a Dark Runes pro delsi boss fighty." },
            },
        },
    },
}

-- =========================================================================
-- 4. VZOROVY BUILD: WARRIOR ROADMAPY PODLE LEVELU (s originalnimi ikonami!)
-- =========================================================================
NS.Data.Builds = {
    ["WARRIOR"] = {
        id = "warrior-fury",
        title = "Warrior (Classic 60)",
        modes = {
            arms_lvl = {
                label = "2H Arms Leveling",
                split = "31 / 20 / 0",
                desc = "Nejstabilnejsi leveling 1-50 s pomalou 2H zbrani (Whirlwind Axe / Ravager). Od lvl 30 drti 2-3 moby naraz pres Sweeping Strikes + Mortal Strike.",
                roadmap = {
                    { lvlFrom = 10, lvlTo = 14, tree = "Fury", name = "Cruelty", pts = "5/5", icon = "Interface\\Icons\\Ability_Rogue_Eviscerate", why = "Prvni povinny talent od lvl 10! +5% Melee Crit dramaticky zveda DPS i generovani Rage." },
                    { lvlFrom = 15, lvlTo = 19, tree = "Arms", name = "Deflection (3/5) + Imp. Rend (2/3)", pts = "5 bodu", icon = "Interface\\Icons\\Ability_Parry", why = "Parry zkracuje cas dalsiho utoku (parry-haste) a odemyka dalsi radu v Arms." },
                    { lvlFrom = 20, lvlTo = 24, tree = "Arms", name = "Tactical Mastery", pts = "5/5", icon = "Interface\\Icons\\Spell_Nature_EnchantArmor", why = "Udrzi az 25 Rage pri prepnuti Stance (Charge -> Berserker -> Intercept/Whirlwind)!" },
                    { lvlFrom = 25, lvlTo = 25, tree = "Arms", name = "Anger Management", pts = "1/1", icon = "Interface\\Icons\\Spell_Holy_BlessingOfStamina", why = "Pasivne pridava 1 Rage kazde 3s v boji a zpomaluje ubytek Rage mimo boj." },
                    { lvlFrom = 26, lvlTo = 28, tree = "Arms", name = "Deep Wounds", pts = "3/3", icon = "Interface\\Icons\\Ability_BackStab", why = "Kazdy crit aplikuje bleed za 60% poskozeni zbrane." },
                    { lvlFrom = 29, lvlTo = 30, tree = "Arms", name = "Impale", pts = "2/2", icon = "Interface\\Icons\\Ability_SearingArrow", why = "+20% kritickeho poskozeni pro Overpower, Whirlwind i Mortal Strike!" },
                    { lvlFrom = 31, lvlTo = 35, tree = "Arms", name = "Axe / Two-Handed Weapon Spec", pts = "5/5", icon = "Interface\\Icons\\INV_Axe_06", why = "S Whirlwind Axe (+5% Crit z Axe Spec) drtis moby na 3 rany!" },
                    { lvlFrom = 36, lvlTo = 36, tree = "Arms", name = "Sweeping Strikes", pts = "1/1", icon = "Interface\\Icons\\Ability_Rogue_SliceDice", why = "Hlavni leveling zbran: tvoje dalsich 5 utoku zasahne 2 moby najednou!" },
                    { lvlFrom = 37, lvlTo = 40, tree = "Arms", name = "Imp. Overpower (2/2) + Mortal Strike", pts = "1/1 MS", icon = "Interface\\Icons\\Ability_Warrior_SavageBlow", why = "Na lvl 40 odemykas Mortal Strike - masivni instantni 2H rana kazdych 6 sekund!" },
                    { lvlFrom = 41, lvlTo = 50, tree = "Fury", name = "Unbridled Wrath (5/5) + Blood Craze (3/3)", pts = "8 bodu", icon = "Interface\\Icons\\Spell_Nature_StoneClawTotem", why = "Extra Rage a pasivni samoleceni po prijatem critu pro nulove prestavky." },
                    { lvlFrom = 51, lvlTo = 60, tree = "Fury", name = "Enrage (5/5) + Piercing Howl / Imp. Execute", pts = "7 bodu", icon = "Interface\\Icons\\Spell_Shadow_UnholyFrenzy", why = "+25% damage po critu a levnejsi dorazeni pres Execute." },
                },
            },
            fury_lvl = {
                label = "DW Fury Leveling",
                split = "17 / 34 / 0",
                desc = "Rychly Dual-Wield Fury build: spousta Rage, Flurry (+30% rychlost) a samoleceni z Bloodthirstu. Nejlepsi od lvl 40-46+ (s Thrash Blade).",
                roadmap = {
                    { lvlFrom = 10, lvlTo = 14, tree = "Fury", name = "Cruelty", pts = "5/5", icon = "Interface\\Icons\\Ability_Rogue_Eviscerate", why = "Zaklad vsech Warrior buildu: +5% Melee Crit spousti vsechny dalsi efekty." },
                    { lvlFrom = 15, lvlTo = 19, tree = "Fury", name = "Unbridled Wrath", pts = "5/5", icon = "Interface\\Icons\\Spell_Nature_StoneClawTotem", why = "40% sance na extra Rage pri kazdem zasahu - klicove pro rychly Dual-Wield." },
                    { lvlFrom = 20, lvlTo = 22, tree = "Fury", name = "Blood Craze", pts = "3/3", icon = "Interface\\Icons\\Spell_Shadow_SummonImp", why = "Regeneruje 3% HP po kazdem critu od moba - mene zastavek na jidlo." },
                    { lvlFrom = 23, lvlTo = 24, tree = "Fury", name = "Improved Battle Shout", pts = "2/5", icon = "Interface\\Icons\\Ability_Warrior_BattleShout", why = "Vetsi bonus k Attack Poweru pro tebe i celou skupinu." },
                    { lvlFrom = 25, lvlTo = 29, tree = "Fury", name = "Enrage", pts = "5/5", icon = "Interface\\Icons\\Spell_Shadow_UnholyFrenzy", why = "+25% melee damage na 12 utoku po prijatem critu - v open worldu bezi neustale!" },
                    { lvlFrom = 30, lvlTo = 34, tree = "Fury", name = "Dual Wield Specialization", pts = "5/5", icon = "Interface\\Icons\\Ability_DualWield", why = "+25% k poskozeni off-hand zbrane (klicove pro dve 1H zbrane)." },
                    { lvlFrom = 35, lvlTo = 35, tree = "Fury", name = "Death Wish", pts = "1/1", icon = "Interface\\Icons\\Spell_Shadow_DeathPact", why = "+20% damage a imunita na Fear po dobu 30s - drti elity i bosse." },
                    { lvlFrom = 36, lvlTo = 40, tree = "Fury", name = "Flurry", pts = "5/5", icon = "Interface\\Icons\\Ability_GhoulFrenzy", why = "+30% rychlost utoku po kazdem critu - srdce celeho Fury stylu!" },
                    { lvlFrom = 41, lvlTo = 43, tree = "Fury", name = "Bloodthirst (1/1) + Imp. Execute (2/2)", pts = "3 body", icon = "Interface\\Icons\\Spell_Nature_BloodLust", why = "Hlavni instantni utok (45% AP + leceni na 5 zasahu) a 10 Rage Execute!" },
                    { lvlFrom = 44, lvlTo = 53, tree = "Arms", name = "Imp. Heroic Strike (3/3) + Tactical Mastery (5/5)", pts = "10 bodu", icon = "Interface\\Icons\\Ability_Rogue_Ambush", why = "Levnejsi Heroic Strike (12 Rage) a plynule prepinani mezi Stance." },
                    { lvlFrom = 54, lvlTo = 60, tree = "Arms", name = "Anger Mgmt (1) + Deep Wounds (3) + Impale (2)", pts = "7 bodu", icon = "Interface\\Icons\\Ability_SearingArrow", why = "Finalni raidove jadro: bleed + 20% kriticke poskozeni schopnosti!" },
                },
            },
            pve_60 = {
                label = "PvE Raid 60 (BiS)",
                split = "17 / 34 / 0",
                desc = "Cisty endgame raid build pro MC, Onyxii, ZG, BWL, AQ40 i Mount Hyjal. Maximum raidoveho Battle Shoutu, Flurry a Execute burstu.",
                roadmap = {
                    { lvlFrom = 10, lvlTo = 14, tree = "Fury", name = "Cruelty", pts = "5/5", icon = "Interface\\Icons\\Ability_Rogue_Eviscerate", why = "+5% Crit drzi 100% uptime Flurry a Deep Wounds." },
                    { lvlFrom = 15, lvlTo = 19, tree = "Fury", name = "Unbridled Wrath", pts = "5/5", icon = "Interface\\Icons\\Spell_Nature_StoneClawTotem", why = "Extra Rage z rychlych dual-wield swingu." },
                    { lvlFrom = 20, lvlTo = 24, tree = "Fury", name = "Improved Battle Shout", pts = "5/5", icon = "Interface\\Icons\\Ability_Warrior_BattleShout", why = "+25% AP pro celou tvoji 5clennou melee skupinu v raidu!" },
                    { lvlFrom = 25, lvlTo = 29, tree = "Fury", name = "Dual Wield Specialization", pts = "5/5", icon = "Interface\\Icons\\Ability_DualWield", why = "+25% off-hand poskozeni na bossech." },
                    { lvlFrom = 30, lvlTo = 36, tree = "Fury", name = "Imp. Execute (2/2) + Enrage (5/5)", pts = "7 bodu", icon = "Interface\\Icons\\INV_Sword_48", why = "10 Rage Execute pod 20% HP bosse = nejvyssi burst ve hre." },
                    { lvlFrom = 37, lvlTo = 43, tree = "Fury", name = "Death Wish (1) + Flurry (5) + Bloodthirst (1)", pts = "7 bodu", icon = "Interface\\Icons\\Spell_Nature_BloodLust", why = "Kompletni Fury jadro: +20% burst CD, +30% rychlost a Bloodthirst." },
                    { lvlFrom = 44, lvlTo = 53, tree = "Arms", name = "Imp. HS (3) + Deflection (2) + Tactical Mastery (5)", pts = "10 bodu", icon = "Interface\\Icons\\Spell_Nature_EnchantArmor", why = "HS-queuing za 12 Rage odstranuje dual-wield off-hand miss penalizaci!" },
                    { lvlFrom = 54, lvlTo = 60, tree = "Arms", name = "Anger Mgmt (1) + Deep Wounds (3) + Impale (2)", pts = "7 bodu", icon = "Interface\\Icons\\Ability_SearingArrow", why = "+20% crit damage na Bloodthirst, Whirlwind, Heroic Strike i Execute." },
                },
            },
            pvp_60 = {
                label = "PvP Fury (BG/World)",
                split = "19 / 32 / 0",
                desc = "Agresivni Battleground build s Piercing Howl, Improved Intercept a Improved Hamstring proti kiterum.",
                roadmap = {
                    { lvlFrom = 10, lvlTo = 19, tree = "Fury", name = "Cruelty (5/5) + Unbridled Wrath (5/5)", pts = "10 bodu", icon = "Interface\\Icons\\Ability_Rogue_Eviscerate", why = "Crit a rychly Rage pro tlak na healery." },
                    { lvlFrom = 20, lvlTo = 24, tree = "Fury", name = "Piercing Howl (1/1) + Blood Craze (3/3)", pts = "4 body", icon = "Interface\\Icons\\Spell_Shadow_DeathScream", why = "AoE 50% zpomaleni nepratel kolem tebe + leceni pri focusu." },
                    { lvlFrom = 25, lvlTo = 35, tree = "Fury", name = "Dual Wield (5) + Enrage (5) + Death Wish (1)", pts = "11 bodu", icon = "Interface\\Icons\\Spell_Shadow_DeathPact", why = "Death Wish okamzite rusi Fear od Priesta/Warlocka a prida +20% burst!" },
                    { lvlFrom = 36, lvlTo = 42, tree = "Fury", name = "Imp. Intercept (2) + Flurry (4) + Bloodthirst (1)", pts = "7 bodu", icon = "Interface\\Icons\\Ability_Rogue_Sprint", why = "-10s CD na Intercept pro udrzeni kontaktu s magy a huntery." },
                    { lvlFrom = 43, lvlTo = 60, tree = "Arms", name = "Deflection (5) + TM (5) + Imp. Overpower (2) + Imp. Hamstring (3)", pts = "19 bodu", icon = "Interface\\Icons\\Ability_ShockWave", why = "Root z Hamstringu, +50% Crit Overpower proti Roguum a Deep Wounds proti Stealthu." },
                },
            },
        },
        gear = {
            { slot = 1,  slotCs = "Hlava",       prio = 4, pre = { id = 13404, name = "Mask of the Unforgiven",      rarity = "rare", src = "Stratholme Live - The Unforgiven (+2% Hit)" },           bis = { id = 12640, name = "Lionheart Helm",                  rarity = "epic", src = "Blacksmithing Craft (BiS celou hru!)" } },
            { slot = 2,  slotCs = "Krk",         prio = 3, pre = { id = 15411, name = "Mark of Fordring",            rarity = "rare", src = "Quest: In Dreams (Eastern Plaguelands)" },               bis = { id = 18404, name = "Onyxia Tooth Pendant",            rarity = "epic", src = "Onyxia's Lair - Head of Onyxia Quest" } },
            { slot = 3,  slotCs = "Ramena",      prio = 3, pre = { id = 12927, name = "Truestrike Shoulders",        rarity = "rare", src = "UBRS - Pyroguard Emberseer (+2% Hit)" },                 bis = { id = 19394, name = "Drake Talon Pauldrons",           rarity = "epic", src = "Blackwing Lair - Draci" } },
            { slot = 5,  slotCs = "Hrud",        prio = 3, pre = { id = 11726, name = "Savage Gladiator Chain",      rarity = "epic", src = "BRD Arena - Gorosh the Dervish (top do AQ40!)" },        bis = { id = 11726, name = "Savage Gladiator Chain",          rarity = "epic", src = "BRD Arena / AQ40 Breastplate" } },
            { slot = 6,  slotCs = "Opasek",      prio = 3, pre = { id = 13959, name = "Omokk's Girth Restrainer",    rarity = "rare", src = "Quest LBRS - Warlord's Command / Maxwell" },             bis = { id = 19137, name = "Onslaught Girdle",                rarity = "epic", src = "Molten Core - Ragnaros (BiS celou hru!)" } },
            { slot = 7,  slotCs = "Nohy",        prio = 3, pre = { id = 15062, name = "Devilsaur Leggings",          rarity = "rare", src = "Leatherworking (2-set s rukavicemi = +2% Hit)" },        bis = { id = 14554, name = "Cloudkeeper / Titanic Leggings",  rarity = "epic", src = "World BoE / Blacksmithing Craft" } },
            { slot = 8,  slotCs = "Boty",        prio = 2, pre = { id = 14616, name = "Bloodmail Boots",             rarity = "rare", src = "Scholomance - 6 mini-bossu" },                           bis = { id = 19387, name = "Chromatic Boots",                 rarity = "epic", src = "Blackwing Lair - Chromaggus" } },
            { slot = 9,  slotCs = "Zapesti",     prio = 1, pre = { id = 12936, name = "Battleborn Armbraces",        rarity = "rare", src = "UBRS - Warchief Rend Blackhand" },                       bis = { id = 19146, name = "Wristguards of Stability",        rarity = "epic", src = "Molten Core - Trash / Bossove" } },
            { slot = 10, slotCs = "Ruce",        prio = 4, pre = { id = 15063, name = "Devilsaur Gauntlets",         rarity = "rare", src = "Leatherworking (nebo Edgemaster's Handguards!)" },       bis = { id = 19143, name = "Flameguard / Edgemaster's",       rarity = "epic", src = "Molten Core / World BoE (+7 Weapon Skill)" } },
            { slot = 11, slotCs = "Prsten 1",    prio = 3, pre = { id = 18500, name = "Tarnished Elven Ring",        rarity = "rare", src = "Dire Maul North - Tribute Chest (+1% Hit)" },            bis = { id = 17063, name = "Band of Accuria",                 rarity = "epic", src = "Molten Core - Ragnaros (+2% Hit!)" } },
            { slot = 12, slotCs = "Prsten 2",    prio = 2, pre = { id = 17713, name = "Blackstone Ring",             rarity = "rare", src = "Maraudon - Princess Theradras (+1% Hit)" },              bis = { id = 18821, name = "Quick Strike Ring",               rarity = "epic", src = "Molten Core - Bossove" } },
            { slot = 13, slotCs = "Trinket 1",   prio = 4, pre = { id = 11815, name = "Hand of Justice",             rarity = "rare", src = "BRD - General Angerforge / Emperor" },                   bis = { id = 11815, name = "Hand of Justice",                 rarity = "rare", src = "BRD (drzi az do Drake Fang Talisman!)" } },
            { slot = 14, slotCs = "Trinket 2",   prio = 4, pre = { id = 13965, name = "Blackhand's Breadth",         rarity = "rare", src = "Quest UBRS - General Drakkisath's Demise" },             bis = { id = 19406, name = "Drake Fang Talisman",             rarity = "epic", src = "Blackwing Lair - Ebonroc (+2% Hit, +56 AP)" } },
            { slot = 15, slotCs = "Plast",       prio = 1, pre = { id = 13340, name = "Cape of the Black Baron",     rarity = "rare", src = "Stratholme UD - Baron Rivendare" },                      bis = { id = 19436, name = "Cloak of Draconic Might",         rarity = "epic", src = "Blackwing Lair - Trash" } },
            { slot = 16, slotCs = "Hlavni zbran",prio = 4, pre = { id = 12940, name = "Dal'Rend's Sacred Charge",    rarity = "rare", src = "UBRS - Rend Blackhand (nebo Thrash Blade)" },            bis = { id = 19352, name = "Chromatically Tempered Sword",    rarity = "epic", src = "Blackwing Lair - Chromaggus (Orc: Deathbringer)" } },
            { slot = 17, slotCs = "Druha zbran", prio = 4, pre = { id = 15806, name = "Mirah's Song",                rarity = "rare", src = "Quest Scholomance - Kirtonos the Herald" },              bis = { id = 19351, name = "Maladath, Runed Blade",           rarity = "epic", src = "Blackwing Lair - Broodlord (+4 Swords!)" } },
            { slot = 18, slotCs = "Strelna",     prio = 1, pre = { id = 18323, name = "Satyr's Bow",                 rarity = "rare", src = "Dire Maul East - Zevrim Thornhoof (+1% Hit)" },          bis = { id = 17069, name = "Striker's Mark",                  rarity = "epic", src = "Molten Core - Magmadar (+1% Hit, +22 AP)" } },
        },
        cheatSheet = {
            stats = {
                { name = "1. Weapon Skill (305+)", note = "Snizuje Glancing Blow penalizaci o 20% a Hit Cap z 9% na 6% (Human mece, Orc sekery, jinak Edgemaster's)." },
                { name = "2. Hit Chance (6% / 9%)", note = "6% pri 305+ Weapon Skill, jinak 9% Hit, aby nemissovaly Bloodthirst a Whirlwind." },
                { name = "3. Critical Strike", note = "Spousti Flurry (+30% rychlost utoku) a Deep Wounds - nejlepsi skalovaci stat." },
                { name = "4. Strength / Attack Power", note = "1 Strength = 2 AP. Primo zveda Bloodthirst i bile zasahy." },
                { name = "5. Agility", note = "20 Agility = 1% Crit + Armor/Dodge." },
            },
            rotation = {
                { name = "1. Bloodthirst (CD 6s)", note = "Priorita c. 1 v Berserker Stance - okamzite na cooldown." },
                { name = "2. Whirlwind (CD 10s)", note = "Priorita c. 2 na single target, masivni cleave na 2-4 cile." },
                { name = "3. Heroic Strike / Cleave (>50 Rage)", note = "Zruseni DW off-hand miss penalizace behem aktivniho HS!" },
                { name = "4. Execute (<20% HP bosse)", note = "Spamuj pod 20% HP (nad 2000 AP kombinuj s Bloodthirstem na CD)." },
                { name = "5. Burst CDs (poslednich 30s)", note = "Death Wish + Recklessness + Mighty Rage Potion!" },
            },
            enchants = {
                { name = "Zbrane (obe)", note = "Crusader (+100 Strength proc + heal) - absolutni BiS na obe 1H!" },
                { name = "Hlava & Nohy", note = "Lesser Arcanum of Voracity (+8 Str) / Zul'Gurub enchant" },
                { name = "Ramena", note = "Zandalar Signet of Might (+30 AP - Zandalar Exalted)" },
                { name = "Hrud & Zapesti", note = "Greater Stats (+4 All Stats) * Superior Strength (+9 Str)" },
                { name = "Ruce & Boty", note = "Greater Strength (+7 Str) * Minor Speed nebo +7 Agility" },
            },
            consumables = {
                { name = "Elixir of the Mongoose", note = "+25 Agility & +2% Crit (povinny raid elixir)" },
                { name = "Juju Power / Elixir of Giants", note = "+30 Strength (+60 AP) na 30 min" },
                { name = "Mighty Rage Potion", note = "+45-75 Rage a +60 Strength do Execute faze" },
                { name = "World Buffy", note = "Rallying Cry of the Dragonslayer + Dire Maul Tribute + Songflower" },
            },
            professions = {
                { name = "Engineering (TOP PvE)", note = "Goblin Sapper Charge (AoE burst), Dense Dynamite, Battle Chicken (+5% attack speed cele parte!)." },
                { name = "Blacksmithing / Herbalism", note = "Glimmering Mithril Insignia (imunita na Fear) nebo vlastni zlato na raid consumably." },
            },
        },
    },
}
