-- VoxCodex - AuctionScanner.lua (StudioVoxario)
-- Zivy skener Aukcni sine (AH) pro realny vypocet zisku profesii (Prodej - Naklady = Zisk)
-- Podporuje:
--   1) Moderni C_AuctionHouse API (AuctionHouseFrame - WoW Forever 1.60.x / 10.x-12.x engine)
--   2) Klasicke QueryAuctionItems API (AuctionFrame - Classic Era / 1.13-1.15)
--   3) Pasivni zachytavani cen pri beznem prohlizeni AH
--   4) Automaticky fallback na Auctionator / TSM, pokud je ma hrac nainstalovane
-- 100% bezpecne v pcall, 0 externich zavislosti, ciste ASCII

local NS = VoxCodexNS

local ahEventsRegistered = false
local ahBar = nil
local scanState = {
    active = false,
    queue = {},
    index = 0,
    total = 0,
    currentItem = nil,
    waitingEvent = false,
    waitElapsed = 0,
    cooldown = 0,
    scannedOk = 0,
    mode = "mine", -- "mine" | "all"
}

local scanDriver = CreateFrame("Frame", "VoxCodexAHScanDriver")

-- =========================================================================
-- 1. FORMATOVANI MENY & STARI DAT (pure ASCII)
-- =========================================================================
function NS.FormatMoney(copper, showSign)
    if type(copper) ~= "number" then
        return "|cff8c8270?g|r"
    end
    local neg = copper < 0
    local absC = math.floor(math.abs(copper) + 0.5)
    local g = math.floor(absC / 10000)
    local s = math.floor((absC % 10000) / 100)
    local c = absC % 100

    local signStr = ""
    if neg then
        signStr = "|cffef4444-"
    elseif showSign and absC > 0 then
        signStr = "|cff34d399+"
    end

    local out = ""
    if g > 0 then
        out = out .. "|cffffd700" .. tostring(g) .. "g|r "
    end
    if s > 0 or g > 0 then
        out = out .. "|cffd1d5db" .. tostring(s) .. "s|r "
    end
    if g == 0 then
        out = out .. "|cffcd7f32" .. tostring(c) .. "c|r"
    end
    out = string.gsub(out, "%s+$", "")
    if signStr ~= "" then
        return signStr .. out .. "|r"
    end
    return out
end

function NS.FormatPriceAge(timestamp)
    if type(timestamp) ~= "number" or timestamp <= 0 or not time then
        return "bez skenu"
    end
    local diff = time() - timestamp
    if diff < 0 then diff = 0 end
    if diff < 60 then
        return "prave ted"
    elseif diff < 3600 then
        return "pred " .. tostring(math.floor(diff / 60)) .. " min"
    elseif diff < 86400 then
        return "pred " .. tostring(math.floor(diff / 3600)) .. " hod"
    else
        return "pred " .. tostring(math.floor(diff / 86400)) .. " dny"
    end
end

-- =========================================================================
-- 2. ULOZISTE ZIVYCH AH CEN (VoxCodexDB.ahPrices[realmKey][itemId])
-- =========================================================================
local function GetRealmAHTable()
    NS.EnsureDB()
    if type(VoxCodexDB.ahPrices) ~= "table" then
        VoxCodexDB.ahPrices = {}
    end
    local realm = (GetRealmName and GetRealmName()) or "Forever"
    if type(VoxCodexDB.ahPrices[realm]) ~= "table" then
        VoxCodexDB.ahPrices[realm] = {}
    end
    return VoxCodexDB.ahPrices[realm]
end

local function SaveAHPrice(itemId, unitPriceCopper, qty)
    local id = tonumber(itemId)
    local price = tonumber(unitPriceCopper)
    if not id or id <= 0 then return end
    local tbl = GetRealmAHTable()
    local now = (time and time()) or 0
    if price and price > 0 then
        tbl[id] = {
            price = math.floor(price + 0.5),
            qty = tonumber(qty) or 1,
            time = now,
        }
    else
        -- Zaznamenej, ze item na AH momentalne neni (qty = 0), ale zachovej starou cenu pokud existuje
        local prev = tbl[id]
        tbl[id] = {
            price = (prev and prev.price) or nil,
            qty = 0,
            time = now,
        }
    end
end

function NS.GetAHScanSummary()
    local tbl = GetRealmAHTable()
    local count = 0
    local newest = 0
    for _, rec in pairs(tbl) do
        if type(rec) == "table" and rec.price and rec.price > 0 then
            count = count + 1
            if (rec.time or 0) > newest then
                newest = rec.time or 0
            end
        end
    end
    return count, newest
end

-- Vraci: unitPriceCopper, qty, timestamp, source ("ah" | "vendor" | "auctionator" | "tsm" | nil)
function NS.GetLiveItemPrice(itemId)
    local id = tonumber(itemId)
    if not id or id <= 0 then return nil, 0, 0, nil end

    -- 1) Pevna vendor cena (vialy, nite, koreni)
    if NS.VENDOR_REAGENT_PRICES and NS.VENDOR_REAGENT_PRICES[id] then
        return NS.VENDOR_REAGENT_PRICES[id], 999, (time and time()) or 0, "vendor"
    end

    -- 2) Vlastni zivy sken VoxCodexu z AH
    local tbl = GetRealmAHTable()
    local rec = tbl[id]
    if rec and rec.price and rec.price > 0 then
        return rec.price, rec.qty or 0, rec.time or 0, "ah"
    end

    -- 3) Automaticky fallback na Auctionator (pokud ho ma hrac nainstalovany)
    if Auctionator and Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetAuctionPriceByItemID then
        local ok, p = pcall(Auctionator.API.v1.GetAuctionPriceByItemID, "VoxCodex", id)
        if ok and type(p) == "number" and p > 0 then
            return p, 1, (time and time()) or 0, "auctionator"
        end
    end

    -- 4) Automaticky fallback na TSM (pokud ho ma hrac nainstalovany)
    if TSM_API and TSM_API.GetCustomPriceValue then
        local ok, p = pcall(TSM_API.GetCustomPriceValue, "dbminbuyout", "i:" .. tostring(id))
        if ok and type(p) == "number" and p > 0 then
            return p, 1, (time and time()) or 0, "tsm"
        end
    end

    return nil, 0, 0, nil
end

-- =========================================================================
-- 3. ZIVY VYPOCET ZISKU RECEPTU (Prodej po 5% AH poplatku - Naklady surovin)
-- =========================================================================
function NS.EvaluateCraftProfit(entry)
    if not entry then return nil end

    local yield = tonumber(entry.yield) or 1
    local matCost = 0
    local missingMats = 0
    local matDetails = {}
    local oldestTs = nil

    for _, r in ipairs(entry.reagents or {}) do
        local unitP, _, ts, src = NS.GetLiveItemPrice(r.id)
        if unitP and unitP > 0 then
            local sub = unitP * (r.qty or 1)
            matCost = matCost + sub
            table.insert(matDetails, tostring(r.qty) .. "x " .. r.name .. " (" .. NS.FormatMoney(sub) .. ")")
            if src ~= "vendor" and ts and ts > 0 then
                if not oldestTs or ts < oldestTs then oldestTs = ts end
            end
        else
            missingMats = missingMats + 1
            table.insert(matDetails, tostring(r.qty) .. "x " .. r.name .. " (bez ceny)")
        end
    end

    local sellUnit, sellQty, sellTs, sellSrc = nil, 0, 0, nil
    if entry.itemId then
        sellUnit, sellQty, sellTs, sellSrc = NS.GetLiveItemPrice(entry.itemId)
        if sellTs and sellTs > 0 and (not oldestTs or sellTs < oldestTs) then
            oldestTs = sellTs
        end
    end

    local grossSell = nil
    local netSell = nil
    local usedVendorSell = false

    if sellUnit and sellUnit > 0 then
        grossSell = sellUnit * yield
        netSell = math.floor(grossSell * 0.95 + 0.5) -- 5% poplatek AH
    elseif entry.vendorPrice and entry.vendorPrice > 0 then
        grossSell = entry.vendorPrice * yield
        netSell = grossSell
        usedVendorSell = true
    end

    local profit = nil
    if netSell and missingMats == 0 then
        profit = netSell - matCost
    end

    return {
        hasLivePrice = (netSell ~= nil) or (matCost > 0 and missingMats == 0),
        isService = (entry.itemId == nil),
        grossSell = grossSell,
        netSell = netSell,
        usedVendorSell = usedVendorSell,
        sellQty = sellQty,
        sellSrc = sellSrc,
        matCost = matCost,
        missingMats = missingMats,
        profit = profit,
        matSummary = NS.SafeConcat(matDetails, " + "),
        timestamp = oldestTs or sellTs or 0,
    }
end

-- =========================================================================
-- 4. SESTAVENI FRONTY ITEMU PRO SKEN AUKCE
-- =========================================================================
local function CollectScanItems(mode)
    local seen = {}
    local list = {}

    local function AddItem(id, name)
        local nId = tonumber(id)
        if not nId or nId <= 0 then return end
        if NS.VENDOR_REAGENT_PRICES and NS.VENDOR_REAGENT_PRICES[nId] then return end
        if seen[nId] then return end
        seen[nId] = true
        table.insert(list, { id = nId, name = name or ("Item #" .. tostring(nId)) })
    end

    local profIds = {}
    if mode == "mine" and NS.GetPlayerProfessions then
        local _, learnedOrder = NS.GetPlayerProfessions()
        for _, pid in ipairs(learnedOrder or {}) do
            table.insert(profIds, pid)
        end
    end
    if #profIds == 0 then
        for _, pid in ipairs(NS.PROFESSION_ORDER or {}) do
            table.insert(profIds, pid)
        end
    end

    for _, pid in ipairs(profIds) do
        local pd = NS.ProfessionsDB and NS.ProfessionsDB[pid]
        if pd and type(pd.profit) == "table" then
            for _, entry in ipairs(pd.profit) do
                if entry.itemId then
                    AddItem(entry.itemId, entry.name)
                end
                for _, r in ipairs(entry.reagents or {}) do
                    AddItem(r.id, r.name)
                end
            end
        end
    end

    return list
end

-- =========================================================================
-- 5. MOTOR SKENU AUKCE (Moderni C_AuctionHouse i Klasicke QueryAuctionItems)
-- =========================================================================
local function IsAuctionHouseOpen()
    if AuctionHouseFrame and AuctionHouseFrame:IsShown() then return true, "modern" end
    if AuctionFrame and AuctionFrame:IsShown() then return true, "classic" end
    return false, nil
end

local function UpdateAHBarUI()
    if not ahBar then return end
    local cnt, newest = NS.GetAHScanSummary()
    if scanState.active then
        ahBar.statusTxt:SetText(
            "|cffe5c158Skenuji AH:|r |cffe8e2d5" .. tostring(scanState.index) .. " / " .. tostring(scanState.total) .. "|r"
                .. (scanState.currentItem and (" |cff8c8270(" .. scanState.currentItem.name .. ")|r") or "")
        )
        ahBar.scanMineBtn.txt:SetText("|cffef4444Zastavit|r")
        NS.ApplyFlatBackdrop(ahBar.scanMineBtn, NS.THEME.bgDanger, NS.THEME.borderDanger)
        ahBar.scanAllBtn:SetAlpha(0.45)
    else
        local age = (cnt > 0) and (" (" .. NS.FormatPriceAge(newest) .. ")") or ""
        ahBar.statusTxt:SetText("|cff34d399Ziva AH data:|r |cffe8e2d5" .. tostring(cnt) .. " itemu|r|cff8c8270" .. age .. "|r")
        ahBar.scanMineBtn.txt:SetText("|cfffff0b3Skenovat moje profese|r")
        NS.ApplyFlatBackdrop(ahBar.scanMineBtn, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
        ahBar.scanAllBtn:SetAlpha(1.0)
    end
end

local function StopAHScan(reason)
    scanState.active = false
    scanState.waitingEvent = false
    scanState.currentItem = nil
    scanDriver:SetScript("OnUpdate", nil)
    UpdateAHBarUI()
    if reason then
        NS.Print(reason)
    end
    if NS.RefreshMainWindow then pcall(NS.RefreshMainWindow) end
    if NS.RefreshProfessionSidebar then pcall(NS.RefreshProfessionSidebar) end
end

local function SendQueryForItem(item)
    local isOpen, ahType = IsAuctionHouseOpen()
    if not isOpen then
        StopAHScan("Sken AH ukoncen (Aukce byla zavrena).")
        return false
    end

    -- A) Moderni C_AuctionHouse API (WoW Forever 1.60.x / 10.x-12.x)
    if ahType == "modern" and C_AuctionHouse then
        if C_AuctionHouse.SendSearchQuery and C_AuctionHouse.MakeItemKey then
            local okKey, key = pcall(C_AuctionHouse.MakeItemKey, item.id)
            if okKey and key then
                local okQ = pcall(C_AuctionHouse.SendSearchQuery, key, {}, false)
                if okQ then return true end
            end
        end
        if C_AuctionHouse.SendBrowseQuery then
            local okQ = pcall(C_AuctionHouse.SendBrowseQuery, {
                searchString = item.name,
                sorts = {},
                filters = {},
            })
            if okQ then return true end
        end
        return false
    end

    -- B) Classic QueryAuctionItems API
    if ahType == "classic" and QueryAuctionItems then
        if CanSendAuctionQuery then
            local okCan, canQuery = pcall(CanSendAuctionQuery)
            if okCan and not canQuery then
                return nil -- cekej chvili na server throttle
            end
        end
        local okQ = pcall(QueryAuctionItems, item.name, nil, nil, 0, nil, nil, false, true)
        if okQ then return true end
    end

    return false
end

local function StepAHScan(dt)
    if not scanState.active then
        scanDriver:SetScript("OnUpdate", nil)
        return
    end

    local isOpen = IsAuctionHouseOpen()
    if not isOpen then
        StopAHScan("Sken AH ukoncen (Aukce zavrena).")
        return
    end

    if scanState.waitingEvent then
        scanState.waitElapsed = scanState.waitElapsed + dt
        if scanState.waitElapsed >= 2.2 then
            -- Timeout na jeden item -> pokracuj dal, at se sken nikdy nezasekne
            scanState.waitingEvent = false
            scanState.cooldown = 0.15
        end
        return
    end

    if scanState.cooldown > 0 then
        scanState.cooldown = scanState.cooldown - dt
        return
    end

    scanState.index = scanState.index + 1
    if scanState.index > scanState.total then
        StopAHScan("Sken AH dokoncen! Nacteno zivych cen: |cff34d399" .. tostring(scanState.scannedOk) .. " / " .. tostring(scanState.total) .. "|r. Otevri |cffffffff/vcx prof|r -> Vydelek & AH!")
        return
    end

    local item = scanState.queue[scanState.index]
    scanState.currentItem = item
    UpdateAHBarUI()

    local sent = SendQueryForItem(item)
    if sent == true then
        scanState.waitingEvent = true
        scanState.waitElapsed = 0
    elseif sent == nil then
        -- Server jeste nepovolil dalsi dotaz, zkus ten samy item za 0.25s
        scanState.index = scanState.index - 1
        scanState.cooldown = 0.25
    else
        -- Chyba dotazu -> preskoc na dalsi
        scanState.cooldown = 0.15
    end
end

function NS.StartAHScan(mode)
    if scanState.active then
        StopAHScan("Sken AH zastaven uzivatelem.")
        return
    end

    local isOpen = IsAuctionHouseOpen()
    if not isOpen then
        NS.Print("Nejdrive otevri okno Aukcni sine (AH) u aukcionare!")
        return
    end

    local queue = CollectScanItems(mode or "mine")
    if #queue == 0 then
        NS.Print("Nebyly nalezeny zadne itemy ke skenu.")
        return
    end

    scanState.active = true
    scanState.mode = mode or "mine"
    scanState.queue = queue
    scanState.index = 0
    scanState.total = #queue
    scanState.currentItem = nil
    scanState.waitingEvent = false
    scanState.waitElapsed = 0
    scanState.cooldown = 0.05
    scanState.scannedOk = 0

    NS.Print("Spoustim zivy sken AH (" .. tostring(#queue) .. " itemu)... Nech okno Aukce chvili otevrene.")
    UpdateAHBarUI()

    scanDriver:SetScript("OnUpdate", function(self, dt)
        StepAHScan(dt or arg1 or 0.05)
    end)
end

-- =========================================================================
-- 6. ZPRACOVANI VYSLEDKU Z AH (AKTIVNI SKEN + PASIVNI ZACHYTAVANI)
-- =========================================================================
local function HandleCommodityResults(itemId)
    if not C_AuctionHouse or not C_AuctionHouse.GetNumCommoditySearchResults or not C_AuctionHouse.GetCommoditySearchResultInfo then
        return
    end
    local okNum, num = pcall(C_AuctionHouse.GetNumCommoditySearchResults, itemId)
    if not okNum or not num or num <= 0 then
        SaveAHPrice(itemId, nil, 0)
    else
        local lowest = nil
        local totalQty = 0
        for i = 1, math.min(num, 20) do
            local okR, res = pcall(C_AuctionHouse.GetCommoditySearchResultInfo, itemId, i)
            if okR and type(res) == "table" and res.unitPrice and res.unitPrice > 0 then
                if not lowest or res.unitPrice < lowest then
                    lowest = res.unitPrice
                end
                totalQty = totalQty + (res.quantity or 0)
            end
        end
        SaveAHPrice(itemId, lowest, totalQty)
        if scanState.active and scanState.currentItem and scanState.currentItem.id == itemId and lowest then
            scanState.scannedOk = scanState.scannedOk + 1
        end
    end

    if scanState.active and scanState.waitingEvent and scanState.currentItem and scanState.currentItem.id == itemId then
        scanState.waitingEvent = false
        scanState.cooldown = 0.22
    end
end

local function HandleItemResults(itemKey)
    if not C_AuctionHouse or not itemKey or not itemKey.itemID then return end
    local itemId = itemKey.itemID
    local okNum, num = pcall(C_AuctionHouse.GetNumItemSearchResults, itemKey)
    if not okNum or not num or num <= 0 then
        SaveAHPrice(itemId, nil, 0)
    else
        local lowest = nil
        for i = 1, math.min(num, 20) do
            local okR, res = pcall(C_AuctionHouse.GetItemSearchResultInfo, itemKey, i)
            if okR and type(res) == "table" and res.buyoutAmount and res.buyoutAmount > 0 then
                if not lowest or res.buyoutAmount < lowest then
                    lowest = res.buyoutAmount
                end
            end
        end
        SaveAHPrice(itemId, lowest, num)
        if scanState.active and scanState.currentItem and scanState.currentItem.id == itemId and lowest then
            scanState.scannedOk = scanState.scannedOk + 1
        end
    end

    if scanState.active and scanState.waitingEvent and scanState.currentItem and scanState.currentItem.id == itemId then
        scanState.waitingEvent = false
        scanState.cooldown = 0.22
    end
end

local function HandleBrowseResults()
    if not C_AuctionHouse or not C_AuctionHouse.GetBrowseResults then return end
    local ok, results = pcall(C_AuctionHouse.GetBrowseResults)
    if ok and type(results) == "table" then
        for _, res in ipairs(results) do
            if res and res.itemKey and res.itemKey.itemID and res.minPrice and res.minPrice > 0 then
                SaveAHPrice(res.itemKey.itemID, res.minPrice, res.totalQuantity or 1)
                if scanState.active and scanState.currentItem and scanState.currentItem.id == res.itemKey.itemID then
                    scanState.scannedOk = scanState.scannedOk + 1
                end
            end
        end
    end
    if scanState.active and scanState.waitingEvent then
        scanState.waitingEvent = false
        scanState.cooldown = 0.25
    end
end

local function HandleClassicAuctionList()
    if not GetNumAuctionItems or not GetAuctionItemInfo then return end
    local okNum, batchCount = pcall(GetNumAuctionItems, "list")
    if not okNum or not batchCount then return end

    local bestById = {}
    local qtyById = {}

    for i = 1, batchCount do
        local okI, _, _, count, _, _, _, _, _, _, buyoutPrice, _, _, _, _, _, _, itemId = pcall(GetAuctionItemInfo, "list", i)
        if okI then
            if (not itemId or itemId == 0) and GetAuctionItemLink then
                local okL, link = pcall(GetAuctionItemLink, "list", i)
                if okL and link then
                    itemId = NS.ParseItemLink(link)
                end
            end
            count = tonumber(count) or 1
            if count <= 0 then count = 1 end
            buyoutPrice = tonumber(buyoutPrice) or 0

            if itemId and itemId > 0 and buyoutPrice > 0 then
                local unitP = math.floor((buyoutPrice / count) + 0.5)
                if not bestById[itemId] or unitP < bestById[itemId] then
                    bestById[itemId] = unitP
                end
                qtyById[itemId] = (qtyById[itemId] or 0) + count
            end
        end
    end

    for id, price in pairs(bestById) do
        SaveAHPrice(id, price, qtyById[id] or 1)
    end

    if scanState.active and scanState.waitingEvent and scanState.currentItem then
        local cid = scanState.currentItem.id
        if bestById[cid] then
            scanState.scannedOk = scanState.scannedOk + 1
        else
            SaveAHPrice(cid, nil, 0)
        end
        scanState.waitingEvent = false
        scanState.cooldown = 0.35
    end
end

-- =========================================================================
-- 7. KOMPAKTNI LISTA VOXCODEX AH SCANNER PRIPNUTA NA OKNO AUKCE
-- =========================================================================
local function EnsureAHBar(hostFrame)
    if not hostFrame then return end
    if ahBar then
        ahBar:SetParent(hostFrame)
        ahBar:ClearAllPoints()
        ahBar:SetPoint("BOTTOMLEFT", hostFrame, "TOPLEFT", 4, 4)
        ahBar:SetFrameLevel((hostFrame:GetFrameLevel() or 5) + 12)
        ahBar:Show()
        UpdateAHBarUI()
        return
    end

    local bar = CreateFrame("Frame", "VoxCodexAHScannerBar", hostFrame, NS.BACKDROP_TEMPLATE)
    bar:SetWidth(540)
    bar:SetHeight(32)
    bar:SetPoint("BOTTOMLEFT", hostFrame, "TOPLEFT", 4, 4)
    bar:SetClampedToScreen(true)
    bar:SetFrameLevel((hostFrame:GetFrameLevel() or 5) + 12)
    NS.ApplyFlatBackdrop(bar, NS.THEME.bgWindow, NS.THEME.borderGold)

    local ico = bar:CreateTexture(nil, "ARTWORK")
    ico:SetWidth(20)
    ico:SetHeight(20)
    ico:SetPoint("LEFT", bar, "LEFT", 7, 0)
    ico:SetTexture(NS.LOGO_TEXTURE)
    ico:SetTexCoord(0.02, 0.98, 0.02, 0.98)

    local statusTxt = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusTxt:SetPoint("LEFT", ico, "RIGHT", 7, 0)
    statusTxt:SetWidth(240)
    statusTxt:SetJustifyH("LEFT")
    bar.statusTxt = statusTxt

    local scanAllBtn = CreateFrame("Button", "VoxCodexAHScanAllBtn", bar, NS.BACKDROP_TEMPLATE)
    scanAllBtn:SetWidth(104)
    scanAllBtn:SetHeight(22)
    scanAllBtn:SetPoint("RIGHT", bar, "RIGHT", -6, 0)
    NS.ApplyFlatBackdrop(scanAllBtn, NS.THEME.bgBtn, NS.THEME.borderCard)
    local allTxt = scanAllBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    allTxt:SetPoint("CENTER", scanAllBtn, "CENTER", 0, 0)
    allTxt:SetText("Vsechny profese")
    scanAllBtn.txt = allTxt
    scanAllBtn:SetScript("OnEnter", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgBtnHover, NS.THEME.borderGoldSoft)
    end)
    scanAllBtn:SetScript("OnLeave", function(self)
        NS.ApplyFlatBackdrop(self or this, NS.THEME.bgBtn, NS.THEME.borderCard)
    end)
    scanAllBtn:SetScript("OnClick", function()
        if not scanState.active then
            NS.StartAHScan("all")
        end
    end)
    bar.scanAllBtn = scanAllBtn

    local scanMineBtn = CreateFrame("Button", "VoxCodexAHScanMineBtn", bar, NS.BACKDROP_TEMPLATE)
    scanMineBtn:SetWidth(148)
    scanMineBtn:SetHeight(22)
    scanMineBtn:SetPoint("RIGHT", scanAllBtn, "LEFT", -6, 0)
    NS.ApplyFlatBackdrop(scanMineBtn, NS.THEME.bgGoldBtn, NS.THEME.borderGold)
    local mineTxt = scanMineBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    mineTxt:SetPoint("CENTER", scanMineBtn, "CENTER", 0, 0)
    mineTxt:SetText("|cfffff0b3Skenovat moje profese|r")
    scanMineBtn.txt = mineTxt
    scanMineBtn:SetScript("OnClick", function()
        NS.StartAHScan("mine")
    end)
    bar.scanMineBtn = scanMineBtn

    ahBar = bar
    UpdateAHBarUI()
end

function NS.InitAuctionScanner()
    if ahEventsRegistered then return end
    ahEventsRegistered = true

    local f = CreateFrame("Frame", "VoxCodexAHEventFrame")
    NS.SafeRegisterEvent(f, "AUCTION_HOUSE_SHOW")
    NS.SafeRegisterEvent(f, "AUCTION_HOUSE_CLOSED")
    NS.SafeRegisterEvent(f, "AUCTION_ITEM_LIST_UPDATE")
    NS.SafeRegisterEvent(f, "COMMODITY_SEARCH_RESULTS_UPDATED")
    NS.SafeRegisterEvent(f, "ITEM_SEARCH_RESULTS_UPDATED")
    NS.SafeRegisterEvent(f, "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")

    f:SetScript("OnEvent", function(self, evt, argA)
        local e = evt or event
        local a1 = argA or arg1

        if e == "AUCTION_HOUSE_SHOW" then
            local host = AuctionHouseFrame or AuctionFrame
            if host then
                pcall(EnsureAHBar, host)
            end
        elseif e == "AUCTION_HOUSE_CLOSED" then
            if scanState.active then
                StopAHScan("Sken AH prerusen (okno Aukce zavreno).")
            end
        elseif e == "COMMODITY_SEARCH_RESULTS_UPDATED" and a1 then
            pcall(HandleCommodityResults, a1)
            UpdateAHBarUI()
        elseif e == "ITEM_SEARCH_RESULTS_UPDATED" and a1 then
            pcall(HandleItemResults, a1)
            UpdateAHBarUI()
        elseif e == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then
            pcall(HandleBrowseResults)
            UpdateAHBarUI()
        elseif e == "AUCTION_ITEM_LIST_UPDATE" then
            pcall(HandleClassicAuctionList)
            UpdateAHBarUI()
        end
    end)
end
