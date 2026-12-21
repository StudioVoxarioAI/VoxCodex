<p align="center">
  <img src="Media/logo.png" alt="VoxCodex Logo" width="160" />
</p>

<h1 align="center">VoxCodex</h1>

<p align="center">
  <strong>All-in-one lightweight in-game companion addon for World of Warcraft: Forever (1.60.1 / 1.60.2, Level 1–60).</strong><br/>
  Native World Map zone &amp; dungeon levels, Live Auction House profit scanner, Professions Advisor, Interactive Wiki, Class &amp; Talent Roadmaps, BiS Tracker, Smart Advisor &amp; Mini-HUD.
</p>

---

## Features

- **Native World Map Integration (`M`)**
  Cleanly displays color-coded zone level ranges, dungeons, and capital city tags directly underneath native zone names on hover — including WoW Forever custom &amp; expanded locations (*Zephras Isle*, *Wetlands 20–30*, *Desolace 30–40*, *Riverglades*, *Shen'dralas*, *Barrow Deeps*, and *Mount Hyjal*). Controlled via a collapsible docked sidebar attached to the right side of the World Map.
- **Release-Ready Mini-HUD &amp; Deterministic Progression Advisor**
  Reads live character level, class color, faction, XP progress, zone, and equipped gear (slots 1–19). Keeps your recommendation stable when standing in an ideal zone, prioritizes your current continent when in a capital city, and lets you cycle alternative zones (`<>`) or pin a target zone (`P`).
- **Professions &amp; Crafting Advisor + Live Auction House Scanner**
  - Auto-detects learned crafting &amp; gathering professions and live skills.
  - Docks a collapsible **Profession Advisor** sidebar directly next to `TradeSkillFrame`, `CraftFrame`, and `ProfessionsFrame` with live skill-up recommendations and color-coded selected recipe tips.
  - Built-in **Live Auction House Scanner** (`AuctionHouseFrame` / `AuctionFrame`, passive price capture, plus Auctionator/TSM fallback) computes real-time **Net Profit** (sell price after 5% AH cut minus live reagent costs) and sorts recipes from most profitable first.
- **Interactive Master-Detail Wiki**
  Two-column browser for Zones, Weapons &amp; Gear, Builds, and WoW Forever specifics with global search, smart faction filtering, and live in-game item tooltips.
- **Classes &amp; Specs Guide**
  Interactive 9-class icon bar and 27 specialization profiles with playstyles, pros &amp; cons, stat priorities, and essential tips.
- **Level-by-Level Talent Roadmaps**
  Step-by-step milestone builds with original spell icons and live highlighting of your exact **Next Step**.
- **Pre-Raid &amp; Endgame BiS Gear Checklist**
  Slot-by-slot level 60 gear checklist with drop sources, native WoW tooltips, and automatic green highlighting for equipped items.
- **Smart Advisor**
  Toggleable contextual alerts at vendors, inside item tooltips, on level-up, and when entering mismatched zones.

## Slash Commands

| Command | Action |
| :--- | :--- |
| `/vcx` *(or `/vc`, `/voxcodex`)* | Open or close the main VoxCodex window (also accessible via minimap button) |
| `/vcx hud` | Show or hide the compact Mini-HUD |
| `/vcx lock` / `/vcx unlock` | Lock or unlock Mini-HUD dragging |
| `/vcx map` | Open the World Map with VoxCodex overlay enabled |
| `/vcx wiki` | Open the interactive Wiki directly |
| `/vcx prof` | Open the Professions &amp; Crafting guide |
| `/vcx scan` | Start a live Auction House scan (while Auction House is open) |
| `/vcx advisor` | Toggle Smart Advisor notifications |
| `/vcx reset` | Reset Mini-HUD and main window positions |

## Installation

1. Download the latest release `.zip` from **CurseForge** or **GitHub Releases**.
2. Extract the `VoxCodex` folder into your WoW Forever AddOns directory:
   ```text
   World of Warcraft\_forever_\Interface\AddOns\VoxCodex\
   ```
3. Launch World of Warcraft: Forever and ensure **VoxCodex** is enabled in the AddOns list.

## Technical Notes

- **Target Client:** World of Warcraft: Forever (`## Interface: 16001, 16002`, max level 60)
- **Zero Dependencies:** 100% standalone native Lua (no Ace3 or external libraries required)
- **Performance:** Event-driven architecture with minimal RAM and near-zero idle CPU impact

---

*Unofficial community fan-made addon by **StudioVoxario**. Not affiliated with or endorsed by the original game publishers. All Rights Reserved.*
