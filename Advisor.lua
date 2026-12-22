-- VoxCodex - Advisor.lua (StudioVoxario)
-- Smart Advisor: kontextove tipy u vendora (MERCHANT_SHOW), v tooltipu itemu,
-- pri level-upu (PLAYER_LEVEL_UP) a zmene zony (ZONE_CHANGED_NEW_AREA).
-- Ciste event-driven (0% CPU v necinnosti, 100% kompatibilni s WoW 1.60.2).

local NS = VoxCodexNS

local banner = nil
local isCollapsed = false
local tooltipHooked = false
local advisorEventsRegistered = false
local lastAdvisedZone = ""

local function ClassMatches(classList, playerClass)
    if not classList then return true end
    for _, c in ipairs(classList) do
        if c == playerClass then return true end
    end
    return false
end

local function FactionMatches(reqFaction, playerFaction)
    if not reqFaction or reqFaction == "Both" or playerFaction == "Neutral" then
        return true
    end
    return reqFaction == playerFaction
end

-- =========================================================================
-- 1. SBALITELNY SMART ADVISOR BANNER (Flat Dark & Gold 1px)
-- =========================================================================
local function UpdateBannerLayout()
    if not banner then return end
    if isCollapsed then
        banner.bodyFrame:Hide()
        banner:SetHeight(26)
        banner.collapseBtn.txt:SetText("+")
    else
        banner.bodyFrame:Show()
        local textH = banner.msgText:GetStringHeight() or 28
        local extraBtnH = banner.actionBtn:IsShown() and 28 or 0
        local totalH = 38 + textH + extraBtnH + 10
        if totalH < 76 then totalH = 76 end
        banner:SetHeight(totalH)
        banner.collapseBtn.txt:SetText("-")
    end
end

local function EnsureBanner()
    if banner then return banner end

    local f = CreateFrame("Frame", "VoxCodexAdvisorBanner", UIParent, NS.BACKDROP_TEMPLATE)
    f:SetWidth(366)
    f:SetHeight(92)
    f:SetPoint("TOP", UIParent, "TOP", 0, -92)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:Hide()
    NS.ApplyFlatBackdrop(f, NS.THEME.bgWindow, NS.THEME.borderGold)

    f:SetScript("OnDragStart", function(self)
        local t = self or this
        if t and t.StartMoving then t:StartMoving() end
    end)
    f:SetScript("OnDragStop", function(self)
        local t = self or this
        if t and t.StopMovingOrSizing then t:StopMovingOrSizing() end
    end)

    -- Horni lista
    local hdr = CreateFrame("Frame", nil, f, NS.BACKDROP_TEMPLATE)
    hdr:SetHeight(24)
    hdr:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    hdr:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    NS.ApplyFlatBackdrop(hdr, NS.THEME.bgHeader, NS.THEME.borderInset)
    f.hdr = hdr

    local title = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("LEFT", hdr, "LEFT", 9, 0)
    title:SetWidth(296)
    title:SetJustifyH("LEFT")
    f.titleText = title

    local closeBtn = CreateFrame("Button", nil, hdr, NS.BACKDROP_TEMPLATE)
    closeBtn:SetWidth(18)
    closeBtn:SetHeight(16)
    closeBtn:SetPoint("RIGHT", hdr, "RIGHT", -4, 0)
    NS.ApplyFlatBackdrop(closeBtn, NS.THEME.bgDanger, NS.THEME.borderDanger)
    local closeTxt = closeBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    closeTxt:SetPoint("CENTER", closeBtn, "CENTER", 0, 0)
    closeTxt:SetText("X")
    closeBtn:SetScript("OnClick", function() f:Hide() end)

    local collapseBtn = CreateFrame("Button", nil, hdr, NS.BACKDROP_TEMPLATE)
    collapseBtn:SetWidth(18)
    collapseBtn:SetHeight(16)
    collapseBtn:SetPoint("RIGHT", closeBtn, "LEFT", -3, 0)
    NS.ApplyFlatBackdrop(collapseBtn, NS.THEME.bgBtn, NS.THEME.borderCard)
    local colTxt = collapseBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    colTxt:SetPoint("CENTER", collapseBtn, "CENTER", 0, 0)
    colTxt:SetText("-")
    collapseBtn.txt = colTxt
    collapseBtn:SetScript("OnClick", function()
        isCollapsed = not isCollapsed
        UpdateBannerLayout()
    end)
    f.collapseBtn = collapseBtn

    -- Telo banneru
    local body = CreateFrame("Frame", nil, f)
    body:SetPoint("TOPLEFT", hdr, "BOTTOMLEFT", 10, -8)
    body:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -10, 8)
    f.bodyFrame = body

    local msg = body:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    msg:SetPoint("TOPLEFT", body, "TOPLEFT", 0, 0)
    msg:SetWidth(344)
    msg:SetJustifyH("LEFT")
    f.msgText = msg

    local actBtn = CreateFrame("Button", nil, body, NS.BACKDROP_TEMPLATE)
    actBtn:SetWidth(156)
    actBtn:SetHeight(22)
    actBtn:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", 0, 0)
    NS.ApplyFlatBackdrop(actBtn, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
    local actTxt = actBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    actTxt:SetPoint("CENTER", actBtn, "CENTER", 0, 0)
    actBtn.txt = actTxt
    actBtn:Hide()
    f.actionBtn = actBtn

    local muteBtn = CreateFrame("Button", nil, body, NS.BACKDROP_TEMPLATE)
    muteBtn:SetWidth(122)
    muteBtn:SetHeight(22)
    muteBtn:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", 0, 0)
    NS.ApplyFlatBackdrop(muteBtn, NS.THEME.bgBtn, NS.THEME.borderCard)
    local muteTxt = muteBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    muteTxt:SetPoint("CENTER", muteBtn, "CENTER", 0, 0)
    muteTxt:SetText("|cff8c8270Uz neukazovat|r")
    muteBtn:SetScript("OnClick", function()
        local s = NS.EnsureDB()
        s.showWrongZoneWarning = false
        f:Hide()
        if NS.UpdateHUD then NS.UpdateHUD() end
        NS.Print("Upozorneni na nevhodnou zonu bylo |cffef4444VYPNUTO|r (lze kdykoli zapnout v Nastaveni nebo na Mini-HUDu).")
    end)
    muteBtn:Hide()
    f.muteBtn = muteBtn

    banner = f
    return f
end

function NS.HideAdvisorBanner()
    if banner and banner:IsShown() then
        banner:Hide()
    end
end

function NS.ShowAdvisorBanner(title, text, kind, actionLabel, onAction, showZoneMuteBtn)
    local s = NS.EnsureDB()
    if not s.advisorEnabled then return end

    local f = EnsureBanner()
    local border = NS.THEME.borderGold
    local prefix = "|cffe5c158SMART ADVISOR:|r "
    if kind == "warn" then
        border = NS.THEME.borderAmber
        prefix = "|cfffbbf24POZOR:|r "
    elseif kind == "danger" then
        border = NS.THEME.borderDanger
        prefix = "|cffef4444VAROVANI:|r "
    elseif kind == "good" then
        border = NS.THEME.borderTeal
        prefix = "|cff34d399TIP:|r "
    end

    NS.ApplyFlatBackdrop(f, NS.THEME.bgWindow, border)
    f.titleText:SetText(prefix .. "|cffe8e2d5" .. tostring(title or "") .. "|r")
    f.msgText:SetText("|cffe8e2d5" .. tostring(text or "") .. "|r")

    if actionLabel and onAction then
        f.actionBtn.txt:SetText("|cffe5c158" .. actionLabel .. "|r")
        f.actionBtn:SetScript("OnClick", function()
            onAction()
            f:Hide()
        end)
        f.actionBtn:Show()
    else
        f.actionBtn:Hide()
    end

    if f.muteBtn then
        if showZoneMuteBtn then
            f.muteBtn:Show()
        else
            f.muteBtn:Hide()
        end
    end

    isCollapsed = false
    f:Show()
    UpdateBannerLayout()
end

-- =========================================================================
-- 2. GAMETOOLTIP HOOK (prida 1 kratky radek s radou pro itemy z databaze)
-- =========================================================================
local function LookupItemTooltipAdvice(itemId)
    if not itemId or itemId <= 0 then return nil, nil end
    local p = NS.GetDisplayPlayer()

    -- 1) Explicitni pravidlo v AdvisorRules.ItemAdvice
    local rule = NS.AdvisorRules and NS.AdvisorRules.ItemAdvice and NS.AdvisorRules.ItemAdvice[itemId]
    if rule and ClassMatches(rule.classes, p.class) then
        return rule.text, rule.color
    end

    -- 2) Automaticka detekce v BiS / Pre-Raid buildu z Data.lua
    local build = NS.GetActiveBuild(p.class)
    if build and build.gear then
        for _, g in ipairs(build.gear) do
            if g.bis and g.bis.id == itemId then
                return "Endgame BiS (" .. g.slotCs .. ") pro " .. build.title .. "!", "green"
            elseif g.pre and g.pre.id == itemId then
                return "Pre-Raid BiS (" .. g.slotCs .. ") - " .. g.pre.src, "gold"
            end
        end
    end
    return nil, nil
end

local function AppendAdviceToTooltip(tooltip, itemId)
    if not tooltip or not itemId then return end
    local s = NS.EnsureDB()
    if not s.advisorEnabled then return end
    if tooltip._fcAnnotatedId == itemId then return end

    local adviceText, colKey = LookupItemTooltipAdvice(itemId)
    if not adviceText then return end

    tooltip._fcAnnotatedId = itemId
    local r, g, b = 0.90, 0.76, 0.35
    if colKey == "green" then
        r, g, b = 0.20, 0.83, 0.60
    elseif colKey == "red" then
        r, g, b = 0.96, 0.36, 0.36
    end
    tooltip:AddLine("VoxCodex: " .. adviceText, r, g, b, true)
end

local function OnTooltipSetItemHandler(tooltip)
    if not tooltip or not tooltip.GetItem then return end
    local _, link = tooltip:GetItem()
    if not link then return end
    local itemId = NS.ParseItemLink(link)
    if itemId and itemId > 0 then
        AppendAdviceToTooltip(tooltip, itemId)
    end
end

function NS.InitTooltipAdvisor()
    if tooltipHooked then return end
    tooltipHooked = true

    -- Moderni Dragonflight / 10.x+ engine (pokud klient pouziva TooltipDataProcessor)
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
        pcall(TooltipDataProcessor.AddTooltipPostCall, Enum.TooltipDataType.Item, function(tooltip, data)
            if tooltip == GameTooltip and data and data.id then
                AppendAdviceToTooltip(tooltip, data.id)
            end
        end)
    elseif GameTooltip and GameTooltip.HookScript then
        -- Standardni OnTooltipSetItem hook (WoW Forever 1.60.2)
        pcall(GameTooltip.HookScript, GameTooltip, "OnTooltipSetItem", OnTooltipSetItemHandler)
    end

    if GameTooltip and GameTooltip.HookScript then
        pcall(GameTooltip.HookScript, GameTooltip, "OnTooltipCleared", function(tt)
            tt._fcAnnotatedId = nil
        end)
    end
end

-- =========================================================================
-- 3. KONTROLA U VENDORA (MERCHANT_SHOW)
-- =========================================================================
function NS.CheckMerchantAdvice()
    local s = NS.EnsureDB()
    if not s.advisorEnabled then return end
    if not GetMerchantNumItems then return end

    local count = GetMerchantNumItems() or 0
    if count <= 0 then return end

    local p = NS.GetDisplayPlayer()
    local hasExpensiveGear = false
    local maxGearPrice = 0

    for i = 1, count do
        local link = GetMerchantItemLink and GetMerchantItemLink(i) or nil
        local _, _, price = GetMerchantItemInfo(i)
        price = tonumber(price) or 0

        if link then
            local itemId = NS.ParseItemLink(link)
            -- Prima shoda s explicitne nevhodnym vendor itemem
            local rule = itemId and NS.AdvisorRules.ItemAdvice[itemId]
            if rule and rule.color == "red" then
                NS.ShowAdvisorBanner(
                    "Rada u vendora",
                    rule.text,
                    "warn",
                    "Otevrit Wiki (Gear)",
                    function()
                        if NS.OpenWikiCategory then NS.OpenWikiCategory("gear") end
                    end
                )
                return
            end

            -- Zkontroluj, zda vendor prodava drahou zbran/zbroj (bila/zelena)
            if NS.GetItemInfoCompat and price >= 2000 then
                local ok, _, _, quality, _, _, itemType = pcall(NS.GetItemInfoCompat, link)
                if ok and (itemType == "Weapon" or itemType == "Armor") and (not quality or quality <= 2) then
                    hasExpensiveGear = true
                    if price > maxGearPrice then maxGearPrice = price end
                end
            end
        end
    end

    if not hasExpensiveGear then return end

    for _, vr in ipairs(NS.AdvisorRules.VendorWeaponAdvice or {}) do
        if p.level >= vr.minLvl and p.level <= vr.maxLvl
            and ClassMatches(vr.classes, p.class)
            and FactionMatches(vr.faction, p.faction)
            and maxGearPrice >= (vr.minVendorCopper or 0)
        then
            NS.ShowAdvisorBanner(
                "Nekupuj zde zbytecne gear!",
                vr.msg,
                "warn",
                "Zobrazit lepsi ve Wiki",
                function()
                    if NS.OpenWikiEntry then NS.OpenWikiEntry(vr.wikiId) end
                end
            )
            return
        end
    end
end

-- =========================================================================
-- 4. KONTROLA PRI LEVEL-UPU A ZMENE ZONY
-- =========================================================================
function NS.OnAdvisorLevelUp(newLevel)
    local s = NS.EnsureDB()
    if not s.advisorEnabled then return end
    local lvl = NS.ClampLevel(newLevel)

    local tip = NS.AdvisorRules.LevelUpTips and NS.AdvisorRules.LevelUpTips[lvl]
    if tip then
        NS.ShowAdvisorBanner(
            tip.title,
            tip.text,
            "good",
            (tip.openTab == "map") and "Otevrit Mapu" or "Otevrit Codex",
            function()
                if tip.wikiId and NS.OpenWikiEntry then
                    NS.OpenWikiEntry(tip.wikiId)
                elseif NS.OpenMainTab then
                    NS.OpenMainTab(tip.openTab or "advisor")
                end
            end
        )
        return
    end

    -- Pokud hrac prave prerostl aktualni zonu, jemne mu doporuc dalsi na mape
    local adv = NS.GetProgressionAdvice(true)
    if adv.curZone and lvl > adv.curZone.maxLvl + 1 and not adv.stayInCurrent then
        NS.ShowAdvisorBanner(
            "Level " .. tostring(lvl) .. " - cas na novou zonu!",
            "Zonu '" .. adv.curZone.name .. "' uz mas prerostlou. Dalsi idealni zona pro tebe je " .. adv.recZone.name .. " (Lvl " .. adv.recZone.minLvl .. "-" .. adv.recZone.maxLvl .. ").",
            "good",
            "Ukazat na mape",
            function()
                if NS.OpenMainTab then NS.OpenMainTab("map") end
            end
        )
    end
end

function NS.OnAdvisorZoneChanged()
    local s = NS.EnsureDB()
    if not s.advisorEnabled then return end
    if not s.showWrongZoneWarning then return end

    local adv = NS.GetProgressionAdvice(true)
    local curName = adv.player.zone or ""
    if curName == "" or curName == lastAdvisedZone then
        return
    end
    lastAdvisedZone = curName

    if adv.warning then
        local isHard = (adv.curStatus == "too_hard")
        NS.ShowAdvisorBanner(
            isHard and "Nebezpecna zona!" or "Nevhodna zona pro tvuj level",
            adv.warning,
            isHard and "danger" or "warn",
            "Ukazat idealni na mape",
            function()
                if NS.OpenMainTab then NS.OpenMainTab("map") end
            end,
            true
        )
    end
end

function NS.InitSmartAdvisor()
    NS.InitTooltipAdvisor()
    if advisorEventsRegistered then return end
    advisorEventsRegistered = true

    local f = CreateFrame("Frame", "VoxCodexAdvisorFrame")
    NS.SafeRegisterEvent(f, "MERCHANT_SHOW")
    f:SetScript("OnEvent", function(self, evt)
        local e = evt or event
        if e == "MERCHANT_SHOW" then
            NS.CheckMerchantAdvice()
        end
    end)
end
