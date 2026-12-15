local ADDON, ns = ...
DaylightUIFP_NS = ns

ns.MODULE_ID = "ForeverProfiteerBadges"
ns.MIN_FONT_SIZE = 8
ns.MAX_FONT_SIZE = 18
ns.DEFAULT_FONT_SIZE = 12

ns.CORNERS = {
    { key = "top_left",     label = "Top Left" },
    { key = "top_right",    label = "Top Right" },
    { key = "bottom_left",  label = "Bottom Left" },
    { key = "bottom_right", label = "Bottom Right" },
}

ns.CATEGORIES = {
    { key = "ah",     label = "Auction House (AH)", defaultText = "AH", defaultColor = { 0.37, 0.89, 0.54, 1 } },
    { key = "de",     label = "Disenchant (DE)",    defaultText = "DE", defaultColor = { 0.78, 0.61, 1.00, 1 } },
    { key = "vendor",          label = "Vendor (V)",                   defaultText = "V",  defaultColor = { 0.85, 0.85, 0.89, 1 } },
    { key = "vendor_fallback", label = "Vendor Fallback (V!)",         defaultText = "V!", defaultColor = { 1.00, 0.72, 0.30, 1 } },
    { key = "keep",            label = "Keep (K)",                     defaultText = "K",  defaultColor = { 0.40, 0.75, 1.00, 1 } },
}

local function copyColor(c)
    return { c[1] or 1, c[2] or 1, c[3] or 1, c[4] or 1 }
end

local function clampFontSize(val)
    local n = tonumber(val) or ns.DEFAULT_FONT_SIZE
    n = math.floor(n + 0.5)
    if n < ns.MIN_FONT_SIZE then return ns.MIN_FONT_SIZE end
    if n > ns.MAX_FONT_SIZE then return ns.MAX_FONT_SIZE end
    return n
end

function ns.GetDefaults()
    local colors = {}
    for _, cat in ipairs(ns.CATEGORIES) do
        colors[cat.key] = copyColor(cat.defaultColor)
    end
    return {
        enabled = true,
        vendorFallback = true,
        corner = "top_left",
        fontSize = ns.DEFAULT_FONT_SIZE,
        colors = colors,
    }
end

function ns.EnsureDB()
    local defs = ns.GetDefaults()
    if type(DaylightUIFP_DB) ~= "table" then
        DaylightUIFP_DB = defs
        return DaylightUIFP_DB
    end
    if DaylightUIFP_DB.enabled == nil then
        DaylightUIFP_DB.enabled = defs.enabled
    end
    if DaylightUIFP_DB.vendorFallback == nil then
        DaylightUIFP_DB.vendorFallback = defs.vendorFallback
    end
    if type(DaylightUIFP_DB.corner) ~= "string" then
        DaylightUIFP_DB.corner = defs.corner
    end
    DaylightUIFP_DB.fontSize = clampFontSize(DaylightUIFP_DB.fontSize)
    if type(DaylightUIFP_DB.colors) ~= "table" then
        DaylightUIFP_DB.colors = {}
    end
    for _, cat in ipairs(ns.CATEGORIES) do
        local c = DaylightUIFP_DB.colors[cat.key]
        if type(c) ~= "table" then
            DaylightUIFP_DB.colors[cat.key] = copyColor(cat.defaultColor)
        else
            c[1] = type(c[1]) == "number" and c[1] or cat.defaultColor[1]
            c[2] = type(c[2]) == "number" and c[2] or cat.defaultColor[2]
            c[3] = type(c[3]) == "number" and c[3] or cat.defaultColor[3]
            c[4] = type(c[4]) == "number" and c[4] or 1
        end
    end
    return DaylightUIFP_DB
end

function ns.GetSetting(key, fallback)
    local db = ns.EnsureDB()
    if type(DaylightUI) == "table" and DaylightUI.API and type(DaylightUI.API.GetSetting) == "function" then
        local ok, val = pcall(DaylightUI.API.GetSetting, ns.MODULE_ID, key)
        if ok and val ~= nil then
            return val
        end
    end
    if db[key] ~= nil then
        return db[key]
    end
    return fallback
end

function ns.SetSetting(key, val)
    local db = ns.EnsureDB()
    db[key] = val
    if type(DaylightUI) == "table" and DaylightUI.API and type(DaylightUI.API.SetSetting) == "function" then
        pcall(DaylightUI.API.SetSetting, ns.MODULE_ID, key, val)
    end
end

function ns.IsEnabled()
    return ns.GetSetting("enabled", true) ~= false
end

function ns.IsVendorFallbackEnabled()
    return ns.GetSetting("vendorFallback", true) ~= false
end

function ns.GetCorner()
    local corner = ns.GetSetting("corner", "top_left")
    for _, c in ipairs(ns.CORNERS) do
        if c.key == corner then
            return corner
        end
    end
    return "top_left"
end

function ns.GetFontSize()
    return clampFontSize(ns.GetSetting("fontSize", ns.DEFAULT_FONT_SIZE))
end

function ns.GetBadgeConfig(actionKey)
    local db = ns.EnsureDB()
    for _, cat in ipairs(ns.CATEGORIES) do
        if cat.key == actionKey then
            local c = db.colors[actionKey] or cat.defaultColor
            return cat.defaultText, c[1], c[2], c[3], c[4] or 1
        end
    end
    return nil
end

function ns.RefreshBags()
    local api = _G.Baganator and _G.Baganator.API
    if api and api.RequestItemButtonsRefresh then
        api.RequestItemButtonsRefresh()
    elseif type(DaylightUI) == "table" and DaylightUI.API and type(DaylightUI.API.RefreshBags) == "function" then
        DaylightUI.API.RefreshBags()
    end
end

local function GetSuggestedAction(details)
    if not ns.IsEnabled() then return nil end
    if not details or not details.itemLink then return nil end

    local FP = _G.ForeverProfiteer
    if not FP then return nil end

    local U, P = FP.Util, FP.Prices
    local link = details.itemLink
    if U and U.IsSecret and U.IsSecret(link) then return nil end

    local info = (U and U.ItemInfo and U.ItemInfo(link))
    if not info and details.itemID and C_Item and C_Item.GetItemInfo then
        local name, _, quality, _, _, _, _, _, _, _, sellPrice, classID, _, bindType = C_Item.GetItemInfo(link)
        if name then
            info = {
                id = details.itemID,
                name = name,
                quality = quality,
                sellPrice = sellPrice,
                classID = classID,
                bindType = bindType,
            }
        end
    end
    if not info then return nil end

    local id = info.id or details.itemID
    local bound = (info.bindType == 1) or (details.isBound == true)

    local deNet
    if FP.DETables and FP.DETables.IsCandidate and FP.DETables.IsCandidate(info) then
        local de = FP.DEValue and FP.DEValue.Get and FP.DEValue.Get(info)
        deNet = de and de.net
    end

    local vkey = (U and U.VersionKey and U.VersionKey(link)) or nil
    local vendor = (U and U.Positive and U.Positive(info.sellPrice)) or ((info.sellPrice and info.sellPrice > 0) and info.sellPrice or nil)
    local ahNet
    local ahRejected = false

    if not bound and P then
        local saleAt = FP.Analyzer and FP.Analyzer.SaleAt
        if saleAt and P.AtBlackwaterAH then
            local here = P.AtBlackwaterAH()
            local s = saleAt(id, vkey, 1, here, vendor)
            local pick = s
            if s and s.listEach and s.listEach > 0 and FP.IgnoreBW and not FP.IgnoreBW() and FP.Analyzer.BetterSale then
                local o = saleAt(id, vkey, 1, not here, vendor)
                if o and o.listEach and o.listEach > 0 and FP.Analyzer.BetterSale(s, o) then
                    pick = o
                end
            end
            if pick and pick.ah and pick.ah > 0 then
                local isSlowVendor = (pick.slowVendor == true) or (type(pick.slowWorth) == "number" and pick.slowWorth < 0)
                if isSlowVendor or (pick.ok == false) then
                    if ns.IsVendorFallbackEnabled() then
                        ahRejected = true
                    else
                        ahNet = pick.ah
                    end
                else
                    ahNet = pick.ah
                end
            end
        end
        if not ahNet and not ahRejected and P.Sell then
            local ahEach = P.Sell(id, vkey)
            if ahEach and ahEach > 0 then
                local cut = (P.AHCut and P.AHCut()) or 0.05
                ahNet = ahEach * (1 - cut)
            end
        end
    end

    local best, bestV = nil, 0
    if vendor and vendor > bestV then
        best, bestV = (ahRejected and "vendor_fallback" or "vendor"), vendor
    end
    if ahNet and ahNet > bestV then
        best, bestV = "ah", ahNet
    end

    local cantDE = bound and not (FP.DENext and FP.DENext.Knows and FP.DENext:Knows())
    if deNet and deNet > bestV and not cantDE then
        best, bestV = "de", deNet
    end

    if not best then
        if info.quality and info.quality >= 1 then
            return "keep"
        end
        return nil
    end

    return best
end

local function applyFontStringStyle(fs, btn, corner, fontSize)
    local point = (corner == "top_right" and "TOPRIGHT")
        or (corner == "bottom_left" and "BOTTOMLEFT")
        or (corner == "bottom_right" and "BOTTOMRIGHT")
        or "TOPLEFT"
    local inset = 2
    local x = point:find("LEFT") and inset or -inset
    local y = point:find("TOP") and -inset or inset
    fs:ClearAllPoints()
    fs:SetPoint(point, btn, point, x, y)
    if point:find("RIGHT") then
        fs:SetJustifyH("RIGHT")
    elseif point:find("LEFT") then
        fs:SetJustifyH("LEFT")
    else
        fs:SetJustifyH("CENTER")
    end

    local font = fs:GetFont()
    if font then
        fs:SetFont(font, clampFontSize(fontSize), "OUTLINE")
    end
end

local registered = false
local function RegisterWidget()
    if registered then return end
    local api = _G.Baganator and _G.Baganator.API
    if not api or type(api.RegisterCornerWidget) ~= "function" then
        return
    end
    registered = true

    api:RegisterCornerWidget(
        "daylightui_forever_profiteer",
        function(fs, details)
            if not ns.IsEnabled() then
                return false
            end

            local action = GetSuggestedAction(details)
            local text, r, g, b, a = ns.GetBadgeConfig(action)
            if not text then
                return false
            end

            local btn = fs:GetParent()
            if btn then
                applyFontStringStyle(fs, btn, ns.GetCorner(), ns.GetFontSize())
            end

            fs:SetText(text)
            fs:SetTextColor(r, g, b, a)
            return true
        end,
        function(btn)
            local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            applyFontStringStyle(fs, btn, ns.GetCorner(), ns.GetFontSize())
            return fs
        end,
        { corner = "top_left", priority = 5 }
    )

    local FP = _G.ForeverProfiteer
    if FP and type(FP.RegisterMessage) == "function" then
        pcall(FP.RegisterMessage, FP, "PRICES_UPDATED", ns.RefreshBags)
        pcall(FP.RegisterMessage, FP, "SCAN_COMPLETE", ns.RefreshBags)
    end

    ns.RefreshBags()
end

SLASH_DAYLIGHTUIFP1 = "/fpbags"
SLASH_DAYLIGHTUIFP2 = "/fpbadges"
SlashCmdList["DAYLIGHTUIFP"] = function(msg)
    msg = strtrim(msg or ""):lower()
    local nextState
    if msg == "on" then
        nextState = true
    elseif msg == "off" then
        nextState = false
    elseif msg == "" then
        nextState = not ns.IsEnabled()
    else
        nextState = not ns.IsEnabled()
    end

    ns.SetSetting("enabled", nextState)
    local state = nextState and "|cff5ee38aON|r" or "|cffff6b6bOFF|r"
    print("|cff8f7cffDaylightUI - Forever Profiteer:|r Bag badges " .. state)
    ns.RefreshBags()
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:RegisterEvent("PLAYER_ENTERING_WORLD")
loader:SetScript("OnEvent", function()
    ns.EnsureDB()
    RegisterWidget()
    C_Timer.After(0.5, ns.RefreshBags)
end)
