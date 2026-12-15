local ADDON, ns = ...
ns = ns or DaylightUIFP_NS

if type(DaylightUI) ~= "table" or type(DaylightUI.RegisterPlugin) ~= "function" or type(DaylightUI.RegisterModule) ~= "function" then
    return
end

local PLUGIN_ID = "ForeverProfiteerBadges"
local MODULE_ID = ns.MODULE_ID or "ForeverProfiteerBadges"

local pluginIcon = "Interface\\AddOns\\FPBagBadges_DaylightUI\\Media\\icon.png"
if C_AddOns and C_AddOns.IsAddOnLoaded and not C_AddOns.IsAddOnLoaded("ForeverProfiteer") then
    pluginIcon = "Interface\\Icons\\INV_Misc_Coin_02"
end

DaylightUI:RegisterPlugin(PLUGIN_ID, {
    addon = ADDON,
    needs = { 1, 7 },
    icon = pluginIcon,
    color = "8f7cff",
    short = "FP Badges",
})

local API = DaylightUI.API
local my = (type(API) == "table" and type(API.For) == "function") and API.For(PLUGIN_ID) or nil

local function syncFromDaylight(key)
    local db = ns.EnsureDB()
    if type(DaylightUI) == "table" and DaylightUI.API and type(DaylightUI.API.GetSetting) == "function" then
        if key then
            local ok, val = pcall(DaylightUI.API.GetSetting, MODULE_ID, key)
            if ok and val ~= nil then
                db[key] = val
            end
        else
            for _, k in ipairs({ "enabled", "vendorFallback", "corner", "fontSize" }) do
                local ok, val = pcall(DaylightUI.API.GetSetting, MODULE_ID, k)
                if ok and val ~= nil then
                    db[k] = val
                end
            end
        end
    end
    db.fontSize = ns.GetFontSize()
    ns.RefreshBags()
end

local function openColorPicker(cat, swatchTex, previewFs)
    local db = ns.EnsureDB()
    local cur = db.colors[cat.key] or cat.defaultColor
    local r, g, b, a = cur[1] or 1, cur[2] or 1, cur[3] or 1, cur[4] or 1

    local function applyColor(nr, ng, nb, na)
        db.colors[cat.key] = { nr, ng, nb, na }
        if swatchTex then
            swatchTex:SetColorTexture(nr, ng, nb, na)
        end
        if previewFs then
            previewFs:SetTextColor(nr, ng, nb, na)
        end
        ns.RefreshBags()
    end

    if ColorPickerFrame and ColorPickerFrame.SetupColorPickerAndShow then
        ColorPickerFrame:SetupColorPickerAndShow({
            r = r,
            g = g,
            b = b,
            opacity = 1 - a,
            hasOpacity = true,
            swatchFunc = function()
                local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                local op = ColorPickerFrame:GetColorAlpha()
                applyColor(nr, ng, nb, 1 - (op or 0))
            end,
            opacityFunc = function()
                local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                local op = ColorPickerFrame:GetColorAlpha()
                applyColor(nr, ng, nb, 1 - (op or 0))
            end,
            cancelFunc = function(prev)
                local pr = prev and prev.r or r
                local pg = prev and prev.g or g
                local pb = prev and prev.b or b
                local pa = prev and prev.opacity and (1 - prev.opacity) or a
                applyColor(pr, pg, pb, pa)
            end,
        })
    elseif ColorPickerFrame then
        ColorPickerFrame.func = function()
            local nr, ng, nb = ColorPickerFrame:GetColorRGB()
            local op = OpacitySliderFrame and OpacitySliderFrame:GetValue() or 0
            applyColor(nr, ng, nb, 1 - op)
        end
        ColorPickerFrame.hasOpacity = true
        ColorPickerFrame.opacityFunc = ColorPickerFrame.func
        ColorPickerFrame.opacity = 1 - a
        ColorPickerFrame.previousValues = { r = r, g = g, b = b, opacity = 1 - a }
        ColorPickerFrame:SetColorRGB(r, g, b)
        ColorPickerFrame:Hide()
        ColorPickerFrame:Show()
    end
end

local function makeColorRowItem(cat)
    return {
        type = "custom",
        build = function(row)
            row:SetHeight(24)

            local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            lbl:SetPoint("LEFT", row, "LEFT", 4, 0)
            lbl:SetText(cat.label)

            local preview = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            preview:SetPoint("LEFT", lbl, "RIGHT", 8, 0)
            preview:SetText("[" .. cat.defaultText .. "]")

            local swatch = CreateFrame("Button", nil, row)
            swatch:SetSize(24, 16)
            swatch:SetPoint("RIGHT", row, "RIGHT", -4, 0)

            local border = swatch:CreateTexture(nil, "BACKGROUND")
            border:SetAllPoints()
            border:SetColorTexture(0.75, 0.75, 0.80, 1)

            local tex = swatch:CreateTexture(nil, "ARTWORK")
            tex:SetPoint("TOPLEFT", 1, -1)
            tex:SetPoint("BOTTOMRIGHT", -1, 1)

            swatch:SetScript("OnClick", function()
                openColorPicker(cat, tex, preview)
            end)

            row.preview = preview
            row.swatchTex = tex
        end,
        update = function(row)
            local db = ns.EnsureDB()
            local c = db.colors[cat.key] or cat.defaultColor
            local r, g, b, a = c[1] or 1, c[2] or 1, c[3] or 1, c[4] or 1
            if row.swatchTex then
                row.swatchTex:SetColorTexture(r, g, b, a)
            end
            if row.preview then
                row.preview:SetTextColor(r, g, b, a)
            end
        end,
    }
end

local colorItems = {}
for _, cat in ipairs(ns.CATEGORIES) do
    colorItems[#colorItems + 1] = makeColorRowItem(cat)
end

local function off(get)
    return get("enabled") ~= true
end

DaylightUI:RegisterModule(MODULE_ID, {
    plugin = PLUGIN_ID,
    label = "Settings",
    defaults = ns.GetDefaults(),
    options = {
        pages = {
            {
                id = "main",
                label = "Settings",
                desc = "Display Forever Profiteer action badges (AH, DE, V, K) on DaylightUI bag slots.",
                groups = {
                    {
                        label = "General",
                        items = {
                            {
                                type = "toggle",
                                key = "enabled",
                                label = "Show bag badges",
                                desc = "Display suggested action letters on DaylightUI bag slots.",
                            },
                            {
                                type = "toggle",
                                key = "vendorFallback",
                                label = "Vendor fallback",
                                desc = "When enabled, items with low Auction House sell-through or high deposit risk fall back to Vendor (shown as a distinct V! badge) instead of recommending AH. When disabled, raw AH value is used.",
                                disabled = off,
                            },
                            {
                                type = "dropdown",
                                key = "corner",
                                label = "Badge position",
                                desc = "Choose which corner of each bag slot displays the badge.",
                                values = {
                                    top_left = "Top Left",
                                    top_right = "Top Right",
                                    bottom_left = "Bottom Left",
                                    bottom_right = "Bottom Right",
                                },
                                order = { "top_left", "top_right", "bottom_left", "bottom_right" },
                                disabled = off,
                            },
                            {
                                type = "slider",
                                key = "fontSize",
                                label = "Badge text size",
                                desc = "Adjust badge font size within a readable range (8px to 18px).",
                                min = ns.MIN_FONT_SIZE,
                                max = ns.MAX_FONT_SIZE,
                                step = 1,
                                unit = "px",
                                disabled = off,
                            },
                        },
                    },
                    {
                        label = "Category Colors",
                        items = colorItems,
                    },
                },
            },
        },
    },
    OnEnable = function()
        syncFromDaylight()
    end,
    OnSettingChanged = function(_, key)
        syncFromDaylight(key)
    end,
})

if my and type(my.On) == "function" then
    my.On("SettingChanged", function(scope, key)
        if scope == MODULE_ID or scope == nil then
            syncFromDaylight(key)
        end
    end)
end
