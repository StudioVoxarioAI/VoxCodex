-- VoxCodex - MainWindow.lua (StudioVoxario)
-- v6.0 (WoW Forever 1.60.2): Flat Dark & Gold UI (960x620), podpora VSECH 9 class,
-- Zive profese (naucene recepty), Dungeony & Loot (Master-Detail), tabulkovy BiS layout,
-- zive Talenty & Staty, Master-Detail Wiki, pruvodce pro novacky a presna mapa (M)
-- 100% ciste ASCII a nativni WoW API (WoW Forever 1.60.2)

local NS = VoxCodexNS

local mainFrame = nil
local minimapBtn = nil

local uiState = {
    activeTab = "advisor",      -- advisor | dungeons | wiki | classes | builds | gear | professions | cheatsheet
    searchText = "",
    -- Wiki Master-Detail
    wikiCat = "zones",          -- zones | gear | builds | forever
    wikiShowAllFactions = false,
    wikiMatchMe = false,
    selectedWikiId = nil,
    -- Classy & Specy
    selectedClassId = nil,      -- nil = automaticky aktivni classa postavy
    selectedSpecId = nil,       -- nil = prvni spec vybrane classy
    -- Talenty & Buildy
    buildMode = nil,            -- nil = auto dle classy a levelu
    lastBuildClass = nil,       -- sleduje zmenu classy pro reset buildu
    -- BiS Gear
    gearTier = "pre",           -- pre | bis
    -- Profese & Crafting
    selectedProfId = nil,       -- nil = automaticky prvni naucena profese postavy
    profSubTab = "learned",     -- learned | leveling | profit | class
    -- Modal
    modalMode = nil,            -- nil | "settings" | "about" | "guide"
}

local TABS = {
    { id = "advisor",     title = "CO TED?",          sub = "Tvuj dalsi krok",        icon = "Interface\\Icons\\INV_Misc_PocketWatch_01" },
    { id = "dungeons",    title = "DUNGEONY & LOOT",  sub = "Bossove, dropy, levely", icon = "Interface\\Icons\\INV_Misc_Bone_Skull_02" },
    { id = "wiki",        title = "WIKI / CODEX",     sub = "Zony, Gear, Forever",    icon = "Interface\\Icons\\INV_Misc_Book_11" },
    { id = "classes",     title = "CLASSY & SPECY",   sub = "Zive staty, specy, tipy",icon = "Interface\\Icons\\Ability_Warrior_DefensiveStance" },
    { id = "builds",      title = "TALENTY & BUILDY", sub = "Zive talenty & Roadmap", icon = "Interface\\Icons\\Spell_Nature_AstralRecal" },
    { id = "gear",        title = "VYBAVENI (BIS)",   sub = "Prehled po slotech",     icon = "Interface\\Icons\\INV_Sword_04" },
    { id = "professions", title = "PROFESE & CRAFT",  sub = "Zive recepty, AH, navod",icon = "Interface\\Icons\\Trade_BlackSmithing" },
    { id = "cheatsheet",  title = "TAHAK PRO HRANI",  sub = "Staty, rotace, buffy",   icon = "Interface\\Icons\\INV_Misc_Book_09" },
}

local FALLBACK_BUILD_MODES = {
    { id = "arms_lvl", label = "2H Arms Leveling", width = 132 },
    { id = "fury_lvl", label = "DW Fury Leveling", width = 132 },
    { id = "pve_60",   label = "PvE Raid 60",      width = 104 },
    { id = "pvp_60",   label = "PvP Fury",         width = 88 },
}

local TREE_COLORS = {
    -- Warrior
    Arms            = { hex = "f59e0b", rgb = { 0.96, 0.62, 0.04 } },
    Fury            = { hex = "ef4444", rgb = { 0.94, 0.27, 0.27 } },
    Protection      = { hex = "60a5fa", rgb = { 0.38, 0.65, 0.98 } },
    -- Paladin & Priest
    Holy            = { hex = "fde047", rgb = { 0.99, 0.88, 0.28 } },
    Retribution     = { hex = "f472b6", rgb = { 0.96, 0.45, 0.71 } },
    Discipline      = { hex = "e2e8f0", rgb = { 0.89, 0.91, 0.94 } },
    Shadow          = { hex = "a855f7", rgb = { 0.66, 0.33, 0.97 } },
    -- Hunter
    ["Beast Mastery"] = { hex = "4ade80", rgb = { 0.29, 0.87, 0.50 } },
    Marksmanship    = { hex = "facc15", rgb = { 0.98, 0.80, 0.08 } },
    Survival        = { hex = "fb923c", rgb = { 0.98, 0.57, 0.24 } },
    -- Rogue
    Assassination   = { hex = "22c55e", rgb = { 0.13, 0.77, 0.37 } },
    Combat          = { hex = "f59e0b", rgb = { 0.96, 0.62, 0.04 } },
    Subtlety        = { hex = "c084fc", rgb = { 0.75, 0.52, 0.99 } },
    -- Shaman & Druid
    Elemental       = { hex = "38bdf8", rgb = { 0.22, 0.74, 0.97 } },
    Enhancement     = { hex = "f97316", rgb = { 0.98, 0.45, 0.09 } },
    Restoration     = { hex = "34d399", rgb = { 0.20, 0.83, 0.60 } },
    Balance         = { hex = "fbbf24", rgb = { 0.98, 0.75, 0.14 } },
    ["Feral Combat"]= { hex = "fb7185", rgb = { 0.98, 0.44, 0.52 } },
    Feral           = { hex = "fb7185", rgb = { 0.98, 0.44, 0.52 } },
    -- Mage
    Arcane          = { hex = "c084fc", rgb = { 0.75, 0.52, 0.99 } },
    Fire            = { hex = "ef4444", rgb = { 0.94, 0.27, 0.27 } },
    Frost           = { hex = "38bdf8", rgb = { 0.22, 0.74, 0.97 } },
    -- Warlock
    Affliction      = { hex = "a855f7", rgb = { 0.66, 0.33, 0.97 } },
    Demonology      = { hex = "818cf8", rgb = { 0.51, 0.55, 0.97 } },
    Destruction     = { hex = "f97316", rgb = { 0.98, 0.45, 0.09 } },
}

local tabButtons = {}
local subBtnPool = {}
local rowPool = {}
local wikiListPool = {}
local classBtnPool = {}
local specBtnPool = {}
local profBtnPool = {}
local profRowPool = {}

-- =========================================================================
-- FLAT UI POMOCNE FUNKCE (1px BackdropTemplate)
-- =========================================================================
local function SetCroppedIcon(tex, path)
    tex:SetTexture(path or "Interface\\Icons\\INV_Misc_QuestionMark")
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
end

local function CreateFlatButton(parent, name, width, height, label, onClick, style)
    local btn = CreateFrame("Button", name, parent, NS.BACKDROP_TEMPLATE)
    btn:SetWidth(width)
    btn:SetHeight(height)

    local bg = NS.THEME.bgBtn
    local bgH = NS.THEME.bgBtnHover
    local br = NS.THEME.borderCard
    local brH = NS.THEME.borderGoldSoft

    if style == "gold" then
        bg = NS.THEME.bgGoldBtn
        bgH = NS.THEME.bgGoldBtnHover
        br = NS.THEME.borderGold
        brH = NS.THEME.borderGold
    elseif style == "danger" then
        bg = NS.THEME.bgDanger
        bgH = { 0.36, 0.09, 0.09, 0.98 }
        br = NS.THEME.borderDanger
        brH = NS.THEME.borderDanger
    elseif style == "teal" then
        bg = NS.THEME.bgTeal
        bgH = { 0.06, 0.24, 0.18, 0.98 }
        br = NS.THEME.borderTeal
        brH = NS.THEME.borderTeal
    end

    btn.baseBg, btn.hoverBg = bg, bgH
    btn.baseBr, btn.hoverBr = br, brH
    NS.ApplyFlatBackdrop(btn, bg, br)

    local txt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    txt:SetPoint("CENTER", btn, "CENTER", 0, 0)
    txt:SetText(label)
    if style == "gold" then
        txt:SetTextColor(0.98, 0.92, 0.72)
    else
        txt:SetTextColor(0.91, 0.89, 0.84)
    end
    btn.labelText = txt

    btn:SetScript("OnEnter", function(self)
        local b = self or this
        if not b.isSelected then
            NS.ApplyFlatBackdrop(b, b.hoverBg, b.hoverBr)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        local b = self or this
        if not b.isSelected then
            NS.ApplyFlatBackdrop(b, b.baseBg, b.baseBr)
        end
    end)
    btn:SetScript("OnClick", onClick)
    return btn
end

local function SetFilterButtonSelected(btn, selected, activeStyle)
    btn.isSelected = selected
    if selected then
        if activeStyle == "teal" then
            NS.ApplyFlatBackdrop(btn, NS.THEME.bgTeal, NS.THEME.borderTeal)
            btn.labelText:SetTextColor(0.76, 0.98, 0.88)
        else
            NS.ApplyFlatBackdrop(btn, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
            btn.labelText:SetTextColor(0.98, 0.92, 0.74)
        end
    else
        NS.ApplyFlatBackdrop(btn, btn.baseBg, btn.baseBr)
        btn.labelText:SetTextColor(0.84, 0.80, 0.72)
    end
end

local function CreateBadge(parent, bg, br, textColorHex)
    local b = CreateFrame("Frame", nil, parent, NS.BACKDROP_TEMPLATE)
    b:SetHeight(18)
    NS.ApplyFlatBackdrop(b, bg, br)
    local txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    txt:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.txt = txt
    b.colorHex = textColorHex or "e5c158"
    function b:SetBadgeText(str)
        self.txt:SetText("|cff" .. self.colorHex .. str .. "|r")
        local w = (self.txt:GetStringWidth() or 40) + 14
        if w < 38 then w = 38 end
        self:SetWidth(w)
    end
    return b
end

local function ShowItemOrCustomTooltip(owner, itemId, title, body, extra)
    if not GameTooltip then return end
    if itemId then
        if NS.GetItemInfoCompat then
            pcall(NS.GetItemInfoCompat, itemId)
        end
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. tostring(itemId))
        if (not ok) or (GameTooltip.NumLines and GameTooltip:NumLines() == 0) then
            GameTooltip:SetText(title or ("Item #" .. tostring(itemId)), 0.90, 0.76, 0.35)
        end
        if NS.PriceService and NS.PriceService.GetPriceInfo then
            local pi = NS.PriceService.GetPriceInfo(itemId)
            GameTooltip:AddLine(" ")
            if pi.ahPrice and pi.ahPrice > 0 then
                GameTooltip:AddLine("AH (" .. tostring(pi.ahSourceLabel or "AH") .. "): " .. NS.FormatMoney(pi.ahPrice), 0.20, 0.83, 0.60, true)
            else
                GameTooltip:AddLine(NS.PriceService.NO_AH_TEXT, 0.65, 0.61, 0.54, true)
                GameTooltip:AddLine(NS.PriceService.NO_AH_TOOLTIP, 0.55, 0.51, 0.44, true)
            end
            if pi.vendorSellPrice and pi.vendorSellPrice > 0 then
                GameTooltip:AddLine("Vendor cena: " .. NS.FormatMoney(pi.vendorSellPrice), 0.90, 0.88, 0.82, true)
            end
        end
        if extra then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(extra, 0.90, 0.76, 0.35, true)
        end
        GameTooltip:Show()
    elseif title then
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 0.90, 0.76, 0.35)
        if body then
            GameTooltip:AddLine(body, 0.91, 0.89, 0.84, true)
        end
        if extra then
            GameTooltip:AddLine(extra, 0.55, 0.51, 0.44, true)
        end
        GameTooltip:Show()
    end
end

-- =========================================================================
-- DRUHY RADEK FILTRU (ciste oddeleny od Search Baru -> NULOVE PREKRYVANI)
-- =========================================================================
local function HideSubFilters()
    for _, b in ipairs(subBtnPool) do
        b:Hide()
    end
    if mainFrame and mainFrame.filterBar then
        mainFrame.filterBar:Hide()
    end
end

local function SetSubFilters(items, activeId, onPick, rightToggles)
    HideSubFilters()
    if not mainFrame or not mainFrame.filterBar then return end
    if (not items or #items == 0) and (not rightToggles or #rightToggles == 0) then
        return
    end

    mainFrame.filterBar:Show()
    local poolIdx = 0
    local x = 0

    for _, item in ipairs(items or {}) do
        poolIdx = poolIdx + 1
        local btn = subBtnPool[poolIdx]
        if not btn then
            btn = CreateFlatButton(mainFrame.filterBar, nil, 90, 22, "", nil)
            subBtnPool[poolIdx] = btn
        end
        local w = item.width or 92
        btn:SetWidth(w)
        btn:ClearAllPoints()
        btn:SetPoint("LEFT", mainFrame.filterBar, "LEFT", x, 0)
        btn.labelText:SetText(item.label)
        SetFilterButtonSelected(btn, item.id == activeId)
        btn:SetScript("OnClick", function() onPick(item.id) end)
        btn:Show()
        x = x + w + 5
    end

    -- Prave prepinace (napr. "Zobrazit vse" a "Moje Classa/Lvl" ve Wiki)
    local rx = 0
    for _, tog in ipairs(rightToggles or {}) do
        poolIdx = poolIdx + 1
        local btn = subBtnPool[poolIdx]
        if not btn then
            btn = CreateFlatButton(mainFrame.filterBar, nil, 110, 22, "", nil)
            subBtnPool[poolIdx] = btn
        end
        local w = tog.width or 116
        btn:SetWidth(w)
        btn:ClearAllPoints()
        btn:SetPoint("RIGHT", mainFrame.filterBar, "RIGHT", -rx, 0)
        btn.labelText:SetText(tog.label)
        SetFilterButtonSelected(btn, tog.active, tog.style)
        btn:SetScript("OnClick", tog.onClick)
        btn:Show()
        rx = rx + w + 5
    end
end

-- =========================================================================
-- UNIVERZALNI SCROLLABLE CARD POOL (Talenty Roadmap s ikonami, BiS, Tahak, Search)
-- =========================================================================
local function HideAllRows()
    for _, r in ipairs(rowPool) do
        r:Hide()
        r:SetAlpha(1)
        r.hoverable = false
        r.itemId = nil
        r.tooltipTitle = nil
        r.tooltipBody = nil
        r.tooltipExtra = nil
        r.onClickFn = nil
    end
end

local function AcquireRow(index)
    local row = rowPool[index]
    if row then return row end

    row = CreateFrame("Button", nil, mainFrame.scrollChild, NS.BACKDROP_TEMPLATE)
    row:SetWidth(694)
    row:RegisterForClicks("LeftButtonUp")

    local accent = row:CreateTexture(nil, "ARTWORK")
    accent:SetWidth(3)
    accent:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -1)
    accent:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 1, 1)
    row.accentBar = accent

    local iconBox = CreateFrame("Frame", nil, row, NS.BACKDROP_TEMPLATE)
    iconBox:SetWidth(30)
    iconBox:SetHeight(30)
    iconBox:SetPoint("TOPLEFT", row, "TOPLEFT", 11, -9)
    NS.ApplyFlatBackdrop(iconBox, NS.THEME.bgInset, NS.THEME.borderGoldSoft)
    local iconTex = iconBox:CreateTexture(nil, "ARTWORK")
    iconTex:SetPoint("TOPLEFT", iconBox, "TOPLEFT", 1, -1)
    iconTex:SetPoint("BOTTOMRIGHT", iconBox, "BOTTOMRIGHT", -1, 1)
    iconBox.tex = iconTex
    iconBox:Hide()
    row.iconBox = iconBox

    local title = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", row, "TOPLEFT", 13, -9)
    title:SetWidth(515)
    title:SetJustifyH("LEFT")
    row.titleText = title

    local badge = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    badge:SetPoint("TOPRIGHT", row, "TOPRIGHT", -12, -10)
    badge:SetWidth(155)
    badge:SetJustifyH("RIGHT")
    row.badgeText = badge

    local body = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -5)
    body:SetWidth(668)
    body:SetJustifyH("LEFT")
    row.bodyText = body

    local sub = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    sub:SetPoint("TOPLEFT", body, "BOTTOMLEFT", 0, -4)
    sub:SetWidth(668)
    sub:SetJustifyH("LEFT")
    row.subText = sub

    row:SetScript("OnEnter", function(self)
        local r = self or this
        if r.hoverable then
            NS.ApplyFlatBackdrop(r, NS.THEME.bgCardHover, NS.THEME.borderGold)
        end
        ShowItemOrCustomTooltip(r, r.itemId, r.tooltipTitle, r.tooltipBody, r.tooltipExtra)
    end)

    row:SetScript("OnLeave", function(self)
        local r = self or this
        if r.hoverable then
            NS.ApplyFlatBackdrop(r, r.bgColor, r.brColor)
        end
        if GameTooltip then GameTooltip:Hide() end
    end)

    row:SetScript("OnClick", function(self)
        local r = self or this
        if r.onClickFn then r.onClickFn() end
    end)

    rowPool[index] = row
    return row
end

local function RenderFlatRows(entries)
    HideAllRows()
    local y = -2
    local count = 0

    for idx, spec in ipairs(entries) do
        count = idx
        local row = AcquireRow(idx)

        row.bgColor = spec.bg or (spec.isHeader and NS.THEME.bgActiveTab or NS.THEME.bgCard)
        row.brColor = spec.br or (spec.isHeader and NS.THEME.borderGoldSoft or NS.THEME.borderCard)
        row.hoverable = (spec.onClick ~= nil) or (spec.itemId ~= nil) or (spec.tooltipTitle ~= nil)

        NS.ApplyFlatBackdrop(row, row.bgColor, row.brColor)
        row:SetAlpha(spec.alpha or 1.0)

        if spec.accent then
            NS.SetSolidColor(row.accentBar, spec.accent[1], spec.accent[2], spec.accent[3], 1)
            row.accentBar:Show()
        else
            row.accentBar:Hide()
        end

        -- Podpora pro originalni ikonu talentu / itemu vlevo
        if spec.icon then
            SetCroppedIcon(row.iconBox.tex, spec.icon)
            NS.ApplyFlatBackdrop(row.iconBox, NS.THEME.bgInset, spec.iconBorder or NS.THEME.borderGoldSoft)
            row.iconBox:Show()
            row.titleText:ClearAllPoints()
            row.titleText:SetPoint("TOPLEFT", row, "TOPLEFT", 50, -9)
            row.titleText:SetWidth(478)
            row.bodyText:SetWidth(630)
            row.subText:SetWidth(630)
        else
            row.iconBox:Hide()
            row.titleText:ClearAllPoints()
            row.titleText:SetPoint("TOPLEFT", row, "TOPLEFT", 13, -9)
            row.titleText:SetWidth(515)
            row.bodyText:SetWidth(668)
            row.subText:SetWidth(668)
        end

        row.titleText:SetText(spec.title or "")
        row.badgeText:SetText(spec.badge or "")
        row.bodyText:SetText(spec.body or "")
        row.subText:SetText(spec.sub or "")

        row.itemId = spec.itemId
        row.tooltipTitle = spec.tooltipTitle
        row.tooltipBody = spec.tooltipBody
        row.tooltipExtra = spec.tooltipExtra
        row.onClickFn = spec.onClick

        local h = 18 + (row.titleText:GetStringHeight() or 14)
        if spec.body and spec.body ~= "" then
            h = h + 6 + (row.bodyText:GetStringHeight() or 12)
        end
        if spec.sub and spec.sub ~= "" then
            h = h + 5 + (row.subText:GetStringHeight() or 11)
        end
        if spec.icon and h < 48 then h = 48 end
        if h < 34 then h = 34 end

        row:SetHeight(h)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", mainFrame.scrollChild, "TOPLEFT", 2, y)
        row:Show()
        y = y - h - 6
    end

    if count == 0 then
        local row = AcquireRow(1)
        row.bgColor = NS.THEME.bgCard
        row.brColor = NS.THEME.borderCard
        NS.ApplyFlatBackdrop(row, row.bgColor, row.brColor)
        row.accentBar:Hide()
        row.iconBox:Hide()
        row.titleText:ClearAllPoints()
        row.titleText:SetPoint("TOPLEFT", row, "TOPLEFT", 13, -9)
        row.titleText:SetText("|cff8c8270Zadna polozka neodpovida vyhledavani nebo filtru.|r")
        row.badgeText:SetText("")
        row.bodyText:SetText("")
        row.subText:SetText("")
        row:SetHeight(40)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", mainFrame.scrollChild, "TOPLEFT", 2, -2)
        row:Show()
        y = -48
    end

    local totalH = math.abs(y) + 16
    if totalH < 460 then totalH = 460 end
    mainFrame.scrollChild:SetHeight(totalH)
    if mainFrame.scrollFrame and mainFrame.scrollFrame.SetVerticalScroll then
        mainFrame.scrollFrame:SetVerticalScroll(0)
    end
end

-- =========================================================================
-- 1. STRUKTUROVANY DASHBOARD "CO TED?"
-- =========================================================================
local function BuildAdvisorDashboard(parent)
    local dash = CreateFrame("Frame", nil, parent)
    dash:SetAllPoints(parent)

    -- 1) HORNI HERO KARTA
    local hero = CreateFrame("Frame", nil, dash, NS.BACKDROP_TEMPLATE)
    hero:SetPoint("TOPLEFT", dash, "TOPLEFT", 0, 0)
    hero:SetPoint("TOPRIGHT", dash, "TOPRIGHT", 0, 0)
    hero:SetHeight(124)
    NS.ApplyFlatBackdrop(hero, NS.THEME.bgCard, NS.THEME.borderCard)

    local heroKicker = hero:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    heroKicker:SetPoint("TOPLEFT", hero, "TOPLEFT", 14, -12)
    heroKicker:SetText("|cffe5c158RADCE 'CO TED?'  *  TVUJ DALSI KROK|r")

    local heroTitle = hero:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    heroTitle:SetPoint("TOPLEFT", heroKicker, "BOTTOMLEFT", 0, -5)
    heroTitle:SetWidth(690)
    heroTitle:SetJustifyH("LEFT")
    dash.heroTitle = heroTitle

    local heroMeta = hero:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    heroMeta:SetPoint("TOPLEFT", heroTitle, "BOTTOMLEFT", 0, -5)
    heroMeta:SetWidth(690)
    heroMeta:SetJustifyH("LEFT")
    dash.heroMeta = heroMeta

    local statBox = CreateFrame("Frame", nil, hero, NS.BACKDROP_TEMPLATE)
    statBox:SetWidth(164)
    statBox:SetHeight(42)
    statBox:SetPoint("BOTTOMLEFT", hero, "BOTTOMLEFT", 14, 10)
    NS.ApplyFlatBackdrop(statBox, NS.THEME.bgInset, NS.THEME.borderInset)

    local statNum = statBox:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    statNum:SetPoint("TOP", statBox, "TOP", 0, -5)
    dash.statNum = statNum

    local statLbl = statBox:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    statLbl:SetPoint("BOTTOM", statBox, "BOTTOM", 0, 5)
    statLbl:SetText("|cff8c8270PRE-RAID / BIS SLOTU|r")
    dash.statLbl = statLbl

    local warnBox = CreateFrame("Frame", nil, hero, NS.BACKDROP_TEMPLATE)
    warnBox:SetPoint("LEFT", statBox, "RIGHT", 10, 0)
    warnBox:SetPoint("RIGHT", hero, "RIGHT", -14, 0)
    warnBox:SetHeight(42)
    NS.ApplyFlatBackdrop(warnBox, NS.THEME.bgAmber, NS.THEME.borderAmber)
    local warnTxt = warnBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    warnTxt:SetPoint("LEFT", warnBox, "LEFT", 10, 0)
    warnTxt:SetPoint("RIGHT", warnBox, "RIGHT", -10, 0)
    warnTxt:SetJustifyH("LEFT")
    warnBox.txt = warnTxt
    warnBox:Hide()
    dash.warnBox = warnBox

    -- 2) PROSTREDNI CAST - 2 KARTY VEDLE SEBE (50% / 50%)
    local leftCard = CreateFrame("Frame", nil, dash, NS.BACKDROP_TEMPLATE)
    leftCard:SetPoint("TOPLEFT", hero, "BOTTOMLEFT", 0, -10)
    leftCard:SetWidth(355)
    leftCard:SetHeight(248)
    NS.ApplyFlatBackdrop(leftCard, NS.THEME.bgCard, NS.THEME.borderCard)

    local leftHdr = leftCard:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    leftHdr:SetPoint("TOPLEFT", leftCard, "TOPLEFT", 14, -12)
    leftHdr:SetText("|cffe5c158KAM JIT TED|r")

    local lvlBadge = CreateBadge(leftCard, NS.THEME.bgTeal, NS.THEME.borderTeal, "34d399")
    lvlBadge:SetPoint("TOPRIGHT", leftCard, "TOPRIGHT", -12, -10)
    dash.lvlBadge = lvlBadge

    local zoneInset = CreateFrame("Frame", nil, leftCard, NS.BACKDROP_TEMPLATE)
    zoneInset:SetPoint("TOPLEFT", leftCard, "TOPLEFT", 12, -36)
    zoneInset:SetPoint("TOPRIGHT", leftCard, "TOPRIGHT", -12, -36)
    zoneInset:SetHeight(72)
    NS.ApplyFlatBackdrop(zoneInset, NS.THEME.bgInset, NS.THEME.borderInset)

    local zName = zoneInset:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    zName:SetPoint("TOPLEFT", zoneInset, "TOPLEFT", 10, -8)
    zName:SetWidth(310)
    zName:SetJustifyH("LEFT")
    dash.zoneName = zName

    local zDesc = zoneInset:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    zDesc:SetPoint("TOPLEFT", zName, "BOTTOMLEFT", 0, -4)
    zDesc:SetWidth(310)
    zDesc:SetJustifyH("LEFT")
    dash.zoneDesc = zDesc

    local dungHdr = leftCard:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    dungHdr:SetPoint("TOPLEFT", zoneInset, "BOTTOMLEFT", 0, -10)
    dungHdr:SetText("|cff8c8270DOPORUCENE DUNGEONY PRO TVUJ LEVEL|r")

    dash.dungRows = {}
    for i = 1, 3 do
        local dr = CreateFrame("Frame", nil, leftCard, NS.BACKDROP_TEMPLATE)
        dr:SetHeight(22)
        dr:SetPoint("TOPLEFT", dungHdr, "BOTTOMLEFT", 0, -6 - (i - 1) * 26)
        dr:SetWidth(331)
        NS.ApplyFlatBackdrop(dr, NS.THEME.bgInset, NS.THEME.borderInset)
        local dt = dr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        dt:SetPoint("LEFT", dr, "LEFT", 9, 0)
        dt:SetWidth(312)
        dt:SetJustifyH("LEFT")
        dr.txt = dt
        dash.dungRows[i] = dr
    end

    local openMapBtn = CreateFlatButton(leftCard, nil, 331, 26, "Ukazat oblast na herni mape (M) ->", function()
        if dash.recZoneId and NS.OpenWorldMapForZone then
            NS.OpenWorldMapForZone(dash.recZoneId)
        elseif NS.OpenWorldMapContinent then
            NS.OpenWorldMapContinent(nil)
        end
    end, "gold")
    openMapBtn:SetPoint("BOTTOMLEFT", leftCard, "BOTTOMLEFT", 12, 10)

    -- Prava karta: PRVNI KUS VYBAVENI K VYMENE
    local rightCard = CreateFrame("Frame", nil, dash, NS.BACKDROP_TEMPLATE)
    rightCard:SetPoint("TOPLEFT", leftCard, "TOPRIGHT", 10, 0)
    rightCard:SetPoint("TOPRIGHT", hero, "BOTTOMRIGHT", 0, -10)
    rightCard:SetHeight(248)
    NS.ApplyFlatBackdrop(rightCard, NS.THEME.bgCard, NS.THEME.borderCard)

    local rightHdr = rightCard:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    rightHdr:SetPoint("TOPLEFT", rightCard, "TOPLEFT", 14, -12)
    rightHdr:SetText("|cffe5c158PRVNI KUS VYBAVENI K VYMENE|r")

    local checkTag = CreateBadge(rightCard, NS.THEME.bgInset, NS.THEME.borderInset, "8c8270")
    checkTag:SetPoint("TOPRIGHT", rightCard, "TOPRIGHT", -12, -10)
    checkTag:SetBadgeText("Pro tvuj level")
    dash.checkTag = checkTag

    local itemInset = CreateFrame("Button", nil, rightCard, NS.BACKDROP_TEMPLATE)
    itemInset:SetPoint("TOPLEFT", rightCard, "TOPLEFT", 12, -36)
    itemInset:SetPoint("TOPRIGHT", rightCard, "TOPRIGHT", -12, -36)
    itemInset:SetHeight(98)
    NS.ApplyFlatBackdrop(itemInset, NS.THEME.bgInset, NS.THEME.borderInset)
    dash.itemInset = itemInset

    local slotLbl = itemInset:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    slotLbl:SetPoint("TOPLEFT", itemInset, "TOPLEFT", 10, -10)
    dash.slotLbl = slotLbl

    local tierBadge = CreateBadge(itemInset, NS.THEME.bgPurple, NS.THEME.borderPurple, "d8a8ff")
    tierBadge:SetPoint("TOPRIGHT", itemInset, "TOPRIGHT", -10, -8)
    dash.tierBadge = tierBadge

    local upgHint = itemInset:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    upgHint:SetPoint("TOPLEFT", slotLbl, "BOTTOMLEFT", 0, -7)
    upgHint:SetText("|cff8c8270Doporuceny upgrade (najed mysi pro WoW tooltip):|r")

    local itemName = itemInset:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    itemName:SetPoint("TOPLEFT", upgHint, "BOTTOMLEFT", 0, -4)
    itemName:SetWidth(310)
    itemName:SetJustifyH("LEFT")
    dash.itemName = itemName

    local itemSrc = itemInset:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    itemSrc:SetPoint("TOPLEFT", itemName, "BOTTOMLEFT", 0, -5)
    itemSrc:SetWidth(310)
    itemSrc:SetJustifyH("LEFT")
    dash.itemSrc = itemSrc

    itemInset:SetScript("OnEnter", function(self)
        local b = self or this
        NS.ApplyFlatBackdrop(b, NS.THEME.bgCardHover, NS.THEME.borderGold)
        if b.itemId then
            ShowItemOrCustomTooltip(b, b.itemId, b.itemTitle, nil, "Kde pada: " .. (b.itemSource or ""))
        end
    end)
    itemInset:SetScript("OnLeave", function(self)
        local b = self or this
        NS.ApplyFlatBackdrop(b, NS.THEME.bgInset, NS.THEME.borderInset)
        if GameTooltip then GameTooltip:Hide() end
    end)
    itemInset:SetScript("OnClick", function()
        uiState.activeTab = "gear"
        NS.RefreshMainWindow()
    end)

    local upgReason = rightCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    upgReason:SetPoint("TOPLEFT", itemInset, "BOTTOMLEFT", 2, -12)
    upgReason:SetWidth(326)
    upgReason:SetJustifyH("LEFT")
    dash.upgReason = upgReason

    local openGearBtn = CreateFlatButton(rightCard, nil, 160, 26, "Otevrit BiS Checklist", function()
        uiState.activeTab = "gear"
        NS.RefreshMainWindow()
    end)
    openGearBtn:SetPoint("BOTTOMLEFT", rightCard, "BOTTOMLEFT", 12, 10)

    local openSheetBtn = CreateFlatButton(rightCard, nil, 160, 26, "Otevrit Tahak", function()
        uiState.activeTab = "cheatsheet"
        NS.RefreshMainWindow()
    end)
    openSheetBtn:SetPoint("BOTTOMRIGHT", rightCard, "BOTTOMRIGHT", -12, 10)

    -- 3) SPODNI KARTA: NA CO SE ZAMERIT
    local focusCard = CreateFrame("Frame", nil, dash, NS.BACKDROP_TEMPLATE)
    focusCard:SetPoint("TOPLEFT", leftCard, "BOTTOMLEFT", 0, -10)
    focusCard:SetPoint("BOTTOMRIGHT", dash, "BOTTOMRIGHT", 0, 0)
    NS.ApplyFlatBackdrop(focusCard, NS.THEME.bgCard, NS.THEME.borderCard)

    local focusHdr = focusCard:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    focusHdr:SetPoint("TOPLEFT", focusCard, "TOPLEFT", 14, -10)
    dash.focusHdr = focusHdr

    local focusBody = focusCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    focusBody:SetPoint("TOPLEFT", focusHdr, "BOTTOMLEFT", 0, -6)
    focusBody:SetWidth(692)
    focusBody:SetJustifyH("LEFT")
    dash.focusBody = focusBody

    return dash
end

local function RefreshAdvisorDashboard()
    local dash = mainFrame.dashboardFrame
    local adv = NS.GetProgressionAdvice()
    local p = adv.player
    local clsInfo = NS.GetClassInfo(p.class)
    local clsCol = NS.CLASS_COLORS[p.class] or "ffffff"

    dash.recZoneId = adv.recZone and adv.recZone.id or nil

    dash.heroTitle:SetText("|cffe8e2d5" .. string.upper(adv.milestone.title) .. "|r")
    dash.heroMeta:SetText(
        "|cff8c8270Postava:|r |cff" .. clsCol .. p.name .. "|r (" .. clsInfo.name .. " Lvl " .. p.level .. ", " .. (p.faction or "Neutral") .. ")"
            .. "   |cff8c8270*   Zona:|r |cffe8e2d5" .. p.zone .. "|r"
            .. "   |cff8c8270*   Build:|r |cffe5c158" .. adv.build.title .. "|r"
    )
    if p.level < 50 then
        dash.statNum:SetText("|cff34d399Lvl " .. p.level .. " / 60|r")
        if dash.statLbl then dash.statLbl:SetText("|cff8c8270POSTUP LEVELINGU|r") end
    else
        dash.statNum:SetText("|cffe8e2d5" .. adv.doneCount .. " / " .. adv.totalCount .. "|r")
        if dash.statLbl then dash.statLbl:SetText("|cff8c8270PRE-RAID / BIS SLOTU|r") end
    end

    if adv.warning then
        NS.ApplyFlatBackdrop(dash.warnBox, NS.THEME.bgAmber, NS.THEME.borderAmber)
        dash.warnBox.txt:SetText("|cfffbbf24POZOR:|r |cffe8e2d5" .. adv.warning .. "|r")
        dash.warnBox:Show()
    elseif adv.stayInCurrent then
        NS.ApplyFlatBackdrop(dash.warnBox, NS.THEME.bgTeal, NS.THEME.borderTeal)
        dash.warnBox.txt:SetText("|cff34d399IDEALNI ZONA:|r |cffe8e2d5Jsi primo v idealni lokaci pro Lvl " .. p.level .. " (" .. p.faction .. "). Pokracuj zde!|r")
        dash.warnBox:Show()
    else
        NS.ApplyFlatBackdrop(dash.warnBox, NS.THEME.bgInset, NS.THEME.borderGoldSoft)
        dash.warnBox.txt:SetText("|cffe5c158TIP PRO NOVACKY:|r |cffb5aa97Klikni nahore na 'Jak zacit?' nebo stiskni M pro barevne levely zon na mape.|r")
        dash.warnBox:Show()
    end

    dash.lvlBadge:SetBadgeText("Lvl " .. adv.recZone.minLvl .. "-" .. adv.recZone.maxLvl)
    local foreverTag = adv.recZone.isForever and "  |cffe5c158[FOREVER]|r" or ""
    local verTag = (adv.recZone.verified == false) and "  |cff8c8270[Orientacni]|r" or ""
    local stayTag = adv.stayInCurrent and "  |cff34d399[ZUSTAN ZDE]|r" or ""
    dash.zoneName:SetText("|cffe8e2d5" .. string.upper(adv.recZone.name) .. "|r" .. foreverTag .. verTag .. stayTag)
    dash.zoneDesc:SetText("|cffb5aa97" .. adv.recZone.summary .. "|r")

    local dungs = adv.recDungeons or adv.milestone.dungeons or {}
    for i = 1, 3 do
        local dr = dash.dungRows[i]
        if dungs[i] then
            dr.txt:SetText("|cffe5c158*|r  |cffe8e2d5" .. dungs[i] .. "|r")
            dr:Show()
        else
            dr:Hide()
        end
    end

    if adv.topUpgrade then
        local u = adv.topUpgrade
        dash.slotLbl:SetText("|cff8c8270SLOT:|r  |cffe8e2d5" .. string.upper(u.slotGuide.slotCs) .. "|r")
        if u.tier == "leveling" then
            NS.ApplyFlatBackdrop(dash.tierBadge, NS.THEME.bgTeal, NS.THEME.borderTeal)
            dash.tierBadge.colorHex = "34d399"
            dash.tierBadge:SetBadgeText("LEVELING CIL")
            if dash.checkTag then dash.checkTag:SetBadgeText("Pro Lvl " .. p.level) end
            dash.itemName:SetText("|cff38bdf8" .. string.upper(u.item.name) .. "|r")
        else
            NS.ApplyFlatBackdrop(dash.tierBadge, NS.THEME.bgPurple, NS.THEME.borderPurple)
            dash.tierBadge.colorHex = "d8a8ff"
            dash.tierBadge:SetBadgeText(u.tier == "bis" and "RAID BIS CIL" or "PRE-RAID CIL")
            if dash.checkTag then dash.checkTag:SetBadgeText("Dle checklistu") end
            dash.itemName:SetText("|cffa335ee" .. string.upper(u.item.name) .. "|r")
        end
        dash.itemSrc:SetText("|cffe5c158Kde pada:|r |cffe8e2d5" .. u.item.src .. "|r")
        dash.upgReason:SetText("|cffb5aa97" .. u.reason .. "|r")
        dash.itemInset.itemId = u.item.id
        dash.itemInset.itemTitle = u.item.name
        dash.itemInset.itemSource = u.item.src
    else
        dash.slotLbl:SetText("|cff34d399VSE SPLNENO!|r")
        NS.ApplyFlatBackdrop(dash.tierBadge, NS.THEME.bgTeal, NS.THEME.borderTeal)
        dash.tierBadge.colorHex = "34d399"
        dash.tierBadge:SetBadgeText("FULL BIS")
        dash.itemName:SetText("|cff34d399Vsechny sloty checklistu jsou hotove!|r")
        dash.itemSrc:SetText("|cffe5c158Gratulace - jsi pripraven na nejtezsi WoW Forever raidy.|r")
        dash.upgReason:SetText("|cffb5aa97Muzes prepnout na Tahak pro kontrolu buffu a rotace.|r")
        dash.itemInset.itemId = nil
    end

    local ms = adv.milestone or { minLvl = 1, maxLvl = 60, title = "Leveling & Pruvodce", tips = {} }
    dash.focusHdr:SetText("|cffe5c158NA CO SE ZAMERIT (LEVEL " .. tostring(ms.minLvl or 1) .. "-" .. tostring(ms.maxLvl or 60) .. ")|r")
    local focusList = (type(ms.tips) == "table" and ms.tips) or (type(ms.focus) == "table" and ms.focus) or {}
    local focusJoined = NS.SafeConcat(focusList, "\n*  ")
    if focusJoined == "" then
        focusJoined = "Pokracuj v questech ve sve doporucene zone."
    end
    dash.focusBody:SetText("|cffe8e2d5*  " .. focusJoined .. "|r")
end

-- =========================================================================
-- 2. INTERAKTIVNI MASTER-DETAIL WIKI (Levy kompaktni seznam + Pravy detail)
-- =========================================================================
local function WikiClassMatches(entry, playerClass)
    if not entry.classes then return true end
    for _, c in ipairs(entry.classes) do
        if c == playerClass then return true end
    end
    return false
end

local function WikiFactionAllowed(entry, playerFaction)
    if uiState.wikiShowAllFactions then return true end
    if not entry.faction or entry.faction == "Both" or playerFaction == "Neutral" then
        return true
    end
    return entry.faction == playerFaction
end

local function BuildWikiMasterDetail(parent)
    local wf = CreateFrame("Frame", nil, parent)
    wf:SetAllPoints(parent)

    -- LEVY SLOUPEC (cca 34% sirky = 248px): kompaktni seznam clanku
    local leftPane = CreateFrame("Frame", nil, wf, NS.BACKDROP_TEMPLATE)
    leftPane:SetPoint("TOPLEFT", wf, "TOPLEFT", 0, 0)
    leftPane:SetPoint("BOTTOMLEFT", wf, "BOTTOMLEFT", 0, 0)
    leftPane:SetWidth(248)
    NS.ApplyFlatBackdrop(leftPane, NS.THEME.bgInset, NS.THEME.borderCard)

    local listScroll = CreateFrame("ScrollFrame", "VoxCodexWikiListScroll", leftPane, "UIPanelScrollFrameTemplate")
    listScroll:SetPoint("TOPLEFT", leftPane, "TOPLEFT", 4, -4)
    listScroll:SetPoint("BOTTOMRIGHT", leftPane, "BOTTOMRIGHT", -24, 4)

    local listChild = CreateFrame("Frame", nil, listScroll)
    listChild:SetWidth(218)
    listChild:SetHeight(440)
    listScroll:SetScrollChild(listChild)

    wf.listScroll = listScroll
    wf.listChild = listChild

    -- PRAVY SLOUPEC (cca 66% sirky = 464px): detail vybraneho clanku
    local rightPane = CreateFrame("Frame", nil, wf, NS.BACKDROP_TEMPLATE)
    rightPane:SetPoint("TOPLEFT", leftPane, "TOPRIGHT", 8, 0)
    rightPane:SetPoint("BOTTOMRIGHT", wf, "BOTTOMRIGHT", 0, 0)
    NS.ApplyFlatBackdrop(rightPane, NS.THEME.bgCard, NS.THEME.borderCard)

    local detScroll = CreateFrame("ScrollFrame", "VoxCodexWikiDetailScroll", rightPane, "UIPanelScrollFrameTemplate")
    detScroll:SetPoint("TOPLEFT", rightPane, "TOPLEFT", 10, -10)
    detScroll:SetPoint("BOTTOMRIGHT", rightPane, "BOTTOMRIGHT", -26, 10)

    local detChild = CreateFrame("Frame", nil, detScroll)
    detChild:SetWidth(426)
    detChild:SetHeight(460)
    detScroll:SetScrollChild(detChild)

    wf.detScroll = detScroll
    wf.detChild = detChild

    -- Detail Header (ikona + nazev + badges + tlacitko Ukazat na mape)
    local dHdr = CreateFrame("Frame", nil, detChild, NS.BACKDROP_TEMPLATE)
    dHdr:SetPoint("TOPLEFT", detChild, "TOPLEFT", 0, 0)
    dHdr:SetWidth(424)
    dHdr:SetHeight(64)
    NS.ApplyFlatBackdrop(dHdr, NS.THEME.bgActiveTab, NS.THEME.borderGoldSoft)
    wf.dHdr = dHdr

    local dIconBox = CreateFrame("Frame", nil, dHdr, NS.BACKDROP_TEMPLATE)
    dIconBox:SetWidth(36)
    dIconBox:SetHeight(36)
    dIconBox:SetPoint("LEFT", dHdr, "LEFT", 10, 0)
    NS.ApplyFlatBackdrop(dIconBox, NS.THEME.bgInset, NS.THEME.borderGold)
    local dIcon = dIconBox:CreateTexture(nil, "ARTWORK")
    dIcon:SetPoint("TOPLEFT", dIconBox, "TOPLEFT", 1, -1)
    dIcon:SetPoint("BOTTOMRIGHT", dIconBox, "BOTTOMRIGHT", -1, 1)
    wf.dIcon = dIcon

    local dTitle = dHdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    dTitle:SetPoint("TOPLEFT", dIconBox, "TOPRIGHT", 10, 0)
    dTitle:SetWidth(250)
    dTitle:SetJustifyH("LEFT")
    wf.dTitle = dTitle

    local dMeta = dHdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    dMeta:SetPoint("TOPLEFT", dTitle, "BOTTOMLEFT", 0, -5)
    dMeta:SetWidth(250)
    dMeta:SetJustifyH("LEFT")
    wf.dMeta = dMeta

    local mapBtn = CreateFlatButton(dHdr, nil, 114, 24, "Ukazat na mape", function()
        if wf.curZoneId and NS.OpenWorldMapForZone then
            NS.OpenWorldMapForZone(wf.curZoneId)
        end
    end, "gold")
    mapBtn:SetPoint("RIGHT", dHdr, "RIGHT", -8, 0)
    wf.mapBtn = mapBtn

    -- Klikatelny / Hoverable Item Box (pro Wiki clanky s itemId -> WoW GameTooltip!)
    local itemBox = CreateFrame("Button", nil, detChild, NS.BACKDROP_TEMPLATE)
    itemBox:SetWidth(424)
    itemBox:SetHeight(48)
    NS.ApplyFlatBackdrop(itemBox, NS.THEME.bgInset, NS.THEME.borderPurple)
    local itemTitle = itemBox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    itemTitle:SetPoint("TOPLEFT", itemBox, "TOPLEFT", 12, -8)
    itemTitle:SetWidth(400)
    itemTitle:SetJustifyH("LEFT")
    itemBox.titleTxt = itemTitle
    local itemSub = itemBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    itemSub:SetPoint("TOPLEFT", itemTitle, "BOTTOMLEFT", 0, -4)
    itemSub:SetWidth(400)
    itemSub:SetJustifyH("LEFT")
    itemBox.subTxt = itemSub
    itemBox:SetScript("OnEnter", function(self)
        local b = self or this
        NS.ApplyFlatBackdrop(b, NS.THEME.bgCardHover, NS.THEME.borderGold)
        if b.itemId then
            ShowItemOrCustomTooltip(b, b.itemId, b.itemName, nil, b.itemSrc)
        end
    end)
    itemBox:SetScript("OnLeave", function(self)
        local b = self or this
        NS.ApplyFlatBackdrop(b, NS.THEME.bgInset, NS.THEME.borderPurple)
        if GameTooltip then GameTooltip:Hide() end
    end)
    wf.itemBox = itemBox

    -- 4 strukturovane sekce detailu (Prehled, Klicove questy/itemy, Tipy, Varovani)
    local function MakeDetailCard(accentRgb, titleHex, titleLabel)
        local c = CreateFrame("Frame", nil, detChild, NS.BACKDROP_TEMPLATE)
        c:SetWidth(424)
        NS.ApplyFlatBackdrop(c, NS.THEME.bgInset, NS.THEME.borderInset)

        local bar = c:CreateTexture(nil, "ARTWORK")
        bar:SetWidth(3)
        bar:SetPoint("TOPLEFT", c, "TOPLEFT", 1, -1)
        bar:SetPoint("BOTTOMLEFT", c, "BOTTOMLEFT", 1, 1)
        NS.SetSolidColor(bar, accentRgb[1], accentRgb[2], accentRgb[3], 1)

        local hdr = c:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        hdr:SetPoint("TOPLEFT", c, "TOPLEFT", 12, -8)
        hdr:SetText("|cff" .. titleHex .. titleLabel .. "|r")

        local body = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        body:SetPoint("TOPLEFT", hdr, "BOTTOMLEFT", 0, -5)
        body:SetWidth(398)
        body:SetJustifyH("LEFT")
        c.body = body
        return c
    end

    wf.secOverview   = MakeDetailCard({ 0.83, 0.69, 0.22 }, "e5c158", "PREHLED")
    wf.secHighlights = MakeDetailCard({ 0.64, 0.21, 0.93 }, "d8a8ff", "KLICOVE QUESTY / ITEMY / ZDROJ")
    wf.secTips       = MakeDetailCard({ 0.20, 0.83, 0.60 }, "34d399", "TIPY PRO HRANI")
    wf.secWarnings   = MakeDetailCard({ 0.90, 0.27, 0.27 }, "f87171", "VAROVANI / NA CO SI DAT POZOR")

    return wf
end

local function AcquireWikiListBtn(idx)
    local btn = wikiListPool[idx]
    if btn then return btn end

    btn = CreateFrame("Button", nil, mainFrame.wikiFrame.listChild, NS.BACKDROP_TEMPLATE)
    btn:SetWidth(214)
    btn:SetHeight(32)
    btn:RegisterForClicks("LeftButtonUp")

    local ico = btn:CreateTexture(nil, "ARTWORK")
    ico:SetWidth(18)
    ico:SetHeight(18)
    ico:SetPoint("LEFT", btn, "LEFT", 6, 0)
    btn.ico = ico

    local lvl = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lvl:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
    lvl:SetWidth(42)
    lvl:SetJustifyH("RIGHT")
    btn.lvlTxt = lvl

    local title = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    title:SetPoint("LEFT", ico, "RIGHT", 6, 0)
    title:SetPoint("RIGHT", lvl, "LEFT", -4, 0)
    title:SetJustifyH("LEFT")
    btn.titleTxt = title

    btn:SetScript("OnEnter", function(self)
        local b = self or this
        if not b.isSelected then
            NS.ApplyFlatBackdrop(b, NS.THEME.bgCardHover, NS.THEME.borderGoldSoft)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        local b = self or this
        if not b.isSelected then
            NS.ApplyFlatBackdrop(b, b.baseBg, b.baseBr)
        end
    end)

    wikiListPool[idx] = btn
    return btn
end

local function RenderWikiDetailPane(entry)
    local wf = mainFrame.wikiFrame
    if not entry then
        wf.dTitle:SetText("|cff8c8270Vyber clanek ze seznamu vlevo.|r")
        wf.dMeta:SetText("")
        wf.mapBtn:Hide()
        wf.itemBox:Hide()
        wf.secOverview:Hide()
        wf.secHighlights:Hide()
        wf.secTips:Hide()
        wf.secWarnings:Hide()
        return
    end

    SetCroppedIcon(wf.dIcon, entry.icon)
    wf.dTitle:SetText("|cffe5c158" .. entry.title .. "|r")

    local facTxt = (entry.faction == "Both" or not entry.faction) and "Obe frakce" or entry.faction
    local lvlTxt = (entry.minLvl and entry.maxLvl) and ("Lvl " .. entry.minLvl .. "-" .. entry.maxLvl) or "Lvl 1-60"
    local verStr = ""
    if entry.zoneId and NS.FindZoneById then
        local zObj = NS.FindZoneById(entry.zoneId)
        if zObj then
            verStr = (zObj.verified == true)
                and "   |cff8c8270*|r   |cff34d399[Overeno na Forever]|r"
                or "   |cff8c8270*|r   |cff8c8270[Orientacni]|r"
        end
    end
    wf.dMeta:SetText("|cff34d399" .. lvlTxt .. "|r   |cff8c8270*|r   |cffe8e2d5" .. facTxt .. "|r" .. verStr)

    wf.curZoneId = entry.zoneId
    if entry.zoneId then
        wf.mapBtn:Show()
        wf.dTitle:SetWidth(240)
    else
        wf.mapBtn:Hide()
        wf.dTitle:SetWidth(356)
    end

    local y = -74

    -- Volitelna karta itemu s nativnim WoW tooltipem
    if entry.itemId then
        wf.itemBox.itemId = entry.itemId
        wf.itemBox.itemName = entry.title
        wf.itemBox.itemSrc = entry.source or ""
        wf.itemBox.titleTxt:SetText("|cffa335ee[" .. entry.title .. "]|r  |cff8c8270(najed mysi pro WoW tooltip)|r")
        wf.itemBox.subTxt:SetText("|cffe5c158Zdroj:|r |cffe8e2d5" .. (entry.source or "Herni drop / quest") .. "|r")
        wf.itemBox:ClearAllPoints()
        wf.itemBox:SetPoint("TOPLEFT", wf.detChild, "TOPLEFT", 0, y)
        wf.itemBox:Show()
        y = y - 56
    else
        wf.itemBox:Hide()
    end

    local function PlaceSection(card, text)
        if text and text ~= "" then
            card.body:SetText("|cffe8e2d5" .. text .. "|r")
            local h = 28 + (card.body:GetStringHeight() or 16)
            if h < 44 then h = 44 end
            card:SetHeight(h)
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", wf.detChild, "TOPLEFT", 0, y)
            card:Show()
            y = y - h - 8
        else
            card:Hide()
        end
    end

    PlaceSection(wf.secOverview, entry.summary)
    PlaceSection(wf.secHighlights, entry.highlights or entry.source)
    PlaceSection(wf.secTips, entry.tips)
    PlaceSection(wf.secWarnings, entry.warnings)

    local totalH = math.abs(y) + 12
    if totalH < 430 then totalH = 430 end
    wf.detChild:SetHeight(totalH)
    if wf.detScroll and wf.detScroll.SetVerticalScroll then
        wf.detScroll:SetVerticalScroll(0)
    end
end

local function RenderWikiTab()
    local p = NS.GetDisplayPlayer()

    -- Druhy radek filtru (kategorie vlevo + frakce & Moje Classa vpravo -> nulove prekryvani!)
    SetSubFilters({
        { id = "zones",   label = "Zony (1-60)",   width = 96 },
        { id = "gear",    label = "Zbrane & Gear", width = 104 },
        { id = "builds",  label = "Buildy",        width = 68 },
        { id = "forever", label = "Forever",       width = 74 },
    }, uiState.wikiCat, function(id)
        uiState.wikiCat = id
        uiState.selectedWikiId = nil
        NS.RefreshMainWindow()
    end, {
        {
            label = uiState.wikiMatchMe and "[X] Moje Classa" or "Moje Classa",
            width = 110,
            active = uiState.wikiMatchMe,
            style = "teal",
            onClick = function()
                uiState.wikiMatchMe = not uiState.wikiMatchMe
                NS.RefreshMainWindow()
            end,
        },
        {
            label = uiState.wikiShowAllFactions and "[X] Zobrazit vse" or "Zobrazit vse",
            width = 110,
            active = uiState.wikiShowAllFactions,
            style = "gold",
            onClick = function()
                uiState.wikiShowAllFactions = not uiState.wikiShowAllFactions
                NS.RefreshMainWindow()
            end,
        },
    })

    local filtered = {}
    for _, entry in ipairs(NS.WikiDB or {}) do
        if entry.category == uiState.wikiCat and WikiFactionAllowed(entry, p.faction) then
            local okMatch = true
            if uiState.wikiMatchMe then
                local clsOk = WikiClassMatches(entry, p.class)
                local lvlOk = (not entry.minLvl) or (p.level >= (entry.minLvl - 4) and p.level <= (entry.maxLvl + 6))
                okMatch = clsOk and lvlOk
            end
            if okMatch then
                table.insert(filtered, entry)
            end
        end
    end

    -- Zvol vychozi clanek (pokud predchozi neni ve vyfiltrovanem seznamu)
    local selectedEntry = nil
    for _, e in ipairs(filtered) do
        if e.id == uiState.selectedWikiId then
            selectedEntry = e
            break
        end
    end
    if not selectedEntry and filtered[1] then
        -- Preferuj prvni clanek odpovidajici aktualnimu levelu hrace
        for _, e in ipairs(filtered) do
            if e.minLvl and p.level >= e.minLvl and p.level <= (e.maxLvl or 60) then
                selectedEntry = e
                break
            end
        end
        selectedEntry = selectedEntry or filtered[1]
        uiState.selectedWikiId = selectedEntry.id
    end

    for _, b in ipairs(wikiListPool) do b:Hide() end

    local y = -2
    for idx, entry in ipairs(filtered) do
        local btn = AcquireWikiListBtn(idx)
        local isSel = (selectedEntry and selectedEntry.id == entry.id)
        btn.isSelected = isSel

        local isIdeal = entry.minLvl and (p.level >= entry.minLvl and p.level <= (entry.maxLvl or 60))
        btn.baseBg = isIdeal and { 0.05, 0.12, 0.09, 0.96 } or NS.THEME.bgCard
        btn.baseBr = isIdeal and NS.THEME.borderTeal or NS.THEME.borderInset

        if isSel then
            NS.ApplyFlatBackdrop(btn, NS.THEME.bgActiveTab, NS.THEME.borderGold)
        else
            NS.ApplyFlatBackdrop(btn, btn.baseBg, btn.baseBr)
        end

        SetCroppedIcon(btn.ico, entry.icon)

        local shortTitle = entry.title
        if string.len(shortTitle) > 22 then
            shortTitle = string.sub(shortTitle, 1, 20) .. ".."
        end
        btn.titleTxt:SetText((isSel and "|cffe5c158" or "|cffe8e2d5") .. shortTitle .. "|r")

        local lvlCol = isIdeal and "34d399" or "8c8270"
        local lvlStr = (entry.minLvl and entry.maxLvl) and (entry.minLvl .. "-" .. entry.maxLvl) or "1-60"
        btn.lvlTxt:SetText("|cff" .. lvlCol .. lvlStr .. "|r")

        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", mainFrame.wikiFrame.listChild, "TOPLEFT", 2, y)
        btn:SetScript("OnClick", function()
            uiState.selectedWikiId = entry.id
            NS.RefreshMainWindow()
        end)
        btn:Show()
        y = y - 36
    end

    local totalH = math.abs(y) + 12
    if totalH < 430 then totalH = 430 end
    mainFrame.wikiFrame.listChild:SetHeight(totalH)

    RenderWikiDetailPane(selectedEntry)
end

-- =========================================================================
-- 3. INTERAKTIVNI "CLASSY & SPECY" (Lista 9 ikon + 3 Spec karty + Profil)
-- =========================================================================
local function BuildClassesPanel(parent)
    local cf = CreateFrame("Frame", nil, parent)
    cf:SetAllPoints(parent)

    -- 1) HORNI KOMPAKTNI LISTA 9 IKON CLASS
    local iconBar = CreateFrame("Frame", nil, cf, NS.BACKDROP_TEMPLATE)
    iconBar:SetPoint("TOPLEFT", cf, "TOPLEFT", 0, 0)
    iconBar:SetPoint("TOPRIGHT", cf, "TOPRIGHT", 0, 0)
    iconBar:SetHeight(56)
    NS.ApplyFlatBackdrop(iconBar, NS.THEME.bgInset, NS.THEME.borderCard)

    local btnW = 74
    local gap = 5
    for idx, cls in ipairs(NS.Data.Classes) do
        local b = CreateFrame("Button", nil, iconBar, NS.BACKDROP_TEMPLATE)
        b:SetWidth(btnW)
        b:SetHeight(44)
        b:SetPoint("LEFT", iconBar, "LEFT", 7 + (idx - 1) * (btnW + gap), 0)
        NS.ApplyFlatBackdrop(b, NS.THEME.bgCard, NS.THEME.borderInset)

        local ico = b:CreateTexture(nil, "ARTWORK")
        ico:SetWidth(20)
        ico:SetHeight(20)
        ico:SetPoint("TOP", b, "TOP", 0, -5)
        SetCroppedIcon(ico, cls.icon)
        b.ico = ico

        local lbl = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        lbl:SetPoint("BOTTOM", b, "BOTTOM", 0, 4)
        local col = NS.CLASS_COLORS[cls.id] or "ffffff"
        lbl:SetText("|cff" .. col .. (cls.short or cls.name) .. "|r")
        b.lbl = lbl
        b.classId = cls.id

        b:SetScript("OnEnter", function(self)
            local t = self or this
            if not t.isSelected then
                NS.ApplyFlatBackdrop(t, NS.THEME.bgCardHover, NS.THEME.borderGoldSoft)
            end
            ShowItemOrCustomTooltip(t, nil, cls.name .. " (" .. cls.nameCs .. ")", cls.roles .. " * " .. cls.armor, "Obtiznost: " .. cls.difficulty)
        end)
        b:SetScript("OnLeave", function(self)
            local t = self or this
            if not t.isSelected then
                NS.ApplyFlatBackdrop(t, NS.THEME.bgCard, NS.THEME.borderInset)
            end
            if GameTooltip then GameTooltip:Hide() end
        end)
        b:SetScript("OnClick", function()
            uiState.selectedClassId = cls.id
            uiState.selectedSpecId = nil
            NS.RefreshMainWindow()
        end)
        classBtnPool[idx] = b
    end

    -- 2) HLAVICKA VYBRANE CLASSY
    local clsBanner = CreateFrame("Frame", nil, cf, NS.BACKDROP_TEMPLATE)
    clsBanner:SetPoint("TOPLEFT", iconBar, "BOTTOMLEFT", 0, -8)
    clsBanner:SetPoint("TOPRIGHT", iconBar, "BOTTOMRIGHT", 0, -8)
    clsBanner:SetHeight(46)
    NS.ApplyFlatBackdrop(clsBanner, NS.THEME.bgCard, NS.THEME.borderCard)

    local cbTitle = clsBanner:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    cbTitle:SetPoint("TOPLEFT", clsBanner, "TOPLEFT", 12, -8)
    cf.cbTitle = cbTitle

    local cbBadge = clsBanner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cbBadge:SetPoint("TOPRIGHT", clsBanner, "TOPRIGHT", -12, -9)
    cf.cbBadge = cbBadge

    local cbSummary = clsBanner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cbSummary:SetPoint("TOPLEFT", cbTitle, "BOTTOMLEFT", 0, -4)
    cbSummary:SetWidth(694)
    cbSummary:SetJustifyH("LEFT")
    cf.cbSummary = cbSummary

    -- 3) 3 KARTY / ZALOZKY PRO SPECY
    local specRow = CreateFrame("Frame", nil, cf)
    specRow:SetPoint("TOPLEFT", clsBanner, "BOTTOMLEFT", 0, -8)
    specRow:SetPoint("TOPRIGHT", clsBanner, "BOTTOMRIGHT", 0, -8)
    specRow:SetHeight(52)

    local specW = 234
    for i = 1, 3 do
        local sb = CreateFrame("Button", nil, specRow, NS.BACKDROP_TEMPLATE)
        sb:SetWidth(specW)
        sb:SetHeight(52)
        sb:SetPoint("LEFT", specRow, "LEFT", (i - 1) * (specW + 9), 0)
        NS.ApplyFlatBackdrop(sb, NS.THEME.bgCard, NS.THEME.borderCard)

        local sIcoBox = CreateFrame("Frame", nil, sb, NS.BACKDROP_TEMPLATE)
        sIcoBox:SetWidth(30)
        sIcoBox:SetHeight(30)
        sIcoBox:SetPoint("LEFT", sb, "LEFT", 10, 0)
        NS.ApplyFlatBackdrop(sIcoBox, NS.THEME.bgInset, NS.THEME.borderGoldSoft)
        local sIco = sIcoBox:CreateTexture(nil, "ARTWORK")
        sIco:SetPoint("TOPLEFT", sIcoBox, "TOPLEFT", 1, -1)
        sIco:SetPoint("BOTTOMRIGHT", sIcoBox, "BOTTOMRIGHT", -1, 1)
        sb.ico = sIco

        local sName = sb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        sName:SetPoint("TOPLEFT", sIcoBox, "TOPRIGHT", 10, -1)
        sName:SetWidth(174)
        sName:SetJustifyH("LEFT")
        sb.nameTxt = sName

        local sRole = sb:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        sRole:SetPoint("TOPLEFT", sName, "BOTTOMLEFT", 0, -3)
        sRole:SetWidth(174)
        sRole:SetJustifyH("LEFT")
        sb.roleTxt = sRole

        sb:SetScript("OnEnter", function(self)
            local t = self or this
            if not t.isSelected then
                NS.ApplyFlatBackdrop(t, NS.THEME.bgCardHover, NS.THEME.borderGoldSoft)
            end
        end)
        sb:SetScript("OnLeave", function(self)
            local t = self or this
            if not t.isSelected then
                NS.ApplyFlatBackdrop(t, NS.THEME.bgCard, NS.THEME.borderCard)
            end
        end)

        specBtnPool[i] = sb
    end

    -- 4) DETAIL VYBRANEHO SPECU (Styl hrani, Plusy/Minusy, Klicove staty, Tipy)
    local styleCard = CreateFrame("Frame", nil, cf, NS.BACKDROP_TEMPLATE)
    styleCard:SetPoint("TOPLEFT", specRow, "BOTTOMLEFT", 0, -8)
    styleCard:SetPoint("TOPRIGHT", specRow, "BOTTOMRIGHT", 0, -8)
    styleCard:SetHeight(56)
    NS.ApplyFlatBackdrop(styleCard, NS.THEME.bgCard, NS.THEME.borderCard)
    local stHdr = styleCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    stHdr:SetPoint("TOPLEFT", styleCard, "TOPLEFT", 12, -8)
    stHdr:SetText("|cffe5c158STYL HRANI|r")
    local stBody = styleCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    stBody:SetPoint("TOPLEFT", stHdr, "BOTTOMLEFT", 0, -4)
    stBody:SetWidth(694)
    stBody:SetJustifyH("LEFT")
    cf.stBody = stBody

    -- Plusy (+) a Minusy (-) vedle sebe
    local prosCard = CreateFrame("Frame", nil, cf, NS.BACKDROP_TEMPLATE)
    prosCard:SetPoint("TOPLEFT", styleCard, "BOTTOMLEFT", 0, -8)
    prosCard:SetWidth(355)
    prosCard:SetHeight(112)
    NS.ApplyFlatBackdrop(prosCard, NS.THEME.bgInset, NS.THEME.borderTeal)
    local pHdr = prosCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    pHdr:SetPoint("TOPLEFT", prosCard, "TOPLEFT", 12, -8)
    pHdr:SetText("|cff34d399PLUSY (+)|r")
    local pBody = prosCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pBody:SetPoint("TOPLEFT", pHdr, "BOTTOMLEFT", 0, -5)
    pBody:SetWidth(330)
    pBody:SetJustifyH("LEFT")
    cf.prosBody = pBody

    local consCard = CreateFrame("Frame", nil, cf, NS.BACKDROP_TEMPLATE)
    consCard:SetPoint("TOPLEFT", prosCard, "TOPRIGHT", 10, 0)
    consCard:SetPoint("TOPRIGHT", styleCard, "BOTTOMRIGHT", 0, -8)
    consCard:SetHeight(112)
    NS.ApplyFlatBackdrop(consCard, NS.THEME.bgInset, NS.THEME.borderDanger)
    local cHdr = consCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    cHdr:SetPoint("TOPLEFT", consCard, "TOPLEFT", 12, -8)
    cHdr:SetText("|cffef4444MINUSY (-)|r")
    local cBody = consCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cBody:SetPoint("TOPLEFT", cHdr, "BOTTOMLEFT", 0, -5)
    cBody:SetWidth(330)
    cBody:SetJustifyH("LEFT")
    cf.consBody = cBody

    -- Klicove staty
    local statCard = CreateFrame("Frame", nil, cf, NS.BACKDROP_TEMPLATE)
    statCard:SetPoint("TOPLEFT", prosCard, "BOTTOMLEFT", 0, -8)
    statCard:SetPoint("TOPRIGHT", consCard, "BOTTOMRIGHT", 0, -8)
    statCard:SetHeight(44)
    NS.ApplyFlatBackdrop(statCard, NS.THEME.bgActiveTab, NS.THEME.borderGoldSoft)
    local statHdr = statCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    statHdr:SetPoint("TOPLEFT", statCard, "TOPLEFT", 12, -7)
    statHdr:SetText("|cffe5c158KLICOVE STATY (PRIORITA)|r")
    local statBody = statCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statBody:SetPoint("TOPLEFT", statHdr, "BOTTOMLEFT", 0, -4)
    statBody:SetWidth(694)
    statBody:SetJustifyH("LEFT")
    cf.statBody = statBody

    -- 2-3 nejdulezitejsi tipy
    local tipCard = CreateFrame("Frame", nil, cf, NS.BACKDROP_TEMPLATE)
    tipCard:SetPoint("TOPLEFT", statCard, "BOTTOMLEFT", 0, -8)
    tipCard:SetPoint("BOTTOMRIGHT", cf, "BOTTOMRIGHT", 0, 0)
    NS.ApplyFlatBackdrop(tipCard, NS.THEME.bgCard, NS.THEME.borderCard)
    local tHdr = tipCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tHdr:SetPoint("TOPLEFT", tipCard, "TOPLEFT", 12, -8)
    tHdr:SetText("|cffe5c158NEJDULEZITEJSI TIPY PRO TENTO SPEC|r")
    local tBody = tipCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    tBody:SetPoint("TOPLEFT", tHdr, "BOTTOMLEFT", 0, -5)
    tBody:SetWidth(694)
    tBody:SetJustifyH("LEFT")
    cf.tipsBody = tBody

    return cf
end

local function RefreshClassesPanel()
    local cf = mainFrame.classesFrame
    local p = NS.GetDisplayPlayer()
    local activeClassId = uiState.selectedClassId or p.class
    local cls = NS.GetClassInfo(activeClassId)
    local clsCol = NS.CLASS_COLORS[cls.id] or "ffffff"

    -- Zvyrazni aktivni ikonu classy v horni liste
    for _, b in ipairs(classBtnPool) do
        local isSel = (b.classId == cls.id)
        b.isSelected = isSel
        if isSel then
            NS.ApplyFlatBackdrop(b, NS.THEME.bgActiveTab, NS.THEME.borderGold)
        else
            NS.ApplyFlatBackdrop(b, NS.THEME.bgCard, NS.THEME.borderInset)
        end
    end

    local isMyClass = (cls.id == p.class)
    local myTag = isMyClass and "  |cff34d399[TVOJE POSTAVA - ZIVE]|r" or ""
    cf.cbTitle:SetText("|cff" .. clsCol .. string.upper(cls.name) .. "|r  |cff8c8270(" .. cls.nameCs .. ")|r" .. myTag)
    cf.cbBadge:SetText("|cffe5c158" .. cls.roles .. "|r   |cff8c8270*|r   |cffe8e2d5" .. cls.armor .. "|r   |cff8c8270*|r   " .. cls.difficulty)

    if isMyClass and not p.isPreview and NS.GetLiveTalentSummary and NS.GetLivePlayerStats then
        local tal = NS.GetLiveTalentSummary()
        local st = NS.GetLivePlayerStats()
        local unspStr = (tal.unspent > 0) and (" |cfffbbf24(+" .. tostring(tal.unspent) .. " volne!)|r") or ""
        local statBrief = "HP " .. tostring(st.hp) .. " | Armor " .. tostring(st.armor)
        if cls.id == "MAGE" or cls.id == "WARLOCK" or cls.id == "PRIEST" then
            statBrief = statBrief .. " | Int " .. tostring(st.intel) .. " | SP " .. tostring(st.sp) .. " | Heal " .. tostring(st.heal)
        elseif cls.id == "HUNTER" or cls.id == "ROGUE" then
            statBrief = statBrief .. " | Agi " .. tostring(st.agi) .. " | AP " .. tostring(st.ap) .. " | Crit " .. string.format("%.1f%%", st.crit)
        elseif cls.id == "WARRIOR" then
            statBrief = statBrief .. " | Str " .. tostring(st.str) .. " | AP " .. tostring(st.ap) .. " | Crit " .. string.format("%.1f%%", st.crit) .. " | Hit " .. tostring(st.hit) .. "%"
        else
            statBrief = statBrief .. " | Str " .. tostring(st.str) .. " | Int " .. tostring(st.intel) .. " | AP " .. tostring(st.ap) .. " | Heal " .. tostring(st.heal)
        end
        cf.cbSummary:SetText("|cff34d399Zive Talenty:|r |cffe8e2d5" .. tal.splitText .. "|r" .. unspStr .. "   |cff8c8270*|r   |cffe5c158" .. statBrief .. "|r")
    else
        cf.cbSummary:SetText("|cffb5aa97" .. cls.summary .. "|r")
    end

    local specs = cls.specs or {}
    local activeSpec = nil
    for _, sp in ipairs(specs) do
        if sp.id == uiState.selectedSpecId then
            activeSpec = sp
            break
        end
    end
    if not activeSpec then
        activeSpec = specs[1]
        uiState.selectedSpecId = activeSpec and activeSpec.id or nil
    end

    for i = 1, 3 do
        local sb = specBtnPool[i]
        local sp = specs[i]
        if sp then
            local isSel = (activeSpec and sp.id == activeSpec.id)
            sb.isSelected = isSel
            SetCroppedIcon(sb.ico, sp.icon)
            sb.nameTxt:SetText((isSel and "|cffe5c158" or "|cffe8e2d5") .. sp.name .. "|r")
            sb.roleTxt:SetText("|cff8c8270" .. sp.role .. "|r")
            if isSel then
                NS.ApplyFlatBackdrop(sb, NS.THEME.bgActiveTab, NS.THEME.borderGold)
            else
                NS.ApplyFlatBackdrop(sb, NS.THEME.bgCard, NS.THEME.borderCard)
            end
            sb:SetScript("OnClick", function()
                uiState.selectedSpecId = sp.id
                NS.RefreshMainWindow()
            end)
            sb:Show()
        else
            sb:Hide()
        end
    end

    if activeSpec then
        cf.stBody:SetText("|cffe8e2d5" .. (activeSpec.style or "") .. "|r")

        local prosLines = {}
        for _, line in ipairs(activeSpec.pros or {}) do
            table.insert(prosLines, "|cff34d399+|r  " .. line)
        end
        cf.prosBody:SetText("|cffe8e2d5" .. NS.SafeConcat(prosLines, "\n") .. "|r")

        local consLines = {}
        for _, line in ipairs(activeSpec.cons or {}) do
            table.insert(consLines, "|cffef4444-|r  " .. line)
        end
        cf.consBody:SetText("|cffe8e2d5" .. NS.SafeConcat(consLines, "\n") .. "|r")

        cf.statBody:SetText("|cffe8e2d5" .. (activeSpec.stats or "") .. "|r")

        local tipLines = {}
        for i, line in ipairs(activeSpec.tips or {}) do
            table.insert(tipLines, "|cffe5c158" .. tostring(i) .. ".|r  " .. line)
        end
        cf.tipsBody:SetText("|cffe8e2d5" .. NS.SafeConcat(tipLines, "\n") .. "|r")
    end
end

-- =========================================================================
-- 4. TALENTY & BUILDY (Roadmap podle levelu + originalni ikony + DALSI KROK)
-- =========================================================================
local function GetDefaultBuildMode(build, level)
    if not build then return "arms_lvl" end
    if level >= 55 and build.defaultEndgameMode and build.modes and build.modes[build.defaultEndgameMode] then
        return build.defaultEndgameMode
    end
    if build.defaultLevelingMode and build.modes and build.modes[build.defaultLevelingMode] then
        return build.defaultLevelingMode
    end
    if build.modeOrder and build.modeOrder[1] then
        return build.modeOrder[1].id
    end
    return "arms_lvl"
end

local function RenderBuildsTab()
    local p = NS.GetDisplayPlayer()
    local clsInfo = NS.GetClassInfo(p.class)
    local clsCol = NS.CLASS_COLORS[p.class] or "ffffff"
    local build = NS.GetActiveBuild(p.class)

    if uiState.lastBuildClass ~= p.class then
        uiState.lastBuildClass = p.class
        uiState.buildMode = nil
    end

    local modeOrder = (build and build.modeOrder) or FALLBACK_BUILD_MODES
    local activeMode = uiState.buildMode or GetDefaultBuildMode(build, p.level)
    if not (build and build.modes and build.modes[activeMode]) then
        activeMode = GetDefaultBuildMode(build, p.level)
        uiState.buildMode = activeMode
    end

    SetSubFilters(modeOrder, activeMode, function(id)
        uiState.buildMode = id
        NS.RefreshMainWindow()
    end)

    local modeData = build.modes[activeMode]
    if not modeData then return end
    local entries = {}

    local liveTal = (not p.isPreview and NS.GetLiveTalentSummary) and NS.GetLiveTalentSummary() or nil
    local liveTalText = ""
    if liveTal then
        liveTalText = "Zive rozdane talenty: |cff34d399" .. liveTal.splitText .. "|r (utraceno " .. tostring(liveTal.totalSpent) .. ")"
        if liveTal.unspent > 0 then
            liveTalText = liveTalText .. " | |cfffbbf24MAS " .. tostring(liveTal.unspent) .. " VOLNYCH BODU (stiskni N)!|r"
        end
    end

    local progressHint = (p.level < 10)
        and "Prvni talent bod ziskas na levelu 10 (klavesa N) - nize vidis tvuj presny prvni cil."
        or ((liveTalText ~= "" and (liveTalText .. "  *  ") or "") .. "Zelene [OK] = hotovo, zlaty radek >> DALSI KROK << = kam dat dalsi bod.")

    table.insert(entries, {
        isHeader = true,
        title = "|cff" .. clsCol .. clsInfo.name .. "|r  |cff8c8270*|r  |cffe5c158" .. modeData.label .. "  (" .. modeData.split .. ")|r",
        badge = "|cff34d399Lvl " .. p.level .. " / 60|r",
        body = "|cffe8e2d5" .. modeData.desc .. "|r",
        sub = "|cffb5aa97" .. progressHint .. "|r",
    })

    -- Najdi presny aktualni / dalsi krok pro hrace
    local nextStepIdx = nil
    for idx, step in ipairs(modeData.roadmap or {}) do
        if p.level < 10 then
            nextStepIdx = 1
            break
        elseif p.level >= step.lvlFrom and p.level <= step.lvlTo then
            nextStepIdx = idx
            break
        end
    end

    for idx, step in ipairs(modeData.roadmap or {}) do
        local treeInfo = TREE_COLORS[step.tree] or { hex = "e5c158", rgb = { 0.83, 0.69, 0.22 } }
        local liveMatch = liveTal and liveTal.learnedTalents and liveTal.learnedTalents[string.lower(step.name or "")]
        local isLiveLearned = (liveMatch and liveMatch.maxRank > 0 and liveMatch.rank >= liveMatch.maxRank)
        local isDone = isLiveLearned or (p.level > step.lvlTo)
        local isCurrent = (idx == nextStepIdx) and (not isLiveLearned)

        local lvlRange = (step.lvlFrom == step.lvlTo)
            and ("Lvl " .. step.lvlFrom)
            or ("Lvl " .. step.lvlFrom .. "-" .. step.lvlTo)

        local badgeStr = "|cff8c8270" .. lvlRange .. "|r"
        local cardBg = NS.THEME.bgCard
        local cardBr = NS.THEME.borderCard
        local accentRgb = treeInfo.rgb
        local rowAlpha = 1.0
        local iconBorder = NS.THEME.borderGoldSoft

        if isLiveLearned then
            badgeStr = "|cff34d399[NAUCENO " .. tostring(liveMatch.rank) .. "/" .. tostring(liveMatch.maxRank) .. "]|r"
            cardBg = NS.THEME.bgInset
            cardBr = NS.THEME.borderTeal
            accentRgb = { 0.20, 0.83, 0.60 }
            rowAlpha = 0.72
            iconBorder = NS.THEME.borderTeal
        elseif isCurrent then
            badgeStr = (liveMatch and liveMatch.rank > 0)
                and ("|cffe5c158>> DALSI (" .. tostring(liveMatch.rank) .. "/" .. tostring(liveMatch.maxRank) .. ") <<|r")
                or "|cffe5c158>> DALSI KROK <<|r"
            cardBg = NS.THEME.bgActiveTab
            cardBr = NS.THEME.borderGold
            accentRgb = { 0.83, 0.69, 0.22 }
            iconBorder = NS.THEME.borderGold
        elseif isDone then
            badgeStr = "|cff34d399[OK] SPLNENO|r"
            cardBg = NS.THEME.bgInset
            cardBr = NS.THEME.borderInset
            accentRgb = { 0.20, 0.83, 0.60 }
            rowAlpha = 0.68
            iconBorder = NS.THEME.borderTeal
        end

        local titleColor = isCurrent and "ffe699" or (isDone and "8c8270" or "e8e2d5")
        table.insert(entries, {
            icon = step.icon,
            iconBorder = iconBorder,
            bg = cardBg,
            br = cardBr,
            accent = accentRgb,
            alpha = rowAlpha,
            title = "|cff" .. treeInfo.hex .. "[" .. step.tree .. "]|r  |cff" .. titleColor .. lvlRange .. ": " .. step.name .. " [" .. step.pts .. "]|r",
            badge = badgeStr,
            body = (isDone and "|cff8c8270" or "|cffe8e2d5") .. step.why .. "|r",
            tooltipTitle = step.name .. " (" .. step.pts .. ")",
            tooltipBody = "Vetev: " .. step.tree .. " | Doporuceny level: " .. lvlRange .. "\n\n" .. step.why,
        })
    end

    RenderFlatRows(entries)
end

-- =========================================================================
-- 5. VYBAVENI (BIS TABULKA -> BisView.lua)
-- =========================================================================
local function RenderGearTab()
    if NS.RenderBisTab then
        NS.RenderBisTab(SetSubFilters)
    end
end

-- =========================================================================
-- 5B. PROFESE & CRAFTING (Ikony profesii + realne WoW itemy + Leveling / AH / Classy)
-- =========================================================================
local function AcquireProfRow(idx)
    local row = profRowPool[idx]
    if row then return row end

    row = CreateFrame("Button", nil, mainFrame.profFrame.scrollChild, NS.BACKDROP_TEMPLATE)
    row:SetWidth(690)

    local accent = row:CreateTexture(nil, "ARTWORK")
    accent:SetWidth(3)
    accent:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -1)
    accent:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 1, 1)
    row.accentBar = accent

    local iconBox = CreateFrame("Frame", nil, row, NS.BACKDROP_TEMPLATE)
    iconBox:SetWidth(28)
    iconBox:SetHeight(28)
    iconBox:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -8)
    NS.ApplyFlatBackdrop(iconBox, NS.THEME.bgInset, NS.THEME.borderGoldSoft)
    local iconTex = iconBox:CreateTexture(nil, "ARTWORK")
    iconTex:SetPoint("TOPLEFT", iconBox, "TOPLEFT", 1, -1)
    iconTex:SetPoint("BOTTOMRIGHT", iconBox, "BOTTOMRIGHT", -1, 1)
    iconBox:Hide()
    row.iconBox = iconBox
    row.iconTex = iconTex

    local title = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", row, "TOPLEFT", 13, -8)
    title:SetWidth(505)
    title:SetJustifyH("LEFT")
    row.titleText = title

    local badge = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    badge:SetPoint("TOPRIGHT", row, "TOPRIGHT", -11, -9)
    badge:SetWidth(160)
    badge:SetJustifyH("RIGHT")
    row.badgeText = badge

    local body = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    body:SetWidth(664)
    body:SetJustifyH("LEFT")
    row.bodyText = body

    local sub = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    sub:SetPoint("TOPLEFT", body, "BOTTOMLEFT", 0, -3)
    sub:SetWidth(664)
    sub:SetJustifyH("LEFT")
    row.subText = sub

    row:SetScript("OnEnter", function(self)
        local r = self or this
        if r.itemId or r.tooltipTitle then
            NS.ApplyFlatBackdrop(r, NS.THEME.bgCardHover, NS.THEME.borderGold)
            ShowItemOrCustomTooltip(r, r.itemId, r.tooltipTitle, r.tooltipBody, r.tooltipExtra)
        end
    end)
    row:SetScript("OnLeave", function(self)
        local r = self or this
        NS.ApplyFlatBackdrop(r, r.baseBg or NS.THEME.bgCard, r.baseBr or NS.THEME.borderCard)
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

    profRowPool[idx] = row
    return row
end

local function RenderProfRows(entries)
    for _, r in ipairs(profRowPool) do
        r:Hide()
        r:SetAlpha(1.0)
    end
    local y = -2
    for idx, spec in ipairs(entries) do
        local row = AcquireProfRow(idx)
        row.baseBg = spec.bg or NS.THEME.bgCard
        row.baseBr = spec.br or NS.THEME.borderCard
        row.itemId = spec.itemId
        row.tooltipTitle = spec.tooltipTitle
        row.tooltipBody = spec.tooltipBody
        row.tooltipExtra = spec.tooltipExtra
        NS.ApplyFlatBackdrop(row, row.baseBg, row.baseBr)
        row:SetAlpha(spec.alpha or 1.0)
        if spec.accent then
            NS.SetSolidColor(row.accentBar, spec.accent[1], spec.accent[2], spec.accent[3], 1)
            row.accentBar:Show()
        else
            row.accentBar:Hide()
        end

        local iconPath = spec.icon
        if spec.itemId and NS.GetItemIconCompat then
            local ok, realIcon = pcall(NS.GetItemIconCompat, spec.itemId)
            if ok and realIcon then
                iconPath = realIcon
            end
        end

        local textLeft = 13
        local titleW = 505
        local bodyW = 664
        if iconPath then
            SetCroppedIcon(row.iconTex, iconPath)
            NS.ApplyFlatBackdrop(row.iconBox, NS.THEME.bgInset, spec.itemId and NS.THEME.borderGold or NS.THEME.borderCard)
            row.iconBox:Show()
            textLeft = 48
            titleW = 470
            bodyW = 628
        else
            row.iconBox:Hide()
        end

        row.titleText:ClearAllPoints()
        row.titleText:SetPoint("TOPLEFT", row, "TOPLEFT", textLeft, -8)
        row.titleText:SetWidth(titleW)
        row.bodyText:SetWidth(bodyW)
        row.subText:SetWidth(bodyW)

        row.titleText:SetText(spec.title or "")
        row.badgeText:SetText(spec.badge or "")
        row.bodyText:SetText(spec.body or "")
        row.subText:SetText(spec.sub or "")

        local h = 16 + (row.titleText:GetStringHeight() or 14)
        if spec.body and spec.body ~= "" then
            h = h + 5 + (row.bodyText:GetStringHeight() or 12)
        end
        if spec.sub and spec.sub ~= "" then
            h = h + 4 + (row.subText:GetStringHeight() or 11)
        end
        if iconPath and h < 44 then h = 44 end
        if h < 34 then h = 34 end

        row:SetHeight(h)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", mainFrame.profFrame.scrollChild, "TOPLEFT", 2, y)
        row:Show()
        y = y - h - 6
    end

    local totalH = math.abs(y) + 12
    if totalH < 340 then totalH = 340 end
    mainFrame.profFrame.scrollChild:SetHeight(totalH)
    if mainFrame.profFrame.scrollFrame and mainFrame.profFrame.scrollFrame.SetVerticalScroll then
        mainFrame.profFrame.scrollFrame:SetVerticalScroll(0)
    end
end

local function BuildProfessionsPanel(parent)
    local pf = CreateFrame("Frame", nil, parent)
    pf:SetAllPoints(parent)

    -- 1) HORNI LISTA 8 IKON PROFESII (zvyraznuje naucene profese postavy!)
    local iconBar = CreateFrame("Frame", nil, pf, NS.BACKDROP_TEMPLATE)
    iconBar:SetPoint("TOPLEFT", pf, "TOPLEFT", 0, 0)
    iconBar:SetPoint("TOPRIGHT", pf, "TOPRIGHT", 0, 0)
    iconBar:SetHeight(56)
    NS.ApplyFlatBackdrop(iconBar, NS.THEME.bgInset, NS.THEME.borderCard)

    local btnW = 83
    local gap = 5
    for idx, profId in ipairs(NS.PROFESSION_ORDER or {}) do
        local pData = NS.ProfessionsDB and NS.ProfessionsDB[profId]
        if pData then
            local b = CreateFrame("Button", nil, iconBar, NS.BACKDROP_TEMPLATE)
            b:SetWidth(btnW)
            b:SetHeight(44)
            b:SetPoint("LEFT", iconBar, "LEFT", 9 + (idx - 1) * (btnW + gap), 0)
            NS.ApplyFlatBackdrop(b, NS.THEME.bgCard, NS.THEME.borderInset)

            local ico = b:CreateTexture(nil, "ARTWORK")
            ico:SetWidth(20)
            ico:SetHeight(20)
            ico:SetPoint("TOP", b, "TOP", 0, -5)
            SetCroppedIcon(ico, pData.icon)
            b.ico = ico

            local lbl = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            lbl:SetPoint("BOTTOM", b, "BOTTOM", 0, 4)
            b.lbl = lbl
            b.profId = profId

            b:SetScript("OnEnter", function(self)
                local t = self or this
                if not t.isSelected then
                    NS.ApplyFlatBackdrop(t, NS.THEME.bgCardHover, NS.THEME.borderGoldSoft)
                end
                local extra = t.learnedInfo
                    and ("Nauceno: Skill " .. tostring(t.learnedInfo.rank) .. " / " .. tostring(t.learnedInfo.maxRank))
                    or "Tuto profesi zatim nemas naucenou (nahled)."
                ShowItemOrCustomTooltip(t, nil, pData.name, pData.summary, extra)
            end)
            b:SetScript("OnLeave", function(self)
                local t = self or this
                if not t.isSelected then
                    NS.ApplyFlatBackdrop(t, t.baseBg or NS.THEME.bgCard, t.baseBr or NS.THEME.borderInset)
                end
                if GameTooltip then GameTooltip:Hide() end
            end)
            b:SetScript("OnClick", function()
                uiState.selectedProfId = profId
                NS.RefreshMainWindow()
            end)
            profBtnPool[idx] = b
        end
    end

    -- 2) HLAVICKA VYBRANE PROFESE
    local banner = CreateFrame("Frame", nil, pf, NS.BACKDROP_TEMPLATE)
    banner:SetPoint("TOPLEFT", iconBar, "BOTTOMLEFT", 0, -8)
    banner:SetPoint("TOPRIGHT", iconBar, "BOTTOMRIGHT", 0, -8)
    banner:SetHeight(44)
    NS.ApplyFlatBackdrop(banner, NS.THEME.bgCard, NS.THEME.borderCard)

    local bTitle = banner:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    bTitle:SetPoint("TOPLEFT", banner, "TOPLEFT", 12, -7)
    pf.bTitle = bTitle

    local bBadge = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bBadge:SetPoint("TOPRIGHT", banner, "TOPRIGHT", -12, -8)
    pf.bBadge = bBadge

    local bSub = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bSub:SetPoint("TOPLEFT", bTitle, "BOTTOMLEFT", 0, -4)
    bSub:SetWidth(694)
    bSub:SetJustifyH("LEFT")
    pf.bSub = bSub

    -- 3) SCROLLOVACI OBSAH PODZALOZKY (Leveling / Vydelek & AH / Tipy pro classu)
    local sf = CreateFrame("ScrollFrame", "VoxCodexProfScrollFrame", pf, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", banner, "BOTTOMLEFT", 0, -8)
    sf:SetPoint("BOTTOMRIGHT", pf, "BOTTOMRIGHT", -24, 0)

    local sc = CreateFrame("Frame", nil, sf)
    sc:SetWidth(694)
    sc:SetHeight(360)
    sf:SetScrollChild(sc)

    pf.scrollFrame = sf
    pf.scrollChild = sc
    return pf
end

local function RenderProfessionsTab()
    SetSubFilters({
        { id = "learned",  label = "Co umim vyrobit (Zive)", width = 166 },
        { id = "leveling", label = "Navod Leveling (1-300)", width = 164 },
        { id = "profit",   label = "Vydelek & AH",           width = 108 },
        { id = "class",    label = "Tipy pro classu",        width = 122 },
    }, uiState.profSubTab, function(id)
        uiState.profSubTab = id
        NS.RefreshMainWindow()
    end)

    local learned, learnedOrder, allLearned = {}, {}, {}
    if NS.GetPlayerProfessions then
        learned, learnedOrder, allLearned = NS.GetPlayerProfessions()
    end
    local activeProfId = uiState.selectedProfId
    if not activeProfId or not (NS.ProfessionsDB and NS.ProfessionsDB[activeProfId]) then
        activeProfId = learnedOrder[1] or "alchemy"
        uiState.selectedProfId = activeProfId
    end

    local pData = NS.ProfessionsDB and NS.ProfessionsDB[activeProfId]
    if not pData then return end

    -- Aktualizuj horni listu ikon profesii
    for _, b in ipairs(profBtnPool) do
        local info = learned[b.profId]
        b.learnedInfo = info
        local isSel = (b.profId == activeProfId)
        b.isSelected = isSel

        local d = NS.ProfessionsDB[b.profId]
        local short = d and d.short or "?"
        if info then
            b.baseBg = { 0.043, 0.120, 0.090, 0.96 }
            b.baseBr = NS.THEME.borderTeal
            b.lbl:SetText("|cff34d399" .. short .. " " .. tostring(info.rank) .. "|r")
        else
            b.baseBg = NS.THEME.bgCard
            b.baseBr = NS.THEME.borderInset
            b.lbl:SetText("|cff8c8270" .. short .. "|r")
        end

        if isSel then
            NS.ApplyFlatBackdrop(b, NS.THEME.bgActiveTab, NS.THEME.borderGold)
            if info then
                b.lbl:SetText("|cffffe680" .. short .. " " .. tostring(info.rank) .. "|r")
            else
                b.lbl:SetText("|cffe5c158" .. short .. "|r")
            end
        else
            NS.ApplyFlatBackdrop(b, b.baseBg, b.baseBr)
        end
    end

    local pf = mainFrame.profFrame
    local myInfo = learned[activeProfId]
    local mySkill = myInfo and myInfo.rank or nil

    pf.bTitle:SetText("|cffe5c158" .. string.upper(pData.name) .. "|r" .. (myInfo and "  |cff34d399[NAUCENO]|r" or "  |cff8c8270[NAHLED]|r"))
    if myInfo then
        pf.bBadge:SetText("|cff34d399Tvuj skill: " .. myInfo.rank .. " / " .. myInfo.maxRank .. "|r")
    elseif #allLearned > 0 then
        local ownParts = {}
        for _, item in ipairs(allLearned) do
            table.insert(ownParts, item.name .. " " .. tostring(item.rank))
        end
        pf.bBadge:SetText("|cff8c8270Tvoje: |cff34d399" .. NS.SafeConcat(ownParts, " * ") .. "|r")
    else
        pf.bBadge:SetText("|cff8c8270Nemas nauceno (otevri u trenera)|r")
    end
    pf.bSub:SetText("|cffb5aa97" .. (pData.summary or "") .. "|r")

    local entries = {}
    local p = NS.GetDisplayPlayer()

    if uiState.profSubTab == "learned" then
        local saved = NS.GetSavedLearnedRecipes and NS.GetSavedLearnedRecipes(activeProfId) or nil
        local recList = (saved and type(saved.recipes) == "table") and saved.recipes or {}

        if #recList == 0 then
            table.insert(entries, {
                bg = NS.THEME.bgActiveTab,
                br = NS.THEME.borderGold,
                accent = { 0.83, 0.69, 0.22 },
                title = "|cffe5c158ZATIM NENACTENO: OTEVRI OKNO PROFESE VE HRE|r",
                badge = "|cfffbbf24Ceka na otevreni|r",
                body = "|cffe8e2d5Otevri okno profese |cfffff0b3" .. pData.name .. "|r ve hre (Spellbook -> " .. pData.name .. "). VoxCodex okamzite zive nacte vsechny tvoje realne naucene recepty, dostupnost surovin a ulozi je do SavedVariables.|r",
                sub = "|cff8c8270Obecny navod 1-300 najdes vedle v zalozce 'Navod Leveling (1-300)'.|r",
            })
        else
            table.insert(entries, {
                bg = { 0.043, 0.125, 0.095, 0.96 },
                br = NS.THEME.borderTeal,
                accent = { 0.20, 0.83, 0.60 },
                title = "|cff34d399TVOJE REALNE NAUCENE RECEPTY (" .. tostring(#recList) .. ")|r",
                badge = "|cff8c8270" .. (NS.FormatPriceAge and NS.FormatPriceAge(saved.updatedAt) or "") .. "|r",
                body = "|cffe8e2d5Serazeno dle zive obtiznosti ze hry (Oranzova -> Zluta -> Zelena -> Seda) a poctu kusu k okamzite vyrobe. Najed pro plny WoW tooltip a ceny z PriceService.|r",
            })

            local sorted = {}
            for idx, r in ipairs(recList) do
                local dm = NS.GetRecipeDifficultyMeta and NS.GetRecipeDifficultyMeta(r.skillType) or { order = 4, short = "SEDA", hex = "9c9280", label = "Seda" }
                table.insert(sorted, { origIdx = idx, rec = r, dm = dm })
            end
            table.sort(sorted, function(a, b)
                if a.dm.order ~= b.dm.order then return a.dm.order < b.dm.order end
                local avA = tonumber(a.rec.numAvailable) or 0
                local avB = tonumber(b.rec.numAvailable) or 0
                if (avA > 0) ~= (avB > 0) then return avA > avB end
                return a.origIdx < b.origIdx
            end)

            for _, x in ipairs(sorted) do
                local r = x.rec
                local dm = x.dm
                local ev = NS.EvaluateLearnedRecipe and NS.EvaluateLearnedRecipe(r) or nil
                local avail = tonumber(r.numAvailable) or 0

                local availBadge = (avail > 0)
                    and ("|cff34d399Muzes vyrobit: " .. tostring(avail) .. " ks|r")
                    or "|cff8c8270Chybi mat (0 ks)|r"

                local priceInfoLine = ""
                if ev and ev.profit ~= nil then
                    local pCol = (ev.profit >= 0) and "34d399" or "ef4444"
                    priceInfoLine = "|cff" .. pCol .. "Zisk AH: " .. NS.FormatMoney(ev.profit, true) .. "|r  |cff8c8270(Prodej: " .. NS.FormatMoney(ev.netSell) .. " / Mat: " .. NS.FormatMoney(ev.matCost) .. ")|r"
                elseif ev and ev.ahPrice and ev.ahPrice > 0 then
                    priceInfoLine = "|cffe5c158AH (" .. tostring(ev.ahSrcLabel or "AH") .. "):|r " .. NS.FormatMoney(ev.ahPrice)
                elseif ev and ev.vendorSell and ev.vendorSell > 0 then
                    priceInfoLine = "|cff8c8270AH: nenaskenovano|r   |cff8c8270*|r   |cffe5c158Vendor:|r " .. NS.FormatMoney(ev.vendorSell)
                else
                    priceInfoLine = "|cff8c8270AH: nenaskenovano (Otevri aukci nebo pouzij Auctionator pro realne ceny)|r"
                end

                local accRgb = { 0.55, 0.51, 0.44 }
                if r.skillType == "optimal" then accRgb = { 1.0, 0.50, 0.25 }
                elseif r.skillType == "medium" then accRgb = { 1.0, 0.90, 0.15 }
                elseif r.skillType == "easy" then accRgb = { 0.25, 0.78, 0.35 }
                end

                table.insert(entries, {
                    bg = (avail > 0) and { 0.043, 0.115, 0.088, 0.96 } or NS.THEME.bgCard,
                    br = (avail > 0) and NS.THEME.borderTeal or NS.THEME.borderCard,
                    accent = accRgb,
                    alpha = (r.skillType == "trivial" and avail == 0) and 0.72 or 1.0,
                    itemId = r.itemId,
                    icon = pData.icon,
                    tooltipTitle = r.name,
                    tooltipBody = "Obtiznost: " .. dm.label .. " | Muzes vyrobit: " .. tostring(avail) .. " ks",
                    tooltipExtra = r.itemId and "Shift-klik: vlozit item do chatu" or nil,
                    title = "|cff" .. dm.hex .. "[" .. dm.short .. "]|r  |cffe8e2d5" .. r.name .. "|r",
                    badge = availBadge,
                    body = priceInfoLine,
                    sub = (ev and ev.matSummary and ev.matSummary ~= "") and ("|cff8c8270Suroviny: " .. ev.matSummary .. "|r") or "",
                })
            end
        end
    elseif uiState.profSubTab == "leveling" then
        table.insert(entries, {
            bg = NS.THEME.bgInset,
            br = NS.THEME.borderGoldSoft,
            accent = { 0.83, 0.69, 0.22 },
            title = "|cffe5c158TIP: NAJED MYSI NA RECEPT PRO PRAVY WOW ITEM & TOOLTIP|r",
            badge = "|cff8c8270Shift-klik = chat|r",
            body = "|cffb5aa97Zlate oznaceny blok je tvuj aktualni rozsah skillu. Zelene [OK] uz mas splneno.|r",
        })
        for _, step in ipairs(pData.leveling or {}) do
            local isDone = (mySkill ~= nil) and (mySkill >= step.maxSkill)
            local isNow = (mySkill ~= nil) and (mySkill >= step.minSkill and mySkill < step.maxSkill)

            local bg = NS.THEME.bgCard
            local br = NS.THEME.borderCard
            local accent = (step.tag == "profit") and { 0.20, 0.83, 0.60 } or { 0.83, 0.69, 0.22 }
            local alpha = 1.0
            local badge = (step.tag == "profit") and "|cff34d399Skill-up + AH zisk|r" or "|cff8c8270Nejlevnejsi skill-up|r"

            if isNow then
                bg = NS.THEME.bgActiveTab
                br = NS.THEME.borderGold
                accent = { 0.83, 0.69, 0.22 }
                badge = "|cffe5c158>> TVUJ AKTUALNI BLOK <<|r"
            elseif isDone then
                bg = NS.THEME.bgInset
                br = NS.THEME.borderInset
                accent = { 0.20, 0.83, 0.60 }
                alpha = 0.65
                badge = "|cff34d399[OK] SPLNENO|r"
            end

            local titleCol = isNow and "ffe680" or (isDone and "8c8270" or "e8e2d5")
            table.insert(entries, {
                bg = bg,
                br = br,
                accent = accent,
                alpha = alpha,
                itemId = step.itemId,
                icon = pData.icon,
                tooltipTitle = step.recipe,
                tooltipBody = step.note,
                tooltipExtra = "Skill " .. tostring(step.minSkill) .. "-" .. tostring(step.maxSkill) .. " | Suroviny: " .. tostring(step.mats) .. (step.itemId and "\nShift-klik: vlozit item do chatu" or ""),
                title = "|cffe5c158[" .. step.minSkill .. "-" .. step.maxSkill .. "]|r  |cff" .. titleCol .. step.recipe .. "|r",
                badge = badge,
                body = "|cffe8e2d5" .. step.note .. "|r",
                sub = "|cffc8a253Suroviny:|r |cffb5aa97" .. step.mats .. "|r",
            })
        end
    elseif uiState.profSubTab == "profit" then
        local ahCount, ahNewest = 0, 0
        if NS.GetAHScanSummary then
            ahCount, ahNewest = NS.GetAHScanSummary()
        end
        local extAddons = (NS.PriceService and NS.PriceService.GetDetectedPriceAddons and NS.PriceService.GetDetectedPriceAddons()) or {}
        local hasExt = (#extAddons > 0)
        local hasAnyAH = (ahCount > 0) or hasExt
        local extStr = hasExt and ("Napojeno: |cff34d399" .. NS.SafeConcat(extAddons, ", ") .. "|r") or "Externi AH addon: nezjisten"

        local ahHeaderTitle = hasAnyAH
            and ("|cff34d399REALNE CENY (PRICESERVICE)|r  |cff8c8270(" .. extStr .. " * AH cache: " .. tostring(ahCount) .. ")|r")
            or "|cffe5c158AH: NENASKENOVANO (ZADNE VYMYSLENE CENY)|r"
        local ahHeaderBody = hasAnyAH
            and "|cffe8e2d5Zobrazuji se vyhradne realne ceny (priorita: Auctionator / aux / TSM -> vlastni AH cache -> realny Vendor). Otevri Aukci pro aktualizaci.|r"
            or "|cffe8e2d5VoxCodex si nikdy nevymysli ceny z AH. Otevri aukci (prohlizeni nebo tlacitko 'Skenovat moje profese') nebo pouzij Auctionator / aux / TSM pro realne ceny!|r"

        table.insert(entries, {
            bg = hasAnyAH and { 0.043, 0.125, 0.095, 0.96 } or NS.THEME.bgActiveTab,
            br = hasAnyAH and NS.THEME.borderTeal or NS.THEME.borderGold,
            accent = hasAnyAH and { 0.20, 0.83, 0.60 } or { 0.83, 0.69, 0.22 },
            title = ahHeaderTitle,
            badge = hasAnyAH and "|cff34d399REALNA DATA|r" or "|cfffbbf24AH: nenaskenovano|r",
            body = ahHeaderBody,
        })

        -- Vyhodnot vsechny profit recepty pres realna data z PriceService a serad od nejvyssiho zisku
        local evaluated = {}
        for idx, pr in ipairs(pData.profit or {}) do
            local ev = NS.EvaluateCraftProfit and NS.EvaluateCraftProfit(pr) or nil
            table.insert(evaluated, {
                origIdx = idx,
                pr = pr,
                ev = ev,
                sortVal = (ev and ev.profit) or -999999999,
            })
        end
        table.sort(evaluated, function(a, b)
            if a.sortVal ~= b.sortVal then
                return a.sortVal > b.sortVal
            end
            return a.origIdx < b.origIdx
        end)

        for _, item in ipairs(evaluated) do
            local pr = item.pr
            local ev = item.ev
            local cardBg = NS.THEME.bgCard
            local cardBr = NS.THEME.borderCard
            local accent = { 0.83, 0.69, 0.22 }
            local badge = "|cff8c8270AH: nenaskenovano|r"
            local bodyLine = "|cffe8e2d5" .. pr.why .. "|r"
            local subLine = ""
            local vendorTag = (ev and ev.vendorSellPrice and ev.vendorSellPrice > 0)
                and ("Vendor: " .. NS.FormatMoney(ev.vendorSellPrice))
                or nil
            local srcLbl = (ev and ev.sellSrcLabel) or "AH"

            if ev and ev.profit ~= nil then
                if ev.profit > 0 then
                    cardBg = { 0.043, 0.115, 0.088, 0.96 }
                    cardBr = NS.THEME.borderTeal
                    accent = { 0.20, 0.83, 0.60 }
                    badge = "|cff34d399ZISK: " .. NS.FormatMoney(ev.profit, true) .. "|r"
                else
                    cardBg = { 0.145, 0.055, 0.055, 0.96 }
                    cardBr = NS.THEME.borderDanger
                    accent = { 0.90, 0.27, 0.27 }
                    badge = "|cffef4444ZTRATA: " .. NS.FormatMoney(ev.profit, true) .. "|r"
                end
                local sellTag = srcLbl .. " (po 5%): " .. NS.FormatMoney(ev.netSell)
                if vendorTag then
                    sellTag = sellTag .. " | " .. vendorTag
                end
                bodyLine = "|cffe5c158" .. sellTag .. "|r   |cff8c8270*|r   |cffe8e2d5Naklady: " .. NS.FormatMoney(ev.matCost) .. "|r\n|cffb5aa97" .. pr.why .. "|r"
                subLine = "|cff8c8270Suroviny: " .. ev.matSummary .. "  *  " .. NS.FormatPriceAge(ev.timestamp) .. "|r"
            elseif ev and ev.isService and ev.matCost > 0 then
                accent = { 0.83, 0.69, 0.22 }
                badge = "|cffe5c158Mat: " .. NS.FormatMoney(ev.matCost) .. "|r"
                bodyLine = "|cffe5c158Realne naklady surovin z AH:|r " .. NS.FormatMoney(ev.matCost) .. "\n|cffb5aa97" .. pr.why .. "|r"
                subLine = "|cff8c8270Suroviny: " .. ev.matSummary .. "  *  " .. NS.FormatPriceAge(ev.timestamp) .. "|r"
            elseif ev and ev.netSell then
                badge = "|cffe5c158AH: " .. NS.FormatMoney(ev.netSell) .. "|r"
                local vPart = vendorTag and (" | " .. vendorTag) or ""
                bodyLine = "|cffe5c158" .. srcLbl .. " (po 5%):|r " .. NS.FormatMoney(ev.netSell) .. vPart .. " |cff8c8270(chybi ceny surovin - otevri AH)|r\n|cffb5aa97" .. pr.why .. "|r"
                subLine = "|cff8c8270Suroviny: " .. ev.matSummary .. "|r"
            else
                badge = "|cff8c8270AH: nenaskenovano|r"
                local pricePrefix = vendorTag
                    and ("|cff8c8270AH: nenaskenovano|r   |cff8c8270*|r   |cffe5c158" .. vendorTag .. "|r\n")
                    or "|cff8c8270AH: nenaskenovano (Otevri aukci nebo pouzij Auctionator pro realne ceny)|r\n"
                bodyLine = pricePrefix .. "|cffb5aa97" .. pr.why .. "|r"
                if ev and ev.matSummary ~= "" then
                    subLine = "|cff8c8270Suroviny: " .. ev.matSummary .. "|r"
                end
            end

            table.insert(entries, {
                bg = cardBg,
                br = cardBr,
                accent = accent,
                itemId = pr.itemId,
                icon = pData.icon,
                tooltipTitle = pr.name,
                tooltipBody = pr.why,
                tooltipExtra = pr.itemId and "Shift-klik: vlozit item do chatu" or "Enchant / Sluzba (otevri aukci pro ceny surovin)",
                title = "|cffe5c158" .. pr.name .. "|r  |cff8c8270(Skill " .. tostring(pr.skill) .. ")|r",
                badge = badge,
                body = bodyLine,
                sub = subLine,
            })
        end
    else
        -- Tipy pro mou classu (nejdriv hracova classa, pak obecne, pak ostatni)
        local clsInfo = NS.GetClassInfo(p.class)
        local clsCol = NS.CLASS_COLORS[p.class] or "ffffff"
        local myTips = pData.classTips and pData.classTips[p.class]
        if myTips and #myTips > 0 then
            table.insert(entries, {
                bg = NS.THEME.bgActiveTab,
                br = NS.THEME.borderGold,
                accent = { 0.83, 0.69, 0.22 },
                title = "|cff" .. clsCol .. "DOPORUCENO PRO TVOU CLASSU (" .. clsInfo.name .. ")|r",
                badge = "|cff34d399Priorita|r",
                body = "|cffe8e2d5*  " .. NS.SafeConcat(myTips, "\n*  ") .. "|r",
            })
        end
        local allTips = pData.classTips and pData.classTips.ALL
        if allTips and #allTips > 0 then
            table.insert(entries, {
                bg = NS.THEME.bgCard,
                br = NS.THEME.borderTeal,
                accent = { 0.20, 0.83, 0.60 },
                title = "|cffe5c158OBECNE TIPY PRO VSECHNY CLASSY|r",
                badge = "|cff8c8270Zaklad|r",
                body = "|cffe8e2d5*  " .. NS.SafeConcat(allTips, "\n*  ") .. "|r",
            })
        end
        for _, cid in ipairs(NS.CLASS_ORDER) do
            if cid ~= p.class and pData.classTips and pData.classTips[cid] then
                local ci = NS.GetClassInfo(cid)
                local cc = NS.CLASS_COLORS[cid] or "ffffff"
                table.insert(entries, {
                    bg = NS.THEME.bgInset,
                    br = NS.THEME.borderInset,
                    title = "|cff" .. cc .. ci.name .. "|r",
                    badge = "|cff8c8270Dalsi classa|r",
                    body = "|cffb5aa97*  " .. NS.SafeConcat(pData.classTips[cid], "\n*  ") .. "|r",
                })
            end
        end
    end

    RenderProfRows(entries)
end

local function RenderCheatSheetTab()
    HideSubFilters()
    local p = NS.GetDisplayPlayer()
    local build = NS.GetActiveBuild(p.class)
    local cs = build.cheatSheet
    local entries = {}

    local function AddSection(title, rows, accentRgb)
        table.insert(entries, {
            isHeader = true,
            accent = accentRgb,
            title = "|cffe5c158" .. title .. "|r",
            badge = "|cff8c8270" .. build.title .. "|r",
        })
        for _, r in ipairs(rows) do
            table.insert(entries, {
                accent = accentRgb,
                title = "|cffe8e2d5" .. r.name .. "|r",
                body = "|cffb5aa97" .. r.note .. "|r",
            })
        end
    end

    AddSection("PRIORITA STATU (HIT CAP & WEAPON SKILL)", cs.stats, { 0.83, 0.69, 0.22 })
    AddSection("ZAKLADNI ROTACE & BURST", cs.rotation, { 0.90, 0.30, 0.30 })
    AddSection("DOPORUCENE ENCHANTY", cs.enchants, { 0.64, 0.21, 0.93 })
    AddSection("CONSUMABLY & WORLD BUFFY", cs.consumables, { 0.20, 0.83, 0.60 })
    AddSection("NEJLEPSI PROFESE", cs.professions, { 0.35, 0.65, 0.95 })

    RenderFlatRows(entries)
end

local function RenderGlobalSearch(query)
    HideSubFilters()
    local needle = string.lower(query)
    local p = NS.GetDisplayPlayer()
    local entries = {}

    table.insert(entries, {
        isHeader = true,
        title = "|cffe5c158VYSLEDKY VYHLEDAVANI: '" .. query .. "'|r",
        badge = "|cff8c8270Klikni na polozku pro otevreni|r",
    })

    -- 1. Wiki clanky
    for _, w in ipairs(NS.WikiDB or {}) do
        local hay = string.lower((w.title or "") .. " " .. (w.summary or "") .. " " .. (w.highlights or "") .. " " .. (w.tips or ""))
        if string.find(hay, needle, 1, true) then
            table.insert(entries, {
                icon = w.icon,
                accent = { 0.83, 0.69, 0.22 },
                title = "|cffe5c158[Wiki]|r " .. w.title,
                badge = "|cff34d399Lvl " .. (w.minLvl or 1) .. "-" .. (w.maxLvl or 60) .. "|r",
                body = "|cffe8e2d5" .. (w.summary or "") .. "|r",
                itemId = w.itemId,
                onClick = function()
                    mainFrame.searchBox:SetText("")
                    uiState.searchText = ""
                    NS.OpenWikiEntry(w.id)
                end,
            })
        end
    end

    -- 2. Zony (kliknuti otevre realnou mapu M!)
    for _, z in ipairs(NS.Data.Zones) do
        local hay = string.lower((z.name or "") .. " " .. (z.region or "") .. " " .. (z.summary or "") .. " " .. NS.SafeConcat(z.dungeons, " "))
        if string.find(hay, needle, 1, true) then
            local _, dCol, dLbl = NS.GetZoneDifficulty(z, p.level)
            table.insert(entries, {
                accent = { 0.20, 0.83, 0.60 },
                title = "|cffe5c158[Zona]|r " .. z.name .. " (" .. z.minLvl .. "-" .. z.maxLvl .. ")",
                badge = "|cff" .. dCol .. dLbl .. "|r",
                body = "|cffe8e2d5" .. z.summary .. "|r",
                sub = "Klikni: ukazat zonu primo na herni mape (M)",
                onClick = function()
                    if NS.OpenWorldMapForZone then NS.OpenWorldMapForZone(z.id) end
                end,
            })
        end
    end

    -- 3. BiS Itemy
    local build = NS.GetActiveBuild(p.class)
    for _, g in ipairs(build.gear) do
        for _, pair in ipairs({ { t = "Pre-Raid", it = g.pre }, { t = "Raid BiS", it = g.bis } }) do
            local hay = string.lower(pair.it.name .. " " .. pair.it.src .. " " .. g.slotCs)
            if string.find(hay, needle, 1, true) then
                local rCol = NS.RARITY_COLORS[pair.it.rarity] or "ffffff"
                table.insert(entries, {
                    accent = { 0.64, 0.21, 0.93 },
                    title = "|cff" .. rCol .. "[" .. pair.t .. "] " .. pair.it.name .. "|r",
                    badge = "|cff8c8270" .. g.slotCs .. "|r",
                    body = "|cffe5c158Kde pada:|r |cffe8e2d5" .. pair.it.src .. "|r",
                    itemId = pair.it.id,
                    tooltipTitle = pair.it.name,
                    onClick = function()
                        mainFrame.searchBox:SetText("")
                        uiState.searchText = ""
                        uiState.activeTab = "gear"
                        NS.RefreshMainWindow()
                    end,
                })
            end
        end
    end

    -- 4. Talent Roadmap kroky
    for modeKey, modeData in pairs(build.modes) do
        for _, step in ipairs(modeData.roadmap or {}) do
            local hay = string.lower(step.name .. " " .. step.tree .. " " .. step.why)
            if string.find(hay, needle, 1, true) then
                table.insert(entries, {
                    icon = step.icon,
                    accent = { 0.90, 0.30, 0.30 },
                    title = "|cffe5c158[Talent - " .. modeData.label .. "]|r " .. step.name .. " (" .. step.pts .. ")",
                    badge = "|cff8c8270Lvl " .. step.lvlFrom .. "-" .. step.lvlTo .. "|r",
                    body = "|cffe8e2d5" .. step.why .. "|r",
                    onClick = function()
                        mainFrame.searchBox:SetText("")
                        uiState.searchText = ""
                        uiState.activeTab = "builds"
                        uiState.buildMode = modeKey
                        NS.RefreshMainWindow()
                    end,
                })
            end
        end
    end

    -- 5. Classy & Specy
    for _, cls in ipairs(NS.Data.Classes) do
        local hay = string.lower(cls.name .. " " .. cls.nameCs .. " " .. cls.roles .. " " .. cls.summary)
        for _, sp in ipairs(cls.specs or {}) do
            hay = hay .. " " .. string.lower(sp.name .. " " .. sp.role .. " " .. sp.style)
        end
        if string.find(hay, needle, 1, true) then
            local col = NS.CLASS_COLORS[cls.id] or "ffffff"
            table.insert(entries, {
                icon = cls.icon,
                title = "|cff" .. col .. "[Classa] " .. cls.name .. " (" .. cls.nameCs .. ")|r",
                badge = "|cff8c8270" .. cls.roles .. "|r",
                body = "|cffe8e2d5" .. cls.summary .. "|r",
                onClick = function()
                    mainFrame.searchBox:SetText("")
                    uiState.searchText = ""
                    uiState.activeTab = "classes"
                    uiState.selectedClassId = cls.id
                    uiState.selectedSpecId = nil
                    NS.RefreshMainWindow()
                end,
            })
        end
    end

    -- 6. Profese & Crafting recepty
    for _, profId in ipairs(NS.PROFESSION_ORDER or {}) do
        local pd = NS.ProfessionsDB and NS.ProfessionsDB[profId]
        if pd then
            for _, pr in ipairs(pd.profit or {}) do
                local hay = string.lower(pd.name .. " " .. pr.name .. " " .. pr.why)
                if string.find(hay, needle, 1, true) then
                    table.insert(entries, {
                        icon = pd.icon,
                        accent = { 0.20, 0.83, 0.60 },
                        title = "|cffe5c158[" .. pd.name .. " - AH]|r " .. pr.name,
                        badge = "|cff34d399Skill " .. tostring(pr.skill) .. "|r",
                        body = "|cffe8e2d5" .. pr.why .. "|r",
                        onClick = function()
                            mainFrame.searchBox:SetText("")
                            uiState.searchText = ""
                            uiState.profSubTab = "profit"
                            NS.OpenProfessionsTab(profId)
                        end,
                    })
                end
            end
            for _, step in ipairs(pd.leveling or {}) do
                local hay = string.lower(pd.name .. " " .. step.recipe .. " " .. step.mats .. " " .. step.note)
                if string.find(hay, needle, 1, true) then
                    table.insert(entries, {
                        icon = pd.icon,
                        accent = { 0.83, 0.69, 0.22 },
                        title = "|cffe5c158[" .. pd.name .. " " .. step.minSkill .. "-" .. step.maxSkill .. "]|r " .. step.recipe,
                        badge = "|cff8c8270Leveling|r",
                        body = "|cffe8e2d5" .. step.note .. "|r",
                        sub = "Suroviny: " .. step.mats,
                        onClick = function()
                            mainFrame.searchBox:SetText("")
                            uiState.searchText = ""
                            uiState.profSubTab = "leveling"
                            NS.OpenProfessionsTab(profId)
                        end,
                    })
                end
            end
        end
    end

    -- 7. Dungeony & Bossove
    for _, d in ipairs(NS.DungeonsDB or {}) do
        local hay = string.lower(d.name .. " " .. d.zone)
        for _, b in ipairs(d.bosses or {}) do
            hay = hay .. " " .. string.lower(b.name)
            for _, it in ipairs(b.loot or {}) do
                hay = hay .. " " .. string.lower(it.name)
            end
        end
        if string.find(hay, needle, 1, true) then
            table.insert(entries, {
                icon = "Interface\\Icons\\INV_Misc_Bone_Skull_02",
                accent = { 0.64, 0.21, 0.93 },
                title = "|cffe5c158[Dungeon]|r " .. d.name .. " (Lvl " .. d.minLvl .. "-" .. d.maxLvl .. ")",
                badge = "|cff34d399" .. d.zone .. "|r",
                body = "|cffe8e2d5Klikni pro zobrazeni vsech bossu a realneho lootu v kategorii Dungeony & Loot.|r",
                onClick = function()
                    mainFrame.searchBox:SetText("")
                    uiState.searchText = ""
                    if NS.SelectDungeonById then NS.SelectDungeonById(d.id) end
                    uiState.activeTab = "dungeons"
                    NS.RefreshMainWindow()
                end,
            })
        end
    end

    RenderFlatRows(entries)
end

-- =========================================================================
-- MODAL NASTAVENI & O APLIKACI
-- =========================================================================
local function BuildModalOverlay(parent)
    local ov = CreateFrame("Frame", nil, parent, NS.BACKDROP_TEMPLATE)
    ov:SetAllPoints(parent)
    ov:SetFrameLevel(parent:GetFrameLevel() + 20)
    ov:EnableMouse(true)
    NS.ApplyFlatBackdrop(ov, { 0.02, 0.02, 0.015, 0.80 }, { 0, 0, 0, 0 })
    ov:Hide()

    local box = CreateFrame("Frame", nil, ov, NS.BACKDROP_TEMPLATE)
    box:SetWidth(456)
    box:SetHeight(324)
    box:SetPoint("CENTER", ov, "CENTER", 0, 0)
    NS.ApplyFlatBackdrop(box, NS.THEME.bgWindow, NS.THEME.borderGold)
    ov.box = box

    local title = box:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", box, "TOPLEFT", 18, -16)
    ov.title = title

    local closeBtn = CreateFlatButton(box, nil, 24, 24, "X", function()
        if uiState.modalMode == "guide" then
            local s = NS.EnsureDB()
            s.seenGuide = true
        end
        uiState.modalMode = nil
        ov:Hide()
    end, "danger")
    closeBtn:SetPoint("TOPRIGHT", box, "TOPRIGHT", -12, -12)

    local body = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -14)
    body:SetWidth(420)
    body:SetJustifyH("LEFT")
    ov.body = body

    local btnGroup = CreateFrame("Frame", nil, box)
    btnGroup:SetPoint("BOTTOMLEFT", box, "BOTTOMLEFT", 18, 14)
    btnGroup:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -18, 14)
    btnGroup:SetHeight(144)
    ov.btnGroup = btnGroup

    local b1 = CreateFlatButton(btnGroup, nil, 204, 26, "Zobrazit / Skryt Mini-HUD", function()
        if NS.ToggleHUD then NS.ToggleHUD() end
        NS.OpenModal("settings")
    end)
    b1:SetPoint("TOPLEFT", btnGroup, "TOPLEFT", 0, 0)
    ov.hudToggleBtn = b1

    local b2 = CreateFlatButton(btnGroup, nil, 204, 26, "Zamknout / Odemknout HUD", function()
        local s = NS.EnsureDB()
        s.locked = not s.locked
        if NS.UpdateHUD then NS.UpdateHUD() end
        NS.Print("Mini-HUD je nyni " .. (s.locked and "ZAMCEN." or "ODEMCEN."))
        NS.OpenModal("settings")
    end)
    b2:SetPoint("TOPRIGHT", btnGroup, "TOPRIGHT", 0, 0)

    local bZone = CreateFlatButton(btnGroup, nil, 420, 26, "[x] Zobrazovat upozorneni na nevhodnou zonu", function()
        local s = NS.EnsureDB()
        s.showWrongZoneWarning = not s.showWrongZoneWarning
        if not s.showWrongZoneWarning and NS.HideAdvisorBanner then
            NS.HideAdvisorBanner()
        end
        if NS.UpdateHUD then NS.UpdateHUD() end
        NS.Print("Upozorneni na nevhodnou zonu: " .. (s.showWrongZoneWarning and "|cff34d399ZAPNUTY|r" or "|cffef4444VYPNUTY|r"))
        NS.OpenModal("settings")
    end)
    bZone:SetPoint("TOPLEFT", b1, "BOTTOMLEFT", 0, -8)
    ov.zoneWarnToggleBtn = bZone

    local b3 = CreateFlatButton(btnGroup, nil, 204, 26, "Smart Advisor: ZAP", function()
        local s = NS.EnsureDB()
        s.advisorEnabled = not s.advisorEnabled
        NS.Print("Smart Advisor: " .. (s.advisorEnabled and "|cff34d399ZAPNUTY|r" or "|cffef4444VYPNUTY|r"))
        NS.OpenModal("settings")
    end)
    b3:SetPoint("TOPLEFT", bZone, "BOTTOMLEFT", 0, -8)
    ov.advisorToggleBtn = b3

    local b4 = CreateFlatButton(btnGroup, nil, 204, 26, "Overlay na mape (M): ZAP", function()
        local s = NS.EnsureDB()
        s.worldMapPins = not s.worldMapPins
        if NS.UpdateWorldMapPins then NS.UpdateWorldMapPins() end
        NS.Print("Popisky zon na WorldMapFrame (M): " .. (s.worldMapPins and "|cff34d399ZAPNUTY|r" or "|cffef4444VYPNUTY|r"))
        NS.OpenModal("settings")
    end)
    b4:SetPoint("TOPRIGHT", bZone, "BOTTOMRIGHT", 0, -8)
    ov.wmToggleBtn = b4

    local b5 = CreateFlatButton(btnGroup, nil, 204, 26, "Reset pozice oken", function()
        local s = NS.EnsureDB()
        s.hudPoint, s.hudRelPoint, s.hudX, s.hudY = "CENTER", "CENTER", 0, 0
        s.hudVisible = true
        if NS.ApplyHUDPosition then NS.ApplyHUDPosition() end
        NS.ResetMainWindowPosition()
        NS.Print("Pozice oken resetovana doprostred.")
    end)
    b5:SetPoint("TOPLEFT", b3, "BOTTOMLEFT", 0, -8)

    local b6 = CreateFlatButton(btnGroup, nil, 204, 26, "Ulozit data (Export)", function()
        NS.RefreshPlayerData(true, true)
        NS.RefreshAllUI()
    end, "gold")
    b6:SetPoint("TOPRIGHT", b4, "BOTTOMRIGHT", 0, -8)

    local guideOkBtn = CreateFlatButton(box, nil, 210, 28, "Rozumim, zacit hrat!", function()
        local s = NS.EnsureDB()
        s.seenGuide = true
        uiState.modalMode = nil
        ov:Hide()
    end, "gold")
    guideOkBtn:SetPoint("BOTTOM", box, "BOTTOM", 0, 16)
    guideOkBtn:Hide()
    ov.guideOkBtn = guideOkBtn

    return ov
end

function NS.OpenModal(mode)
    if not mainFrame then return end
    uiState.modalMode = mode
    local ov = mainFrame.modalOverlay
    local s = NS.EnsureDB()

    if mode == "guide" then
        ov.box:SetWidth(536)
        ov.box:SetHeight(412)
        ov.body:SetWidth(498)
        ov.title:SetText("|cffe5c158PRUVODCE PRO NOVACKY - JAK POUZIVAT VOXCODEX|r")
        ov.body:SetText(
            "|cffe8e2d5VoxCodex automaticky cte tvoji aktualni postavu (classu, level, frakci, profese i gear) a vzdy ti ukaze, co delat dal:|r\n\n"
                .. "|cffe5c1581. CO TED? (Uvodni obrazovka)|r\n"
                .. "|cffb5aa97Ukazuje idealni zonu pro tvuj level, vhodne dungeony a prvni kus gearu pro TVOU classu. Kliknutim na zlate tlacitko otevre primo danou oblast na mape!|r\n\n"
                .. "|cffe5c1582. HERNI MAPA (Klavesa M)|r\n"
                .. "|cffb5aa97Stiskni M a prejizdej mysi po zonach: |cff34d399Zelena|r = idealni ted, |cfffbbf24Zluta|r = dalsi cil, |cff8c8270Seda|r = moc nizky, |cffef4444Cervena|r = moc vysoky. Napravo od mapy mas filtry.|r\n\n"
                .. "|cffe5c1583. TALENTY & CLASSY|r\n"
                .. "|cffb5aa97V zalozce Talenty vidis postupku presne pro tvou classu (Lvl 10-60). Zlaty radek >> DALSI KROK << rika, kam prave ted dat dalsi talent bod.|r\n\n"
                .. "|cffe5c1584. PROFESE & AUKCE (AH)|r\n"
                .. "|cffb5aa97Najed mysi na recept pro pravy WoW item a tooltip (Shift-klik jej vlozi do chatu). U aukcionare klikni na 'Skenovat moje profese' pro zivy vypocet zisku!|r\n\n"
                .. "|cffe5c1585. MINI-HUD & PRIKAZY|r\n"
                .. "|cffb5aa97Maly HUD muzes odemknout (ikona zamku) a pretahnout. V chatu funguje |cffffffff/vcx|r (hlavni okno), |cffffffff/vcx hud|r (prepne HUD) a |cffffffff/vcx map|r (mapa).|r"
        )
        ov.btnGroup:Hide()
        if ov.guideOkBtn then ov.guideOkBtn:Show() end
    elseif mode == "settings" then
        ov.box:SetWidth(456)
        ov.box:SetHeight(356)
        ov.body:SetWidth(420)
        ov.title:SetText("|cffe5c158NASTAVENI VOXCODEX (WOW FOREVER 1.60.2)|r")
        ov.body:SetText(
            "|cffe8e2d5Nastaveni se uklada okamzite do VoxCodexDB a plati i po /reload.\n\n"
                .. "|cffe5c158Mini-HUD:|r " .. (s.hudVisible and "|cff34d399ZOBRAZEN|r" or "|cff8c8270SKRYTY|r") .. "   |cff8c8270*|r   |cffe5c158Nevhodna zona:|r " .. (s.showWrongZoneWarning and "|cff34d399ZAP|r" or "|cffef4444VYP|r") .. "\n"
                .. "|cffe5c158Smart Advisor:|r " .. (s.advisorEnabled and "|cff34d399ZAP|r" or "|cffef4444VYP|r") .. "   |cff8c8270*|r   |cffe5c158Mapa (M) Overlay:|r " .. (s.worldMapPins and "|cff34d399ZAP|r" or "|cffef4444VYP|r") .. "\n\n"
                .. "|cffe5c158Prikazy:|r /vcx  *  /vcx hud  *  /vcx map  *  /vcx prof  *  /vcx scan|r"
        )
        if ov.hudToggleBtn then
            ov.hudToggleBtn.labelText:SetText(s.hudVisible and "Mini-HUD: |cff34d399ZOBRAZEN|r" or "Mini-HUD: |cff8c8270SKRYTY|r")
        end
        if ov.zoneWarnToggleBtn then
            ov.zoneWarnToggleBtn.labelText:SetText(
                s.showWrongZoneWarning
                    and "|cff34d399[x]|r Zobrazovat upozorneni na nevhodnou zonu"
                    or "|cff8c8270[ ]|r Zobrazovat upozorneni na nevhodnou zonu"
            )
        end
        if ov.advisorToggleBtn then
            ov.advisorToggleBtn.labelText:SetText(s.advisorEnabled and "|cff34d399Smart Advisor: ZAP|r" or "|cffef4444Smart Advisor: VYP|r")
        end
        if ov.wmToggleBtn then
            ov.wmToggleBtn.labelText:SetText(s.worldMapPins and "|cff34d399Mapa (M) Overlay: ZAP|r" or "|cffef4444Mapa (M) Overlay: VYP|r")
        end
        if ov.guideOkBtn then ov.guideOkBtn:Hide() end
        ov.btnGroup:Show()
    else
        ov.box:SetWidth(456)
        ov.box:SetHeight(324)
        ov.body:SetWidth(420)
        ov.title:SetText("|cffe5c158O APLIKACI VOXCODEX|r")
        ov.body:SetText(
            "|cffe5c158VoxCodex v" .. NS.VERSION .. "|r  (StudioVoxario)\n"
                .. "Komunitni pruvodce pro World of Warcraft: Forever (klient 1.60.2, max level 60).\n\n"
                .. "|cffe8e2d5* 100% nativni WoW Lua (nulove externi knihovny, 0% CPU v necinnosti)\n"
                .. "* Kompletni buildy, talenty, gear a tahaky pro VSECH 9 class\n"
                .. "* Integrace levelu zon primo do herni mapy (M) s primym priblizenim\n"
                .. "* Realne WoW itemy a zivy AH skener v Profesich & Craftingu\n\n"
                .. "|cff8c8270Neoficialni fanouskovsky komunitni nastroj bez vazby na puvodni vydavatele.|r"
        )
        if ov.guideOkBtn then ov.guideOkBtn:Hide() end
        ov.btnGroup:Hide()
    end
    ov:Show()
end

-- =========================================================================
-- HLAVNI OKNO (960 x 620) - FLAT DARK & GOLD
-- =========================================================================
function NS.InitMainWindow()
    if mainFrame then return mainFrame end

    local f = CreateFrame("Frame", "VoxCodexMainFrame", UIParent, NS.BACKDROP_TEMPLATE)
    f:SetWidth(960)
    f:SetHeight(620)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    f:SetFrameStrata("HIGH")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:Hide()
    NS.ApplyFlatBackdrop(f, NS.THEME.bgWindow, NS.THEME.borderMain)

    if UISpecialFrames then
        local exists = false
        for _, n in ipairs(UISpecialFrames) do
            if n == "VoxCodexMainFrame" then exists = true break end
        end
        if not exists then
            (tinsert or table.insert)(UISpecialFrames, "VoxCodexMainFrame")
        end
    end

    -- ---------------------------------------------------------------------
    -- 1. HORNI LISTA (Header, vyska 52px)
    -- ---------------------------------------------------------------------
    local header = CreateFrame("Frame", nil, f, NS.BACKDROP_TEMPLATE)
    header:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    header:SetHeight(52)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    NS.ApplyFlatBackdrop(header, NS.THEME.bgHeader, NS.THEME.borderInset)
    header:SetScript("OnDragStart", function() f:StartMoving() end)
    header:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)

    local logoBox = CreateFrame("Frame", nil, header, NS.BACKDROP_TEMPLATE)
    logoBox:SetWidth(32)
    logoBox:SetHeight(32)
    logoBox:SetPoint("LEFT", header, "LEFT", 12, 0)
    NS.ApplyFlatBackdrop(logoBox, NS.THEME.bgInset, NS.THEME.borderGold)
    local logoTex = logoBox:CreateTexture(nil, "ARTWORK")
    logoTex:SetPoint("TOPLEFT", logoBox, "TOPLEFT", 1, -1)
    logoTex:SetPoint("BOTTOMRIGHT", logoBox, "BOTTOMRIGHT", -1, 1)
    logoTex:SetTexture(NS.LOGO_TEXTURE)
    logoTex:SetTexCoord(0.02, 0.98, 0.02, 0.98)

    local brand = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    brand:SetPoint("TOPLEFT", logoBox, "TOPRIGHT", 10, -1)
    brand:SetText("|cffe5c158VOXCODEX|r")

    local verBadge = CreateBadge(header, NS.THEME.bgInset, NS.THEME.borderGoldSoft, "c8a253")
    verBadge:SetPoint("LEFT", brand, "RIGHT", 8, 0)
    verBadge:SetBadgeText("WOW FOREVER 1.60.2")

    local subtitle = header:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    subtitle:SetPoint("TOPLEFT", brand, "BOTTOMLEFT", 0, -2)
    subtitle:SetText("|cff8c8270Komunitni MMORPG Pruvodce (StudioVoxario)|r")

    -- Prostredni box s aktivni postavou
    local charPill = CreateFrame("Frame", nil, header, NS.BACKDROP_TEMPLATE)
    charPill:SetHeight(30)
    charPill:SetWidth(290)
    charPill:SetPoint("CENTER", header, "CENTER", -10, 0)
    NS.ApplyFlatBackdrop(charPill, NS.THEME.bgInset, NS.THEME.borderCard)
    local charPillText = charPill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    charPillText:SetPoint("CENTER", charPill, "CENTER", 0, 0)
    charPillText:SetWidth(278)
    charPillText:SetJustifyH("CENTER")
    f.charPillText = charPillText

    -- Tlacitka vpravo
    local closeBtn = CreateFlatButton(header, nil, 26, 26, "X", function() f:Hide() end, "danger")
    closeBtn:SetPoint("RIGHT", header, "RIGHT", -12, 0)

    local aboutBtn = CreateFlatButton(header, nil, 26, 26, "?", function() NS.OpenModal("about") end)
    aboutBtn:SetPoint("RIGHT", closeBtn, "LEFT", -6, 0)

    local setBtn = CreateFlatButton(header, nil, 80, 26, "Nastaveni", function() NS.OpenModal("settings") end)
    setBtn:SetPoint("RIGHT", aboutBtn, "LEFT", -6, 0)

    local guideBtn = CreateFlatButton(header, nil, 82, 26, "Jak zacit?", function() NS.OpenModal("guide") end, "gold")
    guideBtn:SetPoint("RIGHT", setBtn, "LEFT", -6, 0)

    -- ---------------------------------------------------------------------
    -- 2. LEVY SIDEBAR (sirka 210px)
    -- ---------------------------------------------------------------------
    local sidebar = CreateFrame("Frame", nil, f, NS.BACKDROP_TEMPLATE)
    sidebar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
    sidebar:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 1, 1)
    sidebar:SetWidth(210)
    NS.ApplyFlatBackdrop(sidebar, NS.THEME.bgSidebar, NS.THEME.borderInset)

    local modHdr = sidebar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    modHdr:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 14, -12)
    modHdr:SetText("|cff8c8270MODULY KODEXU|r")

    for i, tab in ipairs(TABS) do
        local tb = CreateFrame("Button", nil, sidebar, NS.BACKDROP_TEMPLATE)
        tb:SetWidth(186)
        tb:SetHeight(35)
        tb:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 12, -26 - (i - 1) * 39)
        NS.ApplyFlatBackdrop(tb, NS.THEME.bgCard, NS.THEME.borderInset)

        local icoBox = CreateFrame("Frame", nil, tb, NS.BACKDROP_TEMPLATE)
        icoBox:SetWidth(22)
        icoBox:SetHeight(22)
        icoBox:SetPoint("LEFT", tb, "LEFT", 9, 0)
        NS.ApplyFlatBackdrop(icoBox, NS.THEME.bgInset, NS.THEME.borderCard)
        local ico = icoBox:CreateTexture(nil, "ARTWORK")
        ico:SetPoint("TOPLEFT", icoBox, "TOPLEFT", 1, -1)
        ico:SetPoint("BOTTOMRIGHT", icoBox, "BOTTOMRIGHT", -1, 1)
        SetCroppedIcon(ico, tab.icon)
        tb.icoBox = icoBox

        local t1 = tb:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        t1:SetPoint("TOPLEFT", icoBox, "TOPRIGHT", 9, 1)
        t1:SetText(tab.title)
        tb.titleTxt = t1

        local t2 = tb:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        t2:SetPoint("TOPLEFT", t1, "BOTTOMLEFT", 0, -2)
        t2:SetText("|cff8c8270" .. tab.sub .. "|r")
        tb.subTxt = t2

        tb.tabId = tab.id
        tb:SetScript("OnEnter", function(self)
            local b = self or this
            if uiState.activeTab ~= b.tabId then
                NS.ApplyFlatBackdrop(b, NS.THEME.bgCardHover, NS.THEME.borderCard)
            end
        end)
        tb:SetScript("OnLeave", function(self)
            local b = self or this
            if uiState.activeTab ~= b.tabId then
                NS.ApplyFlatBackdrop(b, NS.THEME.bgCard, NS.THEME.borderInset)
            end
        end)
        tb:SetScript("OnClick", function()
            uiState.activeTab = tab.id
            if f.searchBox and f.searchBox:GetText() ~= "" then
                f.searchBox:SetText("")
                uiState.searchText = ""
            end
            NS.RefreshMainWindow()
        end)
        tabButtons[i] = tb
    end

    -- Rychle tlacitko pro otevreni herni mapy (M) s barevnymi zonami
    local openWorldMapBtn = CreateFlatButton(sidebar, nil, 186, 26, "Otevrit Herni Mapu (M)", function()
        if NS.OpenWorldMapContinent then
            NS.OpenWorldMapContinent(nil)
        end
    end, "gold")
    openWorldMapBtn:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 12, -346)

    -- Spodni box v sidebaru: AKTIVNI POSTAVA (Ziva data vs. Nahled 1-60)
    local charBox = CreateFrame("Frame", nil, sidebar, NS.BACKDROP_TEMPLATE)
    charBox:SetPoint("BOTTOMLEFT", sidebar, "BOTTOMLEFT", 10, 10)
    charBox:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", -10, 10)
    charBox:SetHeight(124)
    NS.ApplyFlatBackdrop(charBox, NS.THEME.bgInset, NS.THEME.borderCard)

    local cbHdr = charBox:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    cbHdr:SetPoint("TOPLEFT", charBox, "TOPLEFT", 10, -8)
    cbHdr:SetText("|cffe5c158AKTIVNI POSTAVA|r")

    local modeToggle = CreateFlatButton(charBox, nil, 64, 18, "ZIVE", function()
        NS.preview.enabled = not NS.preview.enabled
        if NS.preview.enabled then
            NS.preview.class = NS.livePlayer.class or "WARRIOR"
            NS.preview.level = NS.ClampLevel(NS.livePlayer.level or 60)
            NS.preview.zone = NS.livePlayer.zone or "Mount Hyjal"
            NS.preview.faction = NS.livePlayer.faction or "Alliance"
        end
        NS.RefreshAllUI()
    end)
    modeToggle:SetPoint("TOPRIGHT", charBox, "TOPRIGHT", -8, -6)
    f.modeToggle = modeToggle

    local cbInfo = charBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cbInfo:SetPoint("TOPLEFT", cbHdr, "BOTTOMLEFT", 0, -6)
    cbInfo:SetWidth(170)
    cbInfo:SetJustifyH("LEFT")
    f.sidebarCharInfo = cbInfo

    local clsBtn = CreateFlatButton(charBox, nil, 170, 20, "Classa: Warrior", function()
        NS.preview.enabled = true
        local curIdx = 1
        for i, c in ipairs(NS.CLASS_ORDER) do
            if c == NS.preview.class then curIdx = i break end
        end
        local nextIdx = curIdx + 1
        if nextIdx > #NS.CLASS_ORDER then nextIdx = 1 end
        NS.preview.class = NS.CLASS_ORDER[nextIdx]
        NS.RefreshAllUI()
    end)
    clsBtn:SetPoint("BOTTOMLEFT", charBox, "BOTTOMLEFT", 10, 34)
    f.previewClsBtn = clsBtn

    local lvlMinus = CreateFlatButton(charBox, nil, 28, 20, "-", function()
        NS.preview.enabled = true
        NS.preview.level = NS.ClampLevel((NS.preview.level or 60) - 1)
        NS.RefreshAllUI()
    end)
    lvlMinus:SetPoint("BOTTOMLEFT", charBox, "BOTTOMLEFT", 10, 8)

    local lvlPlus = CreateFlatButton(charBox, nil, 28, 20, "+", function()
        NS.preview.enabled = true
        NS.preview.level = NS.ClampLevel((NS.preview.level or 60) + 1)
        NS.RefreshAllUI()
    end)
    lvlPlus:SetPoint("BOTTOMRIGHT", charBox, "BOTTOMRIGHT", -10, 8)

    local lvlRead = charBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lvlRead:SetPoint("LEFT", lvlMinus, "RIGHT", 4, 0)
    lvlRead:SetPoint("RIGHT", lvlPlus, "LEFT", -4, 0)
    lvlRead:SetJustifyH("CENTER")
    f.previewLvlText = lvlRead

    -- ---------------------------------------------------------------------
    -- 3. PRAVY OBSAHOVY PANEL (oddeleny Row 1 Search Bar + Row 2 Sub-Filtry!)
    -- ---------------------------------------------------------------------
    local rightArea = CreateFrame("Frame", nil, f)
    rightArea:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 10, -10)
    rightArea:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -10, 10)
    f.rightArea = rightArea

    -- ROW 1: Nadpis aktivni sekce (vlevo) + Search Box (vpravo) -> ZADNE PREKRYVANI
    local searchRow = CreateFrame("Frame", nil, rightArea)
    searchRow:SetPoint("TOPLEFT", rightArea, "TOPLEFT", 0, 0)
    searchRow:SetPoint("TOPRIGHT", rightArea, "TOPRIGHT", 0, 0)
    searchRow:SetHeight(24)
    f.searchRow = searchRow

    local sectionTitle = searchRow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    sectionTitle:SetPoint("LEFT", searchRow, "LEFT", 2, 0)
    sectionTitle:SetWidth(420)
    sectionTitle:SetJustifyH("LEFT")
    f.sectionTitle = sectionTitle

    local searchWrap = CreateFrame("Frame", nil, searchRow, NS.BACKDROP_TEMPLATE)
    searchWrap:SetWidth(232)
    searchWrap:SetHeight(24)
    searchWrap:SetPoint("RIGHT", searchRow, "RIGHT", 0, 0)
    NS.ApplyFlatBackdrop(searchWrap, NS.THEME.bgInset, NS.THEME.borderCard)

    local searchLbl = searchWrap:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    searchLbl:SetPoint("LEFT", searchWrap, "LEFT", 7, 0)
    searchLbl:SetText("|cff8c8270Hledat:|r")

    local searchBox = CreateFrame("EditBox", "VoxCodexSearchBox", searchWrap)
    searchBox:SetAutoFocus(false)
    searchBox:SetFontObject(GameFontHighlightSmall)
    searchBox:SetPoint("LEFT", searchLbl, "RIGHT", 5, 0)
    searchBox:SetPoint("RIGHT", searchWrap, "RIGHT", -22, 0)
    searchBox:SetHeight(20)
    searchBox:SetScript("OnEscapePressed", function(self) (self or this):ClearFocus() end)
    searchBox:SetScript("OnEnterPressed", function(self) (self or this):ClearFocus() end)
    searchBox:SetScript("OnTextChanged", function(self)
        local eb = self or this
        uiState.searchText = string.gsub(eb:GetText() or "", "^%s*(.-)%s*$", "%1")
        NS.RefreshMainWindow()
    end)
    f.searchBox = searchBox

    local clearBtn = CreateFlatButton(searchWrap, nil, 18, 18, "x", function()
        searchBox:SetText("")
        searchBox:ClearFocus()
        uiState.searchText = ""
        NS.RefreshMainWindow()
    end)
    clearBtn:SetPoint("RIGHT", searchWrap, "RIGHT", -3, 0)

    -- ROW 2: Vyhrazeny radek pro sub-filtry (Wiki, Talenty, BiS) - zcela mimo Search Box!
    local filterBar = CreateFrame("Frame", nil, rightArea)
    filterBar:SetPoint("TOPLEFT", searchRow, "BOTTOMLEFT", 0, -6)
    filterBar:SetPoint("TOPRIGHT", searchRow, "BOTTOMRIGHT", 0, -6)
    filterBar:SetHeight(24)
    filterBar:Hide()
    f.filterBar = filterBar

    -- Kontejner obsahu (dynamicky se pripina pod searchRow nebo pod filterBar)
    local bodyContainer = CreateFrame("Frame", nil, rightArea)
    bodyContainer:SetPoint("TOPLEFT", searchRow, "BOTTOMLEFT", 0, -8)
    bodyContainer:SetPoint("BOTTOMRIGHT", rightArea, "BOTTOMRIGHT", 0, 0)
    f.bodyContainer = bodyContainer

    -- A) Dashboard "Co ted?"
    f.dashboardFrame = BuildAdvisorDashboard(bodyContainer)

    -- A2) Dungeony & Loot (Master-Detail -> DungeonsView.lua)
    f.dungeonsFrame = NS.BuildDungeonsPanel and NS.BuildDungeonsPanel(bodyContainer, ShowItemOrCustomTooltip) or CreateFrame("Frame", nil, bodyContainer)
    f.dungeonsFrame:Hide()

    -- B) Master-Detail Wiki
    f.wikiFrame = BuildWikiMasterDetail(bodyContainer)
    f.wikiFrame:Hide()

    -- C) Interaktivni Classy & Specy
    f.classesFrame = BuildClassesPanel(bodyContainer)
    f.classesFrame:Hide()

    -- C1) Prepracovany tabulkovy BiS layout (-> BisView.lua)
    f.bisFrame = NS.BuildBisPanel and NS.BuildBisPanel(bodyContainer, ShowItemOrCustomTooltip) or CreateFrame("Frame", nil, bodyContainer)
    f.bisFrame:Hide()

    -- C2) Profese & Crafting
    f.profFrame = BuildProfessionsPanel(bodyContainer)
    f.profFrame:Hide()

    -- D) Scrollovaci kontejner (Talenty Roadmap, BiS Checklist, Tahak, Global Search)
    local sf = CreateFrame("ScrollFrame", "VoxCodexMainScrollFrame", bodyContainer, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", bodyContainer, "TOPLEFT", 0, 0)
    sf:SetPoint("BOTTOMRIGHT", bodyContainer, "BOTTOMRIGHT", -24, 0)

    local sc = CreateFrame("Frame", nil, sf)
    sc:SetWidth(698)
    sc:SetHeight(480)
    sf:SetScrollChild(sc)
    sf:Hide()

    f.scrollFrame = sf
    f.scrollChild = sc
    f.modalOverlay = BuildModalOverlay(f)

    mainFrame = f
    NS.RefreshMainWindow()
    return f
end

-- =========================================================================
-- PREKRESLENI HLAVNIHO OKNA
-- =========================================================================
local TAB_TITLES = {
    advisor     = "RADCE 'CO TED?'  *  PREHLED DALSIHO KROKU",
    dungeons    = "DUNGEONY & LOOT  *  BOSSOVE A REALNE DROPY (WOW FOREVER)",
    wiki        = "WIKI / CODEX  *  PRUVODCE ZONAMI, GEAREM & FOREVER",
    classes     = "CLASSY & SPECY  *  ZIVE STATY & PRUVODCE",
    builds      = "TALENTY & BUILDY  *  ZIVE TALENTY & ROADMAP",
    gear        = "VYBAVENI (BIS)  *  TABULKOVY PREHLED PO SLOTECH",
    professions = "PROFESE & CRAFTING  *  ZIVE NAUCENE RECEPTY, AH & NAVOD",
    cheatsheet  = "TAHAK PRO HRANI  *  STATY, ROTACE & ENCHANTY",
}

function NS.IsMainWindowShown()
    return (mainFrame ~= nil) and (mainFrame:IsShown() == true)
end

function NS.RefreshMainWindow(forceRefresh)
    if not mainFrame then return end
    if (not forceRefresh) and (not mainFrame:IsShown()) then return end

    local p = NS.GetDisplayPlayer()
    local clsInfo = NS.GetClassInfo(p.class)
    local clsCol = NS.CLASS_COLORS[p.class] or "ffffff"

    -- Horni pill postavy
    local modeTag = p.isPreview and "  |cffe5c158[NAHLED]|r" or "  |cff34d399[ZIVE]|r"
    mainFrame.charPillText:SetText(
        "|cff" .. clsCol .. p.name .. "|r  |cff8c8270|||r  |cffe8e2d5Lvl " .. p.level .. "|r  |cff8c8270|||r  |cffe5c158" .. (p.faction or "Neutral") .. "|r  |cff8c8270|||r  |cffe8e2d5" .. p.zone .. "|r" .. modeTag
    )

    -- Sidebar postava
    if NS.preview.enabled then
        NS.ApplyFlatBackdrop(mainFrame.modeToggle, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
        mainFrame.modeToggle.labelText:SetText("|cffe8e2d5NAHLED|r")
    else
        NS.ApplyFlatBackdrop(mainFrame.modeToggle, NS.THEME.bgTeal, NS.THEME.borderTeal)
        mainFrame.modeToggle.labelText:SetText("|cff34d399ZIVE|r")
    end
    mainFrame.sidebarCharInfo:SetText(
        "|cff" .. clsCol .. p.name .. "|r (" .. clsInfo.name .. ")\n|cff8c8270" .. p.zone .. " (" .. (p.faction or "Neutral") .. ")|r"
    )
    mainFrame.previewClsBtn.labelText:SetText("Classa: |cff" .. clsCol .. clsInfo.name .. "|r")
    mainFrame.previewLvlText:SetText("|cffe8e2d5Lvl " .. p.level .. " / 60|r")

    -- Zvyrazneni aktivni zalozky v sidebaru
    for _, tb in ipairs(tabButtons) do
        local isAct = (tb.tabId == uiState.activeTab)
        if isAct then
            NS.ApplyFlatBackdrop(tb, NS.THEME.bgActiveTab, NS.THEME.borderGold)
            NS.ApplyFlatBackdrop(tb.icoBox, NS.THEME.bgInset, NS.THEME.borderGold)
            tb.titleTxt:SetTextColor(0.98, 0.88, 0.52)
        else
            NS.ApplyFlatBackdrop(tb, NS.THEME.bgCard, NS.THEME.borderInset)
            NS.ApplyFlatBackdrop(tb.icoBox, NS.THEME.bgInset, NS.THEME.borderCard)
            tb.titleTxt:SetTextColor(0.84, 0.80, 0.72)
        end
    end

    -- Skryj vsechny panely pred vyberem aktivniho
    mainFrame.dashboardFrame:Hide()
    if mainFrame.dungeonsFrame then mainFrame.dungeonsFrame:Hide() end
    mainFrame.wikiFrame:Hide()
    mainFrame.classesFrame:Hide()
    if mainFrame.bisFrame then mainFrame.bisFrame:Hide() end
    mainFrame.profFrame:Hide()
    mainFrame.scrollFrame:Hide()

    local hasSearch = (uiState.searchText and uiState.searchText ~= "")
    local usesFilterRow = (not hasSearch) and (
        uiState.activeTab == "dungeons"
        or uiState.activeTab == "wiki"
        or uiState.activeTab == "builds"
        or uiState.activeTab == "gear"
        or uiState.activeTab == "professions"
    )

    -- Dynamicky ukotvi obsah pod Row 2 (pokud ma zalozka filtry) nebo primo pod Row 1
    mainFrame.bodyContainer:ClearAllPoints()
    if usesFilterRow then
        mainFrame.bodyContainer:SetPoint("TOPLEFT", mainFrame.filterBar, "BOTTOMLEFT", 0, -8)
    else
        HideSubFilters()
        mainFrame.bodyContainer:SetPoint("TOPLEFT", mainFrame.searchRow, "BOTTOMLEFT", 0, -8)
    end
    mainFrame.bodyContainer:SetPoint("BOTTOMRIGHT", mainFrame.rightArea, "BOTTOMRIGHT", 0, 0)

    if hasSearch then
        mainFrame.sectionTitle:SetText("|cffe5c158VYHLEDAVANI V CELEM KODEXU|r")
        mainFrame.scrollFrame:Show()
        RenderGlobalSearch(uiState.searchText)
        return
    end

    mainFrame.sectionTitle:SetText("|cffe5c158" .. (TAB_TITLES[uiState.activeTab] or "VOXCODEX") .. "|r")

    if uiState.activeTab == "advisor" then
        mainFrame.dashboardFrame:Show()
        RefreshAdvisorDashboard()
    elseif uiState.activeTab == "dungeons" then
        mainFrame.dungeonsFrame:Show()
        if NS.RenderDungeonsTab then NS.RenderDungeonsTab(SetSubFilters) end
    elseif uiState.activeTab == "wiki" then
        mainFrame.wikiFrame:Show()
        RenderWikiTab()
    elseif uiState.activeTab == "classes" then
        mainFrame.classesFrame:Show()
        RefreshClassesPanel()
    elseif uiState.activeTab == "builds" then
        mainFrame.scrollFrame:Show()
        RenderBuildsTab()
    elseif uiState.activeTab == "gear" then
        mainFrame.bisFrame:Show()
        RenderGearTab()
    elseif uiState.activeTab == "professions" then
        mainFrame.profFrame:Show()
        RenderProfessionsTab()
    elseif uiState.activeTab == "cheatsheet" then
        mainFrame.scrollFrame:Show()
        RenderCheatSheetTab()
    end
end

-- =========================================================================
-- OTEVIRANI OKNA & EXTERNI PROPOJENI (z Mapy, Smart Advisora a /vc prikazu)
-- =========================================================================
function NS.ToggleMainWindow()
    if not mainFrame then NS.InitMainWindow() end
    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        NS.RefreshPlayerData(false, false)
        mainFrame:Show()
        NS.RefreshMainWindow(true)
        local s = NS.EnsureDB()
        if not s.seenGuide then
            NS.OpenModal("guide")
        end
    end
end

function NS.OpenMainTab(tabId)
    if tabId == "map" then
        if NS.OpenWorldMapContinent then
            NS.OpenWorldMapContinent(nil)
        end
        return
    end
    if not mainFrame then NS.InitMainWindow() end
    uiState.activeTab = tabId or "advisor"
    if mainFrame.searchBox then
        mainFrame.searchBox:SetText("")
        uiState.searchText = ""
    end
    NS.RefreshPlayerData(false, false)
    mainFrame:Show()
    NS.RefreshMainWindow(true)
end

function NS.OpenWikiCategory(cat)
    if not mainFrame then NS.InitMainWindow() end
    uiState.activeTab = "wiki"
    uiState.wikiCat = cat or "zones"
    uiState.selectedWikiId = nil
    if mainFrame.searchBox then
        mainFrame.searchBox:SetText("")
        uiState.searchText = ""
    end
    NS.RefreshPlayerData(false, false)
    mainFrame:Show()
    NS.RefreshMainWindow(true)
end

function NS.OpenWikiEntry(wikiId)
    if not mainFrame then NS.InitMainWindow() end
    local found = nil
    for _, w in ipairs(NS.WikiDB or {}) do
        if w.id == wikiId then
            found = w
            break
        end
    end
    uiState.activeTab = "wiki"
    uiState.wikiMatchMe = false
    if found then
        uiState.wikiCat = found.category
        uiState.selectedWikiId = found.id
        local p = NS.GetDisplayPlayer()
        if found.faction and found.faction ~= "Both" and found.faction ~= p.faction then
            uiState.wikiShowAllFactions = true
        end
    end
    if mainFrame.searchBox then
        mainFrame.searchBox:SetText("")
        uiState.searchText = ""
    end
    NS.RefreshPlayerData(false, false)
    mainFrame:Show()
    NS.RefreshMainWindow(true)
end

function NS.OpenWikiForZone(zoneId)
    if not zoneId then
        NS.OpenWikiCategory("zones")
        return
    end
    for _, w in ipairs(NS.WikiDB or {}) do
        if w.zoneId == zoneId then
            NS.OpenWikiEntry(w.id)
            return
        end
    end
    NS.OpenWikiCategory("zones")
end

function NS.OpenProfessionsTab(profId)
    if not mainFrame then NS.InitMainWindow() end
    uiState.activeTab = "professions"
    if profId and NS.ProfessionsDB and NS.ProfessionsDB[profId] then
        uiState.selectedProfId = profId
    end
    if mainFrame.searchBox then
        mainFrame.searchBox:SetText("")
        uiState.searchText = ""
    end
    NS.RefreshPlayerData(false, false)
    mainFrame:Show()
    NS.RefreshMainWindow(true)
end

function NS.ResetMainWindowPosition()
    if not mainFrame then return end
    mainFrame:ClearAllPoints()
    mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
end

-- =========================================================================
-- KRUHOVE TLACITKO U MINIMAPY (0 externich knihoven)
-- =========================================================================
local function UpdateMinimapButtonPosition()
    if not minimapBtn or not Minimap then return end
    local s = NS.EnsureDB()
    local angle = math.rad(s.minimapAngle or 215)
    local radius = 80
    minimapBtn:ClearAllPoints()
    minimapBtn:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

function NS.InitMinimapButton()
    if minimapBtn or not Minimap then return end

    local btn = CreateFrame("Button", "VoxCodexMinimapButton", Minimap)
    btn:SetWidth(31)
    btn:SetHeight(31)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:EnableMouse(true)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")

    local icon = btn:CreateTexture(nil, "BACKGROUND")
    icon:SetWidth(20)
    icon:SetHeight(20)
    icon:SetPoint("CENTER", btn, "CENTER", 0, 1)
    icon:SetTexture(NS.LOGO_TEXTURE)
    icon:SetTexCoord(0.04, 0.96, 0.04, 0.96)

    local border = btn:CreateTexture(nil, "OVERLAY")
    border:SetWidth(53)
    border:SetHeight(53)
    border:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    btn:SetScript("OnClick", function(self, button)
        local mouseBtn = button or arg1
        if mouseBtn == "RightButton" then
            if NS.ToggleHUD then NS.ToggleHUD() end
        else
            NS.ToggleMainWindow()
        end
    end)

    btn:SetScript("OnDragStart", function(self)
        local b = self or this
        b:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            cx, cy = cx / scale, cy / scale
            local deg = math.deg(math.atan2(cy - my, cx - mx))
            local s = NS.EnsureDB()
            s.minimapAngle = deg
            UpdateMinimapButtonPosition()
        end)
    end)

    btn:SetScript("OnDragStop", function(self)
        local b = self or this
        b:SetScript("OnUpdate", nil)
    end)

    btn:SetScript("OnEnter", function(self)
        local b = self or this
        if GameTooltip then
            GameTooltip:SetOwner(b, "ANCHOR_LEFT")
            GameTooltip:SetText("|cffe5c158VoxCodex|r (v" .. NS.VERSION .. ")")
            GameTooltip:AddLine("Levy klik: Otevrit / zavrit hlavni okno", 0.91, 0.89, 0.84)
            GameTooltip:AddLine("Pravy klik: Zobrazit / skryt Mini-HUD", 0.91, 0.89, 0.84)
            GameTooltip:AddLine("Klavesa M: Zony & levely primo na herni mape", 0.20, 0.83, 0.60)
            GameTooltip:AddLine("Tahni mysi: Presunout kolem minimapy", 0.55, 0.51, 0.44)
            GameTooltip:Show()
        end
    end)

    btn:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)

    minimapBtn = btn
    UpdateMinimapButtonPosition()
end
