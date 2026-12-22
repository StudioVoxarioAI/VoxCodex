-- VoxCodex - DungeonsView.lua (StudioVoxario)
-- Nova propracovana kategorie DUNGEONY & LOOT (Master-Detail pro WoW Forever 1.60.2):
--   - Levy seznam dungeonu serazeny podle levelu s barevnym zvyraznenim (Vhodne ted / Brzy / Nizky / Vysoky)
--   - Filtr: Vsechny / Pro muj level
--   - Pravy detail: Hlavicka (nazev, zona, level, min. vstup, tlacitko Ukazat na mape)
--   - Filtr lootu: Vsechny classy / Jen pro mou classu (+ prepinani libovolne z 9 class)
--   - Rozbalovaci sekce Bossu + realne WoW itemy (ikona + barva kvality + plny GameTooltip + Shift-klik + [OK] Mas)
-- 100% ciste ASCII a nativni WoW API

VoxCodexNS = VoxCodexNS or {}
local NS = VoxCodexNS

local dungPanel = nil
local dungListPool = {}
local bossHeaderPool = {}
local lootRowPool = {}

local dungState = {
    levelFilter = "all",     -- all | mylevel
    onlyClassLoot = true,    -- true = jen pro vybranou classu | false = vsechny classy
    lootClassId = nil,       -- nil = automaticky aktualni classa postavy
    selectedDungId = nil,
    collapsedBosses = {},    -- [dungId .. ":" .. bossIdx] = true
    lastLiveClass = nil,
}

local function SetCroppedIcon(tex, path)
    tex:SetTexture(path or "Interface\\Icons\\INV_Misc_QuestionMark")
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
end

local function GetDungeonStatus(d, playerLvl)
    local lvl = NS.ClampLevel(playerLvl)
    if lvl >= d.minLvl and lvl <= d.maxLvl then
        return "ideal", "34d399", "Vhodne ted"
    elseif lvl < d.minLvl and lvl >= (d.minLvl - 4) then
        return "soon", "fbbf24", "Brzy"
    elseif lvl > d.maxLvl then
        return "low", "8c8270", "Nizky"
    else
        return "high", "ef4444", "Vysoky"
    end
end

local function ItemMatchesClass(lootItem, classId)
    if not lootItem or not lootItem.classes then return true end
    for _, c in ipairs(lootItem.classes) do
        if c == classId then return true end
    end
    return false
end

local function FormatClassShortList(classes)
    if not classes or #classes >= 8 then return "Vsechny classy" end
    local out = {}
    for _, cid in ipairs(classes) do
        local info = NS.GetClassInfo(cid)
        local col = NS.CLASS_COLORS[cid] or "e8e2d5"
        table.insert(out, "|cff" .. col .. (info and info.name or cid) .. "|r")
    end
    return NS.SafeConcat(out, ", ")
end

local function AcquireDungListBtn(idx)
    local btn = dungListPool[idx]
    if btn then return btn end

    btn = CreateFrame("Button", nil, dungPanel.listChild, NS.BACKDROP_TEMPLATE)
    btn:SetWidth(220)
    btn:SetHeight(42)
    btn:RegisterForClicks("LeftButtonUp")

    local bar = btn:CreateTexture(nil, "ARTWORK")
    bar:SetWidth(3)
    bar:SetPoint("TOPLEFT", btn, "TOPLEFT", 1, -1)
    bar:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 1, 1)
    btn.accentBar = bar

    local nameTxt = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    nameTxt:SetPoint("TOPLEFT", btn, "TOPLEFT", 10, -6)
    nameTxt:SetWidth(148)
    nameTxt:SetJustifyH("LEFT")
    btn.nameTxt = nameTxt

    local statusTxt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusTxt:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -7, -6)
    statusTxt:SetWidth(64)
    statusTxt:SetJustifyH("RIGHT")
    btn.statusTxt = statusTxt

    local metaTxt = btn:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    metaTxt:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 10, 6)
    metaTxt:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -7, 6)
    metaTxt:SetJustifyH("LEFT")
    btn.metaTxt = metaTxt

    btn:SetScript("OnEnter", function(self)
        local b = self or this
        if not b.isSelected then
            NS.ApplyFlatBackdrop(b, NS.THEME.bgCardHover, NS.THEME.borderGoldSoft)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        local b = self or this
        if not b.isSelected then
            NS.ApplyFlatBackdrop(b, b.baseBg or NS.THEME.bgCard, b.baseBr or NS.THEME.borderInset)
        end
    end)

    dungListPool[idx] = btn
    return btn
end

local function AcquireBossHeader(idx)
    local hdr = bossHeaderPool[idx]
    if hdr then return hdr end

    hdr = CreateFrame("Button", nil, dungPanel.detChild, NS.BACKDROP_TEMPLATE)
    hdr:SetWidth(422)
    hdr:SetHeight(34)
    hdr:RegisterForClicks("LeftButtonUp")

    local ico = hdr:CreateTexture(nil, "ARTWORK")
    ico:SetWidth(16)
    ico:SetHeight(16)
    ico:SetPoint("LEFT", hdr, "LEFT", 8, 0)
    SetCroppedIcon(ico, "Interface\\Icons\\INV_Misc_Bone_Skull_02")

    local title = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("TOPLEFT", ico, "TOPRIGHT", 7, 4)
    title:SetWidth(352)
    title:SetJustifyH("LEFT")
    hdr.titleTxt = title

    local sub = hdr:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
    sub:SetWidth(352)
    sub:SetJustifyH("LEFT")
    hdr.subTxt = sub

    local chev = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    chev:SetPoint("RIGHT", hdr, "RIGHT", -10, 0)
    hdr.chevTxt = chev

    bossHeaderPool[idx] = hdr
    return hdr
end

local function AcquireLootRow(idx)
    local row = lootRowPool[idx]
    if row then return row end

    row = CreateFrame("Button", nil, dungPanel.detChild, NS.BACKDROP_TEMPLATE)
    row:SetWidth(416)
    row:SetHeight(38)
    row:RegisterForClicks("LeftButtonUp")

    local iconBox = CreateFrame("Frame", nil, row, NS.BACKDROP_TEMPLATE)
    iconBox:SetWidth(26)
    iconBox:SetHeight(26)
    iconBox:SetPoint("LEFT", row, "LEFT", 7, 0)
    NS.ApplyFlatBackdrop(iconBox, NS.THEME.bgInset, NS.THEME.borderGoldSoft)
    local iconTex = iconBox:CreateTexture(nil, "ARTWORK")
    iconTex:SetPoint("TOPLEFT", iconBox, "TOPLEFT", 1, -1)
    iconTex:SetPoint("BOTTOMRIGHT", iconBox, "BOTTOMRIGHT", -1, 1)
    row.iconBox = iconBox
    row.iconTex = iconTex

    local nameTxt = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    nameTxt:SetPoint("TOPLEFT", iconBox, "TOPRIGHT", 8, 2)
    nameTxt:SetWidth(286)
    nameTxt:SetJustifyH("LEFT")
    row.nameTxt = nameTxt

    local subTxt = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    subTxt:SetPoint("TOPLEFT", nameTxt, "BOTTOMLEFT", 0, -2)
    subTxt:SetWidth(286)
    subTxt:SetJustifyH("LEFT")
    row.subTxt = subTxt

    local badgeTxt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    badgeTxt:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    badgeTxt:SetWidth(72)
    badgeTxt:SetJustifyH("RIGHT")
    row.badgeTxt = badgeTxt

    row:SetScript("OnEnter", function(self)
        local r = self or this
        NS.ApplyFlatBackdrop(r, NS.THEME.bgCardHover, NS.THEME.borderGold)
        if dungPanel.showTooltipFn then
            dungPanel.showTooltipFn(r, r.itemId, r.itemName, r.itemSlot, r.itemExtra)
        end
    end)
    row:SetScript("OnLeave", function(self)
        local r = self or this
        NS.ApplyFlatBackdrop(r, r.baseBg or NS.THEME.bgInset, r.baseBr or NS.THEME.borderInset)
        if GameTooltip then GameTooltip:Hide() end
    end)
    row:SetScript("OnClick", function(self)
        local r = self or this
        if r.itemId and IsShiftKeyDown and IsShiftKeyDown() and NS.GetItemInfoCompat then
            local _, link = NS.GetItemInfoCompat(r.itemId)
            if link and ChatEdit_InsertLink then
                ChatEdit_InsertLink(link)
            end
        end
    end)

    lootRowPool[idx] = row
    return row
end

function NS.BuildDungeonsPanel(parent, showTooltipFn)
    local df = CreateFrame("Frame", nil, parent)
    df:SetAllPoints(parent)
    df.showTooltipFn = showTooltipFn

    -- LEVY SLOUPEC (Master seznam dungeonu)
    local leftPane = CreateFrame("Frame", nil, df, NS.BACKDROP_TEMPLATE)
    leftPane:SetPoint("TOPLEFT", df, "TOPLEFT", 0, 0)
    leftPane:SetPoint("BOTTOMLEFT", df, "BOTTOMLEFT", 0, 0)
    leftPane:SetWidth(250)
    NS.ApplyFlatBackdrop(leftPane, NS.THEME.bgInset, NS.THEME.borderCard)

    local listScroll = CreateFrame("ScrollFrame", "VoxCodexDungListScroll", leftPane, "UIPanelScrollFrameTemplate")
    listScroll:SetPoint("TOPLEFT", leftPane, "TOPLEFT", 4, -4)
    listScroll:SetPoint("BOTTOMRIGHT", leftPane, "BOTTOMRIGHT", -24, 4)

    local listChild = CreateFrame("Frame", nil, listScroll)
    listChild:SetWidth(222)
    listChild:SetHeight(440)
    listScroll:SetScrollChild(listChild)
    df.listScroll = listScroll
    df.listChild = listChild

    -- PRAVY SLOUPEC (Detail dungeonu + Bossove + Loot)
    local rightPane = CreateFrame("Frame", nil, df, NS.BACKDROP_TEMPLATE)
    rightPane:SetPoint("TOPLEFT", leftPane, "TOPRIGHT", 8, 0)
    rightPane:SetPoint("BOTTOMRIGHT", df, "BOTTOMRIGHT", 0, 0)
    NS.ApplyFlatBackdrop(rightPane, NS.THEME.bgCard, NS.THEME.borderCard)

    local detScroll = CreateFrame("ScrollFrame", "VoxCodexDungDetailScroll", rightPane, "UIPanelScrollFrameTemplate")
    detScroll:SetPoint("TOPLEFT", rightPane, "TOPLEFT", 10, -10)
    detScroll:SetPoint("BOTTOMRIGHT", rightPane, "BOTTOMRIGHT", -26, 10)

    local detChild = CreateFrame("Frame", nil, detScroll)
    detChild:SetWidth(424)
    detChild:SetHeight(460)
    detScroll:SetScrollChild(detChild)
    df.detScroll = detScroll
    df.detChild = detChild

    -- Hlavicka detailu dungeonu
    local dHdr = CreateFrame("Frame", nil, detChild, NS.BACKDROP_TEMPLATE)
    dHdr:SetPoint("TOPLEFT", detChild, "TOPLEFT", 0, 0)
    dHdr:SetWidth(422)
    dHdr:SetHeight(66)
    NS.ApplyFlatBackdrop(dHdr, NS.THEME.bgActiveTab, NS.THEME.borderGoldSoft)
    df.dHdr = dHdr

    local dTitle = dHdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    dTitle:SetPoint("TOPLEFT", dHdr, "TOPLEFT", 12, -10)
    dTitle:SetWidth(286)
    dTitle:SetJustifyH("LEFT")
    df.dTitle = dTitle

    local dMeta1 = dHdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    dMeta1:SetPoint("TOPLEFT", dTitle, "BOTTOMLEFT", 0, -5)
    dMeta1:SetWidth(286)
    dMeta1:SetJustifyH("LEFT")
    df.dMeta1 = dMeta1

    local dMeta2 = dHdr:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    dMeta2:SetPoint("TOPLEFT", dMeta1, "BOTTOMLEFT", 0, -3)
    dMeta2:SetWidth(398)
    dMeta2:SetJustifyH("LEFT")
    df.dMeta2 = dMeta2

    local mapBtn = CreateFrame("Button", nil, dHdr, NS.BACKDROP_TEMPLATE)
    mapBtn:SetWidth(112)
    mapBtn:SetHeight(24)
    mapBtn:SetPoint("TOPRIGHT", dHdr, "TOPRIGHT", -10, -10)
    NS.ApplyFlatBackdrop(mapBtn, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
    local mTxt = mapBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    mTxt:SetPoint("CENTER", mapBtn, "CENTER", 0, 0)
    mTxt:SetText("|cfffff0b3Ukazat na mape|r")
    mapBtn:SetScript("OnClick", function()
        if df.curZoneId and NS.OpenWorldMapForZone then
            NS.OpenWorldMapForZone(df.curZoneId)
        elseif NS.OpenWorldMapContinent then
            NS.OpenWorldMapContinent(nil)
        end
    end)
    df.mapBtn = mapBtn

    local emptyTxt = detChild:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    emptyTxt:SetPoint("TOPLEFT", dHdr, "BOTTOMLEFT", 6, -14)
    emptyTxt:SetWidth(410)
    emptyTxt:SetJustifyH("LEFT")
    emptyTxt:Hide()
    df.emptyTxt = emptyTxt

    dungPanel = df
    return df
end

function NS.SelectDungeonById(dungId)
    dungState.selectedDungId = dungId
end

function NS.RenderDungeonsTab(setSubFiltersFn)
    if not dungPanel then return end
    local p = NS.GetDisplayPlayer()

    if dungState.lastLiveClass ~= p.class then
        dungState.lastLiveClass = p.class
        dungState.lootClassId = p.class
    end
    local lootClassId = dungState.lootClassId or p.class
    local lootClsInfo = NS.GetClassInfo(lootClassId)

    if setSubFiltersFn then
        setSubFiltersFn({
            { id = "all",     label = "Vsechny dungeony", width = 130 },
            { id = "mylevel", label = "Pro muj level",    width = 112 },
        }, dungState.levelFilter, function(id)
            dungState.levelFilter = id
            NS.RefreshMainWindow()
        end, {
            {
                label = dungState.onlyClassLoot and ("Loot: " .. lootClsInfo.name) or "Loot: Vsechny classy",
                width = 148,
                active = dungState.onlyClassLoot,
                style = "teal",
                onClick = function()
                    dungState.onlyClassLoot = not dungState.onlyClassLoot
                    NS.RefreshMainWindow()
                end,
            },
            {
                label = "Zmenit classu",
                width = 104,
                active = false,
                onClick = function()
                    local curIdx = 1
                    for i, c in ipairs(NS.CLASS_ORDER) do
                        if c == lootClassId then curIdx = i break end
                    end
                    local nxt = curIdx + 1
                    if nxt > #NS.CLASS_ORDER then nxt = 1 end
                    dungState.lootClassId = NS.CLASS_ORDER[nxt]
                    dungState.onlyClassLoot = true
                    NS.RefreshMainWindow()
                end,
            },
        })
    end

    -- Filtruj dungeony do leveho seznamu
    local filtered = {}
    local firstIdeal = nil
    for _, d in ipairs(NS.DungeonsDB or {}) do
        local st = GetDungeonStatus(d, p.level)
        if st == "ideal" and not firstIdeal then
            firstIdeal = d
        end
        if dungState.levelFilter == "all" or st == "ideal" or st == "soon" then
            table.insert(filtered, d)
        end
    end
    if #filtered == 0 then
        for _, d in ipairs(NS.DungeonsDB or {}) do
            table.insert(filtered, d)
        end
    end

    -- Najdi aktivni vybrany dungeon
    local selected = nil
    for _, d in ipairs(filtered) do
        if d.id == dungState.selectedDungId then
            selected = d
            break
        end
    end
    if not selected then
        selected = firstIdeal or filtered[1]
        dungState.selectedDungId = selected and selected.id or nil
    end

    -- Vykresli levy seznam dungeonu
    for _, b in ipairs(dungListPool) do b:Hide() end
    local ly = -2
    for idx, d in ipairs(filtered) do
        local btn = AcquireDungListBtn(idx)
        local st, colHex, stLbl = GetDungeonStatus(d, p.level)
        local isSel = (selected and d.id == selected.id)
        btn.isSelected = isSel

        local acc = { 0.55, 0.51, 0.44 }
        if st == "ideal" then acc = { 0.20, 0.83, 0.60 }
        elseif st == "soon" then acc = { 0.96, 0.75, 0.16 }
        elseif st == "high" then acc = { 0.90, 0.27, 0.27 }
        end

        btn.baseBg = isSel and NS.THEME.bgActiveTab or NS.THEME.bgCard
        btn.baseBr = isSel and NS.THEME.borderGold or NS.THEME.borderInset
        NS.ApplyFlatBackdrop(btn, btn.baseBg, btn.baseBr)
        NS.SetSolidColor(btn.accentBar, acc[1], acc[2], acc[3], 1)

        local shortName = d.name
        if string.len(shortName) > 22 then
            shortName = string.sub(shortName, 1, 20) .. ".."
        end
        btn.nameTxt:SetText((isSel and "|cffe5c158" or "|cffe8e2d5") .. shortName .. "|r")
        btn.statusTxt:SetText("|cff" .. colHex .. stLbl .. "|r")
        btn.metaTxt:SetText("|cff8c8270Lvl " .. tostring(d.minLvl) .. "-" .. tostring(d.maxLvl) .. " * " .. tostring(d.zone) .. "|r")

        btn:SetScript("OnClick", function()
            dungState.selectedDungId = d.id
            NS.RefreshMainWindow()
        end)

        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", dungPanel.listChild, "TOPLEFT", 2, ly)
        btn:Show()
        ly = ly - 46
    end
    local listH = math.abs(ly) + 12
    if listH < 380 then listH = 380 end
    dungPanel.listChild:SetHeight(listH)

    -- Vykresli pravy detail dungeonu (Bossove & Loot)
    for _, h in ipairs(bossHeaderPool) do h:Hide() end
    for _, r in ipairs(lootRowPool) do r:Hide() end
    dungPanel.emptyTxt:Hide()

    if not selected then return end

    local _, stHex, stLbl = GetDungeonStatus(selected, p.level)
    dungPanel.curZoneId = selected.zoneId
    dungPanel.dTitle:SetText("|cffe5c158" .. selected.name .. "|r")
    dungPanel.dMeta1:SetText(
        "|cff8c8270Lokace:|r |cffe8e2d5" .. selected.zone .. "|r   |cff8c8270*|r   |cff" .. stHex .. "Lvl " .. selected.minLvl .. "-" .. selected.maxLvl .. " (" .. stLbl .. ")|r"
    )
    dungPanel.dMeta2:SetText(
        "|cff8c8270Min. vstup: Lvl " .. tostring(selected.minEntry or selected.minLvl) .. "  *  Klikni na bosse pro sbaleni  *  Najed na item pro plny WoW tooltip (Shift-klik = chat)|r"
    )

    local dy = -76
    local hdrIdx = 0
    local rowIdx = 0
    local shownAnyLoot = false

    for bIdx, boss in ipairs(selected.bosses or {}) do
        local matchingLoot = {}
        for _, it in ipairs(boss.loot or {}) do
            if (not dungState.onlyClassLoot) or ItemMatchesClass(it, lootClassId) then
                table.insert(matchingLoot, it)
            end
        end

        if #matchingLoot > 0 or not dungState.onlyClassLoot then
            hdrIdx = hdrIdx + 1
            local hdr = AcquireBossHeader(hdrIdx)
            local colKey = selected.id .. ":" .. tostring(bIdx)
            local isCollapsed = dungState.collapsedBosses[colKey] == true

            NS.ApplyFlatBackdrop(hdr, NS.THEME.bgHeader, NS.THEME.borderCard)
            hdr.titleTxt:SetText("|cffe5c158" .. boss.name .. "|r  |cff8c8270(" .. tostring(#matchingLoot) .. " itemu)|r")
            hdr.subTxt:SetText("|cff8c8270" .. (boss.note or "") .. "|r")
            hdr.chevTxt:SetText(isCollapsed and "|cffe5c158[+]|r" or "|cff8c8270[-]|r")
            hdr:SetScript("OnClick", function()
                dungState.collapsedBosses[colKey] = not dungState.collapsedBosses[colKey]
                NS.RefreshMainWindow()
            end)

            hdr:ClearAllPoints()
            hdr:SetPoint("TOPLEFT", dungPanel.detChild, "TOPLEFT", 0, dy)
            hdr:Show()
            dy = dy - 38

            if not isCollapsed then
                for _, it in ipairs(matchingLoot) do
                    shownAnyLoot = true
                    rowIdx = rowIdx + 1
                    local row = AcquireLootRow(rowIdx)
                    local hasIt, where = NS.HasItemInBagsOrEquipped(it.id, it.name)
                    local rCol = NS.RARITY_COLORS[it.rarity] or "0070dd"

                    local bg = hasIt and { 0.043, 0.115, 0.088, 0.96 } or NS.THEME.bgInset
                    local br = hasIt and NS.THEME.borderTeal or NS.THEME.borderInset
                    row.baseBg = bg
                    row.baseBr = br
                    row.itemId = it.id
                    row.itemName = it.name
                    row.itemSlot = it.slot
                    row.itemExtra = "Boss: " .. boss.name .. " (" .. selected.name .. ")\nVhodne pro: " .. FormatClassShortList(it.classes) .. "\nShift-klik: vlozit item do chatu"

                    NS.ApplyFlatBackdrop(row, bg, br)

                    local iconPath = nil
                    if it.id and NS.GetItemIconCompat then
                        local ok, ic = pcall(NS.GetItemIconCompat, it.id)
                        if ok and ic then iconPath = ic end
                    end
                    SetCroppedIcon(row.iconTex, iconPath or "Interface\\Icons\\INV_Misc_QuestionMark")
                    local icBr = (it.rarity == "epic") and NS.THEME.borderPurple or NS.THEME.borderGoldSoft
                    NS.ApplyFlatBackdrop(row.iconBox, NS.THEME.bgInset, icBr)

                    row.nameTxt:SetText("|cff" .. rCol .. it.name .. "|r")
                    row.subTxt:SetText("|cff8c8270" .. (it.slot or "") .. " * |r" .. FormatClassShortList(it.classes))
                    if hasIt then
                        row.badgeTxt:SetText((where == "equipped") and "|cff34d399[OK] Mas|r" or "|cff34d399[OK] Batoh|r")
                    else
                        row.badgeTxt:SetText("|cff8c8270Drop|r")
                    end

                    row:ClearAllPoints()
                    row:SetPoint("TOPLEFT", dungPanel.detChild, "TOPLEFT", 6, dy)
                    row:Show()
                    dy = dy - 42
                end
            end
            dy = dy - 4
        end
    end

    if not shownAnyLoot and dungState.onlyClassLoot then
        dungPanel.emptyTxt:SetText("|cff8c8270V tomto dungeonu neni pro classu " .. lootClsInfo.name .. " zadny zaznamenany klicovy drop. Prepni nahore na 'Loot: Vsechny classy'.|r")
        dungPanel.emptyTxt:Show()
    end

    local detH = math.abs(dy) + 16
    if detH < 400 then detH = 400 end
    dungPanel.detChild:SetHeight(detH)
    if dungPanel.detScroll and dungPanel.detScroll.SetVerticalScroll then
        dungPanel.detScroll:SetVerticalScroll(0)
    end
end
