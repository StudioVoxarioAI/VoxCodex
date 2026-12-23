-- VoxCodex - HUD.lua (StudioVoxario)
-- Cisty, release-ready Mini-HUD ve flat Dark & Gold (ElvUI) stylu:
--   - Kompaktni hlavicka (Logo + VOXCODEX | Codex, ikona zamku, X)
--   - Radek postavy v barve classy (RAID_CLASS_COLORS), level, frakcni badge + elegantni XP bar
--   - Oddelene sekce Zona / Kam ted (klikatelna + prepinani alternativ + pripnuti) / Dungeon (klikatelny)
--   - Nulovy vyvojarsky balast, ciste ASCII (WoW Forever 1.60.x)

local NS = VoxCodexNS
local hud = nil

local function GetClassColorHex(classToken)
    if RAID_CLASS_COLORS and classToken and RAID_CLASS_COLORS[classToken] then
        local c = RAID_CLASS_COLORS[classToken]
        if c.colorStr and string.len(c.colorStr) == 8 then
            return string.sub(c.colorStr, 3, 8)
        elseif c.r and c.g and c.b then
            return string.format("%02x%02x%02x", math.floor(c.r * 255), math.floor(c.g * 255), math.floor(c.b * 255))
        end
    end
    return NS.CLASS_COLORS[classToken] or "e5c158"
end

-- Obarvi level rozsah typu "(24-29)" podle obtiznosti pro aktualni level hrace
local function GetLevelRangeColor(minLvl, maxLvl, playerLvl)
    local p = NS.ClampLevel(playerLvl)
    if p > maxLvl + 2 then
        return "9c9280" -- seda: moc nizky
    elseif p < minLvl - 3 then
        return "f97316" -- oranzova/cervena: moc tezka
    elseif p < minLvl then
        return "fbbf24" -- zluta: mirne vyssi
    end
    return "34d399"     -- zelena: idealni
end

local function FormatDungeonWithColor(rawText, playerLvl)
    if not rawText or rawText == "" then return "Otevri VoxCodex pro detail" end
    -- Zkrat dlouhy popisek za pomlckou
    local clean = tostring(rawText)
    local dash = string.find(clean, " - ", 1, true)
    if dash and dash > 6 then
        clean = string.sub(clean, 1, dash - 1)
    end
    if string.len(clean) > 34 then
        clean = string.sub(clean, 1, 31) .. "..."
    end
    local _, _, sMin, sMax = string.find(clean, "(%d+)%-(%d+)")
    if sMin and sMax then
        local col = GetLevelRangeColor(tonumber(sMin), tonumber(sMax), playerLvl)
        clean = string.gsub(clean, "(%d+%-%d+)", "|cff" .. col .. "%1|r", 1)
    end
    return clean
end

local function CreateFlatHudBtn(parent, name, width, height, label, onClick, style)
    local btn = CreateFrame("Button", name, parent, NS.BACKDROP_TEMPLATE)
    btn:SetWidth(width)
    btn:SetHeight(height or 18)

    local bg = NS.THEME.bgBtn
    local bgH = NS.THEME.bgBtnHover
    local br = NS.THEME.borderCard
    local brH = NS.THEME.borderGoldSoft

    if style == "danger" then
        bg = NS.THEME.bgDanger
        bgH = { 0.36, 0.09, 0.09, 0.98 }
        br = NS.THEME.borderDanger
        brH = NS.THEME.borderDanger
    elseif style == "gold" then
        bg = NS.THEME.bgGoldBtn
        bgH = NS.THEME.bgGoldBtnHover
        br = NS.THEME.borderGold
        brH = NS.THEME.borderGold
    end

    btn.baseBg, btn.hoverBg = bg, bgH
    btn.baseBr, btn.hoverBr = br, brH
    NS.ApplyFlatBackdrop(btn, bg, br)

    if label and label ~= "" then
        local txt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        txt:SetPoint("CENTER", btn, "CENTER", 0, 0)
        txt:SetText(label)
        btn.labelText = txt
    end

    btn:SetScript("OnEnter", function(self)
        local b = self or this
        NS.ApplyFlatBackdrop(b, b.hoverBg or NS.THEME.bgBtnHover, b.hoverBr or NS.THEME.borderGold)
        if b.tipTitle and GameTooltip then
            GameTooltip:SetOwner(b, "ANCHOR_TOP")
            GameTooltip:SetText("|cffe5c158" .. b.tipTitle .. "|r")
            if b.tipBody then
                GameTooltip:AddLine(b.tipBody, 0.91, 0.89, 0.84, true)
            end
            GameTooltip:Show()
        end
    end)
    btn:SetScript("OnLeave", function(self)
        local b = self or this
        NS.ApplyFlatBackdrop(b, b.baseBg or NS.THEME.bgBtn, b.baseBr or NS.THEME.borderCard)
        if GameTooltip then GameTooltip:Hide() end
    end)
    btn:SetScript("OnClick", onClick)
    return btn
end

-- =========================================================================
-- LEHKA AKTUALIZACE XP BARU (vola se i pri PLAYER_XP_UPDATE bez prekresleni celeho UI)
-- =========================================================================
function NS.UpdateHUDXP()
    if not hud or not hud.xpBar or not hud:IsShown() then return end
    local lvl = NS.ClampLevel((UnitLevel and UnitLevel("player")) or NS.livePlayer.level or 1)
    local barW = hud.xpTrack:GetWidth() or 278

    if lvl >= NS.MAX_LEVEL then
        hud.xpBar:SetWidth(barW)
        NS.SetSolidColor(hud.xpBar, 0.83, 0.69, 0.22, 0.88)
        hud.xpRestBar:Hide()
        hud.xpText:SetText("|cfffff0b3MAX LEVEL 60|r")
        return
    end

    local curXP = (UnitXP and UnitXP("player")) or 0
    local maxXP = (UnitXPMax and UnitXPMax("player")) or 1
    if maxXP <= 0 then maxXP = 1 end

    local pct = curXP / maxXP
    if pct < 0 then pct = 0 end
    if pct > 1 then pct = 1 end

    local fillW = math.max(1, math.floor(barW * pct))
    hud.xpBar:SetWidth(fillW)
    NS.SetSolidColor(hud.xpBar, 0.20, 0.78, 0.56, 0.92)

    local rested = (GetXPExhaustion and GetXPExhaustion()) or 0
    if rested and rested > 0 then
        local restPct = math.min(1, (curXP + rested) / maxXP)
        local restW = math.max(fillW, math.floor(barW * restPct))
        hud.xpRestBar:SetWidth(restW)
        hud.xpRestBar:Show()
    else
        hud.xpRestBar:Hide()
    end

    hud.xpText:SetText("|cffe8e2d5XP " .. tostring(math.floor(pct * 100 + 0.5)) .. "%|r")
end

function NS.ApplyHUDPosition()
    if not hud then return end
    local s = NS.EnsureDB()
    hud:ClearAllPoints()
    hud:SetPoint(s.hudPoint, UIParent, s.hudRelPoint, s.hudX, s.hudY)
    if s.hudVisible then
        hud:Show()
    else
        hud:Hide()
    end
    NS.UpdateHUD()
end

function NS.UpdateHUD()
    if not hud or not hud:IsShown() then return end
    local s = NS.EnsureDB()
    local adv = NS.GetProgressionAdvice(true)
    local p = adv.player
    local classHex = GetClassColorHex(p.class)

    -- 1. Radek postavy + jemny badge frakce
    hud.charLine:SetText("|cff" .. classHex .. p.name .. "|r  |cffe5c158Lvl " .. tostring(p.level) .. "|r")

    if p.faction == "Horde" then
        NS.ApplyFlatBackdrop(hud.factionBadge, { 0.24, 0.06, 0.06, 0.95 }, { 0.75, 0.24, 0.24, 0.85 })
        hud.factionBadge.txt:SetText("|cfff87171Horda|r")
        hud.factionBadge:SetWidth(46)
        hud.factionBadge:Show()
    elseif p.faction == "Alliance" then
        NS.ApplyFlatBackdrop(hud.factionBadge, { 0.06, 0.14, 0.26, 0.95 }, { 0.28, 0.56, 0.92, 0.85 })
        hud.factionBadge.txt:SetText("|cff60a5faAliance|r")
        hud.factionBadge:SetWidth(50)
        hud.factionBadge:Show()
    else
        hud.factionBadge:Hide()
    end

    -- 2. XP progress bar
    NS.UpdateHUDXP()

    -- 3. Aktualni zona
    local zoneStatus = ""
    if adv.curCity then
        zoneStatus = "  |cff69ccf0(Hlavni mesto)|r"
    elseif adv.curLabel and adv.curLabel ~= "" then
        zoneStatus = "  |cff" .. adv.curColor .. "(" .. adv.curLabel .. ")|r"
    end
    hud.zoneLine:SetText("|cff8c8270Zona:|r |cffe8e2d5" .. p.zone .. "|r" .. zoneStatus)

    -- 4. Kam ted (stabilni, klikatelne, s tlacitkem alternativy a pripnuti)
    local rec = adv.recZone
    hud.recZoneId = rec and rec.id or nil
    hud.recZoneObj = rec
    hud.recReason = adv.recReason

    if rec then
        local lvlCol = GetLevelRangeColor(rec.minLvl, rec.maxLvl, p.level)
        local shortZone = rec.name
        if string.len(shortZone) > 21 then
            shortZone = string.sub(shortZone, 1, 19) .. ".."
        end

        if adv.stayInCurrent and not adv.isPinned then
            hud.nextLine:SetText("|cff34d399Zustan tady:|r |cffe8e2d5" .. shortZone .. "|r |cff34d399(Idealni)|r")
        else
            local prefix = adv.isPinned and "|cffe5c158Cil [PIN]:|r " or "|cffe5c158Kam ted:|r "
            hud.nextLine:SetText(prefix .. "|cffe8e2d5" .. shortZone .. "|r |cff" .. lvlCol .. "(" .. rec.minLvl .. "-" .. rec.maxLvl .. ")|r")
        end

        if adv.isPinned then
            hud.pinBtn.baseBg = NS.THEME.bgGoldBtn
            hud.pinBtn.baseBr = NS.THEME.borderGold
            hud.pinBtn.labelText:SetText("|cfffff0b3P|r")
            hud.pinBtn.tipBody = "Klikni pro odepnuti cilove zony."
        else
            hud.pinBtn.baseBg = NS.THEME.bgBtn
            hud.pinBtn.baseBr = NS.THEME.borderCard
            hud.pinBtn.labelText:SetText("|cff8c8270P|r")
            hud.pinBtn.tipBody = "Pripnout tuto zonu jako pevny cil."
        end
        NS.ApplyFlatBackdrop(hud.pinBtn, hud.pinBtn.baseBg, hud.pinBtn.baseBr)

        local hasAlts = (adv.candidates and #adv.candidates > 1)
        if hasAlts then hud.altBtn:Show() else hud.altBtn:Hide() end
    end

    -- 5. Dungeon (klikatelny, obarveny level)
    local rawDung = (adv.recDungeons and adv.recDungeons[1]) or (adv.milestone and adv.milestone.dungeons and adv.milestone.dungeons[1]) or ""
    hud.dungLine:SetText("|cff8c8270Dungeon:|r |cffe8e2d5" .. FormatDungeonWithColor(rawDung, p.level) .. "|r")

    -- 6. Ikona zamku + prepinac upozorneni na nevhodnou zonu v hlavicce
    if hud.zoneWarnBtn then
        if s.showWrongZoneWarning then
            hud.zoneWarnBtn.baseBg = NS.THEME.bgAmber
            hud.zoneWarnBtn.baseBr = NS.THEME.borderAmber
            hud.zoneWarnBtn.labelText:SetText("|cfffbbf24!|r")
            hud.zoneWarnBtn.tipTitle = "Upozorneni na nevhodnou zonu: ZAP"
            hud.zoneWarnBtn.tipBody = "Klikni pro VYPNUTI vyskakovacich varovani pri vstupu do nevhodne zony (ulozi se natrvalo)."
        else
            hud.zoneWarnBtn.baseBg = NS.THEME.bgBtn
            hud.zoneWarnBtn.baseBr = NS.THEME.borderCard
            hud.zoneWarnBtn.labelText:SetText("|cff6e6659!|r")
            hud.zoneWarnBtn.tipTitle = "Upozorneni na nevhodnou zonu: VYP"
            hud.zoneWarnBtn.tipBody = "Varovani pri zmene zony jsou vypnuta. Klikni pro opetovne ZAPNUTI."
        end
        NS.ApplyFlatBackdrop(hud.zoneWarnBtn, hud.zoneWarnBtn.baseBg, hud.zoneWarnBtn.baseBr)
    end

    if s.locked then
        hud.lockIco:SetTexture("Interface\\Buttons\\LockButton-Locked-Up")
        hud.lockBtn.baseBg = NS.THEME.bgActiveTab
        hud.lockBtn.baseBr = NS.THEME.borderGold
        hud.lockBtn.tipTitle = "Mini-HUD je zamceny"
        hud.lockBtn.tipBody = "Klikni pro odemceni presunu mysi (nebo /vcx unlock)."
    else
        hud.lockIco:SetTexture("Interface\\Buttons\\LockButton-Unlocked-Up")
        hud.lockBtn.baseBg = NS.THEME.bgTeal
        hud.lockBtn.baseBr = NS.THEME.borderTeal
        hud.lockBtn.tipTitle = "Mini-HUD lze presouvat"
        hud.lockBtn.tipBody = "Tahni oknem levym tlacitkem mysi. Klikni pro zamceni (/vcx lock)."
    end
    NS.ApplyFlatBackdrop(hud.lockBtn, hud.lockBtn.baseBg, hud.lockBtn.baseBr)
end

function NS.ToggleHUD()
    if not hud then NS.InitHUD() end
    local s = NS.EnsureDB()
    if hud:IsShown() then
        hud:Hide()
        s.hudVisible = false
        NS.Print("Mini-HUD skryt (/vcx hud pro zobrazeni).")
    else
        hud:Show()
        s.hudVisible = true
        NS.UpdateHUD()
    end
end

function NS.InitHUD()
    if hud then return end

    local f = CreateFrame("Frame", "VoxCodexHUD", UIParent, NS.BACKDROP_TEMPLATE)
    f:SetWidth(318)
    f:SetHeight(148)
    f:SetFrameStrata("MEDIUM")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    NS.ApplyFlatBackdrop(f, NS.THEME.bgWindow, NS.THEME.borderGoldSoft)

    f:SetScript("OnDragStart", function(self)
        local target = self or this
        local s = NS.EnsureDB()
        if not s.locked and target and target.StartMoving then
            target:StartMoving()
        end
    end)

    f:SetScript("OnDragStop", function(self)
        local target = self or this
        if target and target.StopMovingOrSizing then
            target:StopMovingOrSizing()
            local point, _, relPoint, xOfs, yOfs = target:GetPoint()
            local s = NS.EnsureDB()
            s.hudPoint = point or "CENTER"
            s.hudRelPoint = relPoint or "CENTER"
            s.hudX = math.floor((xOfs or 0) + 0.5)
            s.hudY = math.floor((yOfs or 0) + 0.5)
        end
    end)

    -- ---------------------------------------------------------------------
    -- HLAVICKA (26px, cista, tlacitka zarovnana na 18px vysku)
    -- ---------------------------------------------------------------------
    local header = CreateFrame("Frame", nil, f, NS.BACKDROP_TEMPLATE)
    header:SetHeight(26)
    header:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    NS.ApplyFlatBackdrop(header, NS.THEME.bgHeader, NS.THEME.borderInset)

    local hudIco = header:CreateTexture(nil, "ARTWORK")
    hudIco:SetWidth(16)
    hudIco:SetHeight(16)
    hudIco:SetPoint("LEFT", header, "LEFT", 7, 0)
    hudIco:SetTexture(NS.LOGO_TEXTURE)
    hudIco:SetTexCoord(0.02, 0.98, 0.02, 0.98)

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("LEFT", hudIco, "RIGHT", 6, 0)
    title:SetText("|cffe5c158VOXCODEX|r")

    local closeBtn = CreateFlatHudBtn(header, "VoxCodexHUDClose", 18, 18, "X", function()
        local s = NS.EnsureDB()
        s.hudVisible = false
        f:Hide()
        NS.Print("Mini-HUD skryt. Napis |cffffffff/vcx hud|r pro zobrazeni.")
    end, "danger")
    closeBtn:SetPoint("RIGHT", header, "RIGHT", -5, 0)

    local lockBtn = CreateFlatHudBtn(header, "VoxCodexHUDLock", 20, 18, "", function()
        local s = NS.EnsureDB()
        s.locked = not s.locked
        NS.UpdateHUD()
    end)
    lockBtn:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
    local lockIco = lockBtn:CreateTexture(nil, "ARTWORK")
    lockIco:SetWidth(14)
    lockIco:SetHeight(14)
    lockIco:SetPoint("CENTER", lockBtn, "CENTER", 0, 0)
    lockIco:SetTexCoord(0.22, 0.78, 0.22, 0.78)
    f.lockBtn = lockBtn
    f.lockIco = lockIco

    local zoneWarnBtn = CreateFlatHudBtn(header, "VoxCodexHUDZoneWarn", 18, 18, "|cfffbbf24!|r", function()
        local s = NS.EnsureDB()
        s.showWrongZoneWarning = not s.showWrongZoneWarning
        if not s.showWrongZoneWarning and NS.HideAdvisorBanner then
            NS.HideAdvisorBanner()
        end
        NS.UpdateHUD()
        NS.Print("Upozorneni na nevhodnou zonu: " .. (s.showWrongZoneWarning and "|cff34d399ZAPNUTY|r" or "|cffef4444VYPNUTY|r"))
    end)
    zoneWarnBtn:SetPoint("RIGHT", lockBtn, "LEFT", -4, 0)
    f.zoneWarnBtn = zoneWarnBtn

    local openBtn = CreateFlatHudBtn(header, "VoxCodexHUDOpen", 48, 18, "|cfffff0b3Codex|r", function()
        if NS.ToggleMainWindow then NS.ToggleMainWindow() end
    end, "gold")
    openBtn:SetPoint("RIGHT", zoneWarnBtn, "LEFT", -4, 0)
    openBtn.tipTitle = "Otevrit VoxCodex"
    openBtn.tipBody = "Otevre hlavni okno pruvodce (/vcx)."

    -- ---------------------------------------------------------------------
    -- TELO HUDu (zadny dolni vyvojarsky radek!)
    -- ---------------------------------------------------------------------
    local body = CreateFrame("Frame", nil, f, NS.BACKDROP_TEMPLATE)
    body:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 7, -6)
    body:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -7, 7)
    NS.ApplyFlatBackdrop(body, NS.THEME.bgInset, NS.THEME.borderInset)

    -- 1) Radek postavy + frakcni badge
    local charLine = body:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    charLine:SetPoint("TOPLEFT", body, "TOPLEFT", 9, -7)
    charLine:SetWidth(220)
    charLine:SetJustifyH("LEFT")
    f.charLine = charLine

    local fBadge = CreateFrame("Frame", nil, body, NS.BACKDROP_TEMPLATE)
    fBadge:SetHeight(16)
    fBadge:SetWidth(48)
    fBadge:SetPoint("TOPRIGHT", body, "TOPRIGHT", -8, -7)
    local fTxt = fBadge:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fTxt:SetPoint("CENTER", fBadge, "CENTER", 0, 0)
    fBadge.txt = fTxt
    f.factionBadge = fBadge

    -- 2) Elegantni tenky XP progress bar (11px)
    local xpTrack = CreateFrame("Frame", nil, body, NS.BACKDROP_TEMPLATE)
    xpTrack:SetHeight(11)
    xpTrack:SetPoint("TOPLEFT", body, "TOPLEFT", 9, -25)
    xpTrack:SetPoint("TOPRIGHT", body, "TOPRIGHT", -9, -25)
    NS.ApplyFlatBackdrop(xpTrack, { 0.03, 0.03, 0.025, 0.98 }, NS.THEME.borderCard)
    f.xpTrack = xpTrack

    local xpRestBar = xpTrack:CreateTexture(nil, "ARTWORK")
    xpRestBar:SetPoint("TOPLEFT", xpTrack, "TOPLEFT", 1, -1)
    xpRestBar:SetPoint("BOTTOMLEFT", xpTrack, "BOTTOMLEFT", 1, 1)
    xpRestBar:SetWidth(1)
    NS.SetSolidColor(xpRestBar, 0.25, 0.52, 0.90, 0.35)
    xpRestBar:Hide()
    f.xpRestBar = xpRestBar

    local xpBar = xpTrack:CreateTexture(nil, "OVERLAY")
    xpBar:SetPoint("TOPLEFT", xpTrack, "TOPLEFT", 1, -1)
    xpBar:SetPoint("BOTTOMLEFT", xpTrack, "BOTTOMLEFT", 1, 1)
    xpBar:SetWidth(1)
    NS.SetSolidColor(xpBar, 0.20, 0.78, 0.56, 0.92)
    f.xpBar = xpBar

    local xpText = xpTrack:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    xpText:SetPoint("CENTER", xpTrack, "CENTER", 0, 0)
    local fp, fs = xpText:GetFont()
    if fp then xpText:SetFont(fp, math.max(9, (fs or 10) - 1), "OUTLINE") end
    f.xpText = xpText

    -- 3) Sekce ZONA (s malou ikonou kompasu)
    local zoneIco = body:CreateTexture(nil, "ARTWORK")
    zoneIco:SetWidth(13)
    zoneIco:SetHeight(13)
    zoneIco:SetPoint("TOPLEFT", xpTrack, "BOTTOMLEFT", 0, -6)
    zoneIco:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
    zoneIco:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local zoneLine = body:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    zoneLine:SetPoint("LEFT", zoneIco, "RIGHT", 6, 0)
    zoneLine:SetPoint("RIGHT", body, "RIGHT", -9, 0)
    zoneLine:SetJustifyH("LEFT")
    f.zoneLine = zoneLine

    -- Jemna horizontalni delici linka (presne vodorovna)
    local sep = body:CreateTexture(nil, "ARTWORK")
    sep:SetHeight(1)
    sep:SetPoint("TOPLEFT", xpTrack, "BOTTOMLEFT", 0, -23)
    sep:SetPoint("TOPRIGHT", xpTrack, "BOTTOMRIGHT", 0, -23)
    NS.SetSolidColor(sep, 0.45, 0.36, 0.20, 0.45)

    -- 4) Sekce KAM TED (klikatelny radek + tlacitko alternativy "<>" a pripnuti "P")
    local pinBtn = CreateFlatHudBtn(body, "VoxCodexHUDPin", 18, 16, "|cff8c8270P|r", function()
        if f.recZoneId and NS.TogglePinZone then
            NS.TogglePinZone(f.recZoneId)
        end
    end)
    pinBtn:SetPoint("TOPRIGHT", sep, "BOTTOMRIGHT", 0, -5)
    pinBtn.tipTitle = "Pripnout cilovou zonu"
    pinBtn.tipBody = "Pripne tuto zonu, aby se doporuceni samo nemenilo."
    f.pinBtn = pinBtn

    local altBtn = CreateFlatHudBtn(body, "VoxCodexHUDAlt", 19, 16, "|cffe5c158<>|r", function()
        if NS.CycleAlternativeZone then
            NS.CycleAlternativeZone()
        end
    end)
    altBtn:SetPoint("RIGHT", pinBtn, "LEFT", -3, 0)
    altBtn.tipTitle = "Jina zona / druhy kontinent"
    altBtn.tipBody = "Prepne na dalsi vhodnou zonu pro tvuj level a frakci."
    f.altBtn = altBtn

    local nextRow = CreateFrame("Button", nil, body)
    nextRow:SetHeight(18)
    nextRow:SetPoint("TOPLEFT", sep, "BOTTOMLEFT", 0, -4)
    nextRow:SetPoint("TOPRIGHT", sep, "BOTTOMRIGHT", -44, -4)
    nextRow:RegisterForClicks("LeftButtonUp")

    local nextIco = nextRow:CreateTexture(nil, "ARTWORK")
    nextIco:SetWidth(13)
    nextIco:SetHeight(13)
    nextIco:SetPoint("LEFT", nextRow, "LEFT", 0, 0)
    nextIco:SetTexture("Interface\\Icons\\INV_Misc_PocketWatch_01")
    nextIco:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local nextLine = nextRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    nextLine:SetPoint("LEFT", nextIco, "RIGHT", 6, 0)
    nextLine:SetPoint("RIGHT", nextRow, "RIGHT", -2, 0)
    nextLine:SetJustifyH("LEFT")
    f.nextLine = nextLine

    nextRow:SetScript("OnEnter", function(self)
        if GameTooltip and f.recZoneObj then
            GameTooltip:SetOwner(self or this, "ANCHOR_RIGHT")
            GameTooltip:SetText("|cffe5c158" .. f.recZoneObj.name .. " (" .. f.recZoneObj.minLvl .. "-" .. f.recZoneObj.maxLvl .. ")|r")
            GameTooltip:AddLine(f.recReason or "", 0.91, 0.89, 0.84, true)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Klikni: Otevrit detail zony ve VoxCodexu", 0.20, 0.83, 0.60)
            GameTooltip:Show()
        end
    end)
    nextRow:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)
    nextRow:SetScript("OnClick", function()
        if f.recZoneId and NS.OpenWikiForZone then
            NS.OpenWikiForZone(f.recZoneId)
        elseif NS.ToggleMainWindow then
            NS.ToggleMainWindow()
        end
    end)

    -- 5) Sekce DUNGEON (klikatelny radek s ikonou lebky)
    local dungRow = CreateFrame("Button", nil, body)
    dungRow:SetHeight(18)
    dungRow:SetPoint("TOPLEFT", sep, "BOTTOMLEFT", 0, -25)
    dungRow:SetPoint("TOPRIGHT", sep, "BOTTOMRIGHT", 0, -25)
    dungRow:RegisterForClicks("LeftButtonUp")

    local dungIco = dungRow:CreateTexture(nil, "ARTWORK")
    dungIco:SetWidth(13)
    dungIco:SetHeight(13)
    dungIco:SetPoint("LEFT", dungRow, "LEFT", 0, 0)
    dungIco:SetTexture("Interface\\Icons\\INV_Misc_Bone_Skull_02")
    dungIco:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local dungLine = dungRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    dungLine:SetPoint("LEFT", dungIco, "RIGHT", 6, 0)
    dungLine:SetPoint("RIGHT", dungRow, "RIGHT", 0, 0)
    dungLine:SetJustifyH("LEFT")
    f.dungLine = dungLine

    dungRow:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self or this, "ANCHOR_RIGHT")
            GameTooltip:SetText("|cffe5c158Doporuceny dungeon|r")
            GameTooltip:AddLine("Klikni pro otevreni detailu ve VoxCodexu.", 0.91, 0.89, 0.84)
            GameTooltip:Show()
        end
    end)
    dungRow:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)
    dungRow:SetScript("OnClick", function()
        if f.recZoneId and NS.OpenWikiForZone then
            NS.OpenWikiForZone(f.recZoneId)
        elseif NS.OpenMainTab then
            NS.OpenMainTab("advisor")
        end
    end)

    hud = f
    NS.ApplyHUDPosition()
end
