# Changelog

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
