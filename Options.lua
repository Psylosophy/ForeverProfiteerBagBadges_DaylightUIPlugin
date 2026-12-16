local ADDON, ns = ...
ns = ns or DaylightUIFP_NS

if type(DaylightUI) ~= "table" or type(DaylightUI.RegisterPlugin) ~= "function" or type(DaylightUI.RegisterModule) ~= "function" then
    return
end

local PLUGIN_ID = ns.PLUGIN_ID
local MODULE_ID = ns.MODULE_ID or "ForeverProfiteerBadges"

local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
local pluginIcon = MEDIA .. "icon.png"
if C_AddOns and C_AddOns.IsAddOnLoaded and not C_AddOns.IsAddOnLoaded("ForeverProfiteer") then
    pluginIcon = "Interface\\Icons\\INV_Misc_Coin_02"
end

DaylightUI:RegisterPlugin(PLUGIN_ID, {
    addon = ADDON,
    needs = { 1, 23 },
    icon = pluginIcon,
    color = "4de8d0",
    short = "FP Bag Badges",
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
        label = cat.label,
        fits = true,
        build = function(row)
            row:SetHeight(24)

            local lbl = API.Text(row, "body")
            lbl:SetPoint("LEFT", row, "LEFT", 13, 0)
            lbl:SetText(cat.label)
            lbl:SetTextColor(unpack(API.Colors().TEXT))

            local preview = API.Text(row, "small")
            preview:SetPoint("LEFT", lbl, "RIGHT", 10, 0)
            preview:SetText("[" .. cat.defaultText .. "]")

            local swatch = CreateFrame("Button", nil, row)
            swatch:SetSize(24, 16)
            swatch:SetPoint("RIGHT", row, "RIGHT", -13, 0)

            local edge = API.CardColors().cardEdge
            local border = swatch:CreateTexture(nil, "BACKGROUND")
            border:SetAllPoints()
            border:SetColorTexture(edge.r or edge[1], edge.g or edge[2], edge.b or edge[3], 1)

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
            row.swatchTex:SetColorTexture(r, g, b, a)
            row.preview:SetTextColor(r, g, b, a)
        end,
    }
end

local colorItems = {}
for _, cat in ipairs(ns.CATEGORIES) do
    colorItems[#colorItems + 1] = makeColorRowItem(cat)
end

local TITLE_STOPS = { { 0.45, 0.55, 1 }, { 0.2, 0.95, 0.85 }, { 0.4, 1, 0.6 } }
local RAIL_STOPS = { { 0.32, 0.73, 0.93 }, { 0.49, 0.65, 0.91 }, { 0.59, 0.57, 0.88 }, { 0.67, 0.59, 0.88 } }

local function gradientText(text, stops)
    local out, n = {}, #text
    for i = 1, n do
        local t = (n > 1 and (i - 1) / (n - 1) or 0) * (#stops - 1)
        local lo = math.min(math.floor(t) + 1, #stops - 1)
        local f = t - (lo - 1)
        local c1, c2 = stops[lo], stops[lo + 1]
        out[i] = ("|cff%02x%02x%02x%s|r"):format(
            math.floor((c1[1] + (c2[1] - c1[1]) * f) * 255),
            math.floor((c1[2] + (c2[2] - c1[2]) * f) * 255),
            math.floor((c1[3] + (c2[3] - c1[3]) * f) * 255),
            text:sub(i, i))
    end
    return table.concat(out)
end

local function buildBanner(parent)
    local frame = CreateFrame("Frame", nil, parent)
    if parent.bg and parent.edge then
        frame:SetScript("OnShow", function()
            parent.bg:Hide()
            parent.edge:Hide()
        end)
        frame:SetScript("OnHide", function()
            parent.bg:Show()
            parent.edge:Show()
        end)
    end

    local glow = frame:CreateTexture(nil, "BACKGROUND")
    glow:SetTexture(MEDIA .. "AuroraGlow.tga")
    glow:SetBlendMode("ADD")
    glow:SetPoint("CENTER")

    local brand = CreateFrame("Frame", nil, frame)
    brand:SetPoint("CENTER", frame, "CENTER", 0, 0)

    local icon = brand:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(pluginIcon)
    icon:SetSize(60, 60)
    icon:SetPoint("LEFT")

    local title = API.Text(brand, "title")
    title:SetPoint("BOTTOMLEFT", icon, "RIGHT", 12, -2)

    local sub = API.Text(brand, "body")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 1, -4)

    local version = C_AddOns.GetAddOnMetadata(ADDON, "Version") or ""

    return {
        frame = frame,
        hint = "",
        Refresh = function(width, room)
            local height = math.min(104, room)
            if height < 70 then
                return 0
            end
            frame:SetSize(width, height)
            glow:SetSize(width, height)

            title:SetFont(API.Font(), 30, "")
            title:SetText(gradientText("FP BAG BADGES", TITLE_STOPS))
            sub:SetText(("v%s  \226\128\162  /fpbags  \226\128\162  Bag & Bank Slot Badges"):format(version))
            sub:SetTextColor(unpack(API.Colors().TEXT))

            brand:SetSize(72 + math.max(title:GetStringWidth(), sub:GetStringWidth()), 60)
            return height
        end,
    }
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
                sample = buildBanner,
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

local function styleHeader()
    local panel, style = DaylightUI.OptionsPanel, DaylightUI.Style
    if not (my and panel and panel.Header and panel.Current and panel.Refresh
        and style and style.SetShellColors and style.Gradient) then
        return
    end
    local prefix = MODULE_ID .. "."
    local blue, teal = { 0.3, 0.55, 1 }, { 0.2, 0.95, 0.85 }
    local painted
    my.Hook(panel, "Refresh", function()
        local header, id = panel.Header(), panel.Current()
        local plaque, rule = header and header.plaque, header and header.rule
        if not (plaque and plaque.shell and plaque.Paint and rule and rule.line and rule.diamond and rule.Paint) then
            return
        end
        if id and id:sub(1, #prefix) == prefix then
            style.SetShellColors(plaque.shell, teal, nil, { blue, teal })
            style.Gradient(rule.line, "HORIZONTAL", 0.2, 0.95, 0.85, 0.85, 0.55, 0.3, 1, 0)
            rule.diamond:SetVertexColor(0.2, 0.95, 0.85, 1)
            painted = header
        elseif painted == header then
            plaque.Paint()
            rule.Paint()
            painted = nil
        end
    end)
end

local function styleRail()
    local nav = DaylightUI.OptionsNav
    if not (my and nav and type(nav.New) == "function") then
        return
    end
    local label = "FP Bag Badges"
    my.Wrap(nav, "New", function(original, ...)
        local instance = original(...)
        if instance and type(instance.Layout) == "function" then
            local layout = instance.Layout
            function instance.Layout(...)
                layout(...)
                for _, set in ipairs({ instance.sectionButtons or {}, instance.groupButtons or {} }) do
                    for id, button in pairs(set) do
                        if type(id) == "string" and id:find(PLUGIN_ID, 1, true) and button.text then
                            button.text:SetText(gradientText(label, RAIL_STOPS))
                        end
                    end
                end
            end
        end
        return instance
    end)
end

styleHeader()
styleRail()
