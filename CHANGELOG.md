# Changelog

## v6.2
- **Compatibility Hotfix**: Restored `## Interface: 16001, 16002` in `VoxCodex.toc` to fix the in-game "Incompatible" warning on the WoW Forever 1.60.2 client (whose internal TOC interface version is `16001`).

## v6.1
- **Critical FPS & Performance Hotfix (Zero Idle / Combat Overhead)**:
  - **Eliminated `SetBackdrop()` Texture Rebuild Thrashing (`Core.lua`)**: `NS.ApplyFlatBackdrop` now uses a single shared static backdrop table and calls `SetBackdrop()` strictly **once** per frame (and skips unchanged color calls), removing 95%+ of UI layout recalculations and garbage collection spikes.
  - **Stopped Hidden UI Rebuilds (`MainWindow.lua`, `HUD.lua`, `Map.lua`, `Professions.lua`)**: Closed windows (`MainWindow`, hidden `Mini-HUD`, closed `WorldMapFrame`, closed profession windows) now perform **zero** background rendering work.
  - **Removed Combat/Quest Event Spam (`Core.lua`)**: Removed unused `QUEST_LOG_UPDATE` and noisy `UNIT_INVENTORY_CHANGED` listeners; `BAG_UPDATE_DELAYED` and talent updates no longer touch the HUD or rebuild hidden panels.
  - **O(1) Bag/Gear Ownership Cache (`Core.lua`)**: Replaced repeated nested bag/slot scans with a single lazy-rebuilt hash map (`ownedItemCache`).
  - **Zero-Cost `GetDisplayPlayer()` & World Map Hover Caching (`Core.lua`, `Map.lua`)**: Stopped scanning 19 inventory slots on every tooltip hover and every World Map mouse frame; cached hover zone label + throttled `labelFinderFrame` to max 12 checks at 0.5s intervals.
  - **Throttled Profession Craft Updates (`Professions.lua`)**: Added 0.4s throttle on `TRADE_SKILL_UPDATE` / `CRAFT_UPDATE` to eliminate stutter while batch-crafting stacks.

## v6.0
- **WoW Forever 1.60.2 Native Release (`## Interface: 16002`)**: Unified all UI, guides, builds, and tooltips strictly for **WoW Forever 1.60.2** — removed all legacy "Classic 60" / "Vanilla" / "1.12" wording.
- **Live Learned Profession Recipes (`Professions.lua`)**: Opening any profession (`TRADE_SKILL_SHOW`, `CRAFT_SHOW`, `ProfessionsFrame`) now scans all **actually learned recipes** (`GetNumTradeSkills`, `GetTradeSkillInfo`, `GetTradeSkillItemLink`, reagents, live `optimal/medium/easy/trivial` difficulty, and live `numAvailable`), persists them in `VoxCodexDB.learnedRecipes`, displays ONLY genuinely known recipes in the docked sidebar, and introduces a dedicated **"Co umim vyrobit (Zive)"** tab in VoxCodex paired with live `PriceService` AH/Vendor comparison.
- **Live Character Talents & Stats (`Core.lua` + `MainWindow.lua`)**: Classes & Specs and Talents & Builds now read live spent talent trees (`GetTalentTabInfo` / `GetTalentInfo`), unspent talent points, and live character stats (`UnitStat`, HP, Armor, AP/SP/Heal, Crit, Hit), highlighting actually learned roadmap talents as `[NAUCENO X/Y]`.
- **Redesigned Tabular BiS Gear View (`BisView.lua`)**: Brand-new clean fixed-row table layout with Class selector (defaults to live class), Role filter (Tank / Healer / Melee DPS / Ranged DPS), Phase filter (Leveling / Pre-Raid / Endgame WoW Forever), real item icons, quality colors, full live server `GameTooltip`, Shift-Click linking, and automatic green `[OK] Mas` / `[OK] Batoh` ownership detection across equipped slots and bags.
- **New Dungeons & Loot Module (`DungeonsView.lua` & `Data/DungeonsDB.lua`)**: Complete Master-Detail dungeon browser ordered by level with live suitability tags (`Vhodne ted` / `Brzy` / `Nizky` / `Vysoky`), level filter (`Vsechny` / `Pro muj level`), class loot filter (`Jen pro mou classu` / `Vsechny classy` + any of the 9 classes), collapsible Boss sections, real WoW `itemID` loot rows with icons, native tooltips, Shift-Click chat linking, and automatic `[OK] Mas` ownership indicator.
- **Wrong-Zone Warning Toggle (`HUD.lua` & `Advisor.lua`)**: Added persistent `[x] Zobrazovat upozorneni na nevhodnou zonu` toggle in Settings, a quick `[!]` toggle directly on the Mini-HUD header, and a `"Uz neukazovat"` button directly on the zone warning banner.

## v5.5
- **Real Prices Only (`PriceService.lua`)**: Completely removed all hardcoded AH/gold price estimates across the entire addon. Introduced modular `PriceService.lua` using strict real-data priority: **1) Auctionator / aux / TSM** API -> **2) Passive & scanned AH cache** (`AUCTION_ITEM_LIST_UPDATE` + `C_AuctionHouse` saved with timestamps in `VoxCodexDB`) -> **3) Real Vendor sell price** (`GetItemInfo` -> `sellPrice`) with clean `AH: nenaskenovano` status and tooltip hint. Formatted in colored game currency (`50g 20s 10c`).
- **Accurate Zones Database & Verification System (`Data/ZonesDB.lua`)**: Extracted all zones into a dedicated `Data/ZonesDB.lua` with a quick-edit template for community feedback and a `verified = true/false` accuracy flag.
- **Desolace Fix (`verified = true`)**: Corrected Desolace for WoW Forever 1.60.2 (34–42; short stop with ~5 main quests, Centaurs are 40+) across Codex, World Map (`M`), Milestones, Wiki, and Smart Advisor.
- **Honest Labeling for Unverified Zones**: Unverified zones (`verified = false`) no longer make fabricated quest/mob claims and are subtly tagged as `(Orientacni)` on the World Map (`M`), Dashboard, and Wiki.

## v5.4
- **All 9 Classes Fully Supported (`Data/ClassBuilds.lua`)**: Added complete Classic / WoW Forever class profiles for **Warrior, Paladin, Hunter, Rogue, Priest, Shaman, Mage, Warlock, and Druid** — including class-specific level-by-level Talent Roadmaps (10–60), Leveling Gear Upgrades (1–54), Level 60 Pre-Raid & Raid BiS checklists, and Cheat Sheets.
- **Live Character Sync & Level-Aware Advisor**: Fixed stale class/level display on the `What Now?` dashboard; players below level 50 now see their live leveling progress (`Lvl X / 60`) and class-appropriate leveling gear upgrades instead of level 60 Warrior BiS.
- **Direct Zone Zoom on World Map (`M`)**: Clicking *Show Zone on Map* now opens the **exact target zone map** (including custom WoW Forever zones via dynamic `C_Map` child lookup + Classic fallback) instead of stopping at the continent view.
- **Real WoW Items & Native Tooltips in Professions (`Data/ProfessionsDB.lua`)**: Linked verified Classic/Wowhead item IDs across all 8 professions (both Leveling 1–300 and Profit & AH), displaying real WoW item icons, native `GameTooltip` on hover, and Shift-Click chat linking.
- **Beginner Walkthrough & In-Tab Hints**: Added a gold **`How to Start?` (`Jak zacit?`)** 5-step beginner guide modal (auto-shown once on first open) plus plain-language contextual tips on every module.

## v5.3
- **Release-Ready Mini-HUD**: Removed developer debug hints and duplicate lock text; added aligned header controls with lock icon toggle, class-colored character name (`RAID_CLASS_COLORS`), faction badge, live XP progress bar (with rested XP indicator), section icons, difficulty-colored level ranges, and clickable `What Now` / `Dungeon` rows.
- **Deterministic & Continent-Aware Recommendations**: Staying in an ideal zone never jumps away; capital cities recommend the closest ideal zone on the current continent; added alternative zone cycling (`<>`) and zone pinning (`P`).
- **Reduced Sub-Zone Flicker**: Removed `ZONE_CHANGED` / `ZONE_CHANGED_INDOORS` spam in favor of `ZONE_CHANGED_NEW_AREA`, `PLAYER_LEVEL_UP`, and lightweight `PLAYER_XP_UPDATE`.
- **Unified Slash Commands**: Standardized all in-game command hints to `/vcx`.

## v5.2
- **Live Auction House Scanner (`AuctionScanner.lua`)**: Added 1-click AH scanning bar (`Scan My Professions` / `All Professions`) supporting both modern `C_AuctionHouse` and Classic `QueryAuctionItems`, passive price capture while browsing, and Auctionator/TSM fallback.
- **Real-Time Craft Profit Calculator**: Live net profit calculation (sell price after 5% AH cut minus live reagent costs) with automatic sorting in **Professions & Crafting -> Profit & AH** and live profit highlights in the docked Profession Sidebar.
- **Dynamic Version Sync**: `NS.VERSION` is automatically read from `VoxCodex.toc`.

## v5.1
- **Professions & Crafting Advisor (`Professions.lua` & `Data/ProfessionsDB.lua`)**: Added docked sidebar next to `TradeSkillFrame`, `CraftFrame`, and `ProfessionsFrame`, live profession skill detection, 1–300 leveling roadmaps, AH profit guides, and class tips for 8 professions.
- **Client Compatibility**: Updated `.toc` to `## Interface: 16001, 16002`.

## v5.0
- Initial public release of **VoxCodex** with custom emblem artwork (`Media/Logo.tga`), native World Map hover levels + docked filter sidebar, Master-Detail Wiki, Classes & Specs guide, Level-by-Level Talent Roadmaps, BiS Gear Checklist, and Smart Advisor.
