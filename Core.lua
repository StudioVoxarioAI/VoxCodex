-- VoxCodex - Core.lua (StudioVoxario)
-- Flat Dark & Gold theme engine, zive cteni postavy (max lvl 60), frakcni doporucovani zon,
-- kompletni eventy a diagnostika /vc debug

local NS = VoxCodexNS

NS.ADDON_NAME = "VoxCodex"
NS.LOGO_TEXTURE = "Interface\\AddOns\\VoxCodex\\Media\\Logo.tga"
NS.GetItemIconCompat = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
-- Jediny zdroj pravdy pro verzi: cte se primo z VoxCodex.toc (nikdy se nerozejde!)
local function SyncVersionFromTOC()
    local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    if getMeta then
        local ok, ver = pcall(getMeta, NS.ADDON_NAME, "Version")
        if ok and ver and ver ~= "" then
            NS.VERSION = tostring(ver)
        end
    end
end
SyncVersionFromTOC()
NS.BACKDROP_TEMPLATE = (BackdropTemplateMixin and "BackdropTemplate") or nil
NS.GetItemInfoCompat = (C_Item and C_Item.GetItemInfo) or GetItemInfo

-- Moderni flat ElvUI-style barevna paleta (zadne tluste Blizzard ramecky)
NS.THEME = {
    bgWindow       = { 0.051, 0.043, 0.035, 0.96 }, -- #0D0B09
    bgHeader       = { 0.075, 0.063, 0.047, 0.98 }, -- #13100C
    bgSidebar      = { 0.063, 0.055, 0.043, 0.98 }, -- #100E0B
    bgCard         = { 0.078, 0.071, 0.059, 0.98 }, -- #14120F
    bgCardHover    = { 0.118, 0.102, 0.078, 0.98 }, -- #1E1A14
    bgInset        = { 0.039, 0.035, 0.027, 0.98 }, -- #0A0907
    bgActiveTab    = { 0.145, 0.114, 0.063, 0.98 }, -- #251D10
    bgGoldBtn      = { 0.345, 0.251, 0.075, 0.98 }, -- #584013
    bgGoldBtnHover = { 0.451, 0.329, 0.102, 0.98 }, -- #73541A
    bgBtn          = { 0.114, 0.098, 0.078, 0.98 }, -- #1D1914
    bgBtnHover     = { 0.176, 0.149, 0.110, 0.98 }, -- #2D261C

    borderMain     = { 0.340, 0.270, 0.155, 1.00 }, -- #574527
    borderCard     = { 0.239, 0.192, 0.118, 1.00 }, -- #3D311E
    borderInset    = { 0.165, 0.133, 0.082, 1.00 }, -- #2A2215
    borderGold     = { 0.831, 0.686, 0.216, 1.00 }, -- #D4AF37
    borderGoldSoft = { 0.784, 0.635, 0.325, 0.85 }, -- #C8A253

    bgTeal         = { 0.043, 0.173, 0.129, 0.96 },
    borderTeal     = { 0.204, 0.827, 0.600, 0.85 }, -- #34D399
    bgPurple       = { 0.180, 0.075, 0.265, 0.96 },
    borderPurple   = { 0.639, 0.208, 0.933, 0.90 }, -- #A335EE
    bgAmber        = { 0.210, 0.145, 0.045, 0.96 },
    borderAmber    = { 0.831, 0.620, 0.180, 0.85 },
    bgDanger       = { 0.235, 0.063, 0.063, 0.96 },
    borderDanger   = { 0.780, 0.260, 0.260, 0.95 },
}

NS.CLASS_ORDER = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

-- Ziva data postavy (vzdy ctena z WoW API, nikdy neprepisovana ze SavedVariables)
NS.livePlayer = {
    loaded = false,
    name = "Nacitam...",
    realm = "Forever",
    class = "WARRIOR",
    level = 1,
    zone = "Nacitam zonu...",
    faction = "Neutral",
    gear = {},
    gearCount = 0,
}

-- Volitelny nahledovy rezim (pouze pokud ho hrac rucne zapne v sidebaru)
NS.preview = {
    enabled = false,
    class = "WARRIOR",
    level = 60,
    zone = "Mount Hyjal",
    faction = "Alliance",
}

function NS.Print(msg)
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage("|cffd4af37[VoxCodex]|r " .. tostring(msg))
    end
end

function NS.SafeRegisterEvent(frame, evtName)
    if frame and frame.RegisterEvent then
        pcall(frame.RegisterEvent, frame, evtName)
    end
end

function NS.SafeConcat(tbl, sep)
    if type(tbl) ~= "table" or #tbl == 0 then
        return ""
    end
    return table.concat(tbl, sep or "")
end

local initErrorReported = {}
local function SafeCallInit(modName, fn)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn)
    if not ok and not initErrorReported[modName] then
        initErrorReported[modName] = true
        NS.Print("|cffef4444Chyba pri inicializaci " .. tostring(modName) .. ":|r " .. tostring(err))
    end
end

function NS.SetSolidColor(tex, r, g, b, a)
    if not tex then return end
    if tex.SetColorTexture then
        tex:SetColorTexture(r, g, b, a or 1)
    else
        tex:SetTexture(r, g, b, a or 1)
    end
end

local FLAT_BACKDROP = {
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    tile = false,
    edgeSize = 1,
    insets = { left = 0, right = 0, top = 0, bottom = 0 },
}

function NS.ApplyFlatBackdrop(frame, bg, border)
    if not frame or not frame.SetBackdrop then return end
    local bgC = bg or NS.THEME.bgCard
    local brC = border or NS.THEME.borderCard
    if not frame._vcBackdropInit then
        frame:SetBackdrop(FLAT_BACKDROP)
        frame._vcBackdropInit = true
    end
    local r1, g1, b1, a1 = bgC[1], bgC[2], bgC[3], bgC[4] or 1
    if frame._vcBgR ~= r1 or frame._vcBgG ~= g1 or frame._vcBgB ~= b1 or frame._vcBgA ~= a1 then
        frame:SetBackdropColor(r1, g1, b1, a1)
        frame._vcBgR, frame._vcBgG, frame._vcBgB, frame._vcBgA = r1, g1, b1, a1
    end
    local r2, g2, b2, a2 = brC[1], brC[2], brC[3], brC[4] or 1
    if frame._vcBrR ~= r2 or frame._vcBrG ~= g2 or frame._vcBrB ~= b2 or frame._vcBrA ~= a2 then
        frame:SetBackdropBorderColor(r2, g2, b2, a2)
        frame._vcBrR, frame._vcBrG, frame._vcBrB, frame._vcBrA = r2, g2, b2, a2
    end
end

function NS.ApplyDialogBackdrop(frame)
    NS.ApplyFlatBackdrop(frame, NS.THEME.bgWindow, NS.THEME.borderGoldSoft)
end

function NS.ApplyCardBackdrop(frame, r, g, b, a, br, bg, bb)
    NS.ApplyFlatBackdrop(
        frame,
        { r or 0.078, g or 0.071, b or 0.059, a or 0.98 },
        { br or 0.239, bg or 0.192, bb or 0.118, 1.0 }
    )
end

function NS.EnsureDB()
    if type(VoxCodexDB) ~= "table" then
        VoxCodexDB = {}
    end
    if type(VoxCodexDB.characters) ~= "table" then
        VoxCodexDB.characters = {}
    end
    if type(VoxCodexDB.checkedGear) ~= "table" then
        VoxCodexDB.checkedGear = {}
    end
    if type(VoxCodexDB.settings) ~= "table" then
        VoxCodexDB.settings = {}
    end
    local s = VoxCodexDB.settings
    if s.locked == nil then s.locked = false end
    if s.hudVisible == nil then s.hudVisible = true end
    if not s.hudPoint then s.hudPoint = "TOPRIGHT" end
    if not s.hudRelPoint then s.hudRelPoint = "TOPRIGHT" end
    if type(s.hudX) ~= "number" then s.hudX = -28 end
    if type(s.hudY) ~= "number" then s.hudY = -170 end
    if type(s.minimapAngle) ~= "number" then s.minimapAngle = 215 end
    if s.advisorEnabled == nil then s.advisorEnabled = true end
    if s.showWrongZoneWarning == nil then s.showWrongZoneWarning = true end
    if s.worldMapPins == nil then s.worldMapPins = true end
    if s.wmShowZoneLevels == nil then s.wmShowZoneLevels = true end
    if s.wmHighlightIdeal == nil then s.wmHighlightIdeal = true end
    if s.worldMapHideRed == nil then s.worldMapHideRed = false end
    if s.wmHideEnemyFaction == nil then s.wmHideEnemyFaction = true end
    if s.wmShowDungeons == nil then s.wmShowDungeons = true end
    if s.wmSidebarCollapsed == nil then s.wmSidebarCollapsed = false end
    if s.profSidebarCollapsed == nil then s.profSidebarCollapsed = false end
    if type(s.altZoneIndex) ~= "number" or s.altZoneIndex < 1 then s.altZoneIndex = 1 end
    return s
end

function NS.ClampLevel(lvl)
    local n = tonumber(lvl) or 1
    if n < 1 then n = 1 end
    if n > NS.MAX_LEVEL then n = NS.MAX_LEVEL end
    return math.floor(n)
end

function NS.ParseItemLink(link)
    if not link then return nil, nil end
    local _, _, idStr, itemName = string.find(link, "item:(%d+):.-%[(.-)%]")
    if not idStr then return nil, nil end
    return tonumber(idStr) or 0, itemName or ""
end

function NS.GetCurrentZoneName()
    local z = ""
    if GetRealZoneText then
        z = GetRealZoneText() or ""
    end
    if z == "" and GetZoneText then
        z = GetZoneText() or ""
    end
    if z == "" and GetSubZoneText then
        z = GetSubZoneText() or ""
    end
    if z == "" then z = "Neznama zona" end
    return z
end

function NS.NormalizeFaction(rawFaction)
    local f = string.lower(tostring(rawFaction or ""))
    if string.find(f, "horde", 1, true) then
        return "Horde"
    elseif string.find(f, "alliance", 1, true) then
        return "Alliance"
    end
    return "Neutral"
end

function NS.GetClassInfo(classId)
    for _, cls in ipairs(NS.Data.Classes) do
        if cls.id == classId then return cls end
    end
    return NS.Data.Classes[1]
end

-- Vzdy cte cerstva ziva data primo z WoW API (overrideLevel slouzi pro PLAYER_LEVEL_UP)
function NS.RefreshPlayerData(saveToDB, verbose, overrideLevel)
    NS.EnsureDB()

    local name = (UnitName and UnitName("player")) or nil
    if not name or name == "" or name == "Unknown" then
        return false
    end

    local realm = (GetRealmName and GetRealmName()) or "Forever"
    local localizedClass, classToken
    if UnitClass then
        localizedClass, classToken = UnitClass("player")
    end
    local finalClass = string.upper(string.gsub(classToken or localizedClass or "WARRIOR", "%s+", ""))

    local rawLevel = (overrideLevel and tonumber(overrideLevel)) or (UnitLevel and UnitLevel("player")) or 1
    if rawLevel <= 0 then rawLevel = 1 end
    local level = NS.ClampLevel(rawLevel)

    local zone = NS.GetCurrentZoneName()

    local rawFaction = "Neutral"
    if UnitFactionGroup then
        local engFaction, locFaction = UnitFactionGroup("player")
        rawFaction = engFaction or locFaction or "Neutral"
    end
    local faction = NS.NormalizeFaction(rawFaction)

    local gear = {}
    local gearCount = 0
    if GetInventoryItemLink then
        for slot = 1, 19 do
            local link = GetInventoryItemLink("player", slot)
            local itemId, itemName = NS.ParseItemLink(link)
            if itemId and itemId > 0 then
                gear[slot] = { id = itemId, name = itemName }
                gearCount = gearCount + 1
            end
        end
    end

    NS.livePlayer.loaded = true
    NS.livePlayer.name = name
    NS.livePlayer.realm = realm
    NS.livePlayer.class = finalClass
    NS.livePlayer.level = level
    NS.livePlayer.zone = zone
    NS.livePlayer.faction = faction
    NS.livePlayer.gear = gear
    NS.livePlayer.gearCount = gearCount

    if saveToDB then
        local key = name .. "-" .. realm
        VoxCodexDB.characters[key] = {
            name = name,
            realm = realm,
            class = finalClass,
            level = level,
            zone = zone,
            faction = faction,
            gear = gear,
            updatedAt = (time and time()) or 0,
        }
        if verbose then
            NS.Print(
                "Data ulozena pro "
                    .. name
                    .. " (Lvl "
                    .. tostring(level)
                    .. " "
                    .. finalClass
                    .. ", "
                    .. faction
                    .. ", "
                    .. zone
                    .. ", "
                    .. tostring(gearCount)
                    .. " itemu). Pro zapis na disk napis |cffffffff/reload|r."
            )
        end
    end
    return true
end

-- Vraci aktualne zobrazovanou postavu (lehke O(1) cteni bez zbytecneho skenovani 19 slotu pri kazdem volani!)
function NS.GetDisplayPlayer()
    if NS.preview.enabled then
        return {
            isPreview = true,
            name = "Nahled",
            realm = NS.livePlayer.realm or "Forever",
            class = NS.preview.class or NS.livePlayer.class or "WARRIOR",
            level = NS.ClampLevel(NS.preview.level),
            zone = NS.preview.zone or NS.livePlayer.zone or "Mount Hyjal",
            faction = NS.preview.faction or NS.livePlayer.faction or "Alliance",
            gear = {},
            gearCount = 0,
        }
    end

    if not NS.livePlayer.loaded then
        NS.RefreshPlayerData(false, false)
    end

    return NS.livePlayer
end

-- =========================================================================
-- PROGRESSION & ZONE ENGINE (deterministicky, kontinent-aware, pripinatelny)
-- =========================================================================
local CAPITAL_CITIES_MAP = {
    ["orgrimmar"]         = { name = "Orgrimmar",      continent = "kalimdor", faction = "Horde" },
    ["thunder bluff"]     = { name = "Thunder Bluff",  continent = "kalimdor", faction = "Horde" },
    ["darnassus"]         = { name = "Darnassus",      continent = "kalimdor", faction = "Alliance" },
    ["undercity"]         = { name = "Undercity",      continent = "ek",       faction = "Horde" },
    ["the undercity"]     = { name = "Undercity",      continent = "ek",       faction = "Horde" },
    ["stormwind city"]    = { name = "Stormwind City", continent = "ek",       faction = "Alliance" },
    ["stormwind"]         = { name = "Stormwind City", continent = "ek",       faction = "Alliance" },
    ["ironforge"]         = { name = "Ironforge",      continent = "ek",       faction = "Alliance" },
    ["city of ironforge"] = { name = "Ironforge",      continent = "ek",       faction = "Alliance" },
}

function NS.GetCapitalCityInfo(zoneName)
    local key = string.lower(string.gsub(tostring(zoneName or ""), "^%s*(.-)%s*$", "%1"))
    return CAPITAL_CITIES_MAP[key]
end

function NS.GetZoneContinent(zone)
    if not zone then return nil end
    if NS.MapPins then
        for _, pd in ipairs(NS.MapPins) do
            if pd.zoneId == zone.id then
                return pd.continent
            end
        end
    end
    local r = string.lower(tostring(zone.region or ""))
    if string.find(r, "kalimdor", 1, true) then return "kalimdor" end
    if string.find(r, "eastern", 1, true) then return "ek" end
    return nil
end

function NS.GetPlayerContinent(zoneName)
    -- 1) Hlavni mesta maji pevne znamy kontinent
    local city = NS.GetCapitalCityInfo(zoneName)
    if city then return city.continent end

    -- 2) Znama zona z databaze
    local zObj = NS.FindZoneByName(zoneName)
    if zObj then
        local c = NS.GetZoneContinent(zObj)
        if c then return c end
    end

    -- 3) WoW API GetInstanceInfo (0 = Eastern Kingdoms, 1 = Kalimdor)
    if GetInstanceInfo then
        local ok, _, _, _, _, _, _, _, instanceID = pcall(GetInstanceInfo)
        if ok then
            if instanceID == 0 then return "ek" end
            if instanceID == 1 then return "kalimdor" end
        end
    end

    -- 4) Moderni C_Map (walk parent mapID k 1414 Kalimdor / 1415 EK)
    if C_Map and C_Map.GetBestMapForUnit and C_Map.GetMapInfo then
        local okM, mapID = pcall(C_Map.GetBestMapForUnit, "player")
        local steps = 0
        while okM and mapID and steps < 6 do
            if mapID == 1414 then return "kalimdor" end
            if mapID == 1415 then return "ek" end
            local okI, info = pcall(C_Map.GetMapInfo, mapID)
            mapID = (okI and info) and info.parentMapID or nil
            steps = steps + 1
        end
    end

    return nil
end

function NS.IsZoneAllowedForFaction(zone, faction)
    if not zone then return false end
    local fg = zone.factionGroup or "Both"
    if fg == "Both" or faction == "Neutral" or not faction then
        return true
    end
    return fg == faction
end

function NS.GetZoneDifficulty(zone, level)
    local lvl = NS.ClampLevel(level or NS.GetDisplayPlayer().level)
    if lvl > zone.maxLvl + 2 then
        return "too_easy", "9c9280", "Moc lehka"
    elseif lvl < zone.minLvl - 3 then
        return "too_hard", "f97316", "Moc tezka"
    elseif lvl < zone.minLvl then
        return "higher", "fbbf24", "Dalsi cil"
    else
        return "ideal", "34d399", "Idealni"
    end
end

function NS.FindZoneByName(zoneName)
    local needle = string.lower(tostring(zoneName or ""))
    if needle == "" then return nil end
    for _, z in ipairs(NS.Data.Zones) do
        if string.lower(z.name) == needle then
            return z
        end
        if z.aliases then
            for _, alias in ipairs(z.aliases) do
                if alias == needle then
                    return z
                end
            end
        end
    end
    for _, z in ipairs(NS.Data.Zones) do
        if string.find(string.lower(z.name), needle, 1, true) then
            return z
        end
    end
    return nil
end

function NS.FindZoneById(zoneId)
    if not zoneId then return nil end
    for _, z in ipairs(NS.Data.Zones) do
        if z.id == zoneId then return z end
    end
    return nil
end

-- Deterministicky serazeny seznam vhodnych zon (nejdrive stejny kontinent, pak idealni stred levelu)
function NS.GetCandidateZones(level, faction, curContinent)
    local list = {}
    for _, z in ipairs(NS.Data.Zones) do
        if NS.IsZoneAllowedForFaction(z, faction) then
            local inRange = (level >= z.minLvl and level <= z.maxLvl)
            local nearRange = (level >= (z.minLvl - 3) and level <= (z.maxLvl + 2))
            local zCont = NS.GetZoneContinent(z)
            local sameCont = (curContinent ~= nil and zCont == curContinent)

            local score = 0
            if inRange then
                score = score + 200
                local mid = (z.minLvl + z.maxLvl) * 0.5
                score = score - math.abs(level - mid) * 3
                if (z.maxLvl - level) >= 2 then
                    score = score + 14
                end
            elseif nearRange then
                local dist = (level < z.minLvl) and (z.minLvl - level) or (level - z.maxLvl)
                score = score + 80 - dist * 16
            else
                local dist = (level < z.minLvl) and (z.minLvl - level) or (level - z.maxLvl)
                score = score - dist * 20
            end

            -- Kdyz je hrac ve meste nebo mimo svuj level, preferuj nejblizsi idealni zonu na JEHO kontinentu!
            if sameCont and inRange then
                score = score + 45
            elseif sameCont and nearRange then
                score = score + 20
            end

            if level <= 30 and z.factionGroup == faction then
                score = score + 18
            end

            -- WoW Forever pravidla
            if z.id == "zephras-isle" and level > 12 then
                score = score - 120
            elseif z.id == "riverglades" and level < 38 then
                score = score - 30
            elseif z.id == "mount-hyjal" and level >= 54 then
                score = score + 24
            elseif z.isForever and inRange and z.id ~= "zephras-isle" then
                score = score + 8
            end

            table.insert(list, {
                zone = z,
                score = score,
                inRange = inRange,
                continent = zCont,
                sameCont = sameCont,
            })
        end
    end

    -- 100% deterministicke razeni (pri shode rozhoduje pevne z.id)
    table.sort(list, function(a, b)
        if a.score ~= b.score then
            return a.score > b.score
        end
        return tostring(a.zone.id) < tostring(b.zone.id)
    end)

    -- Vrat max 6 relevantnich kandidatu (alespon 1 vzdy)
    local out = {}
    for i, item in ipairs(list) do
        if i <= 6 and (i == 1 or item.inRange or item.score > 20) then
            table.insert(out, item.zone)
        end
    end
    if #out == 0 and NS.Data.Zones[1] then
        table.insert(out, NS.Data.Zones[1])
    end
    return out
end

-- Stabilni vyber doporucene zony: 1) Pripnuty cil -> 2) Zustan v aktualni idealni -> 3) Deterministicky kandidat
function NS.SelectRecommendedZone(level, faction, curZone, milestone, curZoneName)
    local s = NS.EnsureDB()
    local curCont = NS.GetPlayerContinent(curZoneName)
    local candidates = NS.GetCandidateZones(level, faction, curCont)

    -- 1) Pokud ma hrac pripnuty cil a jeste ho neprerostl, respektuj ho
    if s.pinnedZoneId then
        local pinned = NS.FindZoneById(s.pinnedZoneId)
        if pinned and level <= (pinned.maxLvl + 2) then
            local inPinned = (curZone and curZone.id == pinned.id)
            return pinned, inPinned, "Pripnuty cil (" .. pinned.minLvl .. "-" .. pinned.maxLvl .. ").", true, candidates
        else
            s.pinnedZoneId = nil
        end
    end

    -- 2) Pokud hrac stoji v zone, ktera odpovida jeho levelu a frakci, ZUSTAN TADY (nepreskakuj jinam!)
    if curZone and NS.IsZoneAllowedForFaction(curZone, faction) then
        if level >= curZone.minLvl and level <= curZone.maxLvl then
            s.altZoneIndex = 1
            return curZone, true, "Aktualni zona je idealni pro Lvl " .. level .. ".", false, candidates
        end
    end

    -- 3) Mesto nebo zona mimo level -> deterministicky kandidat (vcetne volby alternativni zony)
    local idx = tonumber(s.altZoneIndex) or 1
    if idx < 1 or idx > #candidates then
        idx = 1
        s.altZoneIndex = 1
    end
    local chosen = candidates[idx] or candidates[1] or NS.Data.Zones[1]
    local contLabel = (NS.GetZoneContinent(chosen) == "kalimdor") and "Kalimdor" or "Eastern Kingdoms"
    return chosen, false, "Nejblizsi idealni zona (" .. contLabel .. ", Lvl " .. chosen.minLvl .. "-" .. chosen.maxLvl .. ").", false, candidates
end

function NS.CycleAlternativeZone()
    local s = NS.EnsureDB()
    local p = NS.livePlayer.loaded and NS.livePlayer or NS.GetDisplayPlayer()
    local curCont = NS.GetPlayerContinent(p.zone)
    local candidates = NS.GetCandidateZones(NS.ClampLevel(p.level), NS.NormalizeFaction(p.faction), curCont)
    if #candidates <= 1 then
        NS.Print("Pro tvuj aktualni level neni zadna dalsi alternativni zona.")
        return
    end
    s.pinnedZoneId = nil
    local nextIdx = (tonumber(s.altZoneIndex) or 1) + 1
    if nextIdx > #candidates then nextIdx = 1 end
    s.altZoneIndex = nextIdx
    local picked = candidates[nextIdx]
    local contName = (NS.GetZoneContinent(picked) == "kalimdor") and "Kalimdor" or "Eastern Kingdoms"
    NS.Print("Alternativni zona (" .. tostring(nextIdx) .. "/" .. tostring(#candidates) .. "): |cff34d399" .. picked.name .. " (" .. picked.minLvl .. "-" .. picked.maxLvl .. ", " .. contName .. ")|r")
    NS.RefreshAllUI()
end

function NS.TogglePinZone(zoneId)
    local s = NS.EnsureDB()
    if not zoneId then return end
    if s.pinnedZoneId == zoneId then
        s.pinnedZoneId = nil
        NS.Print("Cilova zona odepnuta - automaticky rezim.")
    else
        local z = NS.FindZoneById(zoneId)
        if z then
            s.pinnedZoneId = z.id
            NS.Print("Pripnuto jako cil: |cffe5c158" .. z.name .. " (" .. z.minLvl .. "-" .. z.maxLvl .. ")|r.")
        end
    end
    NS.RefreshAllUI()
end

function NS.GetActiveBuild(classId)
    local cid = classId or NS.GetDisplayPlayer().class
    local b = NS.Data.Builds[cid]
    if b then return b, true end
    return NS.Data.Builds["WARRIOR"], false
end

-- =========================================================================
-- ZIVE TALENTY, STATY A KONTROLA ITEMU V BATOHU / NA POSTAVE (WoW Forever 1.60.2)
-- =========================================================================
function NS.GetLiveTalentSummary()
    local tabs = {}
    local learnedTalents = {}
    local totalSpent = 0

    if GetNumTalentTabs and GetTalentTabInfo then
        local okN, numTabs = pcall(GetNumTalentTabs)
        if okN and type(numTabs) == "number" and numTabs > 0 then
            for t = 1, numTabs do
                local okT, tName, tIcon, pts = pcall(GetTalentTabInfo, t)
                -- Nektere verze API vraci (id, name, desc, icon, pts) -> zkontroluj typy bezpecne!
                local tabName, tabIcon, tabPts = nil, nil, 0
                if okT then
                    if type(tName) == "string" and type(pts) == "number" then
                        tabName, tabIcon, tabPts = tName, tIcon, pts
                    else
                        local _, _, n2, _, i2, p2 = pcall(GetTalentTabInfo, t)
                        tabName = type(n2) == "string" and n2 or ("Vetev " .. tostring(t))
                        tabIcon = i2
                        tabPts = tonumber(p2) or tonumber(pts) or 0
                    end
                end
                tabName = tabName or ("Vetev " .. tostring(t))
                tabPts = tonumber(tabPts) or 0
                totalSpent = totalSpent + tabPts
                table.insert(tabs, { name = tabName, icon = tabIcon, points = tabPts })

                if GetNumTalents and GetTalentInfo then
                    local okNT, nTal = pcall(GetNumTalents, t)
                    if okNT and type(nTal) == "number" then
                        for i = 1, nTal do
                            local okTI, name, _, _, _, curRank, maxRank = pcall(GetTalentInfo, t, i)
                            if okTI and type(name) == "string" and name ~= "" then
                                learnedTalents[string.lower(name)] = {
                                    name = name,
                                    rank = tonumber(curRank) or 0,
                                    maxRank = tonumber(maxRank) or 0,
                                    tab = tabName,
                                }
                            end
                        end
                    end
                end
            end
        end
    end

    local unspent = 0
    if UnitCharacterPoints then
        local okU, u = pcall(UnitCharacterPoints, "player")
        if okU and type(u) == "number" and u > 0 then unspent = u end
    end

    local splitParts = {}
    for _, tb in ipairs(tabs) do
        table.insert(splitParts, tostring(tb.points or 0))
    end
    local splitText = (#splitParts > 0) and NS.SafeConcat(splitParts, " / ") or "0 / 0 / 0"

    return {
        tabs = tabs,
        totalSpent = totalSpent,
        unspent = unspent,
        splitText = splitText,
        learnedTalents = learnedTalents,
    }
end

function NS.GetLivePlayerStats()
    local function SafeStat(idx)
        if not UnitStat then return 0 end
        local ok, _, eff = pcall(UnitStat, "player", idx)
        if ok and type(eff) == "number" then return math.floor(eff) end
        return 0
    end

    local hp = (UnitHealthMax and UnitHealthMax("player")) or 0
    local str = SafeStat(1)
    local agi = SafeStat(2)
    local sta = SafeStat(3)
    local intel = SafeStat(4)
    local spi = SafeStat(5)

    local armor = 0
    if UnitArmor then
        local okA, _, effA = pcall(UnitArmor, "player")
        if okA and type(effA) == "number" then armor = math.floor(effA) end
    end

    local ap = 0
    if UnitAttackPower then
        local okAP, base, pos, neg = pcall(UnitAttackPower, "player")
        if okAP then ap = math.floor((tonumber(base) or 0) + (tonumber(pos) or 0) + (tonumber(neg) or 0)) end
    end

    local crit = 0
    if GetCritChance then
        local okC, c = pcall(GetCritChance)
        if okC and type(c) == "number" then crit = c end
    end

    local sp = 0
    if GetSpellBonusDamage then
        local bestSp = 0
        for school = 2, 7 do
            local okS, val = pcall(GetSpellBonusDamage, school)
            if okS and type(val) == "number" and val > bestSp then bestSp = val end
        end
        sp = math.floor(bestSp)
    end

    local heal = 0
    if GetSpellBonusHealing then
        local okH, val = pcall(GetSpellBonusHealing)
        if okH and type(val) == "number" then heal = math.floor(val) end
    end

    local hit = 0
    if GetHitModifier then
        local okHit, val = pcall(GetHitModifier)
        if okHit and type(val) == "number" then hit = val end
    end

    return {
        hp = hp,
        armor = armor,
        str = str,
        agi = agi,
        sta = sta,
        intel = intel,
        spi = spi,
        ap = ap,
        crit = crit,
        sp = sp,
        heal = heal,
        hit = hit,
    }
end

-- O(1) cache vlastnenych itemu (nasazene + batohy) - prestavi se jen kdyz se zmeni gear/batohy!
local ownedItemCache = {}
local ownedNameCache = {}
local ownedCacheDirty = true

function NS.MarkOwnedItemsDirty()
    ownedCacheDirty = true
end

local function RebuildOwnedItemCache()
    ownedItemCache = {}
    ownedNameCache = {}
    ownedCacheDirty = false

    -- 1) Batohy 0..4
    local getSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local getItemId = (C_Container and C_Container.GetContainerItemID) or GetContainerItemID
    if getSlots and getItemId then
        for bag = 0, 4 do
            local okS, numSlots = pcall(getSlots, bag)
            if okS and type(numSlots) == "number" and numSlots > 0 then
                for slot = 1, numSlots do
                    local okI, bagItemId = pcall(getItemId, bag, slot)
                    if okI and bagItemId and bagItemId > 0 then
                        ownedItemCache[bagItemId] = "bag"
                    end
                end
            end
        end
    end

    -- 2) Nasazene sloty 1-19 (prepise "bag" na "equipped")
    local p = NS.livePlayer
    if p and type(p.gear) == "table" then
        for slot = 1, 19 do
            local eq = p.gear[slot]
            if eq then
                if eq.id and eq.id > 0 then
                    ownedItemCache[eq.id] = "equipped"
                end
                if eq.name and eq.name ~= "" then
                    ownedNameCache[string.lower(eq.name)] = "equipped"
                end
            end
        end
    end
end

-- Zjisti v O(1) case, zda ma hrac dany item nasazeny na sobe nebo v batohu
function NS.HasItemInBagsOrEquipped(itemId, itemName)
    if ownedCacheDirty then
        RebuildOwnedItemCache()
    end
    local id = tonumber(itemId)
    if id and id > 0 then
        local w = ownedItemCache[id]
        if w then return true, w end
    end
    if itemName and itemName ~= "" then
        local w2 = ownedNameCache[string.lower(itemName)]
        if w2 then return true, w2 end
    end
    return false, nil
end

function NS.IsItemEquipped(slotGuide, tier, playerObj)
    local p = playerObj or NS.GetDisplayPlayer()
    local equipped = p.gear and p.gear[slotGuide.slot]
    if not equipped then return false end
    local target = (tier == "bis") and slotGuide.bis or slotGuide.pre
    if not target then return false end
    if equipped.id and target.id and equipped.id == target.id then
        return true
    end
    if equipped.name and target.name then
        local eq = string.lower(equipped.name)
        local tg = string.lower(target.name)
        if eq == tg or string.find(eq, tg, 1, true) or string.find(tg, eq, 1, true) then
            return true
        end
    end
    return false
end

function NS.GetGearCheckKey(buildId, tier, slot)
    return tostring(buildId) .. ":" .. tostring(tier) .. ":" .. tostring(slot)
end

function NS.IsGearChecked(buildId, tier, slotGuide, playerObj)
    if NS.IsItemEquipped(slotGuide, tier, playerObj) then
        return true, true
    end
    NS.EnsureDB()
    local key = NS.GetGearCheckKey(buildId, tier, slotGuide.slot)
    return VoxCodexDB.checkedGear[key] == true, false
end

function NS.ToggleGearCheck(buildId, tier, slot)
    NS.EnsureDB()
    local key = NS.GetGearCheckKey(buildId, tier, slot)
    if VoxCodexDB.checkedGear[key] then
        VoxCodexDB.checkedGear[key] = nil
    else
        VoxCodexDB.checkedGear[key] = true
    end
end

function NS.GetProgressionAdvice(useLiveOnly)
    if useLiveOnly and not NS.livePlayer.loaded then
        NS.RefreshPlayerData(false, false)
    end
    local p = useLiveOnly and NS.livePlayer or NS.GetDisplayPlayer()
    local lvl = NS.ClampLevel(p.level)
    local faction = NS.NormalizeFaction(p.faction)

    local milestone = NS.Data.Milestones[1]
    for _, m in ipairs(NS.Data.Milestones) do
        if lvl >= m.minLvl and lvl <= m.maxLvl then
            milestone = m
            break
        end
        milestone = m
    end

    local curZone = NS.FindZoneByName(p.zone)
    local recZone, stayInCurrent, recReason, isPinned, candidates = NS.SelectRecommendedZone(lvl, faction, curZone, milestone, p.zone)
    local curCity = NS.GetCapitalCityInfo(p.zone)

    local curStatus, curColor, curLabel = "unknown", "dfd0b4", ""
    local warning = nil

    if curZone then
        curStatus, curColor, curLabel = NS.GetZoneDifficulty(curZone, lvl)
        if not NS.IsZoneAllowedForFaction(curZone, faction) then
            warning = "Zona '" .. p.zone .. "' je primarne pro opacnou frakci. Pro " .. faction .. " (Lvl " .. lvl .. ") doporucujeme: " .. recZone.name .. "."
        elseif curStatus == "too_easy" then
            warning = "Aktualni zona '" .. p.zone .. "' (" .. curZone.minLvl .. "-" .. curZone.maxLvl .. ") je pro Lvl " .. lvl .. " uz moc lehka. Presun se do " .. recZone.name .. "."
        elseif curStatus == "too_hard" then
            warning = "Pozor! Zona '" .. p.zone .. "' (" .. curZone.minLvl .. "-" .. curZone.maxLvl .. ") je pro Lvl " .. lvl .. " moc tezka. Vrat se do " .. recZone.name .. "."
        end
    end

    local build, isExactBuild = NS.GetActiveBuild(p.class)
    local topUpgrade = nil
    local topScore = -1
    local doneCount = 0
    local totalCount = 0

    if build and build.gear then
        for _, g in ipairs(build.gear) do
            totalCount = totalCount + 1
            local hasBis = NS.IsGearChecked(build.id, "bis", g, p)
            local hasPre = hasBis or NS.IsGearChecked(build.id, "pre", g, p)
            if hasPre then
                doneCount = doneCount + 1
                if not hasBis then
                    local score = g.prio
                    if score > topScore then
                        topScore = score
                        topUpgrade = {
                            slotGuide = g,
                            tier = "bis",
                            item = g.bis,
                            equipped = p.gear and p.gear[g.slot] or nil,
                            reason = "Pre-Raid zaklad uz mas - dalsi velky skok pro " .. g.slotCs .. " je Raid BiS.",
                        }
                    end
                end
            else
                local eq = p.gear and p.gear[g.slot] or nil
                local bonus = eq and 0 or 2
                local score = g.prio * 10 + bonus
                if score > topScore then
                    topScore = score
                    topUpgrade = {
                        slotGuide = g,
                        tier = "pre",
                        item = g.pre,
                        equipped = eq,
                        reason = eq
                            and ("Nyni nosis '" .. eq.name .. "' - vymena za tento kus da nejvyssi narust sily.")
                            or ("Slot " .. g.slotCs .. " zatim neni splneny - doporuceny prvni cil pro rychly narust sily."),
                    }
                end
            end
        end
    end

    -- Pro hrace pod levelem 50 ukaz misto lvl 60 raidu cilovy LEVELING UPGRADE pro JEHO classu a level!
    if lvl < 50 and build and type(build.levelingUpgrades) == "table" then
        for _, lu in ipairs(build.levelingUpgrades) do
            if lvl >= lu.minLvl and lvl <= lu.maxLvl then
                topUpgrade = {
                    slotGuide = { slot = 16, slotCs = lu.slotCs or "Zbran" },
                    tier = "leveling",
                    item = { id = lu.id, name = lu.name, src = lu.src },
                    equipped = nil,
                    reason = lu.reason,
                }
                break
            end
        end
    end

    -- Dungeony: kombinuj dungeony doporucene zony + milniku bez duplicit
    local recDungeons = {}
    if recZone and recZone.dungeons then
        for _, d in ipairs(recZone.dungeons) do
            table.insert(recDungeons, d)
        end
    end
    if milestone and milestone.dungeons then
        for _, d in ipairs(milestone.dungeons) do
            local dup = false
            for _, ex in ipairs(recDungeons) do
                if ex == d then dup = true break end
            end
            if not dup then
                table.insert(recDungeons, d)
            end
        end
    end

    return {
        player = p,
        milestone = milestone,
        recZone = recZone,
        stayInCurrent = stayInCurrent,
        isPinned = isPinned,
        candidates = candidates,
        curCity = curCity,
        recReason = recReason,
        recDungeons = recDungeons,
        curZone = curZone,
        curStatus = curStatus,
        curColor = curColor,
        curLabel = curLabel,
        warning = warning,
        build = build,
        isExactBuild = isExactBuild,
        topUpgrade = topUpgrade,
        doneCount = doneCount,
        totalCount = totalCount,
    }
end

function NS.RefreshAllUI()
    if NS.UpdateHUD then NS.UpdateHUD() end
    if NS.RefreshMainWindow and NS.IsMainWindowShown and NS.IsMainWindowShown() then
        NS.RefreshMainWindow()
    end
    if NS.UpdateWorldMapPins and WorldMapFrame and WorldMapFrame:IsShown() then
        NS.UpdateWorldMapPins()
    end
    if NS.RefreshProfessionSidebar then
        if (TradeSkillFrame and TradeSkillFrame:IsShown())
            or (CraftFrame and CraftFrame:IsShown())
            or (ProfessionsFrame and ProfessionsFrame:IsShown())
        then
            NS.RefreshProfessionSidebar()
        end
    end
end

-- Jednorazovy zpozdeny refresh (0.5s) pro pripady, kdy WoW po loginu/level-upu donacita zonu/level
local delayFrame = CreateFrame("Frame", "VoxCodexDelayFrame")
local delayElapsed = 0
local delayActive = false

local function ScheduleDelayedRefresh(seconds)
    if C_Timer and C_Timer.After then
        C_Timer.After(seconds or 0.5, function()
            NS.RefreshPlayerData(true, false)
            NS.RefreshAllUI()
        end)
        return
    end
    delayElapsed = 0
    delayActive = true
    delayFrame:SetScript("OnUpdate", function(self, dt)
        local delta = dt or arg1 or 0.05
        delayElapsed = delayElapsed + delta
        if delayElapsed >= (seconds or 0.5) then
            delayActive = false
            self:SetScript("OnUpdate", nil)
            NS.RefreshPlayerData(true, false)
            NS.RefreshAllUI()
        end
    end)
end

-- =========================================================================
-- EVENT DISPATCHER (0% CPU v boji a necinnosti - zadny QUEST_LOG / UNIT_INVENTORY spam!)
-- =========================================================================
local eventFrame = CreateFrame("Frame", "VoxCodexEventFrame")
local announced = false
local lastBagRefresh = 0

NS.SafeRegisterEvent(eventFrame, "ADDON_LOADED")
NS.SafeRegisterEvent(eventFrame, "PLAYER_LOGIN")
NS.SafeRegisterEvent(eventFrame, "PLAYER_ENTERING_WORLD")
NS.SafeRegisterEvent(eventFrame, "PLAYER_LEVEL_UP")
NS.SafeRegisterEvent(eventFrame, "PLAYER_XP_UPDATE")
NS.SafeRegisterEvent(eventFrame, "ZONE_CHANGED_NEW_AREA")
NS.SafeRegisterEvent(eventFrame, "PLAYER_EQUIPMENT_CHANGED")
NS.SafeRegisterEvent(eventFrame, "CHARACTER_POINTS_CHANGED")
NS.SafeRegisterEvent(eventFrame, "PLAYER_TALENT_UPDATE")
NS.SafeRegisterEvent(eventFrame, "BAG_UPDATE_DELAYED")
NS.SafeRegisterEvent(eventFrame, "PLAYER_LOGOUT")

eventFrame:SetScript("OnEvent", function(self, evt, argA)
    local e = evt or event
    local a1 = argA or arg1

    if e == "ADDON_LOADED" then
        if a1 == NS.ADDON_NAME then
            NS.EnsureDB()
            NS.RefreshPlayerData(false, false)
            NS.MarkOwnedItemsDirty()
            SafeCallInit("PriceService", NS.InitPriceService)
            SafeCallInit("HUD", NS.InitHUD)
            SafeCallInit("MainWindow", NS.InitMainWindow)
            SafeCallInit("MinimapButton", NS.InitMinimapButton)
            SafeCallInit("SmartAdvisor", NS.InitSmartAdvisor)
            SafeCallInit("WorldMapHook", NS.InitWorldMapHook)
            SafeCallInit("AuctionScanner", NS.InitAuctionScanner)
            SafeCallInit("Professions", NS.InitProfessionsAdvisor)
        end
        return
    end

    if e == "PLAYER_XP_UPDATE" then
        if NS.UpdateHUDXP then pcall(NS.UpdateHUDXP) end
        return
    end

    -- Zmena batohu: jen oznac cache jako dirty a prekresli POUZE pokud je otevrene hlavni okno!
    if e == "BAG_UPDATE_DELAYED" then
        NS.MarkOwnedItemsDirty()
        if NS.IsMainWindowShown and NS.IsMainWindowShown() then
            local now = (GetTime and GetTime()) or 0
            if now - lastBagRefresh >= 0.4 then
                lastBagRefresh = now
                if NS.RefreshMainWindow then pcall(NS.RefreshMainWindow) end
            end
        end
        return
    end

    -- Zmena talentu: prekresli POUZE pokud je otevrene hlavni okno!
    if e == "CHARACTER_POINTS_CHANGED" or e == "PLAYER_TALENT_UPDATE" then
        if NS.IsMainWindowShown and NS.IsMainWindowShown() then
            if NS.RefreshMainWindow then pcall(NS.RefreshMainWindow) end
        end
        return
    end

    -- Zmena nasazeneho gearu: obnov gear + cache, prekresli jen pokud je otevrene hlavni okno
    if e == "PLAYER_EQUIPMENT_CHANGED" then
        NS.RefreshPlayerData(false, false)
        NS.MarkOwnedItemsDirty()
        if NS.IsMainWindowShown and NS.IsMainWindowShown() then
            if NS.RefreshMainWindow then pcall(NS.RefreshMainWindow) end
        end
        return
    end

    if e == "PLAYER_LOGOUT" then
        NS.RefreshPlayerData(true, false)
        return
    end

    -- Pri PLAYER_LEVEL_UP obsahuje a1 NOVY level (UnitLevel jeste muze vracet stary!)
    local overrideLevel = nil
    if e == "PLAYER_LEVEL_UP" and tonumber(a1) then
        overrideLevel = tonumber(a1)
    end

    NS.RefreshPlayerData(true, false, overrideLevel)
    NS.MarkOwnedItemsDirty()
    NS.RefreshAllUI()

    if e == "PLAYER_LEVEL_UP" and NS.OnAdvisorLevelUp then
        NS.OnAdvisorLevelUp(overrideLevel or NS.livePlayer.level)
    elseif e == "ZONE_CHANGED_NEW_AREA" and NS.OnAdvisorZoneChanged then
        NS.OnAdvisorZoneChanged()
    end

    if e == "PLAYER_LOGIN" or e == "PLAYER_ENTERING_WORLD" or e == "PLAYER_LEVEL_UP" or e == "ZONE_CHANGED_NEW_AREA" then
        ScheduleDelayedRefresh(0.5)
    end

    if e == "PLAYER_ENTERING_WORLD" and not announced then
        announced = true
        NS.Print("VoxCodex v" .. NS.VERSION .. " aktivni! Prikazy: |cffffffff/vcx|r (hlavni okno), |cffffffff/vcx hud|r, |cffffffff/vcx prof|r, |cffffffff/vcx map|r.")
    end
end)

-- =========================================================================
-- DIAGNOSTIKA (/vc debug nebo /vcx debug)
-- =========================================================================
function NS.PrintDebugDiagnostics()
    NS.RefreshPlayerData(true, false)
    NS.RefreshAllUI()

    local rawName = (UnitName and UnitName("player")) or "nil"
    local rawLvl = (UnitLevel and UnitLevel("player")) or "nil"
    local _, rawClass = UnitClass and UnitClass("player")
    local rawFacEng, rawFacLoc = UnitFactionGroup and UnitFactionGroup("player")
    local rawRealZone = (GetRealZoneText and GetRealZoneText()) or ""
    local rawZone = (GetZoneText and GetZoneText()) or ""
    local rawSubZone = (GetSubZoneText and GetSubZoneText()) or ""

    local adv = NS.GetProgressionAdvice(false)
    local curInfo = adv.curZone
        and (adv.curZone.name .. " (" .. adv.curZone.minLvl .. "-" .. adv.curZone.maxLvl .. ", " .. (adv.curZone.factionGroup or "Both") .. ", " .. adv.curLabel .. ")")
        or "Nerozpoznana / Mesto"

    NS.Print("=== DIAGNOSTIKA (/vc debug) ===")
    NS.Print("Ziva WoW API: Jmeno=" .. tostring(rawName) .. " | Lvl=" .. tostring(rawLvl) .. " | Class=" .. tostring(rawClass) .. " | Frakce=" .. tostring(rawFacEng) .. " (" .. tostring(rawFacLoc) .. ")")
    NS.Print("Ziva zona: RealZone='" .. tostring(rawRealZone) .. "' | Zone='" .. tostring(rawZone) .. "' | SubZone='" .. tostring(rawSubZone) .. "'")
    NS.Print("Aktivni stav: Preview=" .. (NS.preview.enabled and "|cffffcc44ZAPNUTY|r" or "|cff34d399VYPNUTY (Ziva data)|r") .. " | Pouzity Lvl=" .. tostring(adv.player.level) .. " | Frakce=" .. tostring(adv.player.faction))
    NS.Print("Rozpoznana aktualni zona: " .. curInfo)
    NS.Print("Doporuceni 'Kam ted': |cff34d399" .. adv.recZone.name .. " (" .. adv.recZone.minLvl .. "-" .. adv.recZone.maxLvl .. ", " .. (adv.recZone.factionGroup or "Both") .. ")|r | Zustat zde=" .. tostring(adv.stayInCurrent))
    NS.Print("Duvod vyberu: " .. tostring(adv.recReason))
    NS.Print("Top dungeon: " .. tostring((adv.recDungeons and adv.recDungeons[1]) or "zadny"))
end

-- =========================================================================
-- SLASH PRIKAZY (/vcx, /vc, /voxcodex)
-- =========================================================================
SLASH_VOXCODEX1 = "/vcx"
SLASH_VOXCODEX2 = "/vc"
SLASH_VOXCODEX3 = "/voxcodex"

SlashCmdList["VOXCODEX"] = function(msg)
    local cmd = string.lower(string.gsub(msg or "", "^%s*(.-)%s*$", "%1"))
    local s = NS.EnsureDB()

    if cmd == "" then
        if NS.ToggleMainWindow then NS.ToggleMainWindow() end
    elseif cmd == "debug" then
        NS.PrintDebugDiagnostics()
    elseif cmd == "profdebug" then
        if NS.PrintProfessionsDebug then NS.PrintProfessionsDebug() end
    elseif cmd == "map" then
        if NS.OpenWorldMapContinent then NS.OpenWorldMapContinent(nil) end
    elseif cmd == "wiki" then
        if NS.OpenMainTab then NS.OpenMainTab("wiki") end
    elseif cmd == "prof" or cmd == "professions" then
        if NS.OpenProfessionsTab then NS.OpenProfessionsTab(nil) end
    elseif cmd == "ah" or cmd == "scan" then
        if NS.StartAHScan then NS.StartAHScan("mine") end
    elseif cmd == "advisor" then
        s.advisorEnabled = not s.advisorEnabled
        NS.Print("Smart Advisor je nyni: " .. (s.advisorEnabled and "|cff34d399ZAPNUTY|r" or "|cffef4444VYPNUTY|r"))
    elseif cmd == "hud" then
        if NS.ToggleHUD then NS.ToggleHUD() end
    elseif cmd == "lock" then
        s.locked = true
        if NS.UpdateHUD then NS.UpdateHUD() end
        NS.Print("Mini-HUD zamcen.")
    elseif cmd == "unlock" then
        s.locked = false
        if NS.UpdateHUD then NS.UpdateHUD() end
        NS.Print("Mini-HUD odemcen - muzes ho pretahnout levym tlacitkem mysi.")
    elseif cmd == "reset" then
        s.hudPoint = "CENTER"
        s.hudRelPoint = "CENTER"
        s.hudX = 0
        s.hudY = 0
        s.hudVisible = true
        if NS.ApplyHUDPosition then NS.ApplyHUDPosition() end
        if NS.ResetMainWindowPosition then NS.ResetMainWindowPosition() end
        NS.Print("Pozice Mini-HUDu i hlavniho okna resetovana doprostred obrazovky.")
    elseif cmd == "export" then
        NS.RefreshPlayerData(true, true)
        NS.RefreshAllUI()
    elseif cmd == "save" or cmd == "reload" then
        NS.RefreshPlayerData(true, true)
        if ReloadUI then ReloadUI() end
    else
        NS.Print("Prikazy: |cffffffff/vcx|r | |cffffffff/vcx hud|r | |cffffffff/vcx map|r | |cffffffff/vcx prof|r | |cffffffff/vcx scan|r | |cffffffff/vcx lock|r | |cffffffff/vcx unlock|r | |cffffffff/vcx reset|r")
    end
end
