-- VoxCodex - BisView.lua (StudioVoxario)
-- Prepracovany tabulkovy/kartovy BiS layout pro WoW Forever 1.60.2:
--   - Horni filtry: Classa (vychozi = moje aktualni) + Role (Vse / Tank / Healer / Melee DPS / Ranged DPS)
--     + Faze (Leveling / Pre-Raid / Endgame WoW Forever)
--   - Pevne radky (40px) se sloupci: Ikona itemu | Slot | Nazev v barve kvality (plny GameTooltip) | Zdroj (Drop) | Stav ([OK] Mas)
-- 100% ciste ASCII a nativni WoW API

VoxCodexNS = VoxCodexNS or {}
local NS = VoxCodexNS

local bisPanel = nil
local bisClassBtns = {}
local bisRoleBtns = {}
local bisRowPool = {}

local bisState = {
    classId = nil,      -- nil = automaticky aktualni classa postavy
    role = "all",       -- all | tank | healer | melee | ranged
    phase = "pre",      -- leveling | pre | bis
    lastLiveClass = nil,
}

local ROLE_FILTERS = {
    { id = "all",    label = "Vse",        width = 48 },
    { id = "tank",   label = "Tank",       width = 56 },
    { id = "healer", label = "Healer",     width = 64 },
    { id = "melee",  label = "Melee DPS",  width = 84 },
    { id = "ranged", label = "Ranged DPS", width = 92 },
}

local CLASS_ROLES = {
    WARRIOR = { tank = true, melee = true },
    PALADIN = { tank = true, healer = true, melee = true },
    HUNTER  = { ranged = true },
    ROGUE   = { melee = true },
    PRIEST  = { healer = true, ranged = true },
    SHAMAN  = { healer = true, melee = true, ranged = true },
    MAGE    = { ranged = true },
    WARLOCK = { ranged = true },
    DRUID   = { tank = true, healer = true, melee = true, ranged = true },
}

local CLASS_ROLE_LABEL = {
    WARRIOR = "Tank / Melee DPS",
    PALADIN = "Healer / Tank / Melee",
    HUNTER  = "Ranged DPS",
    ROGUE   = "Melee DPS",
    PRIEST  = "Healer / Ranged DPS",
    SHAMAN  = "Healer / Melee / Ranged",
    MAGE    = "Ranged DPS",
    WARLOCK = "Ranged DPS",
    DRUID   = "Tank / Healer / DPS",
}

local function SetCroppedIcon(tex, path)
    tex:SetTexture(path or "Interface\\Icons\\INV_Misc_QuestionMark")
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
end

local function AcquireBisRow(idx)
    local row = bisRowPool[idx]
    if row then return row end

    row = CreateFrame("Button", nil, bisPanel.scrollChild, NS.BACKDROP_TEMPLATE)
    row:SetWidth(692)
    row:SetHeight(40)
    row:RegisterForClicks("LeftButtonUp")

    local accent = row:CreateTexture(nil, "ARTWORK")
    accent:SetWidth(3)
    accent:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -1)
    accent:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 1, 1)
    row.accentBar = accent

    -- Sloupec 1: Ikona itemu (28x28)
    local iconBox = CreateFrame("Frame", nil, row, NS.BACKDROP_TEMPLATE)
    iconBox:SetWidth(28)
    iconBox:SetHeight(28)
    iconBox:SetPoint("LEFT", row, "LEFT", 10, 0)
    NS.ApplyFlatBackdrop(iconBox, NS.THEME.bgInset, NS.THEME.borderGoldSoft)
    local iconTex = iconBox:CreateTexture(nil, "ARTWORK")
    iconTex:SetPoint("TOPLEFT", iconBox, "TOPLEFT", 1, -1)
    iconTex:SetPoint("BOTTOMRIGHT", iconBox, "BOTTOMRIGHT", -1, 1)
    row.iconBox = iconBox
    row.iconTex = iconTex

    -- Sloupec 2: Slot (pevna sirka 86px, tlumena barva)
    local slotTxt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    slotTxt:SetPoint("LEFT", iconBox, "RIGHT", 8, 0)
    slotTxt:SetWidth(86)
    slotTxt:SetJustifyH("LEFT")
    row.slotTxt = slotTxt

    -- Sloupec 3: Nazev itemu v barve kvality (sirka 214px)
    local nameTxt = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    nameTxt:SetPoint("LEFT", slotTxt, "RIGHT", 6, 0)
    nameTxt:SetWidth(214)
    nameTxt:SetJustifyH("LEFT")
    row.nameTxt = nameTxt

    -- Sloupec 4: Zdroj / Drop (sirka 244px)
    local srcTxt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    srcTxt:SetPoint("LEFT", nameTxt, "RIGHT", 6, 0)
    srcTxt:SetWidth(244)
    srcTxt:SetJustifyH("LEFT")
    row.srcTxt = srcTxt

    -- Sloupec 5: Stav ([OK] Mas / [ ] Zbyva)
    local statusTxt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusTxt:SetPoint("RIGHT", row, "RIGHT", -10, 0)
    statusTxt:SetWidth(76)
    statusTxt:SetJustifyH("RIGHT")
    row.statusTxt = statusTxt

    row:SetScript("OnEnter", function(self)
        local r = self or this
        NS.ApplyFlatBackdrop(r, NS.THEME.bgCardHover, NS.THEME.borderGold)
        if bisPanel.showTooltipFn then
            bisPanel.showTooltipFn(r, r.itemId, r.itemName, r.itemReason, r.itemExtra)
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
                return
            end
        end
        if r.onToggle then
            r.onToggle()
        end
    end)

    bisRowPool[idx] = row
    return row
end

function NS.BuildBisPanel(parent, showTooltipFn)
    local bf = CreateFrame("Frame", nil, parent)
    bf:SetAllPoints(parent)
    bf.showTooltipFn = showTooltipFn

    -- 1) HORNI RADEK: Vyber classy (9 ikon) + Role filtr vpravo
    local topBar = CreateFrame("Frame", nil, bf, NS.BACKDROP_TEMPLATE)
    topBar:SetPoint("TOPLEFT", bf, "TOPLEFT", 0, 0)
    topBar:SetPoint("TOPRIGHT", bf, "TOPRIGHT", 0, 0)
    topBar:SetHeight(40)
    NS.ApplyFlatBackdrop(topBar, NS.THEME.bgInset, NS.THEME.borderCard)

    local clsX = 6
    for idx, cls in ipairs(NS.Data.Classes or {}) do
        local b = CreateFrame("Button", nil, topBar, NS.BACKDROP_TEMPLATE)
        b:SetWidth(30)
        b:SetHeight(30)
        b:SetPoint("LEFT", topBar, "LEFT", clsX + (idx - 1) * 33, 0)
        NS.ApplyFlatBackdrop(b, NS.THEME.bgCard, NS.THEME.borderInset)

        local ico = b:CreateTexture(nil, "ARTWORK")
        ico:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
        ico:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
        SetCroppedIcon(ico, cls.icon)
        b.ico = ico
        b.classId = cls.id
        b.clsName = cls.name

        b:SetScript("OnEnter", function(self)
            local t = self or this
            if not t.isSelected then
                NS.ApplyFlatBackdrop(t, NS.THEME.bgCardHover, NS.THEME.borderGoldSoft)
            end
            if showTooltipFn then
                showTooltipFn(t, nil, cls.name .. " (" .. cls.nameCs .. ")", "Role: " .. (CLASS_ROLE_LABEL[cls.id] or cls.roles), "Klikni pro zobrazeni BiS vybaveni teto classy.")
            end
        end)
        b:SetScript("OnLeave", function(self)
            local t = self or this
            if not t.isSelected then
                NS.ApplyFlatBackdrop(t, NS.THEME.bgCard, NS.THEME.borderInset)
            end
            if GameTooltip then GameTooltip:Hide() end
        end)
        b:SetScript("OnClick", function()
            bisState.classId = cls.id
            NS.RefreshMainWindow()
        end)
        bisClassBtns[idx] = b
    end

    -- Role filtry napravo v horni liste
    local rx = 6
    for i = #ROLE_FILTERS, 1, -1 do
        local rf = ROLE_FILTERS[i]
        local rb = CreateFrame("Button", nil, topBar, NS.BACKDROP_TEMPLATE)
        rb:SetWidth(rf.width)
        rb:SetHeight(24)
        rb:SetPoint("RIGHT", topBar, "RIGHT", -rx, 0)
        NS.ApplyFlatBackdrop(rb, NS.THEME.bgBtn, NS.THEME.borderCard)
        local txt = rb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        txt:SetPoint("CENTER", rb, "CENTER", 0, 0)
        txt:SetText(rf.label)
        rb.lbl = txt
        rb.roleId = rf.id
        rb:SetScript("OnClick", function()
            bisState.role = rf.id
            -- Pokud zvolena classa nema tuto roli, prepni na prvni vhodnou classu
            if rf.id ~= "all" then
                local curC = bisState.classId or (NS.GetDisplayPlayer().class)
                if not (CLASS_ROLES[curC] and CLASS_ROLES[curC][rf.id]) then
                    for _, c in ipairs(NS.CLASS_ORDER) do
                        if CLASS_ROLES[c] and CLASS_ROLES[c][rf.id] then
                            bisState.classId = c
                            break
                        end
                    end
                end
            end
            NS.RefreshMainWindow()
        end)
        bisRoleBtns[i] = rb
        rx = rx + rf.width + 4
    end

    -- 2) INFO BANNER + HLAVICKA TABULKY
    local infoBanner = CreateFrame("Frame", nil, bf, NS.BACKDROP_TEMPLATE)
    infoBanner:SetPoint("TOPLEFT", topBar, "BOTTOMLEFT", 0, -6)
    infoBanner:SetPoint("TOPRIGHT", topBar, "BOTTOMRIGHT", 0, -6)
    infoBanner:SetHeight(28)
    NS.ApplyFlatBackdrop(infoBanner, NS.THEME.bgCard, NS.THEME.borderCard)

    local infoLeft = infoBanner:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    infoLeft:SetPoint("LEFT", infoBanner, "LEFT", 10, 0)
    bf.infoLeft = infoLeft

    local infoRight = infoBanner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    infoRight:SetPoint("RIGHT", infoBanner, "RIGHT", -10, 0)
    bf.infoRight = infoRight

    local tblHdr = CreateFrame("Frame", nil, bf, NS.BACKDROP_TEMPLATE)
    tblHdr:SetPoint("TOPLEFT", infoBanner, "BOTTOMLEFT", 0, -6)
    tblHdr:SetPoint("TOPRIGHT", infoBanner, "BOTTOMRIGHT", -24, -6)
    tblHdr:SetHeight(22)
    NS.ApplyFlatBackdrop(tblHdr, NS.THEME.bgHeader, NS.THEME.borderGoldSoft)

    local function MakeColHdr(xOfs, w, text, align)
        local fs = tblHdr:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        fs:SetPoint("LEFT", tblHdr, "LEFT", xOfs, 0)
        fs:SetWidth(w)
        fs:SetJustifyH(align or "LEFT")
        fs:SetText("|cffc8a253" .. text .. "|r")
        return fs
    end
    MakeColHdr(10,  34,  "IKO")
    MakeColHdr(46,  86,  "SLOT")
    MakeColHdr(138, 214, "NAZEV ITEMU (TOOLTIP)")
    MakeColHdr(358, 244, "ZDROJ (DROP / QUEST)")
    MakeColHdr(606, 78,  "STAV", "RIGHT")

    -- 3) SCROLLFRAME SE SEZNAMEM SLOTU
    local sf = CreateFrame("ScrollFrame", "VoxCodexBisScrollFrame", bf, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", tblHdr, "BOTTOMLEFT", 0, -4)
    sf:SetPoint("BOTTOMRIGHT", bf, "BOTTOMRIGHT", -24, 0)

    local sc = CreateFrame("Frame", nil, sf)
    sc:SetWidth(694)
    sc:SetHeight(360)
    sf:SetScrollChild(sc)

    bf.scrollFrame = sf
    bf.scrollChild = sc
    bisPanel = bf
    return bf
end

function NS.GetBisPhase()
    return bisState.phase
end

function NS.SetBisPhase(phaseId)
    bisState.phase = phaseId or "pre"
end

function NS.RenderBisTab(setSubFiltersFn)
    if not bisPanel then return end
    local p = NS.GetDisplayPlayer()

    -- Pri prvnim otevreni nebo zmene postavy nastav vychozi classu a fazi podle levelu
    if bisState.lastLiveClass ~= p.class then
        bisState.lastLiveClass = p.class
        bisState.classId = p.class
        if p.level < 50 then
            bisState.phase = "leveling"
        elseif bisState.phase == "leveling" then
            bisState.phase = "pre"
        end
    end

    if setSubFiltersFn then
        setSubFiltersFn({
            { id = "leveling", label = "Leveling (1-54)",         width = 128 },
            { id = "pre",      label = "Pre-Raid (WoW Forever)",  width = 162 },
            { id = "bis",      label = "Endgame (WoW Forever)",   width = 154 },
        }, bisState.phase, function(id)
            bisState.phase = id
            NS.RefreshMainWindow()
        end)
    end

    local activeClassId = bisState.classId or p.class
    local clsInfo = NS.GetClassInfo(activeClassId)
    local clsCol = NS.CLASS_COLORS[activeClassId] or "ffffff"
    local build = NS.GetActiveBuild(activeClassId)

    -- Aktualizuj tlacitka class a roli
    for _, b in ipairs(bisClassBtns) do
        local isSel = (b.classId == activeClassId)
        local matchesRole = (bisState.role == "all") or (CLASS_ROLES[b.classId] and CLASS_ROLES[b.classId][bisState.role])
        b.isSelected = isSel
        b:SetAlpha(matchesRole and 1.0 or 0.35)
        if isSel then
            NS.ApplyFlatBackdrop(b, NS.THEME.bgActiveTab, NS.THEME.borderGold)
        else
            NS.ApplyFlatBackdrop(b, NS.THEME.bgCard, NS.THEME.borderInset)
        end
    end

    for _, rb in ipairs(bisRoleBtns) do
        local isSel = (rb.roleId == bisState.role)
        if isSel then
            NS.ApplyFlatBackdrop(rb, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
            rb.lbl:SetTextColor(1.0, 0.94, 0.72)
        else
            NS.ApplyFlatBackdrop(rb, NS.THEME.bgBtn, NS.THEME.borderCard)
            rb.lbl:SetTextColor(0.84, 0.80, 0.72)
        end
    end

    for _, r in ipairs(bisRowPool) do
        r:Hide()
    end

    local rows = {}
    local ownedCount = 0

    if bisState.phase == "leveling" then
        for _, lu in ipairs((build and build.levelingUpgrades) or {}) do
            local hasIt, where = NS.HasItemInBagsOrEquipped(lu.id, lu.name)
            if hasIt then ownedCount = ownedCount + 1 end
            table.insert(rows, {
                itemId = lu.id,
                slotLabel = (lu.slotCs or "Zbran") .. " (" .. tostring(lu.minLvl) .. "-" .. tostring(lu.maxLvl) .. ")",
                itemName = lu.name,
                rarity = "rare",
                src = lu.src,
                reason = lu.reason,
                hasIt = hasIt,
                where = where,
                isManual = false,
                onToggle = nil,
            })
        end
    else
        local tier = (bisState.phase == "bis") and "bis" or "pre"
        for _, g in ipairs((build and build.gear) or {}) do
            local target = (tier == "bis") and g.bis or g.pre
            if target then
                local hasIt, where = NS.HasItemInBagsOrEquipped(target.id, target.name)
                local isChecked = NS.IsGearChecked(build.id, tier, g, p)
                if hasIt or isChecked then ownedCount = ownedCount + 1 end
                table.insert(rows, {
                    itemId = target.id,
                    slotLabel = g.slotCs,
                    itemName = target.name,
                    rarity = target.rarity or "rare",
                    src = target.src,
                    reason = "Zdroj: " .. target.src,
                    hasIt = hasIt,
                    where = where,
                    isManual = (not hasIt) and isChecked,
                    onToggle = function()
                        NS.ToggleGearCheck(build.id, tier, g.slot)
                        NS.RefreshAllUI()
                    end,
                })
            end
        end
    end

    local phaseLabel = (bisState.phase == "leveling") and "LEVELING UPGRADY"
        or ((bisState.phase == "bis") and "ENDGAME BIS (WOW FOREVER)" or "PRE-RAID BIS (WOW FOREVER)")
    bisPanel.infoLeft:SetText(
        "|cff" .. clsCol .. string.upper(clsInfo.name) .. "|r  |cff8c8270*|r  |cffe5c158" .. phaseLabel .. "|r  |cff8c8270(" .. (CLASS_ROLE_LABEL[activeClassId] or clsInfo.roles) .. ")|r"
    )
    bisPanel.infoRight:SetText("|cff34d399[OK] Mas: " .. tostring(ownedCount) .. " / " .. tostring(#rows) .. "|r  |cff8c8270(Shift-klik = chat)|r")

    local y = -2
    for idx, spec in ipairs(rows) do
        local row = AcquireBisRow(idx)
        local rCol = NS.RARITY_COLORS[spec.rarity] or "0070dd"

        local bg = NS.THEME.bgCard
        local br = NS.THEME.borderCard
        local accent = { 0.83, 0.69, 0.22 }
        local stStr = "|cff8c8270[ ] Zbyva|r"

        if spec.hasIt then
            bg = { 0.043, 0.115, 0.088, 0.96 }
            br = NS.THEME.borderTeal
            accent = { 0.20, 0.83, 0.60 }
            stStr = (spec.where == "equipped") and "|cff34d399[OK] Mas|r" or "|cff34d399[OK] Batoh|r"
        elseif spec.isManual then
            bg = NS.THEME.bgActiveTab
            br = NS.THEME.borderGoldSoft
            accent = { 0.83, 0.69, 0.22 }
            stStr = "|cffe5c158[OK] Rucne|r"
        end

        row.baseBg = bg
        row.baseBr = br
        row.itemId = spec.itemId
        row.itemName = spec.itemName
        row.itemReason = spec.reason
        row.itemExtra = "Zdroj: " .. tostring(spec.src) .. "\nShift-klik: vlozit do chatu | Klik: rucne odskrtnout"
        row.onToggle = spec.onToggle

        NS.ApplyFlatBackdrop(row, bg, br)
        NS.SetSolidColor(row.accentBar, accent[1], accent[2], accent[3], 1)

        local iconPath = nil
        if spec.itemId and NS.GetItemIconCompat then
            local ok, ic = pcall(NS.GetItemIconCompat, spec.itemId)
            if ok and ic then iconPath = ic end
        end
        SetCroppedIcon(row.iconTex, iconPath or "Interface\\Icons\\INV_Misc_QuestionMark")

        local brCol = (spec.rarity == "epic") and NS.THEME.borderPurple or NS.THEME.borderGoldSoft
        NS.ApplyFlatBackdrop(row.iconBox, NS.THEME.bgInset, brCol)

        row.slotTxt:SetText("|cff8c8270" .. tostring(spec.slotLabel) .. "|r")
        row.nameTxt:SetText("|cff" .. rCol .. tostring(spec.itemName) .. "|r")
        row.srcTxt:SetText("|cffe8e2d5" .. tostring(spec.src) .. "|r")
        row.statusTxt:SetText(stStr)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", bisPanel.scrollChild, "TOPLEFT", 2, y)
        row:Show()
        y = y - 44
    end

    local totalH = math.abs(y) + 12
    if totalH < 340 then totalH = 340 end
    bisPanel.scrollChild:SetHeight(totalH)
    if bisPanel.scrollFrame and bisPanel.scrollFrame.SetVerticalScroll then
        bisPanel.scrollFrame:SetVerticalScroll(0)
    end
end
