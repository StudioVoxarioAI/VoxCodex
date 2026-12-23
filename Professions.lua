-- VoxCodex - Professions.lua (StudioVoxario)
-- Ziva detekce naucenych profesii i vsech REALNE NAUCENYCH receptu postavy
-- + Prima integrace Radce profesii do TradeSkillFrame, CraftFrame i ProfessionsFrame
-- Vsechny API volani a hooky obalene v pcall (WoW Forever 1.60.2), ciste ASCII

local NS = VoxCodexNS

local profEventsRegistered = false
local tradeSkillHooked = false
local craftHooked = false
local modernProfHooked = false

local profSidebar = nil
local profCollapseTab = nil
local currentHostFrame = nil
local currentOpenProfId = nil
local lastProfScanTime = 0
local lastProfUpdateTime = 0

-- Univerzalni WoW SkillLine ID -> VoxCodex profId (funguje bez ohledu na lokalizaci)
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

    -- 2) Zakladni skill list API: GetNumSkillLines() + GetSkillLineInfo(i)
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

-- =========================================================================
-- 1B. ZIVE CTENI A UKLADANI REALNE NAUCENYCH RECEPTU POSTAVY (SavedVariables)
-- =========================================================================
local DIFF_META = {
    optimal = { label = "Oranzova (100% skill-up)", short = "ORANZOVA", hex = "ff8040", order = 1 },
    medium  = { label = "Zluta (vysoka sance)",     short = "ZLUTA",    hex = "ffff00", order = 2 },
    easy    = { label = "Zelena (nizka sance)",     short = "ZELENA",   hex = "40bf40", order = 3 },
    trivial = { label = "Seda (bez skill-upu)",     short = "SEDA",     hex = "9c9280", order = 4 },
}

function NS.GetRecipeDifficultyMeta(skillType)
    return DIFF_META[skillType] or DIFF_META.trivial
end

local function GetCharRecipeKey()
    local name = (UnitName and UnitName("player")) or "Unknown"
    local realm = (GetRealmName and GetRealmName()) or "Forever"
    return tostring(name) .. "-" .. tostring(realm)
end

local function GetCharSavedRecipesTable()
    NS.EnsureDB()
    if type(VoxCodexDB.learnedRecipes) ~= "table" then
        VoxCodexDB.learnedRecipes = {}
    end
    local key = GetCharRecipeKey()
    if type(VoxCodexDB.learnedRecipes[key]) ~= "table" then
        VoxCodexDB.learnedRecipes[key] = {}
    end
    return VoxCodexDB.learnedRecipes[key]
end

local function SaveLearnedRecipesForProf(profId, skillName, rank, maxRank, recipes)
    if not profId then return end
    local charTbl = GetCharSavedRecipesTable()
    charTbl[profId] = {
        profId = profId,
        skillName = skillName,
        rank = tonumber(rank) or 0,
        maxRank = tonumber(maxRank) or 75,
        updatedAt = (time and time()) or 0,
        recipes = recipes or {},
    }
end

function NS.GetSavedLearnedRecipes(profId)
    if not profId then return nil end
    local charTbl = GetCharSavedRecipesTable()
    return charTbl[profId]
end

function NS.EvaluateLearnedRecipe(rec)
    if not rec then return nil end
    local PS = NS.PriceService
    local matCost = 0
    local missingMats = 0
    local matParts = {}
    local reagents = rec.reagents or {}

    for _, r in ipairs(reagents) do
        local qty = tonumber(r.qty) or 1
        local have = tonumber(r.have) or 0
        local pi = (PS and r.id and r.id > 0) and PS.GetPriceInfo(r.id) or nil
        if pi and pi.ahPrice and pi.ahPrice > 0 then
            local sub = pi.ahPrice * qty
            matCost = matCost + sub
            table.insert(matParts, tostring(qty) .. "x " .. (r.name or "?") .. " (" .. NS.FormatMoney(sub) .. ")")
        else
            missingMats = missingMats + 1
            table.insert(matParts, tostring(have) .. "/" .. tostring(qty) .. " " .. (r.name or "?"))
        end
    end

    local outInfo = (PS and rec.itemId and rec.itemId > 0) and PS.GetPriceInfo(rec.itemId) or nil
    local ahPrice = outInfo and outInfo.ahPrice or nil
    local ahSrcLabel = outInfo and outInfo.ahSourceLabel or nil
    local vendorSell = outInfo and outInfo.vendorSellPrice or nil
    local netSell = (ahPrice and ahPrice > 0) and math.floor(ahPrice * 0.95 + 0.5) or nil

    local profit = nil
    if netSell and #reagents > 0 and missingMats == 0 then
        profit = netSell - matCost
    end

    return {
        ahPrice = ahPrice,
        ahSrcLabel = ahSrcLabel,
        netSell = netSell,
        vendorSell = vendorSell,
        matCost = matCost,
        missingMats = missingMats,
        profit = profit,
        matSummary = NS.SafeConcat(matParts, " + "),
    }
end

local function NormalizeModernDiff(relDiff)
    if relDiff == 0 then return "optimal"
    elseif relDiff == 1 then return "medium"
    elseif relDiff == 2 then return "easy"
    end
    return "trivial"
end

-- Zive nacte VSECHNY realne naucene recepty z prave otevreneho okna profese
function NS.ScanAndSaveOpenProfessionRecipes()
    local recipes = {}
    local profId, skillName, rank, maxRank = nil, nil, 0, 75

    -- 1) TradeSkillFrame (GetNumTradeSkills / GetTradeSkillInfo / GetTradeSkillItemLink / Reagents)
    if TradeSkillFrame and TradeSkillFrame:IsShown() and GetTradeSkillLine and GetNumTradeSkills and GetTradeSkillInfo then
        local okL, sName, sRank, sMax = pcall(GetTradeSkillLine)
        if okL and sName and sName ~= "UNKNOWN" then
            skillName = sName
            rank = tonumber(sRank) or 0
            maxRank = tonumber(sMax) or 75
            profId = NS.ResolveProfessionId(sName, nil)

            local okN, num = pcall(GetNumTradeSkills)
            if okN and type(num) == "number" and num > 0 then
                for i = 1, num do
                    local okI, rName, rType, numAvail = pcall(GetTradeSkillInfo, i)
                    if okI and rName and rType and rType ~= "header" and rType ~= "subheader" then
                        local itemId = nil
                        if GetTradeSkillItemLink then
                            local okLink, link = pcall(GetTradeSkillItemLink, i)
                            if okLink and link and NS.ParseItemLink then
                                itemId = NS.ParseItemLink(link)
                            end
                        end
                        local rList = {}
                        if GetTradeSkillNumReagents and GetTradeSkillReagentInfo then
                            local okRN, nReag = pcall(GetTradeSkillNumReagents, i)
                            if okRN and type(nReag) == "number" then
                                for r = 1, nReag do
                                    local okR, reagName, _, reagCount, playerCount = pcall(GetTradeSkillReagentInfo, i, r)
                                    if okR and reagName then
                                        local reagId = nil
                                        if GetTradeSkillReagentItemLink then
                                            local okRL, rLink = pcall(GetTradeSkillReagentItemLink, i, r)
                                            if okRL and rLink and NS.ParseItemLink then
                                                reagId = NS.ParseItemLink(rLink)
                                            end
                                        end
                                        table.insert(rList, {
                                            id = reagId,
                                            name = reagName,
                                            qty = tonumber(reagCount) or 1,
                                            have = tonumber(playerCount) or 0,
                                        })
                                    end
                                end
                            end
                        end
                        table.insert(recipes, {
                            index = i,
                            name = rName,
                            skillType = rType,
                            numAvailable = tonumber(numAvail) or 0,
                            itemId = itemId,
                            reagents = rList,
                        })
                    end
                end
            end
        end
    -- 2) CraftFrame (Enchanting: GetNumCrafts / GetCraftInfo / GetCraftItemLink / Reagents)
    elseif CraftFrame and CraftFrame:IsShown() and GetCraftDisplaySkillLine and GetNumCrafts and GetCraftInfo then
        local okL, sName, sRank, sMax = pcall(GetCraftDisplaySkillLine)
        if okL and sName then
            skillName = sName
            rank = tonumber(sRank) or 0
            maxRank = tonumber(sMax) or 75
            profId = NS.ResolveProfessionId(sName, nil)

            local okN, num = pcall(GetNumCrafts)
            if okN and type(num) == "number" and num > 0 then
                for i = 1, num do
                    local okI, rName, _, rType, numAvail = pcall(GetCraftInfo, i)
                    if okI and rName and rType and rType ~= "header" then
                        local itemId = nil
                        if GetCraftItemLink then
                            local okLink, link = pcall(GetCraftItemLink, i)
                            if okLink and link and NS.ParseItemLink then
                                itemId = NS.ParseItemLink(link)
                            end
                        end
                        local rList = {}
                        if GetCraftNumReagents and GetCraftReagentInfo then
                            local okRN, nReag = pcall(GetCraftNumReagents, i)
                            if okRN and type(nReag) == "number" then
                                for r = 1, nReag do
                                    local okR, reagName, _, reagCount, playerCount = pcall(GetCraftReagentInfo, i, r)
                                    if okR and reagName then
                                        local reagId = nil
                                        if GetCraftReagentItemLink then
                                            local okRL, rLink = pcall(GetCraftReagentItemLink, i, r)
                                            if okRL and rLink and NS.ParseItemLink then
                                                reagId = NS.ParseItemLink(rLink)
                                            end
                                        end
                                        table.insert(rList, {
                                            id = reagId,
                                            name = reagName,
                                            qty = tonumber(reagCount) or 1,
                                            have = tonumber(playerCount) or 0,
                                        })
                                    end
                                end
                            end
                        end
                        table.insert(recipes, {
                            index = i,
                            name = rName,
                            skillType = rType,
                            numAvailable = tonumber(numAvail) or 0,
                            itemId = itemId,
                            reagents = rList,
                        })
                    end
                end
            end
        end
    -- 3) Moderni ProfessionsFrame + C_TradeSkillUI
    elseif ProfessionsFrame and ProfessionsFrame:IsShown() and C_TradeSkillUI then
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
            skillName = info.professionName
            rank = tonumber(info.skillLevel) or 0
            maxRank = tonumber(info.maxSkillLevel) or 75
            profId = NS.ResolveProfessionId(skillName, info.parentProfessionID or info.professionID)

            if C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeInfo then
                local okIds, ids = pcall(C_TradeSkillUI.GetAllRecipeIDs)
                if okIds and type(ids) == "table" then
                    for _, rid in ipairs(ids) do
                        local okR, rInfo = pcall(C_TradeSkillUI.GetRecipeInfo, rid)
                        if okR and type(rInfo) == "table" and rInfo.learned and rInfo.name then
                            local rList = {}
                            if C_TradeSkillUI.GetRecipeSchematic then
                                local okS, sch = pcall(C_TradeSkillUI.GetRecipeSchematic, rid, false)
                                if okS and type(sch) == "table" and type(sch.reagentSlotSchematics) == "table" then
                                    for _, slot in ipairs(sch.reagentSlotSchematics) do
                                        local first = slot.reagents and slot.reagents[1]
                                        if first and first.itemID then
                                            local rName = (NS.GetItemInfoCompat and NS.GetItemInfoCompat(first.itemID)) or ("Item #" .. tostring(first.itemID))
                                            local haveCnt = (GetItemCount and GetItemCount(first.itemID, true)) or 0
                                            table.insert(rList, {
                                                id = first.itemID,
                                                name = rName,
                                                qty = tonumber(slot.quantityRequired) or 1,
                                                have = tonumber(haveCnt) or 0,
                                            })
                                        end
                                    end
                                end
                            end
                            table.insert(recipes, {
                                index = rid,
                                name = rInfo.name,
                                skillType = NormalizeModernDiff(rInfo.relativeDifficulty),
                                numAvailable = tonumber(rInfo.numAvailable) or 0,
                                itemId = rInfo.outputItemID or rInfo.itemID,
                                reagents = rList,
                            })
                        end
                    end
                end
            end
        end
    end

    if profId and #recipes > 0 then
        SaveLearnedRecipesForProf(profId, skillName, rank, maxRank, recipes)
    end
    return profId, recipes
end

-- Vraci 1-3 nejvyhodnejsi recepty VYHRADNE z realne naucenych receptu postavy!
local function GetLiveLearnedRecommendations(liveRecipes)
    local recs = {}
    if type(liveRecipes) ~= "table" or #liveRecipes == 0 then
        return recs
    end

    local evaluated = {}
    for idx, r in ipairs(liveRecipes) do
        local dm = NS.GetRecipeDifficultyMeta(r.skillType)
        local ev = NS.EvaluateLearnedRecipe(r)
        local canCraft = (tonumber(r.numAvailable) or 0) > 0
        -- Skore pro skill-up: nejdriv Oranzova -> Zluta -> Zelena, bonus za to ze mam suroviny hned ted!
        local skillScore = (5 - dm.order) * 100 + (canCraft and 50 or 0) + math.min(20, tonumber(r.numAvailable) or 0)
        table.insert(evaluated, {
            origIdx = idx,
            rec = r,
            dm = dm,
            ev = ev,
            canCraft = canCraft,
            skillScore = skillScore,
        })
    end

    -- 1) TOP recept na skill-up (pouze nauceny!)
    local bySkill = {}
    for _, x in ipairs(evaluated) do table.insert(bySkill, x) end
    table.sort(bySkill, function(a, b)
        if a.skillScore ~= b.skillScore then return a.skillScore > b.skillScore end
        return a.origIdx < b.origIdx
    end)

    local usedNames = {}
    local function FormatPriceNote(x)
        local availStr = x.canCraft
            and ("|cff34d399Muzes vyrobit: " .. tostring(x.rec.numAvailable) .. " ks|r")
            or "|cff8c8270Chybi suroviny (0 ks)|r"
        local ev = x.ev
        if ev and ev.profit ~= nil then
            return availStr .. " | Zisk AH: " .. NS.FormatMoney(ev.profit, true)
        elseif ev and ev.ahPrice and ev.ahPrice > 0 then
            return availStr .. " | AH: " .. NS.FormatMoney(ev.ahPrice)
        elseif ev and ev.vendorSell and ev.vendorSell > 0 then
            return availStr .. " | AH: nenaskenovano | Vendor: " .. NS.FormatMoney(ev.vendorSell)
        end
        return availStr .. " | AH: nenaskenovano"
    end

    -- Pridej az 2 nejlepsi naucene skill-up / ihned vyrobitelne recepty
    for _, x in ipairs(bySkill) do
        if #recs >= 2 then break end
        if not usedNames[x.rec.name] then
            usedNames[x.rec.name] = true
            table.insert(recs, {
                range = x.dm.short .. (x.canCraft and (" * " .. tostring(x.rec.numAvailable) .. " ks") or " * 0 ks"),
                recipe = x.rec.name,
                note = FormatPriceNote(x),
                tag = (x.rec.skillType == "optimal" or x.rec.skillType == "medium") and "skillup" or "profit",
                diffHex = x.dm.hex,
                isCurrent = (#recs == 0),
            })
        end
    end

    -- 3) Nejziskovejsi nauceny recept dle realneho PriceService (AH zisk nebo Vendor)
    local bestProfitItem = nil
    local bestVal = -999999999
    for _, x in ipairs(evaluated) do
        if not usedNames[x.rec.name] then
            local val = (x.ev and x.ev.profit) or (x.ev and x.ev.ahPrice) or (x.ev and x.ev.vendorSell) or -999999999
            if val > bestVal then
                bestVal = val
                bestProfitItem = x
            end
        end
    end

    if bestProfitItem then
        table.insert(recs, {
            range = (bestProfitItem.ev and bestProfitItem.ev.profit ~= nil) and "NEJVYSSI REALNY ZISK (AH)" or "NAUCENY RECEPT (CENY)",
            recipe = bestProfitItem.rec.name,
            note = FormatPriceNote(bestProfitItem),
            tag = "profit",
            diffHex = bestProfitItem.dm.hex,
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
    recHdr:SetText("|cffc8a253Z TVYCH NAUCENYCH RECEPTU (ZIVE)|r")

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
    -- 1) TradeSkillFrame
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

    -- 2) CraftFrame (Enchanting)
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

    -- Zive nacti VSECHNY realne naucene recepty prave otevrene profese a uloz do SavedVariables!
    local _, liveRecipes = NS.ScanAndSaveOpenProfessionRecipes()
    local liveCount = liveRecipes and #liveRecipes or 0

    profSidebar.skillTxt:SetText(
        "|cffe5c158" .. tostring(skillName) .. "|r  |cff8c8270*|r  |cff34d399" .. tostring(rank) .. "/" .. tostring(maxRank) .. "|r  |cff8c8270(" .. tostring(liveCount) .. " rec.)|r"
    )

    local recs = GetLiveLearnedRecommendations(liveRecipes)
    if #recs == 0 then
        table.insert(recs, {
            range = "ZADNE NAUCENE RECEPTY",
            recipe = "Nebyly nalezeny zadne recepty",
            note = "Zkontroluj, zda nemas v okne profese zapnuty filtr, nebo navstiv trenera.",
            tag = "skip",
            diffHex = "8c8270",
            isCurrent = false,
        })
    end

    for i = 1, 3 do
        local c = profSidebar.recCards[i]
        local r = recs[i]
        if r then
            local bg = r.isCurrent and NS.THEME.bgActiveTab or NS.THEME.bgCard
            local br = r.isCurrent and NS.THEME.borderGold or NS.THEME.borderInset
            NS.ApplyFlatBackdrop(c, bg, br)

            local tagCol = r.diffHex or ((r.tag == "profit") and "34d399" or (r.isCurrent and "ffe680" or "8c8270"))
            c.tagTxt:SetText("|cff" .. tagCol .. r.range .. "|r")
            c.nameTxt:SetText("|cffe8e2d5" .. r.recipe .. "|r")
            c.noteTxt:SetText("|cffb5aa97" .. (r.note or "") .. "|r")
            c:Show()
        else
            c:Hide()
        end
    end

    -- Najdi zivy zaznam vybraneho receptu (numAvailable + realna cena z PriceService)
    local selLive = nil
    if selName and type(liveRecipes) == "table" then
        for _, lr in ipairs(liveRecipes) do
            if lr.name == selName then
                selLive = lr
                break
            end
        end
    end

    local p = NS.GetDisplayPlayer()
    local tip = LookupSelectedRecipeTip(profData, selName, selType, p.class)
    if tip then
        local colHex = StyleTagBadge(profSidebar.selBadge, tip.tag)
        profSidebar.selBadge.txt:SetText("|cff" .. colHex .. tip.label .. "|r")
        local availBadge = ""
        if selLive then
            local dm = NS.GetRecipeDifficultyMeta(selLive.skillType)
            availBadge = " |cff" .. dm.hex .. "[" .. dm.short .. "]|r"
        end
        profSidebar.selTitle:SetText("|cffe5c158" .. tip.recipe .. "|r" .. availBadge)
        local nStr = tip.note or ""
        if selLive then
            local ev = NS.EvaluateLearnedRecipe(selLive)
            local liveLine = "Muzes vyrobit: " .. tostring(selLive.numAvailable or 0) .. " ks"
            if ev and ev.profit ~= nil then
                liveLine = liveLine .. " | Zisk AH: " .. NS.FormatMoney(ev.profit, true)
            elseif ev and ev.ahPrice and ev.ahPrice > 0 then
                liveLine = liveLine .. " | AH: " .. NS.FormatMoney(ev.ahPrice)
            elseif ev and ev.vendorSell and ev.vendorSell > 0 then
                liveLine = liveLine .. " | Vendor: " .. NS.FormatMoney(ev.vendorSell)
            else
                liveLine = liveLine .. " | AH: nenaskenovano"
            end
            nStr = liveLine .. "\n" .. nStr
        end
        profSidebar.selNote:SetText("|cffe8e2d5" .. nStr .. "|r")
    else
        NS.ApplyFlatBackdrop(profSidebar.selBadge, NS.THEME.bgCard, NS.THEME.borderInset)
        profSidebar.selBadge.txt:SetText("|cff8c8270Klikni na recept vlevo|r")
        profSidebar.selTitle:SetText("|cffe8e2d5Vyber nauceny recept|r")
        profSidebar.selNote:SetText("|cff8c8270Zobrazi se realna obtiznost, pocet ks k vyrobe a srovnani cen z PriceService.|r")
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

        if e == "TRADE_SKILL_SHOW" or e == "TRADE_SKILL_DATA_SOURCE_CHANGED" or e == "CRAFT_SHOW" then
            TryHookTradeSkillUI()
            TryHookCraftUI()
            TryHookModernProfessionsUI()
            lastProfUpdateTime = (GetTime and GetTime()) or 0
            pcall(NS.RefreshProfessionSidebar)
            if NS.RefreshMainWindow and NS.IsMainWindowShown and NS.IsMainWindowShown() then
                pcall(NS.RefreshMainWindow)
            end
        elseif e == "TRADE_SKILL_UPDATE" or e == "CRAFT_UPDATE" then
            local now = (GetTime and GetTime()) or 0
            if now - lastProfUpdateTime < 0.4 then return end
            lastProfUpdateTime = now
            pcall(NS.RefreshProfessionSidebar)
            if NS.RefreshMainWindow and NS.IsMainWindowShown and NS.IsMainWindowShown() then
                pcall(NS.RefreshMainWindow)
            end
        elseif e == "TRADE_SKILL_CLOSE" or e == "CRAFT_CLOSE" then
            pcall(NS.RefreshProfessionSidebar)
        elseif e == "SKILL_LINES_CHANGED" then
            if (TradeSkillFrame and TradeSkillFrame:IsShown()) or (CraftFrame and CraftFrame:IsShown()) or (ProfessionsFrame and ProfessionsFrame:IsShown()) then
                pcall(NS.RefreshProfessionSidebar)
            end
            if NS.RefreshMainWindow and NS.IsMainWindowShown and NS.IsMainWindowShown() then
                pcall(NS.RefreshMainWindow)
            end
        end
    end)
end
