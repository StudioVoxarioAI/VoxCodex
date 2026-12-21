-- VoxCodex - PriceService.lua (StudioVoxario)
-- 100% realna cenova sluzba (ZADNE vymyslene / hardcoded ceny z AH!)
-- Priorita ziskavani cen:
--   1) Externi AH addony: Auctionator, aux (aux-addon), TSM (TradeSkillMaster)
--   2) Vlastni lehky cache z Aukcni sine (AUCTION_ITEM_LIST_UPDATE + C_AuctionHouse) v VoxCodexDB
--   3) Fallback: realna Vendor prodejni cena z WoW API (GetItemInfo -> sellPrice) + "AH: nenaskenovano"
-- 100% bezpecne v pcall, ciste ASCII (WoW Forever 1.60.2)

VoxCodexNS = VoxCodexNS or {}
local NS = VoxCodexNS

NS.PriceService = NS.PriceService or {}
local PS = NS.PriceService

PS.NO_AH_TEXT = "AH: nenaskenovano"
PS.NO_AH_TOOLTIP = "Otevri aukci nebo pouzij Auctionator pro realne ceny"

local listenerRegistered = false

-- =========================================================================
-- 1. FORMATOVANI CENY V HERNIM STYLU (50g 20s 10c) & STARI DAT
-- =========================================================================
function PS.FormatMoney(copper, showSign)
    if type(copper) ~= "number" then
        return "|cff8c8270--|r"
    end
    local neg = copper < 0
    local absC = math.floor(math.abs(copper) + 0.5)
    local g = math.floor(absC / 10000)
    local s = math.floor((absC % 10000) / 100)
    local c = absC % 100

    local signPrefix = ""
    if neg then
        signPrefix = "|cffef4444-|r"
    elseif showSign and absC > 0 then
        signPrefix = "|cff34d399+|r"
    end

    local parts = {}
    if g > 0 then
        table.insert(parts, "|cffffd700" .. tostring(g) .. "g|r")
    end
    if s > 0 or (g > 0 and c > 0) then
        table.insert(parts, "|cffc7c7cf" .. tostring(s) .. "s|r")
    end
    if c > 0 or (g == 0 and s == 0) then
        table.insert(parts, "|cffeda55f" .. tostring(c) .. "c|r")
    end

    return signPrefix .. NS.SafeConcat(parts, " ")
end

function PS.FormatPriceAge(timestamp)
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

-- Zpetna kompatibilita pro existujici volani v addonu
NS.FormatMoney = PS.FormatMoney
NS.FormatPriceAge = PS.FormatPriceAge

-- =========================================================================
-- 2. REALM CACHE V SAVEDVARIABLES (VoxCodexDB.ahPrices[realm][itemId])
-- =========================================================================
local function GetRealmCache()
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

function PS.SaveAHPrice(itemId, unitPriceCopper, qty)
    local id = tonumber(itemId)
    local price = tonumber(unitPriceCopper)
    if not id or id <= 0 then return end
    local tbl = GetRealmCache()
    local now = (time and time()) or 0

    if price and price > 0 then
        tbl[id] = {
            price = math.floor(price + 0.5),
            qty = tonumber(qty) or 1,
            time = now,
        }
    else
        local prev = tbl[id]
        tbl[id] = {
            price = (prev and prev.price) or nil,
            qty = 0,
            time = now,
        }
    end
end

function PS.GetAHCacheSummary()
    local tbl = GetRealmCache()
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

NS.GetAHScanSummary = PS.GetAHCacheSummary

-- =========================================================================
-- 3. REALNA VENDOR PRODEJNI CENA Z HERNIHO API (GetItemInfo -> 11. navratova hodnota)
-- =========================================================================
function PS.GetVendorSellPrice(itemId)
    local id = tonumber(itemId)
    if not id or id <= 0 then return nil end

    if C_Item and C_Item.GetItemInfo then
        local ok, _, _, _, _, _, _, _, _, _, _, sellPrice = pcall(C_Item.GetItemInfo, id)
        if ok and type(sellPrice) == "number" and sellPrice > 0 then
            return sellPrice
        end
    end
    if GetItemInfo then
        local ok, _, _, _, _, _, _, _, _, _, _, sellPrice = pcall(GetItemInfo, id)
        if ok and type(sellPrice) == "number" and sellPrice > 0 then
            return sellPrice
        end
    end
    return nil
end

-- =========================================================================
-- 4. INTEGRACE S EXTERNIMI AH ADDONY (Auctionator, aux, TSM)
-- =========================================================================
local function QueryAuctionator(itemId)
    if Auctionator and Auctionator.API and Auctionator.API.v1 and Auctionator.API.v1.GetAuctionPriceByItemID then
        local ok, price = pcall(Auctionator.API.v1.GetAuctionPriceByItemID, "VoxCodex", itemId)
        if ok and type(price) == "number" and price > 0 then
            return math.floor(price + 0.5), "auctionator", "Auctionator"
        end
    end
    return nil, nil, nil
end

local function QueryAux(itemId)
    -- aux-addon (Classic / Vanilla / Classic+)
    local itemKey = tostring(itemId) .. ":0"

    if type(aux) == "table" then
        -- Varianta A: aux.core.history.market_value(item_key)
        if type(aux.core) == "table" and type(aux.core.history) == "table" and type(aux.core.history.market_value) == "function" then
            local ok, price = pcall(aux.core.history.market_value, itemKey)
            if ok and type(price) == "number" and price > 0 then
                return math.floor(price + 0.5), "aux", "aux"
            end
        end
        -- Varianta B: aux.history.market_value(item_key)
        if type(aux.history) == "table" and type(aux.history.market_value) == "function" then
            local ok, price = pcall(aux.history.market_value, itemKey)
            if ok and type(price) == "number" and price > 0 then
                return math.floor(price + 0.5), "aux", "aux"
            end
        end
    end

    -- Varianta C: globalni SavedVariables aux_history / AuxAccount
    if type(aux_history) == "table" then
        local realm = (GetRealmName and GetRealmName()) or ""
        local faction = (UnitFactionGroup and UnitFactionGroup("player")) or ""
        local realmKey = realm .. "|" .. faction
        local bucket = aux_history[realmKey] or aux_history[realm]
        if type(bucket) == "table" then
            local raw = bucket[itemKey] or bucket[tostring(itemId)]
            if type(raw) == "number" and raw > 0 then
                return math.floor(raw + 0.5), "aux", "aux"
            elseif type(raw) == "string" then
                local _, _, valStr = string.find(raw, "^(%d+)")
                local val = tonumber(valStr)
                if val and val > 0 then
                    return math.floor(val + 0.5), "aux", "aux"
                end
            end
        end
    end

    return nil, nil, nil
end

local function QueryTSM(itemId)
    if TSM_API and TSM_API.GetCustomPriceValue then
        local itemStr = "i:" .. tostring(itemId)
        local ok, price = pcall(TSM_API.GetCustomPriceValue, "dbminbuyout", itemStr)
        if ok and type(price) == "number" and price > 0 then
            return math.floor(price + 0.5), "tsm", "TSM"
        end
        local ok2, market = pcall(TSM_API.GetCustomPriceValue, "dbmarket", itemStr)
        if ok2 and type(market) == "number" and market > 0 then
            return math.floor(market + 0.5), "tsm", "TSM"
        end
    end
    return nil, nil, nil
end

function PS.GetDetectedPriceAddons()
    local found = {}
    if Auctionator and Auctionator.API and Auctionator.API.v1 then
        table.insert(found, "Auctionator")
    end
    if type(aux) == "table" or type(aux_history) == "table" then
        table.insert(found, "aux")
    end
    if TSM_API and TSM_API.GetCustomPriceValue then
        table.insert(found, "TSM")
    end
    return found
end

-- =========================================================================
-- 5. HLAVNI API: ZISKEJ REALNOU CENU ITEMU (NIKDY SI CENU NEVYMYSLEJ!)
-- Poradi: 1) Auctionator / aux / TSM  ->  2) Vlastni AH cache  ->  3) Vendor fallback
-- =========================================================================
function PS.GetPriceInfo(itemId)
    local id = tonumber(itemId)
    if not id or id <= 0 then
        return {
            ahPrice = nil,
            ahSource = nil,
            ahSourceLabel = nil,
            ahQty = 0,
            ahTime = 0,
            vendorSellPrice = nil,
            statusText = PS.NO_AH_TEXT,
            tooltipHint = PS.NO_AH_TOOLTIP,
        }
    end

    local vendorSell = PS.GetVendorSellPrice(id)

    -- 1) Externi AH addony (Auctionator -> aux -> TSM)
    local p, src, srcLbl = QueryAuctionator(id)
    if not p then p, src, srcLbl = QueryAux(id) end
    if not p then p, src, srcLbl = QueryTSM(id) end

    if p and p > 0 then
        return {
            ahPrice = p,
            ahSource = src,
            ahSourceLabel = srcLbl,
            ahQty = 1,
            ahTime = (time and time()) or 0,
            vendorSellPrice = vendorSell,
            statusText = "AH: " .. PS.FormatMoney(p) .. " (" .. srcLbl .. ")",
            tooltipHint = "Realna cena z addonu " .. srcLbl .. ".",
        }
    end

    -- 2) Vlastni lehky cache z Aukcni sine (VoxCodexDB.ahPrices)
    local tbl = GetRealmCache()
    local rec = tbl[id]
    if rec and rec.price and rec.price > 0 then
        return {
            ahPrice = rec.price,
            ahSource = "ah",
            ahSourceLabel = "AH cache",
            ahQty = rec.qty or 0,
            ahTime = rec.time or 0,
            vendorSellPrice = vendorSell,
            statusText = "AH: " .. PS.FormatMoney(rec.price) .. " (" .. PS.FormatPriceAge(rec.time) .. ")",
            tooltipHint = "Realna nejnizsi buyout cena z AH (" .. PS.FormatPriceAge(rec.time) .. ").",
        }
    end

    -- 3) Zadne AH data -> NIKDY nevymyslej cenu! Ukaz realny Vendor + cisty stav AH
    return {
        ahPrice = nil,
        ahSource = nil,
        ahSourceLabel = nil,
        ahQty = 0,
        ahTime = 0,
        vendorSellPrice = vendorSell,
        statusText = PS.NO_AH_TEXT,
        tooltipHint = PS.NO_AH_TOOLTIP,
    }
end

-- Kompatibilni wrapper: vraci unitPriceCopper, qty, timestamp, source (pouze REALNA AH cena!)
function NS.GetLiveItemPrice(itemId)
    local info = PS.GetPriceInfo(itemId)
    return info.ahPrice, info.ahQty, info.ahTime, info.ahSource
end

-- =========================================================================
-- 6. PASIVNI LISTENER NA OTEVRENI A PROHLIZENI AUKCE (AUCTION_ITEM_LIST_UPDATE)
-- =========================================================================
function PS.CaptureClassicAuctionPage()
    if not GetNumAuctionItems or not GetAuctionItemInfo then return nil end
    local okNum, batchCount = pcall(GetNumAuctionItems, "list")
    if not okNum or not batchCount or batchCount <= 0 then return nil end

    local bestById = {}
    local qtyById = {}

    for i = 1, batchCount do
        local okI, _, _, count, _, _, _, _, _, _, buyoutPrice, _, _, _, _, _, _, itemId = pcall(GetAuctionItemInfo, "list", i)
        if okI then
            if (not itemId or itemId == 0) and GetAuctionItemLink then
                local okL, link = pcall(GetAuctionItemLink, "list", i)
                if okL and link and NS.ParseItemLink then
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
        PS.SaveAHPrice(id, price, qtyById[id] or 1)
    end
    return bestById
end

function NS.InitPriceService()
    if listenerRegistered then return end
    listenerRegistered = true

    local f = CreateFrame("Frame", "VoxCodexPriceServiceFrame")
    NS.SafeRegisterEvent(f, "AUCTION_ITEM_LIST_UPDATE")
    f:SetScript("OnEvent", function(self, evt)
        local e = evt or event
        if e == "AUCTION_ITEM_LIST_UPDATE" then
            pcall(PS.CaptureClassicAuctionPage)
        end
    end)
end
