-- VoxCodex - Map.lua (StudioVoxario)
-- Cisty nativni vzhled herni mapy (ve stylu Leatrix Maps):
--   - Zadny tmavy box v rohu mapy, zadne plovouci stitky pres kontinent
--   - Level zony + dungeony (nebo "Hlavni mesto") primo pod nativnim nazvem zony pri najeti mysi
--     ve stejnem hernim fontu s cernym obrysem (bez pozadi a ramecku)
--   - Cisty bocni panel filtru pripnuty napravo od WorldMapFrame (VoxCodexMapSidebar)
-- 100% nativni WoW API (Classic 1.12 / 1.13+ / WoW Forever 1.60.2), ciste ASCII

local NS = VoxCodexNS

local wmHooked = false
local wmSidebar = nil
local wmCollapseTab = nil

-- Reference na nativni FontStringy popisku zony + vlastni cisty FontString s obrysem (bez pozadi)
local nativeNameFS = nil
local nativeDescFS = nil
local fcSubLabel = nil
local nativeLabelsHooked = false
local inHookGuard = false
local labelFinderFrame = nil

-- =========================================================================
-- KOMPLETNI DATABAZE HLAVNICH MEST & INDIVIDUALNICH ZON (Classic + Forever)
-- =========================================================================
local CAPITAL_CITIES = {
    ["orgrimmar"]         = { name = "Orgrimmar",      faction = "Horda" },
    ["thunder bluff"]     = { name = "Thunder Bluff",  faction = "Horda" },
    ["undercity"]         = { name = "Undercity",      faction = "Horda" },
    ["the undercity"]     = { name = "Undercity",      faction = "Horda" },
    ["stormwind city"]    = { name = "Stormwind City", faction = "Aliance" },
    ["stormwind"]         = { name = "Stormwind City", faction = "Aliance" },
    ["ironforge"]         = { name = "Ironforge",      faction = "Aliance" },
    ["city of ironforge"] = { name = "Ironforge",      faction = "Aliance" },
    ["darnassus"]         = { name = "Darnassus",      faction = "Aliance" },
}

local ZONE_HOVER_DB = {
    -- WoW Forever specialni & rozsirene zony
    ["zephras isle"]         = { minLvl = 1,  maxLvl = 12, factionGroup = "Both",     isForever = true,  dungeons = nil },
    ["wetlands"]             = { minLvl = 20, maxLvl = 30, factionGroup = "Alliance", isForever = true,  dungeons = "Excavation Site (24-29)" },
    ["desolace"]             = { minLvl = 30, maxLvl = 40, factionGroup = "Both",     isForever = true,  dungeons = "Maraudon (46-52)" },
    ["riverglades"]          = { minLvl = 36, maxLvl = 44, factionGroup = "Both",     isForever = true,  dungeons = "Krol'dok Stronghold (40-45)" },
    ["the riverglades"]      = { minLvl = 36, maxLvl = 44, factionGroup = "Both",     isForever = true,  dungeons = "Krol'dok Stronghold (40-45)" },
    ["shen'dralas"]          = { minLvl = 40, maxLvl = 45, factionGroup = "Both",     isForever = true,  dungeons = "Elity 40-45 (questy od 35)" },
    ["shendralas"]           = { minLvl = 40, maxLvl = 45, factionGroup = "Both",     isForever = true,  dungeons = "Elity 40-45 (questy od 35)" },
    ["barrow deeps"]         = { minLvl = 45, maxLvl = 56, factionGroup = "Both",     isForever = true,  dungeons = "Barrow Deeps (48-56)" },
    ["mount hyjal"]          = { minLvl = 54, maxLvl = 60, factionGroup = "Both",     isForever = true,  dungeons = "Hyjal Raidy (60)" },
    ["hyjal"]                = { minLvl = 54, maxLvl = 60, factionGroup = "Both",     isForever = true,  dungeons = "Hyjal Raidy (60)" },

    -- Eastern Kingdoms (Classic)
    ["elwynn forest"]        = { minLvl = 1,  maxLvl = 10, factionGroup = "Alliance", dungeons = "The Stockade (22-28)" },
    ["dun morogh"]           = { minLvl = 1,  maxLvl = 10, factionGroup = "Alliance", dungeons = "Gnomeregan (26-34)" },
    ["tirisfal glades"]      = { minLvl = 1,  maxLvl = 10, factionGroup = "Horde",    dungeons = "Scarlet Monastery (30-42)" },
    ["westfall"]             = { minLvl = 10, maxLvl = 20, factionGroup = "Alliance", dungeons = "The Deadmines (17-23)" },
    ["loch modan"]           = { minLvl = 10, maxLvl = 20, factionGroup = "Alliance", dungeons = nil },
    ["silverpine forest"]    = { minLvl = 10, maxLvl = 20, factionGroup = "Horde",    dungeons = "Shadowfang Keep (22-28)" },
    ["redridge mountains"]   = { minLvl = 15, maxLvl = 25, factionGroup = "Alliance", dungeons = nil },
    ["duskwood"]             = { minLvl = 18, maxLvl = 30, factionGroup = "Alliance", dungeons = nil },
    ["hillsbrad foothills"]  = { minLvl = 20, maxLvl = 30, factionGroup = "Horde",    dungeons = nil },
    ["alterac mountains"]    = { minLvl = 30, maxLvl = 40, factionGroup = "Both",     dungeons = nil },
    ["arathi highlands"]     = { minLvl = 30, maxLvl = 40, factionGroup = "Both",     dungeons = nil },
    ["stranglethorn vale"]   = { minLvl = 30, maxLvl = 45, factionGroup = "Both",     dungeons = "Zul'Gurub (Raid 60)" },
    ["badlands"]             = { minLvl = 35, maxLvl = 45, factionGroup = "Both",     dungeons = "Uldaman (40-46)" },
    ["swamp of sorrows"]     = { minLvl = 35, maxLvl = 45, factionGroup = "Both",     dungeons = "Sunken Temple (50-56)" },
    ["the hinterlands"]      = { minLvl = 40, maxLvl = 50, factionGroup = "Both",     dungeons = nil },
    ["hinterlands"]          = { minLvl = 40, maxLvl = 50, factionGroup = "Both",     dungeons = nil },
    ["searing gorge"]        = { minLvl = 43, maxLvl = 50, factionGroup = "Both",     dungeons = "BRD (52-60) | LBRS/UBRS (55-60)" },
    ["blasted lands"]        = { minLvl = 45, maxLvl = 55, factionGroup = "Both",     dungeons = nil },
    ["burning steppes"]      = { minLvl = 50, maxLvl = 58, factionGroup = "Both",     dungeons = "BRD / UBRS / MC / BWL" },
    ["western plaguelands"]  = { minLvl = 51, maxLvl = 58, factionGroup = "Both",     dungeons = "Scholomance (58-60)" },
    ["eastern plaguelands"]  = { minLvl = 53, maxLvl = 60, factionGroup = "Both",     dungeons = "Stratholme (58-60) | Naxxramas" },
    ["deadwind pass"]        = { minLvl = 55, maxLvl = 60, factionGroup = "Both",     dungeons = nil },

    -- Kalimdor (Classic)
    ["durotar"]              = { minLvl = 1,  maxLvl = 10, factionGroup = "Horde",    dungeons = "Ragefire Chasm (13-18)" },
    ["mulgore"]              = { minLvl = 1,  maxLvl = 10, factionGroup = "Horde",    dungeons = nil },
    ["teldrassil"]           = { minLvl = 1,  maxLvl = 10, factionGroup = "Alliance", dungeons = nil },
    ["darkshore"]            = { minLvl = 10, maxLvl = 20, factionGroup = "Alliance", dungeons = "Blackfathom Deeps (20-26)" },
    ["the barrens"]          = { minLvl = 10, maxLvl = 25, factionGroup = "Horde",    dungeons = "Wailing Caverns (17-24) | RFK (28-34) | RFD (36-42)" },
    ["barrens"]              = { minLvl = 10, maxLvl = 25, factionGroup = "Horde",    dungeons = "Wailing Caverns (17-24) | RFK (28-34) | RFD (36-42)" },
    ["stonetalon mountains"] = { minLvl = 15, maxLvl = 27, factionGroup = "Both",     dungeons = nil },
    ["ashenvale"]            = { minLvl = 18, maxLvl = 30, factionGroup = "Both",     dungeons = "Blackfathom Deeps (20-26)" },
    ["thousand needles"]     = { minLvl = 25, maxLvl = 35, factionGroup = "Both",     dungeons = nil },
    ["dustwallow marsh"]     = { minLvl = 35, maxLvl = 45, factionGroup = "Both",     dungeons = "Onyxia's Lair (Raid 60)" },
    ["feralas"]              = { minLvl = 40, maxLvl = 50, factionGroup = "Both",     dungeons = "Dire Maul (56-60)" },
    ["tanaris"]              = { minLvl = 40, maxLvl = 50, factionGroup = "Both",     dungeons = "Zul'Farrak (44-50)" },
    ["azshara"]              = { minLvl = 45, maxLvl = 55, factionGroup = "Both",     dungeons = nil },
    ["felwood"]              = { minLvl = 48, maxLvl = 55, factionGroup = "Both",     dungeons = nil },
    ["un'goro crater"]       = { minLvl = 48, maxLvl = 55, factionGroup = "Both",     dungeons = nil },
    ["moonglade"]            = { minLvl = 1,  maxLvl = 60, factionGroup = "Both",     dungeons = nil },
    ["winterspring"]         = { minLvl = 53, maxLvl = 60, factionGroup = "Both",     dungeons = nil },
    ["silithus"]             = { minLvl = 55, maxLvl = 60, factionGroup = "Both",     dungeons = "AQ20 / AQ40 (Raid 60)" },
}

-- =========================================================================
-- KLASIFIKACE ZONY DLE LEVELU A FRAKCE HRACE
-- =========================================================================
function NS.GetMapPinState(zone, level, faction)
    if not zone then
        return "gray", { 0.55, 0.51, 0.44 }, "9c9280", "Neznama", false, false
    end
    local lvl = NS.ClampLevel(level)
    local allowed = NS.IsZoneAllowedForFaction(zone, faction)

    if not allowed then
        return "red", { 0.90, 0.25, 0.25 }, "ef4444", "Nepratelske uzemi", true, false
    end
    if lvl >= zone.minLvl and lvl <= zone.maxLvl then
        return "green", { 0.20, 0.83, 0.60 }, "34d399", "Idealni", false, false
    end
    if lvl < zone.minLvl and lvl >= (zone.minLvl - 4) then
        return "yellow", { 0.96, 0.75, 0.16 }, "fbbf24", "Dalsi cil", false, false
    end
    if lvl < zone.minLvl - 4 then
        return "red", { 0.90, 0.25, 0.25 }, "ef4444", "Moc vysoky lvl", false, true
    end
    return "gray", { 0.55, 0.51, 0.44 }, "9c9280", "Nizky lvl", false, false
end

local function CleanZoneName(raw)
    if not raw or raw == "" then return "" end
    local s = tostring(raw)
    s = string.gsub(s, "|c%x%x%x%x%x%x%x%x", "")
    s = string.gsub(s, "|r", "")
    s = string.gsub(s, "%s*%([^%)]*%d+[^%)]*%)%s*$", "")
    s = string.gsub(s, "^%s*(.-)%s*$", "%1")
    return s
end

local function LookupZoneOrCity(zoneName)
    local clean = CleanZoneName(zoneName)
    if clean == "" then return nil, nil end
    local key = string.lower(clean)

    local city = CAPITAL_CITIES[key]
    if city then
        return nil, city
    end

    local z = ZONE_HOVER_DB[key]
    if z then
        return {
            name = clean,
            minLvl = z.minLvl,
            maxLvl = z.maxLvl,
            factionGroup = z.factionGroup or "Both",
            isForever = z.isForever == true,
            dungeons = z.dungeons,
        }, nil
    end

    local found = NS.FindZoneByName(clean)
    if found then
        local dStr = nil
        if type(found.dungeons) == "table" and found.dungeons[1] then
            local low = string.lower(tostring(found.dungeons[1]))
            if not string.find(low, "startovni lokace", 1, true) then
                dStr = NS.SafeConcat(found.dungeons, " | ")
            end
        end
        return {
            name = clean,
            minLvl = found.minLvl,
            maxLvl = found.maxLvl,
            factionGroup = found.factionGroup or "Both",
            isForever = found.isForever == true,
            dungeons = dStr,
        }, nil
    end

    return nil, nil
end

-- =========================================================================
-- 1. NATIVNI POPISKY POD NAZVEM ZONY (LEATRIX MAPS STYL - ZADNE BOXY)
-- Podporuje WorldMapFrameAreaLabel/Description i moderni AreaLabelDataProvider
-- =========================================================================
local function DiscoverNativeAreaLabels()
    if nativeNameFS and nativeNameFS.GetText then
        return nativeNameFS, nativeDescFS
    end

    -- A) Klasicke globalni FontStringy (1.12 / WotLK / Classic)
    if WorldMapFrameAreaLabel and WorldMapFrameAreaLabel.GetText then
        nativeNameFS = WorldMapFrameAreaLabel
        nativeDescFS = WorldMapFrameAreaDescription
        return nativeNameFS, nativeDescFS
    end

    -- B) Moderni Classic Era / 1.13+ / 1.60.2 MapCanvas: AreaLabelDataProviderMixin
    if WorldMapFrame and type(WorldMapFrame.dataProviders) == "table" then
        for dp in pairs(WorldMapFrame.dataProviders) do
            if type(dp) == "table" and dp.Label and dp.Label.Name and dp.Label.Name.GetText then
                nativeNameFS = dp.Label.Name
                nativeDescFS = dp.Label.Description
                return nativeNameFS, nativeDescFS
            end
        end
    end

    -- C) Zalozni prohledani potomku WorldMapFrame / ScrollContainer
    local containers = {
        WorldMapFrame,
        WorldMapFrame and WorldMapFrame.ScrollContainer,
        WorldMapFrame and WorldMapFrame.ScrollContainer and WorldMapFrame.ScrollContainer.Child,
    }
    for _, parent in ipairs(containers) do
        if parent and parent.GetChildren then
            local children = { parent:GetChildren() }
            for _, child in ipairs(children) do
                if child and child.Name and child.Name.GetText then
                    nativeNameFS = child.Name
                    nativeDescFS = (child.Description and child.Description.GetText) and child.Description or nil
                    return nativeNameFS, nativeDescFS
                end
            end
        end
    end

    return nil, nil
end

local function EnsureSubLabel()
    if fcSubLabel then return fcSubLabel end
    if not nativeNameFS then return nil end

    -- Rodic je primo nativni AreaLabel frame -> pri skryti/fadu nativniho popisku zmizi automaticky i nas text
    local parent = (nativeNameFS.GetParent and nativeNameFS:GetParent()) or WorldMapFrame
    local fs = parent:CreateFontString("VoxCodexAreaSubLabel", "OVERLAY", "GameFontNormalLarge")
    fs:SetJustifyH("CENTER")

    local fontPath, fontSize = nativeNameFS:GetFont()
    if fontPath then
        local subSize = math.max(13, math.floor((fontSize or 22) * 0.68))
        fs:SetFont(fontPath, subSize, "OUTLINE")
    end
    fs:SetShadowColor(0, 0, 0, 1)
    fs:SetShadowOffset(1, -1)
    fs:Hide()
    fcSubLabel = fs
    return fs
end

-- Sestavi cisty text pod nativni nazev zony: "(10-25)" + volitelne dungeony, nebo "Hlavni mesto"
local function BuildUnderLabelText(rawZoneName)
    local s = NS.EnsureDB()
    if not s.worldMapPins then return nil end

    local baseName = CleanZoneName(rawZoneName)
    if baseName == "" then return nil end

    local zoneInfo, cityInfo = LookupZoneOrCity(baseName)
    if not zoneInfo and not cityInfo then
        return nil
    end

    -- Hlavni mesto -> cisty zlaty text bez levelu
    if cityInfo then
        return "|cffe5c158Hlavni mesto (" .. cityInfo.faction .. ")|r"
    end

    -- Levelovaci zona -> barevny level + volitelne dungeony na dalsim radku
    local p = NS.GetDisplayPlayer()
    local _, _, hexCol, _, isEnemy, isTooHigh = NS.GetMapPinState(zoneInfo, p.level, p.faction)

    if s.wmHideEnemyFaction and isEnemy then return nil end
    if s.worldMapHideRed and isTooHigh then return nil end

    local lines = {}
    if s.wmShowZoneLevels then
        local foreverTag = zoneInfo.isForever and "  |cffe5c158[WoW Forever]|r" or ""
        table.insert(lines, "|cff" .. hexCol .. "(" .. zoneInfo.minLvl .. "-" .. zoneInfo.maxLvl .. ")|r" .. foreverTag)
    end
    if s.wmShowDungeons and zoneInfo.dungeons and zoneInfo.dungeons ~= "" then
        table.insert(lines, "|cffe5c158" .. zoneInfo.dungeons .. "|r")
    end

    if #lines == 0 then return nil end
    return NS.SafeConcat(lines, "\n")
end

-- Zobrazi cisty text s obrysem primo pod nativnim nazvem zony (bez zasahu do Blizzard SetText -> nulove smycky a prepsani)
local function ApplySubLabelNow()
    if inHookGuard then return end
    inHookGuard = true

    local nameFS, descFS = DiscoverNativeAreaLabels()
    if not nameFS then
        inHookGuard = false
        return
    end

    local sub = EnsureSubLabel()
    if not sub then
        inHookGuard = false
        return
    end

    if (not WorldMapFrame) or (not WorldMapFrame:IsShown()) or (nameFS.IsShown and not nameFS:IsShown()) then
        sub:SetText("")
        sub:Hide()
        inHookGuard = false
        return
    end

    local rawName = nameFS:GetText()
    local subText = BuildUnderLabelText(rawName)

    if subText then
        -- Pokud Blizzard sam zobrazuje popis (napr. "Contested Territory"), dej nas text ciste pod nej, jinak primo pod nazev
        local anchorTo = nameFS
        if descFS and descFS.IsShown and descFS:IsShown() then
            local dTxt = descFS:GetText()
            if dTxt and dTxt ~= "" then
                anchorTo = descFS
            end
        end
        sub:ClearAllPoints()
        sub:SetPoint("TOP", anchorTo, "BOTTOM", 0, -2)
        sub:SetText(subText)
        sub:Show()
    else
        sub:SetText("")
        sub:Hide()
    end

    inHookGuard = false
end

local function AttachNativeLabelHooks()
    if nativeLabelsHooked then return true end
    local nameFS, descFS = DiscoverNativeAreaLabels()
    if not nameFS then return false end

    nativeLabelsHooked = true
    EnsureSubLabel()

    if hooksecurefunc then
        local function OnNativeChange()
            if inHookGuard then return end
            pcall(ApplySubLabelNow)
        end

        pcall(hooksecurefunc, nameFS, "SetText", OnNativeChange)
        if nameFS.SetFormattedText then
            pcall(hooksecurefunc, nameFS, "SetFormattedText", OnNativeChange)
        end
        if nameFS.Hide then
            pcall(hooksecurefunc, nameFS, "Hide", OnNativeChange)
        end
        if nameFS.SetShown then
            pcall(hooksecurefunc, nameFS, "SetShown", OnNativeChange)
        end
        if descFS and descFS.SetText then
            pcall(hooksecurefunc, descFS, "SetText", OnNativeChange)
        end
    else
        -- Zaloha pro stare 1.12 klienty bez hooksecurefunc
        local watcher = CreateFrame("Frame", "VoxCodexWMFallbackWatcher", WorldMapFrame)
        watcher:SetScript("OnUpdate", function()
            pcall(ApplySubLabelNow)
        end)
    end

    pcall(ApplySubLabelNow)
    return true
end

-- =========================================================================
-- 2. DOCKED BOCNI PANEL NAPRAVO OD WORLDMAPFRAME (VoxCodexMapSidebar)
-- =========================================================================
local FILTER_DEFS = {
    { key = "wmShowZoneLevels",   label = "Levely zon pod nazvem" },
    { key = "wmShowDungeons",     label = "Zobrazit dungeony a levely" },
    { key = "worldMapHideRed",    label = "Skryt cervene (vysoky lvl)" },
    { key = "wmHideEnemyFaction", label = "Skryt nepratelskou frakci" },
}

local function CreateSidebarCheckbox(parent, yOffset, def, onToggle)
    local row = CreateFrame("Button", nil, parent, NS.BACKDROP_TEMPLATE)
    row:SetWidth(202)
    row:SetHeight(24)
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 11, yOffset)
    NS.ApplyFlatBackdrop(row, NS.THEME.bgInset, NS.THEME.borderInset)

    local box = CreateFrame("Frame", nil, row, NS.BACKDROP_TEMPLATE)
    box:SetWidth(14)
    box:SetHeight(14)
    box:SetPoint("LEFT", row, "LEFT", 6, 0)
    NS.ApplyFlatBackdrop(box, NS.THEME.bgWindow, NS.THEME.borderCard)
    row.box = box

    local mark = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    mark:SetPoint("CENTER", box, "CENTER", 0, 0)
    mark:SetText("")
    row.mark = mark

    local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lbl:SetPoint("LEFT", box, "RIGHT", 7, 0)
    lbl:SetPoint("RIGHT", row, "RIGHT", -5, 0)
    lbl:SetJustifyH("LEFT")
    lbl:SetText(def.label)
    row.lbl = lbl
    row.settingKey = def.key

    row:SetScript("OnEnter", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgCardHover, NS.THEME.borderGoldSoft)
    end)
    row:SetScript("OnLeave", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgInset, NS.THEME.borderInset)
    end)
    row:SetScript("OnClick", function()
        local s = NS.EnsureDB()
        s[def.key] = not s[def.key]
        if onToggle then onToggle() end
    end)
    return row
end

local function RefreshMapSidebarUI()
    if not wmSidebar or not wmCollapseTab then return end
    local s = NS.EnsureDB()

    if s.wmSidebarCollapsed then
        wmSidebar:Hide()
        wmCollapseTab:Show()
        if s.worldMapPins then
            NS.ApplyFlatBackdrop(wmCollapseTab, NS.THEME.bgActiveTab, NS.THEME.borderGold)
            wmCollapseTab.txt:SetText("|cffe5c158>|r\n|cff34d399VC|r")
        else
            NS.ApplyFlatBackdrop(wmCollapseTab, NS.THEME.bgWindow, NS.THEME.borderCard)
            wmCollapseTab.txt:SetText("|cff8c8270>|r\n|cff8c8270VC|r")
        end
        return
    end

    wmCollapseTab:Hide()
    wmSidebar:Show()

    local p = NS.GetDisplayPlayer()
    local clsCol = NS.CLASS_COLORS[p.class] or "ffffff"
    wmSidebar.charInfo:SetText(
        "|cff" .. clsCol .. p.name .. "|r  |cff8c8270*|r  |cffe5c158Lvl " .. tostring(p.level) .. "|r  |cff8c8270(" .. tostring(p.faction or "Neutral") .. ")|r"
    )

    if s.worldMapPins then
        NS.ApplyFlatBackdrop(wmSidebar.masterBtn, NS.THEME.bgTeal, NS.THEME.borderTeal)
        wmSidebar.masterBtn.txt:SetText("|cff34d399Overlay na mape: ZAP|r")
    else
        NS.ApplyFlatBackdrop(wmSidebar.masterBtn, NS.THEME.bgBtn, NS.THEME.borderCard)
        wmSidebar.masterBtn.txt:SetText("|cffef4444Overlay na mape: VYP|r")
    end

    for _, cb in ipairs(wmSidebar.checkboxes) do
        local isOn = s[cb.settingKey] == true
        if isOn then
            NS.ApplyFlatBackdrop(cb.box, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
            cb.mark:SetText("|cfffff0b3X|r")
            cb.lbl:SetTextColor(0.94, 0.91, 0.85)
        else
            NS.ApplyFlatBackdrop(cb.box, NS.THEME.bgWindow, NS.THEME.borderCard)
            cb.mark:SetText("")
            cb.lbl:SetTextColor(0.55, 0.51, 0.44)
        end
        cb:SetAlpha(s.worldMapPins and 1.0 or 0.55)
    end
end

local function EnsureMapSidebar()
    if wmSidebar or not WorldMapFrame then return end

    local tab = CreateFrame("Button", "VoxCodexMapSidebarTab", WorldMapFrame, NS.BACKDROP_TEMPLATE)
    tab:SetWidth(26)
    tab:SetHeight(56)
    tab:SetPoint("TOPLEFT", WorldMapFrame, "TOPRIGHT", 4, -8)
    tab:SetClampedToScreen(true)
    tab:SetFrameLevel((WorldMapFrame:GetFrameLevel() or 5) + 16)
    NS.ApplyFlatBackdrop(tab, NS.THEME.bgWindow, NS.THEME.borderGold)

    local tabTxt = tab:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tabTxt:SetPoint("CENTER", tab, "CENTER", 0, 0)
    tabTxt:SetJustifyH("CENTER")
    tab.txt = tabTxt

    tab:SetScript("OnEnter", function(self)
        local b = self or this
        NS.ApplyFlatBackdrop(b, NS.THEME.bgCardHover, NS.THEME.borderGold)
        if GameTooltip then
            GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
            GameTooltip:SetText("|cffe5c158VoxCodex|r")
            GameTooltip:AddLine("Klikni pro rozbaleni panelu filtru mapy.", 0.91, 0.89, 0.84)
            GameTooltip:Show()
        end
    end)
    tab:SetScript("OnLeave", function()
        RefreshMapSidebarUI()
        if GameTooltip then GameTooltip:Hide() end
    end)
    tab:SetScript("OnClick", function()
        local s = NS.EnsureDB()
        s.wmSidebarCollapsed = false
        RefreshMapSidebarUI()
    end)
    tab:Hide()
    wmCollapseTab = tab

    local panel = CreateFrame("Frame", "VoxCodexMapSidebar", WorldMapFrame, NS.BACKDROP_TEMPLATE)
    panel:SetWidth(224)
    panel:SetHeight(366)
    panel:SetPoint("TOPLEFT", WorldMapFrame, "TOPRIGHT", 6, 0)
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    panel:SetFrameLevel((WorldMapFrame:GetFrameLevel() or 5) + 16)
    NS.ApplyFlatBackdrop(panel, NS.THEME.bgWindow, NS.THEME.borderGoldSoft)

    local hdr = CreateFrame("Frame", nil, panel, NS.BACKDROP_TEMPLATE)
    hdr:SetHeight(32)
    hdr:SetPoint("TOPLEFT", panel, "TOPLEFT", 1, -1)
    hdr:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -1, -1)
    NS.ApplyFlatBackdrop(hdr, NS.THEME.bgHeader, NS.THEME.borderInset)

    local ico = hdr:CreateTexture(nil, "ARTWORK")
    ico:SetWidth(20)
    ico:SetHeight(20)
    ico:SetPoint("LEFT", hdr, "LEFT", 8, 0)
    ico:SetTexture(NS.LOGO_TEXTURE)
    ico:SetTexCoord(0.02, 0.98, 0.02, 0.98)

    local title = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", ico, "RIGHT", 7, 0)
    title:SetText("|cffe5c158VOXCODEX|r")

    local collapseBtn = CreateFrame("Button", nil, hdr, NS.BACKDROP_TEMPLATE)
    collapseBtn:SetWidth(22)
    collapseBtn:SetHeight(20)
    collapseBtn:SetPoint("RIGHT", hdr, "RIGHT", -6, 0)
    NS.ApplyFlatBackdrop(collapseBtn, NS.THEME.bgBtn, NS.THEME.borderCard)
    local colTxt = collapseBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    colTxt:SetPoint("CENTER", collapseBtn, "CENTER", 0, 0)
    colTxt:SetText("|cffe5c158<|r")
    collapseBtn:SetScript("OnEnter", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgBtnHover, NS.THEME.borderGold)
        if GameTooltip then
            GameTooltip:SetOwner(self or this, "ANCHOR_RIGHT")
            GameTooltip:SetText("Sbalit bocni panel")
            GameTooltip:Show()
        end
    end)
    collapseBtn:SetScript("OnLeave", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgBtn, NS.THEME.borderCard)
        if GameTooltip then GameTooltip:Hide() end
    end)
    collapseBtn:SetScript("OnClick", function()
        local s = NS.EnsureDB()
        s.wmSidebarCollapsed = true
        RefreshMapSidebarUI()
    end)

    local charBox = CreateFrame("Frame", nil, panel, NS.BACKDROP_TEMPLATE)
    charBox:SetWidth(202)
    charBox:SetHeight(22)
    charBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 11, -40)
    NS.ApplyFlatBackdrop(charBox, NS.THEME.bgInset, NS.THEME.borderInset)
    local charInfo = charBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    charInfo:SetPoint("CENTER", charBox, "CENTER", 0, 0)
    panel.charInfo = charInfo

    local masterBtn = CreateFrame("Button", "VoxCodexWMMasterToggle", panel, NS.BACKDROP_TEMPLATE)
    masterBtn:SetWidth(202)
    masterBtn:SetHeight(28)
    masterBtn:SetPoint("TOPLEFT", panel, "TOPLEFT", 11, -68)
    local mTxt = masterBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    mTxt:SetPoint("CENTER", masterBtn, "CENTER", 0, 0)
    masterBtn.txt = mTxt
    masterBtn:SetScript("OnClick", function()
        local s = NS.EnsureDB()
        s.worldMapPins = not s.worldMapPins
        NS.UpdateWorldMapPins()
    end)
    panel.masterBtn = masterBtn

    local filterHdr = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    filterHdr:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -104)
    filterHdr:SetText("|cffc8a253FILTRY MAPY (PRI NAJETI)|r")

    panel.checkboxes = {}
    local y = -120
    for i, def in ipairs(FILTER_DEFS) do
        panel.checkboxes[i] = CreateSidebarCheckbox(panel, y, def, function()
            NS.UpdateWorldMapPins()
        end)
        y = y - 27
    end

    local legBox = CreateFrame("Frame", nil, panel, NS.BACKDROP_TEMPLATE)
    legBox:SetWidth(202)
    legBox:SetHeight(92)
    legBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 11, y - 6)
    NS.ApplyFlatBackdrop(legBox, NS.THEME.bgCard, NS.THEME.borderCard)

    local legHdr = legBox:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    legHdr:SetPoint("TOPLEFT", legBox, "TOPLEFT", 8, -7)
    legHdr:SetText("|cffc8a253LEGENDA BAREV|r")

    local legendItems = {
        { rgb = { 0.20, 0.83, 0.60 }, hex = "34d399", text = "Zelena = idealni ted" },
        { rgb = { 0.96, 0.75, 0.16 }, hex = "fbbf24", text = "Zluta = dalsi cil (+1..4)" },
        { rgb = { 0.55, 0.51, 0.44 }, hex = "9c9280", text = "Seda = moc nizky level" },
        { rgb = { 0.90, 0.25, 0.25 }, hex = "f87171", text = "Cervena = vysoky / nepritel" },
    }
    for idx, li in ipairs(legendItems) do
        local ly = -23 - (idx - 1) * 16
        local dot = legBox:CreateTexture(nil, "ARTWORK")
        dot:SetWidth(7)
        dot:SetHeight(7)
        dot:SetPoint("TOPLEFT", legBox, "TOPLEFT", 9, ly - 3)
        NS.SetSolidColor(dot, li.rgb[1], li.rgb[2], li.rgb[3], 1)

        local ltxt = legBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        ltxt:SetPoint("LEFT", dot, "RIGHT", 7, 0)
        ltxt:SetText("|cff" .. li.hex .. li.text .. "|r")
    end

    local openBtn = CreateFrame("Button", nil, panel, NS.BACKDROP_TEMPLATE)
    openBtn:SetWidth(202)
    openBtn:SetHeight(24)
    openBtn:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 11, 10)
    NS.ApplyFlatBackdrop(openBtn, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
    local oTxt = openBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    oTxt:SetPoint("CENTER", openBtn, "CENTER", 0, 0)
    oTxt:SetText("|cfffff0b3Otevrit VoxCodex (/vcx)|r")
    openBtn:SetScript("OnEnter", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgGoldBtnHover, NS.THEME.borderGold)
    end)
    openBtn:SetScript("OnLeave", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
    end)
    openBtn:SetScript("OnClick", function()
        if NS.ToggleMainWindow then NS.ToggleMainWindow() end
    end)

    wmSidebar = panel
    RefreshMapSidebarUI()
end

-- =========================================================================
-- HLAVNI AKTUALIZACE & INICIALIZACE HOOKU
-- =========================================================================
function NS.UpdateWorldMapPins()
    EnsureMapSidebar()
    RefreshMapSidebarUI()
    AttachNativeLabelHooks()
    pcall(ApplySubLabelNow)
end

function NS.OpenWorldMapContinent(continentKey)
    local s = NS.EnsureDB()
    s.worldMapPins = true

    if WorldMapFrame and not WorldMapFrame:IsShown() then
        if ToggleWorldMap then
            pcall(ToggleWorldMap)
        elseif ShowUIPanel then
            pcall(ShowUIPanel, WorldMapFrame)
        end
    end

    if continentKey then
        local mapID = (continentKey == "kalimdor") and 1414 or 1415
        if WorldMapFrame and WorldMapFrame.SetMapID then
            pcall(WorldMapFrame.SetMapID, WorldMapFrame, mapID)
        elseif SetMapZoom then
            pcall(SetMapZoom, (continentKey == "kalimdor") and 1 or 2)
        end
    end

    NS.UpdateWorldMapPins()
end

-- Mapovani Classic zoneId -> presne uiMapID zony (pro prime otevreni konkretni oblasti, ne jen kontinentu!)
local ZONE_UIMAP_IDS = {
    ["alliance-start"]          = 1429, -- Elwynn Forest
    ["horde-start"]             = 1411, -- Durotar
    ["westfall-loch-darkshore"] = 1436, -- Westfall
    ["barrens-silverpine"]      = 1413, -- The Barrens
    ["redridge-duskwood"]       = 1431, -- Duskwood
    ["stonetalon-ashenvale"]    = 1440, -- Ashenvale
    ["wetlands-forever"]        = 1437, -- Wetlands
    ["hillsbrad-foothills"]     = 1424, -- Hillsbrad Foothills
    ["thousand-needles-arathi"] = 1441, -- Thousand Needles
    ["desolace-forever"]        = 1443, -- Desolace
    ["stranglethorn-vale"]      = 1434, -- Stranglethorn Vale
    ["tanaris-ungoro"]          = 1446, -- Tanaris
    ["searing-blackrock"]       = 1427, -- Searing Gorge
    ["plaguelands"]             = 1423, -- Eastern Plaguelands
    ["diremaul-winterspring"]   = 1452, -- Winterspring
}

-- Dynamicky najde presne uiMapID i pro custom WoW Forever zony (Riverglades, Shen'dralas, Mount Hyjal, Zephras Isle...)
local function ResolveExactZoneMapID(zoneObj)
    if not zoneObj then return nil end

    -- 1) Zkus dynamicke vyhledani v C_Map podle nazvu a aliasu (funguje i pro vsechny custom Forever zony!)
    if C_Map and C_Map.GetMapChildrenInfo then
        local needles = {}
        local baseClean = string.lower(string.gsub(zoneObj.name or "", "%s*%([^%)]*%)", ""))
        baseClean = string.gsub(baseClean, "^%s*(.-)%s*$", "%1")
        if baseClean ~= "" then table.insert(needles, baseClean) end
        if type(zoneObj.aliases) == "table" then
            for _, al in ipairs(zoneObj.aliases) do
                table.insert(needles, string.lower(al))
            end
        end

        local roots = { 1414, 1415, 947 }
        for _, rootId in ipairs(roots) do
            local ok, children = pcall(C_Map.GetMapChildrenInfo, rootId)
            if ok and type(children) == "table" then
                -- Nejdriv presna shoda
                for _, ch in ipairs(children) do
                    if ch and ch.mapID and ch.name then
                        local chLow = string.lower(ch.name)
                        for _, n in ipairs(needles) do
                            if chLow == n then
                                return ch.mapID
                            end
                        end
                    end
                end
                -- Pak castecna shoda
                for _, ch in ipairs(children) do
                    if ch and ch.mapID and ch.name then
                        local chLow = string.lower(ch.name)
                        for _, n in ipairs(needles) do
                            if string.len(n) >= 5 and (string.find(chLow, n, 1, true) or string.find(n, chLow, 1, true)) then
                                return ch.mapID
                            end
                        end
                    end
                end
            end
        end
    end

    -- 2) Fallback na znamou Classic tabulku uiMapID
    if ZONE_UIMAP_IDS[zoneObj.id] then
        return ZONE_UIMAP_IDS[zoneObj.id]
    end
    return nil
end

function NS.OpenWorldMapForZone(zoneId)
    local s = NS.EnsureDB()
    s.worldMapPins = true

    if WorldMapFrame and not WorldMapFrame:IsShown() then
        if ToggleWorldMap then
            pcall(ToggleWorldMap)
        elseif ShowUIPanel then
            pcall(ShowUIPanel, WorldMapFrame)
        end
    end

    local zoneObj = NS.FindZoneById and NS.FindZoneById(zoneId) or nil
    local exactMapID = ResolveExactZoneMapID(zoneObj)

    -- 1) Prime otevreni konkretni zony na modernim WorldMapFrame (1.13+ / 1.60.x)
    if exactMapID and WorldMapFrame and WorldMapFrame.SetMapID then
        local ok = pcall(WorldMapFrame.SetMapID, WorldMapFrame, exactMapID)
        if ok then
            NS.UpdateWorldMapPins()
            return
        end
    end

    -- 2) Klasicke 1.12 API fallback: SetMapZoom(continentIdx, zoneIdx)
    local continent = nil
    for _, pd in ipairs(NS.MapPins or {}) do
        if pd.zoneId == zoneId then
            continent = pd.continent
            break
        end
    end
    if zoneObj and SetMapZoom and GetMapZones and continent then
        local cIdx = (continent == "kalimdor") and 1 or 2
        local zList = { GetMapZones(cIdx) }
        local targetLow = string.lower(zoneObj.name or "")
        for zIdx, zName in ipairs(zList) do
            local znLow = string.lower(zName or "")
            if znLow == targetLow or string.find(targetLow, znLow, 1, true) then
                pcall(SetMapZoom, cIdx, zIdx)
                NS.UpdateWorldMapPins()
                return
            end
        end
    end

    -- 3) Zaloha: pokud klient nema vlastni podmapu pro danou zonu, otevri kontinent
    NS.OpenWorldMapContinent(continent)
end

function NS.InitWorldMapHook()
    if wmHooked or not WorldMapFrame then return end
    wmHooked = true

    EnsureMapSidebar()
    AttachNativeLabelHooks()

    -- Pokud Blizzard vytvari AreaLabelFrame liny az pri prvnim otevreni mapy,
    -- jednorazove ho najdeme pri prvnim OnShow a pak OnUpdate okamzite vypneme (0% CPU).
    labelFinderFrame = CreateFrame("Frame", "VoxCodexWMLabelFinder", WorldMapFrame)
    labelFinderFrame:SetScript("OnUpdate", function(self)
        if AttachNativeLabelHooks() then
            self:SetScript("OnUpdate", nil)
        end
    end)

    if WorldMapFrame.HookScript then
        pcall(WorldMapFrame.HookScript, WorldMapFrame, "OnShow", function()
            NS.UpdateWorldMapPins()
        end)
    end

    if hooksecurefunc and WorldMapFrame.OnMapChanged then
        pcall(hooksecurefunc, WorldMapFrame, "OnMapChanged", function()
            NS.UpdateWorldMapPins()
        end)
    end

    local wmEvent = CreateFrame("Frame", "VoxCodexWMEventFrame")
    NS.SafeRegisterEvent(wmEvent, "WORLD_MAP_UPDATE")
    NS.SafeRegisterEvent(wmEvent, "ZONE_CHANGED_NEW_AREA")
    NS.SafeRegisterEvent(wmEvent, "PLAYER_LEVEL_UP")
    wmEvent:SetScript("OnEvent", function()
        if WorldMapFrame and WorldMapFrame:IsShown() then
            NS.UpdateWorldMapPins()
        end
    end)
end
