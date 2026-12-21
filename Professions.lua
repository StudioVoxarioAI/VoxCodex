-- VoxCodex - Professions.lua (StudioVoxario)
-- Ziva detekce naucenych profesii postavy (GetProfessions + GetNumSkillLines + C_TradeSkillUI)
-- + Prima integrace Radce profesii do TradeSkillFrame, CraftFrame i moderniho ProfessionsFrame
-- Vsechny API volani a hooky obalene v pcall (100% kompatibilni s WoW Forever 1.60.1 / 1.60.2), ciste ASCII

local NS = VoxCodexNS

local profEventsRegistered = false
local tradeSkillHooked = false
local craftHooked = false
local modernProfHooked = false

local profSidebar = nil
local profCollapseTab = nil
local currentHostFrame = nil
local currentOpenProfId = nil

-- Univerzalni WoW SkillLine ID -> VoxCodex profId (funguje bez ohledu na lokalizaci ci prefix "Classic ...")
local SKILL_LINE_TO_ID = {
    [171] = "alchemy",
    [164] = "blacksmithing",
    [202] = "engineering",
    [165] = "leatherworking",
    [197] = "tailoring",
    [333] = "enchanting",
    [185] = "cooking",
    [129] = "firstaid",
}

local GATHERING_LINE_IDS = {
    [186] = "Mining",
    [182] = "Herbalism",
    [393] = "Skinning",
    [356] = "Fishing",
}

local GATHERING_ALIASES = {
    { key = "mining",     name = "Mining" },
    { key = "tezba",      name = "Mining" },
    { key = "herbalism",  name = "Herbalism" },
    { key = "bylinkar",   name = "Herbalism" },
    { key = "skinning",   name = "Skinning" },
    { key = "stahovani",  name = "Skinning" },
    { key = "fishing",    name = "Fishing" },
    { key = "rybareni",   name = "Fishing" },
}

-- =========================================================================
-- 1. IDENTIFIKACE PROFESII & MULTI-API SKENER NAUCENYCH SKILLU POSTAVY
-- =========================================================================
function NS.ResolveProfessionId(rawName, skillLineId)
    if skillLineId and SKILL_LINE_TO_ID[tonumber(skillLineId)] then
        return SKILL_LINE_TO_ID[tonumber(skillLineId)]
    end
    if not rawName or rawName == "" then return nil end
    local low = string.lower(string.gsub(tostring(rawName), "^%s*(.-)%s*$", "%1"))
    for _, profId in ipairs(NS.PROFESSION_ORDER or {}) do
        local p = NS.ProfessionsDB and NS.ProfessionsDB[profId]
        if p then
            local pLow = string.lower(p.name)
            if pLow == low or string.find(low, pLow, 1, true) then
                return profId
            end
            if p.aliases then
                for _, al in ipairs(p.aliases) do
                    if al == low or string.find(low, al, 1, true) then
                        return profId
                    end
                end
            end
        end
    end
    return nil
end

local function ResolveGatheringName(rawName, skillLineId)
    if skillLineId and GATHERING_LINE_IDS[tonumber(skillLineId)] then
        return GATHERING_LINE_IDS[tonumber(skillLineId)]
    end
    if not rawName or rawName == "" then return nil end
    local low = string.lower(tostring(rawName))
    for _, g in ipairs(GATHERING_ALIASES) do
        if string.find(low, g.key, 1, true) then
            return g.name
        end
    end
    return nil
end

-- Vraci:
--   learned      = { [profId] = { id, name, rank, maxRank } } (crafting + cooking + firstaid)
--   learnedOrder = { profId1, profId2, ... }
--   allLearned   = { { name, rank, maxRank, profId }, ... } (vcetne sbernych profesii Mining/Herbalism/Skinning/Fishing!)
function NS.GetPlayerProfessions()
    local learned = {}
    local learnedOrder = {}
    local allLearned = {}
    local seenAll = {}

    local function RecordSkill(skillName, rank, maxRank, skillLineId)
        local r = tonumber(rank) or 0
        local mr = tonumber(maxRank) or 75
        if mr <= 0 then mr = 75 end

        local profId = NS.ResolveProfessionId(skillName, skillLineId)
        if profId then
            if not learned[profId] or r > (learned[profId].rank or 0) then
                local isNew = (learned[profId] == nil)
                learned[profId] = {
                    id = profId,
                    name = (NS.ProfessionsDB[profId] and NS.ProfessionsDB[profId].name) or tostring(skillName),
                    rank = r,
                    maxRank = mr,
                }
                if isNew then
                    table.insert(learnedOrder, profId)
                end
            end
            local k = "p:" .. profId
            if not seenAll[k] then
                seenAll[k] = true
                table.insert(allLearned, { name = learned[profId].name, rank = r, maxRank = mr, profId = profId })
            end
            return
        end

        local gathName = ResolveGatheringName(skillName, skillLineId)
        if gathName then
            local k = "g:" .. gathName
            if not seenAll[k] then
                seenAll[k] = true
                table.insert(allLearned, { name = gathName, rank = r, maxRank = mr, profId = nil })
            end
        end
    end

    -- 1) Moderni WoW / WoW Forever 1.60.x API: GetProfessions() + GetProfessionInfo(idx)
    if GetProfessions and GetProfessionInfo then
        local ok, p1, p2, p3, p4, p5, p6 = pcall(GetProfessions)
        if ok then
            local indices = { p1, p2, p3, p4, p5, p6 }
            for _, idx in ipairs(indices) do
                if idx then
                    local okInfo, name, _, skillLevel, maxSkillLevel, _, _, skillLine = pcall(GetProfessionInfo, idx)
                    if okInfo and name then
                        RecordSkill(name, skillLevel, maxSkillLevel, skillLine)
                    end
                end
            end
        end
    end

    -- 2) Classic API: GetNumSkillLines() + GetSkillLineInfo(i) (vcetne First Aid v Classic tabu!)
    if GetNumSkillLines and GetSkillLineInfo then
        local okCount, numSkills = pcall(GetNumSkillLines)
        if okCount and type(numSkills) == "number" and numSkills > 0 then
            for i = 1, numSkills do
                local ok, skillName, isHeader, _, skillRank, _, _, skillMaxRank = pcall(GetSkillLineInfo, i)
                if ok and skillName and not isHeader then
                    RecordSkill(skillName, skillRank, skillMaxRank, nil)
                end
            end
        end
    end

    -- 3) Moderni C_TradeSkillUI zaloha (pokud klient pouziva 10.x-12.x profession API)
    if C_TradeSkillUI and C_TradeSkillUI.GetAllProfessionTradeSkillLines and C_TradeSkillUI.GetProfessionInfoBySkillLineID then
        local okLines, lines = pcall(C_TradeSkillUI.GetAllProfessionTradeSkillLines)
        if okLines and type(lines) == "table" then
            for _, lineId in ipairs(lines) do
                local okP, info = pcall(C_TradeSkillUI.GetProfessionInfoBySkillLineID, lineId)
                if okP and type(info) == "table" and info.skillLevel and info.skillLevel > 0 then
                    RecordSkill(info.professionName or info.parentProfessionName, info.skillLevel, info.maxSkillLevel, info.parentProfessionID or info.professionID or lineId)
                end
            end
        end
    end

    -- 4) Kdyz ma hrac zrovna otevrene okno profese, aktualizuj presny skill i z nej
    if GetTradeSkillLine and TradeSkillFrame and TradeSkillFrame:IsShown() then
        local ok, sName, sRank, sMax = pcall(GetTradeSkillLine)
        if ok and sName and sName ~= "UNKNOWN" then
            RecordSkill(sName, sRank, sMax, nil)
        end
    end
    if GetCraftDisplaySkillLine and CraftFrame and CraftFrame:IsShown() then
        local ok, sName, sRank, sMax = pcall(GetCraftDisplaySkillLine)
        if ok and sName then
            RecordSkill(sName, sRank, sMax, nil)
        end
    end

    return learned, learnedOrder, allLearned
end

-- Diagnostika pro chat (/vc profdebug)
function NS.PrintProfessionsDebug()
    local learned, learnedOrder, allLearned = NS.GetPlayerProfessions()
    NS.Print("=== DIAGNOSTIKA PROFESII (/vc profdebug) ===")
    NS.Print("Dostupne API: GetProfessions=" .. tostring(GetProfessions ~= nil)
        .. " | GetNumSkillLines=" .. tostring(GetNumSkillLines ~= nil)
        .. " | C_TradeSkillUI=" .. tostring(C_TradeSkillUI ~= nil)
        .. " | TradeSkillFrame=" .. tostring(TradeSkillFrame ~= nil)
        .. " | ProfessionsFrame=" .. tostring(ProfessionsFrame ~= nil))

    if #allLearned == 0 then
        NS.Print("Detekovane profese: ZADNE (zkus otevrit okno Skills / Profese).")
    else
        local parts = {}
        for _, item in ipairs(allLearned) do
            table.insert(parts, item.name .. " (" .. item.rank .. "/" .. item.maxRank .. ")")
        end
        NS.Print("Detekovane profese (" .. tostring(#allLearned) .. "): " .. NS.SafeConcat(parts, ", "))
    end
    NS.Print("Crafting profese v VoxCodexu: " .. tostring(#learnedOrder))
end

-- Vraci 1-3 nejvyhodnejsi recepty z databaze pro aktualni skill otevrene profese
local function GetCurrentSkillRecommendations(profData, curSkill)
    local recs = {}
    if not profData or type(profData.leveling) ~= "table" then return recs end

    local skill = tonumber(curSkill) or 1
    local matchIdx = nil

    for idx, step in ipairs(profData.leveling) do
        if skill >= step.minSkill and skill < step.maxSkill then
            matchIdx = idx
            break
        end
    end

    if skill >= 300 then
        for i = 1, math.min(3, #(profData.profit or {})) do
            local pr = profData.profit[i]
            table.insert(recs, {
                range = "Skill " .. tostring(pr.skill),
                recipe = pr.name,
                note = pr.why,
                tag = "profit",
            })
        end
        return recs
    end

    if not matchIdx then
        matchIdx = #profData.leveling
    end

    local curStep = profData.leveling[matchIdx]
    if curStep then
        table.insert(recs, {
            range = "Skill " .. curStep.minSkill .. "-" .. curStep.maxSkill,
            recipe = curStep.recipe,
            note = curStep.note .. " (" .. curStep.mats .. ")",
            tag = curStep.tag or "skillup",
            isCurrent = true,
        })
    end

    local nextStep = profData.leveling[matchIdx + 1]
    if nextStep then
        table.insert(recs, {
            range = "Dalsi (" .. nextStep.minSkill .. "-" .. nextStep.maxSkill .. ")",
            recipe = nextStep.recipe,
            note = nextStep.note,
            tag = nextStep.tag or "skillup",
            isCurrent = false,
        })
    end

    if profData.profit and profData.profit[1] then
        -- Vyber recept s nejvyssim ZIVYM ziskem z AH (pokud je naskenovano)
        local bestPr = profData.profit[1]
        local bestEv = NS.EvaluateCraftProfit and NS.EvaluateCraftProfit(bestPr) or nil
        local bestScore = (bestEv and bestEv.profit) or -999999999

        if NS.EvaluateCraftProfit then
            for _, cand in ipairs(profData.profit) do
                local ev = NS.EvaluateCraftProfit(cand)
                if ev and ev.profit and ev.profit > bestScore then
                    bestScore = ev.profit
                    bestPr = cand
                    bestEv = ev
                end
            end
        end

        local profitNote = bestPr.why
        if bestEv and bestEv.profit then
            profitNote = "Zive z AH -> Zisk: " .. NS.FormatMoney(bestEv.profit, true) .. " (prodej " .. NS.FormatMoney(bestEv.netSell) .. ", mat " .. NS.FormatMoney(bestEv.matCost) .. ")"
        elseif bestEv and bestEv.isService and bestEv.matCost > 0 then
            profitNote = "Naklady surovin (AH): " .. NS.FormatMoney(bestEv.matCost) .. " | " .. bestPr.why
        elseif bestEv and bestEv.vendorSellPrice and bestEv.vendorSellPrice > 0 then
            profitNote = "AH: nenaskenovano | Vendor: " .. NS.FormatMoney(bestEv.vendorSellPrice) .. " | " .. bestPr.why
        else
            profitNote = "AH: nenaskenovano (otevri AH / Auctionator) | " .. bestPr.why
        end

        table.insert(recs, {
            range = (bestEv and bestEv.profit) and "Vydelek na AH (ZIVE)" or "Vydelek na AH",
            recipe = bestPr.name,
            note = profitNote,
            tag = "profit",
            isCurrent = false,
        })
    end

    return recs
end

-- Vyhleda tip pro vybrany recept (databaze + chytry fallback dle obtiznosti)
local function LookupSelectedRecipeTip(profData, recipeName, recipeType, playerClass)
    if not recipeName or recipeName == "" then
        return nil
    end

    local low = string.lower(recipeName)
    local matched = nil

    if profData and type(profData.recipeTips) == "table" then
        matched = profData.recipeTips[low]
        if not matched then
            for key, info in pairs(profData.recipeTips) do
                if string.find(low, key, 1, true) or string.find(key, low, 1, true) then
                    matched = info
                    break
                end
            end
        end
    end

    if matched then
        local tag = matched.tag or "skillup"
        local label = matched.label or "Doporuceno"
        if matched.classes and playerClass then
            for _, c in ipairs(matched.classes) do
                if c == playerClass then
                    tag = "class"
                    if matched.tag ~= "class" then
                        label = "Uzitecne pro tvou classu + AH!"
                    end
                    break
                end
            end
        end
        return {
            recipe = recipeName,
            tag = tag,
            label = label,
            note = matched.note or "",
        }
    end

    if profData and type(profData.leveling) == "table" then
        for _, step in ipairs(profData.leveling) do
            if string.find(string.lower(step.recipe), low, 1, true) or string.find(low, string.lower(step.recipe), 1, true) then
                return {
                    recipe = recipeName,
                    tag = (step.tag == "profit") and "profit" or "skillup",
                    label = (step.tag == "profit") and "Dobre se prodava na AH" or "Doporuceno na skill-up",
                    note = "Soucast optimalni cesty (" .. step.minSkill .. "-" .. step.maxSkill .. "): " .. step.note,
                }
            end
        end
    end

    if recipeType == "trivial" then
        return {
            recipe = recipeName,
            tag = "skip",
            label = "Sedy recept - neda skill-up",
            note = "Vyrabej jen pokud ma recept zisk na AH nebo ho potrebujes pro sebe.",
        }
    elseif recipeType == "optimal" then
        return {
            recipe = recipeName,
            tag = "skillup",
            label = "100% sance na skill-up",
            note = "Oranzovy recept zaruci +1 skill. Porovnej cenu surovin s doporucenim vyse.",
        }
    elseif recipeType == "medium" then
        return {
            recipe = recipeName,
            tag = "skillup",
            label = "Vysoka sance na skill-up",
            note = "Zluty recept - dobry na skill-up, pokud ma levne suroviny.",
        }
    elseif recipeType == "easy" then
        return {
            recipe = recipeName,
            tag = "skip",
            label = "Nizka sance na skill-up",
            note = "Zeleny recept - casto se nevyplati, zkus recept z doporuceni vyse.",
        }
    end

    return {
        recipe = recipeName,
        tag = "skillup",
        label = "Vybrany recept",
        note = "Porovnej cenu surovin s doporucenymi recepty pro tvuj aktualni skill.",
    }
end

-- =========================================================================
-- 2. DOCKED BOCNI PANEL NAPRAVO OD OKNA PROFESE
-- =========================================================================
local function StyleTagBadge(frame, tag)
    if tag == "skillup" or tag == "profit" then
        NS.ApplyFlatBackdrop(frame, NS.THEME.bgTeal, NS.THEME.borderTeal)
        return "34d399"
    elseif tag == "class" then
        NS.ApplyFlatBackdrop(frame, NS.THEME.bgActiveTab, NS.THEME.borderGold)
        return "ffe680"
    else
        NS.ApplyFlatBackdrop(frame, NS.THEME.bgDanger, NS.THEME.borderDanger)
        return "f87171"
    end
end

local function DockProfSidebarTo(hostFrame)
    if not hostFrame or not profSidebar or not profCollapseTab then return end
    currentHostFrame = hostFrame

    local xOfs = (hostFrame == ProfessionsFrame) and 6 or -30
    local yOfs = (hostFrame == ProfessionsFrame) and 0 or -14

    profSidebar:SetParent(hostFrame)
    profSidebar:ClearAllPoints()
    profSidebar:SetPoint("TOPLEFT", hostFrame, "TOPRIGHT", xOfs, yOfs)
    profSidebar:SetFrameLevel((hostFrame:GetFrameLevel() or 5) + 12)

    profCollapseTab:SetParent(hostFrame)
    profCollapseTab:ClearAllPoints()
    profCollapseTab:SetPoint("TOPLEFT", hostFrame, "TOPRIGHT", xOfs, yOfs - 6)
    profCollapseTab:SetFrameLevel((hostFrame:GetFrameLevel() or 5) + 12)
end

local function EnsureProfSidebar(hostFrame)
    if profSidebar then
        DockProfSidebarTo(hostFrame)
        return
    end
    if not hostFrame then return end

    local tab = CreateFrame("Button", "VoxCodexProfSidebarTab", hostFrame, NS.BACKDROP_TEMPLATE)
    tab:SetWidth(26)
    tab:SetHeight(56)
    tab:SetClampedToScreen(true)
    NS.ApplyFlatBackdrop(tab, NS.THEME.bgActiveTab, NS.THEME.borderGold)

    local tabTxt = tab:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tabTxt:SetPoint("CENTER", tab, "CENTER", 0, 0)
    tabTxt:SetJustifyH("CENTER")
    tabTxt:SetText("|cffe5c158>|r\n|cff34d399VC|r")
    tab.txt = tabTxt

    tab:SetScript("OnEnter", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgCardHover, NS.THEME.borderGold)
        if GameTooltip then
            GameTooltip:SetOwner(self or this, "ANCHOR_RIGHT")
            GameTooltip:SetText("|cffe5c158VoxCodex: Radce profese|r")
            GameTooltip:AddLine("Klikni pro rozbaleni panelu.", 0.91, 0.89, 0.84)
            GameTooltip:Show()
        end
    end)
    tab:SetScript("OnLeave", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgActiveTab, NS.THEME.borderGold)
        if GameTooltip then GameTooltip:Hide() end
    end)
    tab:SetScript("OnClick", function()
        local s = NS.EnsureDB()
        s.profSidebarCollapsed = false
        NS.RefreshProfessionSidebar()
    end)
    tab:Hide()
    profCollapseTab = tab

    local p = CreateFrame("Frame", "VoxCodexProfSidebar", hostFrame, NS.BACKDROP_TEMPLATE)
    p:SetWidth(248)
    p:SetHeight(422)
    p:SetClampedToScreen(true)
    p:EnableMouse(true)
    NS.ApplyFlatBackdrop(p, NS.THEME.bgWindow, NS.THEME.borderGoldSoft)

    local hdr = CreateFrame("Frame", nil, p, NS.BACKDROP_TEMPLATE)
    hdr:SetHeight(32)
    hdr:SetPoint("TOPLEFT", p, "TOPLEFT", 1, -1)
    hdr:SetPoint("TOPRIGHT", p, "TOPRIGHT", -1, -1)
    NS.ApplyFlatBackdrop(hdr, NS.THEME.bgHeader, NS.THEME.borderInset)

    local ico = hdr:CreateTexture(nil, "ARTWORK")
    ico:SetWidth(20)
    ico:SetHeight(20)
    ico:SetPoint("LEFT", hdr, "LEFT", 8, 0)
    ico:SetTexture(NS.LOGO_TEXTURE)
    ico:SetTexCoord(0.02, 0.98, 0.02, 0.98)

    local title = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("LEFT", ico, "RIGHT", 6, 0)
    title:SetText("|cffe5c158VOXCODEX: RADCE PROFESE|r")

    local colBtn = CreateFrame("Button", nil, hdr, NS.BACKDROP_TEMPLATE)
    colBtn:SetWidth(22)
    colBtn:SetHeight(20)
    colBtn:SetPoint("RIGHT", hdr, "RIGHT", -6, 0)
    NS.ApplyFlatBackdrop(colBtn, NS.THEME.bgBtn, NS.THEME.borderCard)
    local colTxt = colBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    colTxt:SetPoint("CENTER", colBtn, "CENTER", 0, 0)
    colTxt:SetText("|cffe5c158<|r")
    colBtn:SetScript("OnEnter", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgBtnHover, NS.THEME.borderGold)
    end)
    colBtn:SetScript("OnLeave", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgBtn, NS.THEME.borderCard)
    end)
    colBtn:SetScript("OnClick", function()
        local s = NS.EnsureDB()
        s.profSidebarCollapsed = true
        NS.RefreshProfessionSidebar()
    end)

    local skillBox = CreateFrame("Frame", nil, p, NS.BACKDROP_TEMPLATE)
    skillBox:SetWidth(226)
    skillBox:SetHeight(24)
    skillBox:SetPoint("TOPLEFT", p, "TOPLEFT", 11, -40)
    NS.ApplyFlatBackdrop(skillBox, NS.THEME.bgInset, NS.THEME.borderCard)
    local skillTxt = skillBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    skillTxt:SetPoint("CENTER", skillBox, "CENTER", 0, 0)
    p.skillTxt = skillTxt

    local recHdr = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    recHdr:SetPoint("TOPLEFT", p, "TOPLEFT", 12, -72)
    recHdr:SetText("|cffc8a253NEJVYHODNEJSI PRO TVUJ SKILL|r")

    p.recCards = {}
    for i = 1, 3 do
        local c = CreateFrame("Frame", nil, p, NS.BACKDROP_TEMPLATE)
        c:SetWidth(226)
        c:SetHeight(58)
        c:SetPoint("TOPLEFT", p, "TOPLEFT", 11, -88 - (i - 1) * 62)
        NS.ApplyFlatBackdrop(c, NS.THEME.bgCard, NS.THEME.borderInset)

        local rTag = c:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        rTag:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -5)
        rTag:SetWidth(210)
        rTag:SetJustifyH("LEFT")
        c.tagTxt = rTag

        local rName = c:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        rName:SetPoint("TOPLEFT", rTag, "BOTTOMLEFT", 0, -2)
        rName:SetWidth(210)
        rName:SetJustifyH("LEFT")
        c.nameTxt = rName

        local rNote = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        rNote:SetPoint("TOPLEFT", rName, "BOTTOMLEFT", 0, -2)
        rNote:SetWidth(210)
        rNote:SetJustifyH("LEFT")
        c.noteTxt = rNote

        p.recCards[i] = c
    end

    local selHdr = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    selHdr:SetPoint("TOPLEFT", p, "TOPLEFT", 12, -278)
    selHdr:SetText("|cffc8a253TIP K VYBRANEMU RECEPTU|r")

    local selBox = CreateFrame("Frame", nil, p, NS.BACKDROP_TEMPLATE)
    selBox:SetWidth(226)
    selBox:SetHeight(84)
    selBox:SetPoint("TOPLEFT", p, "TOPLEFT", 11, -294)
    NS.ApplyFlatBackdrop(selBox, NS.THEME.bgInset, NS.THEME.borderCard)
    p.selBox = selBox

    local selBadge = CreateFrame("Frame", nil, selBox, NS.BACKDROP_TEMPLATE)
    selBadge:SetHeight(18)
    selBadge:SetPoint("TOPLEFT", selBox, "TOPLEFT", 8, -7)
    selBadge:SetPoint("TOPRIGHT", selBox, "TOPRIGHT", -8, -7)
    NS.ApplyFlatBackdrop(selBadge, NS.THEME.bgTeal, NS.THEME.borderTeal)
    local selBadgeTxt = selBadge:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    selBadgeTxt:SetPoint("CENTER", selBadge, "CENTER", 0, 0)
    selBadge.txt = selBadgeTxt
    p.selBadge = selBadge

    local selTitle = selBox:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    selTitle:SetPoint("TOPLEFT", selBadge, "BOTTOMLEFT", 0, -5)
    selTitle:SetWidth(210)
    selTitle:SetJustifyH("LEFT")
    p.selTitle = selTitle

    local selNote = selBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    selNote:SetPoint("TOPLEFT", selTitle, "BOTTOMLEFT", 0, -3)
    selNote:SetWidth(210)
    selNote:SetJustifyH("LEFT")
    p.selNote = selNote

    local openBtn = CreateFrame("Button", nil, p, NS.BACKDROP_TEMPLATE)
    openBtn:SetWidth(226)
    openBtn:SetHeight(26)
    openBtn:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", 11, 10)
    NS.ApplyFlatBackdrop(openBtn, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
    local oTxt = openBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    oTxt:SetPoint("CENTER", openBtn, "CENTER", 0, 0)
    oTxt:SetText("|cfffff0b3Otevrit cely navod ve VoxCodexu|r")
    openBtn:SetScript("OnEnter", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgGoldBtnHover, NS.THEME.borderGold)
    end)
    openBtn:SetScript("OnLeave", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
    end)
    openBtn:SetScript("OnClick", function()
        if NS.OpenProfessionsTab then
            NS.OpenProfessionsTab(currentOpenProfId)
        end
    end)

    profSidebar = p
    DockProfSidebarTo(hostFrame)
end

-- =========================================================================
-- 3. ZIVE CTENI OTEVRENEHO OKNA (TradeSkillFrame / CraftFrame / ProfessionsFrame)
-- =========================================================================
local function ReadOpenProfessionState()
    -- 1) Classic TradeSkillFrame
    if TradeSkillFrame and TradeSkillFrame:IsShown() and GetTradeSkillLine then
        local ok, skillName, rank, maxRank = pcall(GetTradeSkillLine)
        if ok and skillName and skillName ~= "UNKNOWN" then
            local selName, selType = nil, nil
            if GetTradeSkillSelectionIndex and GetTradeSkillInfo then
                local okIdx, idx = pcall(GetTradeSkillSelectionIndex)
                if okIdx and idx and idx > 0 then
                    local okInfo, rName, rType = pcall(GetTradeSkillInfo, idx)
                    if okInfo and rName and rType ~= "header" then
                        selName = rName
                        selType = rType
                    end
                end
            end
            return TradeSkillFrame, skillName, tonumber(rank) or 0, tonumber(maxRank) or 75, selName, selType, nil
        end
    end

    -- 2) Classic CraftFrame (Enchanting)
    if CraftFrame and CraftFrame:IsShown() and GetCraftDisplaySkillLine then
        local ok, skillName, rank, maxRank = pcall(GetCraftDisplaySkillLine)
        if ok and skillName then
            local selName, selType = nil, nil
            if GetCraftSelectionIndex and GetCraftInfo then
                local okIdx, idx = pcall(GetCraftSelectionIndex)
                if okIdx and idx and idx > 0 then
                    local okInfo, rName, _, rType = pcall(GetCraftInfo, idx)
                    if okInfo and rName and rType ~= "header" then
                        selName = rName
                        selType = rType
                    end
                end
            end
            return CraftFrame, skillName, tonumber(rank) or 0, tonumber(maxRank) or 75, selName, selType, nil
        end
    end

    -- 3) Moderni ProfessionsFrame + C_TradeSkillUI (pokud ho 1.60.2 engine pouziva!)
    if ProfessionsFrame and ProfessionsFrame:IsShown() and C_TradeSkillUI then
        local info = nil
        if C_TradeSkillUI.GetChildProfessionInfo then
            local ok, res = pcall(C_TradeSkillUI.GetChildProfessionInfo)
            if ok and type(res) == "table" and res.professionName and res.professionName ~= "" then
                info = res
            end
        end
        if not info and C_TradeSkillUI.GetBaseProfessionInfo then
            local ok, res = pcall(C_TradeSkillUI.GetBaseProfessionInfo)
            if ok and type(res) == "table" and res.professionName then
                info = res
            end
        end
        if info then
            local selName, selType = nil, nil
            if ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage.SchematicForm and ProfessionsFrame.CraftingPage.SchematicForm.GetRecipeInfo then
                local okR, rInfo = pcall(ProfessionsFrame.CraftingPage.SchematicForm.GetRecipeInfo, ProfessionsFrame.CraftingPage.SchematicForm)
                if okR and type(rInfo) == "table" and rInfo.name then
                    selName = rInfo.name
                    if rInfo.relativeDifficulty == 0 then selType = "optimal"
                    elseif rInfo.relativeDifficulty == 1 then selType = "medium"
                    elseif rInfo.relativeDifficulty == 2 then selType = "easy"
                    elseif rInfo.relativeDifficulty == 3 then selType = "trivial"
                    end
                end
            end
            return ProfessionsFrame, info.professionName, tonumber(info.skillLevel) or 0, tonumber(info.maxSkillLevel) or 75, selName, selType, (info.parentProfessionID or info.professionID)
        end
    end

    return nil, nil, 0, 0, nil, nil, nil
end

function NS.RefreshProfessionSidebar()
    local host, skillName, rank, maxRank, selName, selType, skillLineId = ReadOpenProfessionState()
    if not host then
        if profSidebar then profSidebar:Hide() end
        if profCollapseTab then profCollapseTab:Hide() end
        return
    end

    EnsureProfSidebar(host)
    if not profSidebar or not profCollapseTab then return end

    local s = NS.EnsureDB()
    if s.profSidebarCollapsed then
        profSidebar:Hide()
        profCollapseTab:Show()
        return
    end

    profCollapseTab:Hide()
    profSidebar:Show()

    local profId = NS.ResolveProfessionId(skillName, skillLineId)
    currentOpenProfId = profId
    local profData = profId and NS.ProfessionsDB and NS.ProfessionsDB[profId] or nil

    profSidebar.skillTxt:SetText(
        "|cffe5c158" .. tostring(skillName) .. "|r  |cff8c8270*|r  |cff34d399Skill " .. tostring(rank) .. " / " .. tostring(maxRank) .. "|r"
    )

    local recs = GetCurrentSkillRecommendations(profData, rank)
    for i = 1, 3 do
        local c = profSidebar.recCards[i]
        local r = recs[i]
        if r then
            local bg = r.isCurrent and NS.THEME.bgActiveTab or NS.THEME.bgCard
            local br = r.isCurrent and NS.THEME.borderGold or NS.THEME.borderInset
            NS.ApplyFlatBackdrop(c, bg, br)

            local tagCol = (r.tag == "profit") and "34d399" or (r.isCurrent and "ffe680" or "8c8270")
            c.tagTxt:SetText("|cff" .. tagCol .. r.range .. "|r")
            c.nameTxt:SetText("|cffe8e2d5" .. r.recipe .. "|r")

            local shortNote = r.note or ""
            if string.len(shortNote) > 68 then
                shortNote = string.sub(shortNote, 1, 65) .. "..."
            end
            c.noteTxt:SetText("|cffb5aa97" .. shortNote .. "|r")
            c:Show()
        else
            c:Hide()
        end
    end

    local p = NS.GetDisplayPlayer()
    local tip = LookupSelectedRecipeTip(profData, selName, selType, p.class)
    if tip then
        local colHex = StyleTagBadge(profSidebar.selBadge, tip.tag)
        profSidebar.selBadge.txt:SetText("|cff" .. colHex .. tip.label .. "|r")
        profSidebar.selTitle:SetText("|cffe5c158" .. tip.recipe .. "|r")
        local nStr = tip.note or ""
        if string.len(nStr) > 95 then
            nStr = string.sub(nStr, 1, 92) .. "..."
        end
        profSidebar.selNote:SetText("|cffe8e2d5" .. nStr .. "|r")
    else
        NS.ApplyFlatBackdrop(profSidebar.selBadge, NS.THEME.bgCard, NS.THEME.borderInset)
        profSidebar.selBadge.txt:SetText("|cff8c8270Klikni na recept vlevo|r")
        profSidebar.selTitle:SetText("|cffe8e2d5Vyber recept v seznamu|r")
        profSidebar.selNote:SetText("|cff8c8270Zobrazi se hodnoceni: skill-up, vydelek na AH nebo tip pro tvou classu.|r")
    end
end

-- =========================================================================
-- 4. BEZPECNE HOOKY NA TRADESKILLFRAME / CRAFTFRAME / PROFESSIONSFRAME (pcall)
-- =========================================================================
local function TryHookTradeSkillUI()
    if tradeSkillHooked then return end
    if TradeSkillFrame then
        tradeSkillHooked = true
        if TradeSkillFrame.HookScript then
            pcall(TradeSkillFrame.HookScript, TradeSkillFrame, "OnShow", function()
                pcall(NS.RefreshProfessionSidebar)
            end)
        end
        if hooksecurefunc and TradeSkillFrame_SetSelection then
            pcall(hooksecurefunc, "TradeSkillFrame_SetSelection", function()
                pcall(NS.RefreshProfessionSidebar)
            end)
        end
    end
end

local function TryHookCraftUI()
    if craftHooked then return end
    if CraftFrame then
        craftHooked = true
        if CraftFrame.HookScript then
            pcall(CraftFrame.HookScript, CraftFrame, "OnShow", function()
                pcall(NS.RefreshProfessionSidebar)
            end)
        end
        if hooksecurefunc and CraftFrame_SetSelection then
            pcall(hooksecurefunc, "CraftFrame_SetSelection", function()
                pcall(NS.RefreshProfessionSidebar)
            end)
        end
    end
end

local function TryHookModernProfessionsUI()
    if modernProfHooked then return end
    if ProfessionsFrame then
        modernProfHooked = true
        if ProfessionsFrame.HookScript then
            pcall(ProfessionsFrame.HookScript, ProfessionsFrame, "OnShow", function()
                pcall(NS.RefreshProfessionSidebar)
            end)
            pcall(ProfessionsFrame.HookScript, ProfessionsFrame, "OnHide", function()
                pcall(NS.RefreshProfessionSidebar)
            end)
        end
        if hooksecurefunc and ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage.SchematicForm and ProfessionsFrame.CraftingPage.SchematicForm.Init then
            pcall(hooksecurefunc, ProfessionsFrame.CraftingPage.SchematicForm, "Init", function()
                pcall(NS.RefreshProfessionSidebar)
            end)
        end
    end
end

function NS.InitProfessionsAdvisor()
    TryHookTradeSkillUI()
    TryHookCraftUI()
    TryHookModernProfessionsUI()

    if profEventsRegistered then return end
    profEventsRegistered = true

    local f = CreateFrame("Frame", "VoxCodexProfEventFrame")
    NS.SafeRegisterEvent(f, "ADDON_LOADED")
    NS.SafeRegisterEvent(f, "TRADE_SKILL_SHOW")
    NS.SafeRegisterEvent(f, "TRADE_SKILL_UPDATE")
    NS.SafeRegisterEvent(f, "TRADE_SKILL_CLOSE")
    NS.SafeRegisterEvent(f, "TRADE_SKILL_DATA_SOURCE_CHANGED")
    NS.SafeRegisterEvent(f, "CRAFT_SHOW")
    NS.SafeRegisterEvent(f, "CRAFT_UPDATE")
    NS.SafeRegisterEvent(f, "CRAFT_CLOSE")
    NS.SafeRegisterEvent(f, "SKILL_LINES_CHANGED")

    f:SetScript("OnEvent", function(self, evt, argA)
        local e = evt or event
        local a1 = argA or arg1

        if e == "ADDON_LOADED" then
            if a1 == "Blizzard_TradeSkillUI" then
                TryHookTradeSkillUI()
            elseif a1 == "Blizzard_CraftUI" then
                TryHookCraftUI()
            elseif a1 == "Blizzard_Professions" then
                TryHookModernProfessionsUI()
            end
            return
        end

        if e == "TRADE_SKILL_SHOW" or e == "TRADE_SKILL_UPDATE" or e == "TRADE_SKILL_DATA_SOURCE_CHANGED" then
            TryHookTradeSkillUI()
            TryHookModernProfessionsUI()
            pcall(NS.RefreshProfessionSidebar)
            if NS.RefreshMainWindow then pcall(NS.RefreshMainWindow) end
        elseif e == "CRAFT_SHOW" or e == "CRAFT_UPDATE" then
            TryHookCraftUI()
            pcall(NS.RefreshProfessionSidebar)
            if NS.RefreshMainWindow then pcall(NS.RefreshMainWindow) end
        elseif e == "TRADE_SKILL_CLOSE" or e == "CRAFT_CLOSE" then
            pcall(NS.RefreshProfessionSidebar)
        elseif e == "SKILL_LINES_CHANGED" then
            pcall(NS.RefreshProfessionSidebar)
            if NS.RefreshMainWindow then pcall(NS.RefreshMainWindow) end
        end
    end)
end
