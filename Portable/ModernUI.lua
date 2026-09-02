local myName, me = ...
local L = me.L

--[[
    Portable Modern UI (22.20)
    -------------------------
    The old destination artwork is intentionally no longer used here.
    Spell icons are read directly from WoW via C_Spell.GetSpellTexture().
    The regular Hearthstone is the only item and uses C_Item.GetItemIconByID().
]]

local ITEM_HEARTHSTONE = 6948
local HEARTHSTONE_SPELL_ID = 8690
local FALLBACK_ICON = 134400

local CARD_H = 126
local CARD_GAP = 10
local CONTENT_PAD = 24
local HEADER_H = 86
local GRID_TOP_GAP = 14
local BOTTOM_PAD = 8
local MIN_CARD_W = 138
local DEFAULT_FRAME_W = 980
local MIN_FRAME_W = 700
local MAX_FRAME_W = 1280
local SCREEN_MARGIN = 36
local ROUND_CORNER = "Interface\\AddOns\\Portable\\Media\\Texture\\rounded_corner"
local ROUND_BORDER_CORNER = "Interface\\AddOns\\Portable\\Media\\Texture\\rounded_border_corner"

local COLOR = {
    bg = { 0.035, 0.045, 0.065, 0.97 },
    panel = { 0.065, 0.078, 0.108, 0.96 },
    panelHover = { 0.09, 0.108, 0.148, 0.98 },
    border = { 0.20, 0.23, 0.31, 1.00 },
    accent = { 0.84, 0.15, 0.42, 1.00 },
    accentSoft = { 0.84, 0.15, 0.42, 0.35 },
    ready = { 0.23, 0.85, 0.55, 1.00 },
    locked = { 0.46, 0.49, 0.56, 1.00 },
    text = { 0.95, 0.97, 1.00, 1.00 },
    subtext = { 0.63, 0.68, 0.78, 1.00 },
    alliance = { 0.25, 0.55, 1.00, 1.00 },
    horde = { 0.95, 0.30, 0.28, 1.00 },
}

local ROUNDED_TEXTURE_KEYS = { "tl", "tr", "bl", "br", "top", "bottom", "left", "right", "center" }

local function DestinationCount()
    if me.GetMageDestinationCount then
        local n = tonumber(me:GetMageDestinationCount())
        if n and n >= 0 then return n end
    end

    -- Fallback: count the actual mage destinations instead of trusting an old
    -- saved/derived button count. The regular Hearthstone is not part of the grid.
    local spells = me.aSpell or {}
    local count = 0
    for _, data in ipairs(spells) do
        if data and data.tid ~= HEARTHSTONE_SPELL_ID then
            count = count + 1
        end
    end
    return count
end

local function RoundPixel(value)
    return math.floor((tonumber(value) or 0) + 0.5)
end

local function TintTextures(textures, r, g, b, a)
    if not textures then return end
    -- Rounded layers also store numeric layout metadata (_inset/_radius).
    -- Only touch the actual Texture regions so metadata can never be treated
    -- like a WoW texture object.
    for _, key in ipairs(ROUNDED_TEXTURE_KEYS) do
        local tex = textures[key]
        if tex and tex.SetVertexColor then
            tex:SetVertexColor(r, g, b, a)
        end
    end
end

local function LayoutRoundedFill(frame, layer, inset, radius)
    if not frame or not layer then return end
    inset = inset or layer._inset or 0
    radius = radius or layer._radius or 11
    layer._inset = inset
    layer._radius = radius

    local tl, tr, bl, br = layer.tl, layer.tr, layer.bl, layer.br
    if not (tl and tr and bl and br) then return end

    for _, corner in ipairs({ tl, tr, bl, br }) do
        corner:ClearAllPoints()
        corner:SetSize(radius, radius)
    end
    tl:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
    tr:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -inset, -inset)
    bl:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", inset, inset)
    br:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)

    layer.top:ClearAllPoints()
    layer.top:SetPoint("TOPLEFT", tl, "TOPRIGHT", 0, 0)
    layer.top:SetPoint("BOTTOMRIGHT", tr, "BOTTOMLEFT", 0, 0)
    layer.bottom:ClearAllPoints()
    layer.bottom:SetPoint("TOPLEFT", bl, "TOPRIGHT", 0, 0)
    -- The lower strip must extend down to the bottom edge of the BR corner.
    -- Using BR:TOPLEFT made this strip zero pixels high, which exposed the
    -- game world through the bottom of every rounded frame.
    layer.bottom:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT", 0, 0)
    layer.left:ClearAllPoints()
    layer.left:SetPoint("TOPLEFT", tl, "BOTTOMLEFT", 0, 0)
    layer.left:SetPoint("BOTTOMRIGHT", bl, "TOPRIGHT", 0, 0)
    layer.right:ClearAllPoints()
    layer.right:SetPoint("TOPLEFT", tr, "BOTTOMLEFT", 0, 0)
    layer.right:SetPoint("BOTTOMRIGHT", br, "TOPRIGHT", 0, 0)
    layer.center:ClearAllPoints()
    layer.center:SetPoint("TOPLEFT", tl, "BOTTOMRIGHT", 0, 0)
    layer.center:SetPoint("BOTTOMRIGHT", br, "TOPLEFT", 0, 0)
end

local function CreateRoundedFill(frame, key, inset, radius, subLevel)
    frame._portableRounded = frame._portableRounded or {}
    local layer = frame._portableRounded[key]
    if layer then
        LayoutRoundedFill(frame, layer, inset, radius)
        return layer
    end

    layer = { _inset = inset, _radius = radius }
    frame._portableRounded[key] = layer

    local function rect(name)
        local t = frame:CreateTexture(nil, "BACKGROUND", nil, subLevel)
        t:SetColorTexture(1, 1, 1, 1)
        layer[name] = t
        return t
    end
    local function corner(name, texcoord)
        local t = frame:CreateTexture(nil, "BACKGROUND", nil, subLevel)
        t:SetTexture(ROUND_CORNER)
        t:SetTexCoord(unpack(texcoord))
        layer[name] = t
        return t
    end

    corner("tl", {0, 1, 0, 1})
    corner("tr", {1, 0, 0, 1})
    corner("bl", {0, 1, 1, 0})
    corner("br", {1, 0, 1, 0})
    rect("top")
    rect("bottom")
    rect("left")
    rect("right")
    rect("center")

    LayoutRoundedFill(frame, layer, inset, radius)
    return layer
end

local function LayoutRoundedBorder(frame, layer, inset, radius, thickness)
    if not frame or not layer then return end
    inset = inset or layer._inset or 0
    radius = radius or layer._radius or 11
    thickness = math.max(1, thickness or layer._thickness or 1)
    layer._inset = inset
    layer._radius = radius
    layer._thickness = thickness

    local tl, tr, bl, br = layer.tl, layer.tr, layer.bl, layer.br
    if not (tl and tr and bl and br) then return end

    for _, corner in ipairs({ tl, tr, bl, br }) do
        corner:ClearAllPoints()
        corner:SetSize(radius, radius)
    end
    tl:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
    tr:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -inset, -inset)
    bl:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", inset, inset)
    br:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)

    -- Give every straight border strip an explicit rectangular area.
    -- Anchoring both points to the same TOP/BOTTOM edge and then applying
    -- SetHeight/SetWidth can collapse the lower strip on some UI scales.
    -- That was why the Alliance badge and reorder rows had rounded corners
    -- but no horizontal line between the lower corners.
    layer.top:ClearAllPoints()
    layer.top:SetPoint("TOPLEFT", frame, "TOPLEFT", inset + radius, -inset)
    layer.top:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -(inset + radius), -(inset + thickness))

    layer.bottom:ClearAllPoints()
    -- A one-UI-unit strip can be rounded down to zero physical pixels when it
    -- sits exactly on the lower edge (depending on UI scale).  That is why the
    -- top/side borders were visible while the straight lower edge disappeared.
    -- Anchor only the horizontal axis and give the lower strip a guaranteed
    -- two-UI-unit height so it can never collapse after pixel snapping.
    layer.bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", inset + radius, inset)
    layer.bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(inset + radius), inset)
    layer.bottom:SetHeight(math.max(2, thickness))

    layer.left:ClearAllPoints()
    layer.left:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -(inset + radius))
    layer.left:SetPoint("BOTTOMRIGHT", frame, "BOTTOMLEFT", inset + thickness, inset + radius)

    layer.right:ClearAllPoints()
    layer.right:SetPoint("TOPLEFT", frame, "TOPRIGHT", -(inset + thickness), -(inset + radius))
    layer.right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset + radius)
end

local function CreateRoundedBorder(frame, key, inset, radius, thickness, subLevel)
    frame._portableRounded = frame._portableRounded or {}
    local layer = frame._portableRounded[key]
    if layer then
        LayoutRoundedBorder(frame, layer, inset, radius, thickness)
        return layer
    end

    layer = { _inset = inset, _radius = radius, _thickness = thickness }
    frame._portableRounded[key] = layer

    local function strip(name)
        local t = frame:CreateTexture(nil, "BORDER", nil, subLevel)
        t:SetColorTexture(1, 1, 1, 1)
        layer[name] = t
        return t
    end
    local function corner(name, texcoord)
        local t = frame:CreateTexture(nil, "BORDER", nil, subLevel)
        t:SetTexture(ROUND_BORDER_CORNER)
        t:SetTexCoord(unpack(texcoord))
        layer[name] = t
        return t
    end

    corner("tl", {0, 1, 0, 1})
    corner("tr", {1, 0, 0, 1})
    corner("bl", {0, 1, 1, 0})
    corner("br", {1, 0, 1, 0})
    strip("top")
    strip("bottom")
    strip("left")
    strip("right")

    LayoutRoundedBorder(frame, layer, inset, radius, thickness)
    return layer
end

local function SetPanelBackground(frame, r, g, b, a)
    if frame and frame._portableRounded and frame._portableRounded.inner then
        TintTextures(frame._portableRounded.inner, r, g, b, a)
    end
end

local function SetPanelBorder(frame, r, g, b, a)
    if frame and frame._portableRounded and frame._portableRounded.outer then
        TintTextures(frame._portableRounded.outer, r, g, b, a)
    end
end

local function SetBackdrop(frame, bg, border, borderSize, radius)
    borderSize = math.max(1, borderSize or 1)
    radius = radius or 11
    if frame.SetBackdrop then frame:SetBackdrop(nil) end

    -- Background and border are independent layers. This avoids the old
    -- two-filled-rounded-rect technique that could visually eat the top edge.
    local inner = CreateRoundedFill(frame, "inner", borderSize, math.max(2, radius - borderSize), -7)
    local outer = CreateRoundedBorder(frame, "outer", 0, radius, borderSize, 1)
    TintTextures(inner, unpack(bg or COLOR.panel))
    TintTextures(outer, unpack(border or COLOR.border))
end

local function SetCardHover(card, hovering)
    if not card then return end
    if hovering then
        SetPanelBackground(card, unpack(COLOR.panelHover))
        SetPanelBorder(card, unpack(COLOR.accent))
    else
        SetPanelBackground(card, unpack(COLOR.panel))
        if card.isAvailable then
            SetPanelBorder(card, 0.18, 0.40, 0.42, 1)
        else
            SetPanelBorder(card, unpack(COLOR.border))
        end
    end
end

local function GetSpellIcon(spellID)
    if not spellID then return nil end
    local iconID = C_Spell.GetSpellTexture(spellID)
    if iconID then return iconID end
    local info = C_Spell.GetSpellInfo(spellID)
    return info and info.iconID or nil
end

function me:GetTravelIcon(portalID, teleportID, isHearthstone)
    if isHearthstone then
        return C_Item.GetItemIconByID(ITEM_HEARTHSTONE) or FALLBACK_ICON
    end
    return GetSpellIcon(teleportID) or GetSpellIcon(portalID) or FALLBACK_ICON
end

local function GetFactionAccent()
    if UnitFactionGroup("player") == "Horde" then
        return COLOR.horde
    end
    return COLOR.alliance
end

local function GetSpellName(spellID)
    if not spellID then return nil end
    local info = C_Spell.GetSpellInfo(spellID)
    return info and info.name or nil
end

local function GetNativeUIFont()
    -- Use Blizzard's active UI font instead of forcing Arial Narrow. This keeps
    -- Portable visually consistent with the current WoW client and also lets
    -- WoW select an appropriate glyph font for every supported locale.
    if GameFontNormal and GameFontNormal.GetFont then
        local path = GameFontNormal:GetFont()
        if path and path ~= "" then return path end
    end
    return "Fonts\\FRIZQT__.TTF"
end

local NATIVE_UI_FONT = GetNativeUIFont()

local function ApplyFont(fontString, size, flags)
    if not fontString then return end
    -- Integer font sizes + no outline/shadow avoid the soft/condensed appearance
    -- seen with the previous ARIALN based theme.
    local cleanFlags = (flags == "MONOCHROME") and "MONOCHROME" or ""
    fontString:SetFont(NATIVE_UI_FONT, RoundPixel(size or 12), cleanFlags)
    if fontString.SetShadowColor then
        fontString:SetShadowColor(0, 0, 0, 0)
        fontString:SetShadowOffset(0, 0)
    end
end

local function CreateTextButton(parent, name, text, width)
    local btn = CreateFrame("Button", name, parent, "BackdropTemplate")
    btn:SetSize(width or 82, 30)
    SetBackdrop(btn, { 0.065, 0.078, 0.11, 1 }, COLOR.border, 1, 9)
    btn.text = btn:CreateFontString(nil, "OVERLAY")
    btn.text:SetPoint("CENTER")
    ApplyFont(btn.text, 11, "")
    btn.text:SetTextColor(unpack(COLOR.subtext))
    btn.text:SetText(text)
    btn:SetScript("OnEnter", function(self)
        SetPanelBackground(self, 0.10, 0.12, 0.17, 1)
        SetPanelBorder(self, unpack(COLOR.accent))
        self.text:SetTextColor(unpack(COLOR.text))
    end)
    btn:SetScript("OnLeave", function(self)
        SetPanelBackground(self, 0.065, 0.078, 0.11, 1)
        SetPanelBorder(self, unpack(COLOR.border))
        self.text:SetTextColor(unpack(COLOR.subtext))
    end)
    return btn
end

-- Expose a small visual toolkit for the reorder window. Reorder.lua is loaded
-- before this file, but its UI is only created after all addon files are loaded.
me.ModernUI = {
    SetBackdrop = SetBackdrop,
    SetPanelBackground = SetPanelBackground,
    SetPanelBorder = SetPanelBorder,
    ApplyFont = ApplyFont,
    CreateTextButton = CreateTextButton,
    Colors = COLOR,
    GetSpellIcon = GetSpellIcon,
}

-- ============================================================================
-- Main window
-- ============================================================================

function me:CreateUI()
    me:CreateUI_Frame()
    me:CreateUI_Container()
    me:CreateUI_Buttons()
    me:CreateUI_Hearthstone()
end

function me:CreateUI_Frame()
    me.ui = CreateFrame("Frame", "PortableUIFrame", UIParent, "BackdropTemplate")
    me.ui:Hide()
    me.ui:SetFrameStrata("DIALOG")
    me.ui:SetClampedToScreen(true)
    me.ui:SetMovable(true)
    me.ui:EnableMouse(true)
    me.ui:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    SetBackdrop(me.ui, COLOR.bg, { 0.16, 0.18, 0.25, 1 }, 1)

    -- No fake full-frame shadow. Earlier versions used a solid rounded frame
    -- extending below Portable; that looked like extra empty bottom padding.

    -- Accent line
    me.ui.accent = me.ui:CreateTexture(nil, "ARTWORK")
    me.ui.accent:SetColorTexture(unpack(COLOR.accent))
    me.ui.accent:SetPoint("TOPLEFT", me.ui, "TOPLEFT", 0, 0)
    me.ui.accent:SetPoint("TOPRIGHT", me.ui, "TOPRIGHT", 0, 0)
    me.ui.accent:SetHeight(2)

    -- Header controls live on their own frame level, fully separated from the
    -- destination cards below.
    me.ui.headerArea = CreateFrame("Frame", nil, me.ui)
    me.ui.headerArea:SetPoint("TOPLEFT", me.ui, "TOPLEFT", 0, 0)
    me.ui.headerArea:SetPoint("TOPRIGHT", me.ui, "TOPRIGHT", 0, 0)
    me.ui.headerArea:SetHeight(HEADER_H)
    me.ui.headerArea:SetFrameLevel(me.ui:GetFrameLevel() + 12)

    -- Header icon - also dynamically sourced from WoW spell data
    me.ui.headerIconBg = CreateFrame("Frame", nil, me.ui.headerArea, "BackdropTemplate")
    me.ui.headerIconBg:SetSize(58, 58)
    me.ui.headerIconBg:SetPoint("TOPLEFT", me.ui.headerArea, "TOPLEFT", CONTENT_PAD, -16)
    SetBackdrop(me.ui.headerIconBg, { 0.05, 0.06, 0.09, 1 }, COLOR.accent, 2, 12)

    me.ui.headerIcon = me.ui.headerIconBg:CreateTexture(nil, "ARTWORK")
    me.ui.headerIcon:SetPoint("TOPLEFT", 3, -3)
    me.ui.headerIcon:SetPoint("BOTTOMRIGHT", -3, 3)
    me.ui.headerIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    me.ui.headerIcon:SetTexture(GetSpellIcon(344597) or GetSpellIcon(3561) or FALLBACK_ICON)

    me.ui.title = me.ui.headerArea:CreateFontString(nil, "OVERLAY")
    me.ui.title:SetPoint("TOPLEFT", me.ui.headerIconBg, "TOPRIGHT", 12, -2)
    ApplyFont(me.ui.title, 24, "")
    me.ui.title:SetTextColor(unpack(COLOR.text))
    me.ui.title:SetText(L["Portable"])

    me.ui.subtitle = me.ui.headerArea:CreateFontString(nil, "OVERLAY")
    me.ui.subtitle:SetPoint("TOPLEFT", me.ui.title, "BOTTOMLEFT", 0, -5)
    ApplyFont(me.ui.subtitle, 12, "")
    me.ui.subtitle:SetTextColor(unpack(COLOR.subtext))
    me.ui.subtitle:SetText(L["Mage Travel Network"])

    me.ui.modeBadge = CreateFrame("Frame", nil, me.ui.headerArea, "BackdropTemplate")
    me.ui.modeBadge:SetSize(132, 30)
    me.ui.modeBadge:SetPoint("TOPRIGHT", me.ui.headerArea, "TOPRIGHT", -CONTENT_PAD, -18)
    SetBackdrop(me.ui.modeBadge, { 0.05, 0.06, 0.09, 1 }, GetFactionAccent(), 1, 9)
    me.ui.modeBadge.text = me.ui.modeBadge:CreateFontString(nil, "OVERLAY")
    me.ui.modeBadge.text:SetPoint("CENTER")
    ApplyFont(me.ui.modeBadge.text, 11, "")
    me.ui.modeBadge.text:SetTextColor(unpack(GetFactionAccent()))

    me.ui.btnClose = CreateTextButton(me.ui.headerArea, "PortableUICloseButton", "X", 36)
    me.ui.btnClose:SetPoint("TOPRIGHT", me.ui.modeBadge, "BOTTOMRIGHT", 0, -6)
    me.ui.btnClose:SetScript("OnClick", function() me.ui:Hide() end)
    me:MakeTooltip(me.ui.btnClose, L["Close Portable."])

    me.ui.btnConfig = CreateTextButton(me.ui.headerArea, "PortableUIConfigurationButton", L["SETTINGS"], 92)
    me.ui.btnConfig:SetPoint("RIGHT", me.ui.btnClose, "LEFT", -6, 0)
    me.ui.btnConfig:SetScript("OnClick", function()
        me:Helper_ShowConfig()
        me.ui:Hide()
    end)
    me:MakeTooltip(me.ui.btnConfig, L["Open Portable Configuration."])

    me.ui.btnSort = CreateTextButton(me.ui.headerArea, "PortableUISortButton", L["SORT"], 84)
    me.ui.btnSort:SetPoint("RIGHT", me.ui.btnConfig, "LEFT", -6, 0)
    me.ui.btnSort:SetScript("OnClick", function()
        me:ShowReorderUI(strlower(UnitFactionGroup("player")))
    end)
    me:MakeTooltip(me.ui.btnSort, format(L["Manually Change the Spell Order for %s."], UnitFactionGroup("player")))

    -- No dedicated footer area. Every destination card already shows its
    -- left/right-click action, so a second mode line only created dead space
    -- below the grid. The content area now ends directly above the frame edge.
    me.ui.contentArea = CreateFrame("Frame", nil, me.ui)
    me.ui.contentArea:SetPoint("TOPLEFT", me.ui, "TOPLEFT", CONTENT_PAD, -(HEADER_H + GRID_TOP_GAP))
    me.ui.contentArea:SetPoint("BOTTOMRIGHT", me.ui, "BOTTOMRIGHT", -CONTENT_PAD, BOTTOM_PAD)
    me.ui.contentArea:SetFrameLevel(me.ui:GetFrameLevel() + 4)

    -- Native Blizzard resize grip: no text symbol or hand-drawn strokes.
    -- This uses the same unobtrusive artwork WoW uses for resizable chat UI.
    me.ui.resizeGrip = CreateFrame("Button", nil, me.ui)
    me.ui.resizeGrip:SetSize(16, 16)
    me.ui.resizeGrip:SetPoint("BOTTOMRIGHT", me.ui, "BOTTOMRIGHT", -5, 5)
    me.ui.resizeGrip:SetFrameLevel(me.ui:GetFrameLevel() + 20)
    me.ui.resizeGrip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    me.ui.resizeGrip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    me.ui.resizeGrip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    if me.ui.resizeGrip:GetNormalTexture() then
        me.ui.resizeGrip:GetNormalTexture():SetVertexColor(0.72, 0.76, 0.84, 0.72)
    end
    if me.ui.resizeGrip:GetHighlightTexture() then
        me.ui.resizeGrip:GetHighlightTexture():SetVertexColor(unpack(COLOR.accent))
    end
    if me.ui.resizeGrip:GetPushedTexture() then
        me.ui.resizeGrip:GetPushedTexture():SetVertexColor(unpack(COLOR.accent))
    end

    me.ui.resizeGrip:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
        GameTooltip:SetText(L["Drag to resize Portable"], 1, 1, 1)
        GameTooltip:Show()
    end)
    me.ui.resizeGrip:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
    me.ui.resizeGrip:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" or not me.db then return end
        self._startCursorX = GetCursorPosition() / UIParent:GetEffectiveScale()
        self._startWidth = me.ui:GetWidth()
        self._dragScale = me.ui:GetScale() or 1
        self._dragging = true
        self._lastUpdate = 0
        me.ui._resizeColumnsLock = me.ui._activeColumns
        self:SetScript("OnUpdate", function(grip, elapsed)
            if not grip._dragging then return end
            grip._lastUpdate = (grip._lastUpdate or 0) + elapsed
            if grip._lastUpdate < 0.03 then return end
            grip._lastUpdate = 0
            local cursorX = GetCursorPosition() / UIParent:GetEffectiveScale()
            local wanted = grip._startWidth + ((cursorX - grip._startCursorX) / grip._dragScale)
            me.db.profile.modernWidth = RoundPixel(wanted)
            me:UpdateUI(true)
        end)
    end)
    me.ui.resizeGrip:SetScript("OnMouseUp", function(self)
        self._dragging = false
        self:SetScript("OnUpdate", nil)
        me.ui._resizeColumnsLock = nil
        if me.db then me.db.profile.modernWidth = RoundPixel(me.ui:GetWidth()) end
        me:UpdateUI(false)
    end)

    local function stopMoving(self)
        self:StopMovingOrSizing()
    end
    me.ui:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then self:StartMoving() end
    end)
    me.ui:SetScript("OnMouseUp", stopMoving)
    me.ui:SetScript("OnHide", stopMoving)
    me.ui:SetScript("OnShow", function()
        me:UpdateUI()
        me:UpdateUI_ButtonActions()
    end)
end

function me:CreateUI_Container()
    me.ui.container = CreateFrame("Frame", "PortableUIContainer", me.ui.contentArea)
    -- Size/position are set with integer values in UpdateUI(). Keeping the
    -- container on one centered anchor avoids fractional stretch geometry.
    me.ui.container:SetPoint("TOP", me.ui.contentArea, "TOP", 0, 0)
end

function me:CreateUI_Buttons()
    local destinationCount = DestinationCount()
    for n = 1, destinationCount do
        local key = "button"..tostring(n)
        local card = CreateFrame("Frame", "PortableUIButton"..tostring(n), me.ui.container, "BackdropTemplate")
        me.ui[key] = card
        card.ID = n
        card:SetSize(MIN_CARD_W, CARD_H)
        SetBackdrop(card, COLOR.panel, COLOR.border, 1, 12)

        card.name = card:CreateFontString(nil, "OVERLAY")
        card.name:SetPoint("TOPLEFT", card, "TOPLEFT", 13, -11)
        card.name:SetPoint("TOPRIGHT", card, "TOPRIGHT", -62, -11)
        ApplyFont(card.name, 12, "")
        card.name:SetTextColor(unpack(COLOR.text))
        card.name:SetJustifyH("LEFT")
        card.name:SetJustifyV("TOP")
        card.name:SetWordWrap(false)

        card.statusBg = CreateFrame("Frame", nil, card, "BackdropTemplate")
        card.statusBg:SetSize(54, 18)
        card.statusBg:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -9)
        SetBackdrop(card.statusBg, { 0.055, 0.065, 0.09, 0.95 }, COLOR.border, 1, 7)
        card.status = card.statusBg:CreateFontString(nil, "OVERLAY")
        card.status:SetPoint("CENTER", 0, 0)
        ApplyFont(card.status, 10, "")
        card.status:SetTextColor(unpack(COLOR.locked))
        card.status:SetText(L["LOCKED"])

        -- Two action tiles. Their textures come straight from C_Spell.GetSpellTexture().
        card.iconBg = CreateFrame("Frame", nil, card, "BackdropTemplate")
        card.iconBg:SetSize(54, 54)
        card.iconBg:SetPoint("TOPLEFT", card, "TOPLEFT", 13, -39)
        SetBackdrop(card.iconBg, { 0.025, 0.03, 0.045, 1 }, { 0.16, 0.18, 0.24, 1 }, 2, 10)
        card.icon = card.iconBg:CreateTexture(nil, "ARTWORK")
        card.icon:SetPoint("TOPLEFT", 4, -4)
        card.icon:SetPoint("BOTTOMRIGHT", -4, 4)
        card.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        card.icon2Bg = CreateFrame("Frame", nil, card, "BackdropTemplate")
        card.icon2Bg:SetSize(54, 54)
        card.icon2Bg:SetPoint("TOPRIGHT", card, "TOPRIGHT", -13, -39)
        SetBackdrop(card.icon2Bg, { 0.025, 0.03, 0.045, 1 }, { 0.16, 0.18, 0.24, 1 }, 2, 10)
        card.icon2 = card.icon2Bg:CreateTexture(nil, "ARTWORK")
        card.icon2:SetPoint("TOPLEFT", 4, -4)
        card.icon2:SetPoint("BOTTOMRIGHT", -4, 4)
        card.icon2:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        local function makeMouseTag(bg, text)
            local tag = CreateFrame("Frame", nil, bg, "BackdropTemplate")
            tag:SetSize(text == "L/R" and 25 or 18, 17)
            tag:SetPoint("BOTTOMLEFT", bg, "BOTTOMLEFT", 4, 4)
            SetBackdrop(tag, { 0.02, 0.025, 0.04, 0.96 }, { 0.28, 0.31, 0.40, 1 }, 1, 6)
            tag.text = tag:CreateFontString(nil, "OVERLAY")
            tag.text:SetPoint("CENTER")
            ApplyFont(tag.text, 9, "")
            tag.text:SetTextColor(1, 1, 1)
            tag.text:SetText(text)
            return tag
        end
        card.leftTagBg = makeMouseTag(card.iconBg, "L")
        card.leftTag = card.leftTagBg.text
        card.rightTagBg = makeMouseTag(card.icon2Bg, "R")
        card.rightTag = card.rightTagBg.text

        card.action = card:CreateFontString(nil, "OVERLAY")
        card.action:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 13, 9)
        card.action:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -13, 9)
        ApplyFont(card.action, 10, "")
        card.action:SetTextColor(unpack(COLOR.subtext))
        card.action:SetJustifyH("CENTER")

        card.locked = card:CreateTexture(nil, "OVERLAY")
        card.locked:SetAllPoints(card.icon)
        card.locked:SetColorTexture(0.02, 0.025, 0.04, 0.54)
        card.locked:Hide()
        card.locked2 = card:CreateTexture(nil, "OVERLAY")
        card.locked2:SetAllPoints(card.icon2)
        card.locked2:SetColorTexture(0.02, 0.025, 0.04, 0.54)
        card.locked2:Hide()

        -- Keep the proven spell-action implementation from 22.2 untouched.
        card.sab = CreateFrame("Button", "PortableUIButton"..tostring(n).."SAB", card, "InsecureActionButtonTemplate")
        card.sab:SetAllPoints(card)
        card.sab:RegisterForClicks("LeftButtonDown", "RightButtonDown")
        card.sab:SetAttribute("pressAndHoldAction", "1")
        card.sab.ID = n
        card.sab:SetScript("OnEnter", function(self)
            SetCardHover(self:GetParent(), true)
            me:DoScript_OnEnter(self)
        end)
        card.sab:SetScript("OnLeave", function(self)
            SetCardHover(self:GetParent(), false)
            me:DoScript_OnLeave(self)
        end)
        card.sab:HookScript("OnClick", function(self, button)
            me:DoScript_OnClick(self, button)
        end)
    end
end

function me:CreateUI_Hearthstone()
    -- Keep the Hearthstone as the only item, but place it in the header instead
    -- of reserving an entire footer row below the destination grid.
    local hs = CreateFrame("Frame", "PortableHearthstoneUtility", me.ui.headerArea, "BackdropTemplate")
    me.ui.hearthstone = hs
    hs:SetSize(168, 30)
    hs:SetPoint("RIGHT", me.ui.btnSort, "LEFT", -6, 0)
    SetBackdrop(hs, COLOR.panel, COLOR.border, 1, 9)

    hs.iconBg = CreateFrame("Frame", nil, hs, "BackdropTemplate")
    hs.iconBg:SetSize(24, 24)
    hs.iconBg:SetPoint("LEFT", hs, "LEFT", 4, 0)
    SetBackdrop(hs.iconBg, { 0.025, 0.03, 0.045, 1 }, { 0.18, 0.21, 0.28, 1 }, 1, 7)
    hs.icon = hs.iconBg:CreateTexture(nil, "ARTWORK")
    hs.icon:SetPoint("TOPLEFT", 2, -2)
    hs.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    hs.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    hs.icon:SetTexture(me:GetTravelIcon(nil, nil, true))

    hs.name = hs:CreateFontString(nil, "OVERLAY")
    hs.name:SetPoint("TOPLEFT", hs.iconBg, "TOPRIGHT", 7, -2)
    hs.name:SetPoint("RIGHT", hs, "RIGHT", -6, 0)
    ApplyFont(hs.name, 10, "")
    hs.name:SetTextColor(unpack(COLOR.text))
    hs.name:SetJustifyH("LEFT")
    hs.name:SetText(L["Hearthstone"])

    hs.bind = hs:CreateFontString(nil, "OVERLAY")
    hs.bind:SetPoint("BOTTOMLEFT", hs.iconBg, "BOTTOMRIGHT", 7, 2)
    hs.bind:SetPoint("RIGHT", hs, "RIGHT", -6, 0)
    ApplyFont(hs.bind, 9, "")
    hs.bind:SetTextColor(unpack(COLOR.subtext))
    hs.bind:SetJustifyH("LEFT")

    hs.sab = CreateFrame("Button", "PortableHearthstoneUtilitySAB", hs, "InsecureActionButtonTemplate")
    hs.sab:SetAllPoints(hs)
    hs.sab:RegisterForClicks("LeftButtonDown", "RightButtonDown")
    hs.sab:SetAttribute("pressAndHoldAction", "1")
    hs.sab:SetScript("OnEnter", function(self)
        local parent = self:GetParent()
        SetPanelBackground(parent, unpack(COLOR.panelHover))
        SetPanelBorder(parent, unpack(COLOR.accent))
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(L["Hearthstone"], 1, 1, 1)
        GameTooltip:AddLine(" ")
        if parent.canUse then
            GameTooltip:AddLine(L["Left/Right Click: Hearthstone"], COLOR.ready[1], COLOR.ready[2], COLOR.ready[3])
        else
            GameTooltip:AddLine(L["Hearthstone not found in your bags."], COLOR.locked[1], COLOR.locked[2], COLOR.locked[3])
        end
        GameTooltip:Show()
    end)
    hs.sab:SetScript("OnLeave", function(self)
        local parent = self:GetParent()
        SetPanelBackground(parent, unpack(COLOR.panel))
        if parent.canUse then
            SetPanelBorder(parent, 0.18, 0.40, 0.42, 1)
        else
            SetPanelBorder(parent, unpack(COLOR.border))
        end
        GameTooltip:Hide()
    end)
    hs.sab:HookScript("OnClick", function()
        if hs.canUse and me.ui then me.ui:Hide() end
    end)
end

function me:UpdateUI(isResizing)
    if not me.ui or not me.db then return end
    local p = me.db.profile

    -- Never apply a hidden automatic scale. The profile scale is the only scale
    -- Portable uses, which keeps text sharp at the default 1.0 setting.
    local scale = tonumber(p.modernScale) or 1
    local preferredCols = math.max(4, math.min(6, tonumber(p.modernColumns) or 5))
    local safeScreenWidth = RoundPixel((UIParent:GetWidth() - SCREEN_MARGIN) / scale)
    local safeScreenHeight = RoundPixel((UIParent:GetHeight() - SCREEN_MARGIN) / scale)

    -- Column count is based on the selected layout and available SCREEN size,
    -- not on the current drag width. This prevents cards from jumping between
    -- rows while the user resizes the frame.
    local screenMaxCols = math.max(3, math.floor((safeScreenWidth - (CONTENT_PAD * 2) + CARD_GAP) / (MIN_CARD_W + CARD_GAP)))
    local cols = math.min(preferredCols, screenMaxCols)
    if isResizing and me.ui._resizeColumnsLock then
        cols = math.min(me.ui._resizeColumnsLock, screenMaxCols)
    end

    -- If a 4-column layout is too tall for the current screen, move to five
    -- columns when the screen can support it instead of shrinking the entire UI.
    local destinationCount = DestinationCount()
    local function layoutHeight(columnCount)
        local rows = math.max(1, math.ceil(destinationCount / columnCount))
        local gridHeight = (rows * CARD_H) + ((rows - 1) * CARD_GAP)
        return HEADER_H + GRID_TOP_GAP + gridHeight + BOTTOM_PAD, rows, gridHeight
    end
    local height, rows, gridHeight = layoutHeight(cols)
    while height > safeScreenHeight and cols < math.min(6, screenMaxCols) do
        cols = cols + 1
        height, rows, gridHeight = layoutHeight(cols)
    end

    local minWidthForCols = (CONTENT_PAD * 2) + (cols * MIN_CARD_W) + ((cols - 1) * CARD_GAP)
    local effectiveMinWidth = math.min(safeScreenWidth, math.max(MIN_FRAME_W, minWidthForCols))
    local wantedWidth = RoundPixel(tonumber(p.modernWidth) or DEFAULT_FRAME_W)
    local width = math.max(effectiveMinWidth, math.min(MAX_FRAME_W, safeScreenWidth, wantedWidth))

    local usable = width - (CONTENT_PAD * 2)
    local cardW = math.max(MIN_CARD_W, math.floor((usable - ((cols - 1) * CARD_GAP)) / cols))
    local gridWidth = (cols * cardW) + ((cols - 1) * CARD_GAP)

    me.ui._activeColumns = cols
    me.ui._cardWidth = cardW
    me.ui._gridWidth = gridWidth
    me.ui:SetScale(scale)
    me.ui:SetSize(RoundPixel(width), RoundPixel(height))

    me.ui.container:ClearAllPoints()
    me.ui.container:SetPoint("TOP", me.ui.contentArea, "TOP", 0, 0)
    me.ui.container:SetSize(gridWidth, gridHeight)

    me:UpdateUI_ButtonGrid()

    -- Defensive final height: derive it from the exact number of cards actually
    -- laid out. This prevents a stale MAX_BUTTONS/profile value from reserving
    -- an invisible fourth row.
    local actualRows = math.max(1, math.ceil(DestinationCount() / cols))
    local actualGridHeight = (actualRows * CARD_H) + ((actualRows - 1) * CARD_GAP)
    local actualHeight = HEADER_H + GRID_TOP_GAP + actualGridHeight + BOTTOM_PAD
    if math.abs((me.ui:GetHeight() or 0) - actualHeight) > 0.5 then
        me.ui:SetHeight(RoundPixel(actualHeight))
        me.ui.container:SetHeight(actualGridHeight)
    end

    if not isResizing then
        me:UpdateUI_TextStyle()
        me:Helper_EscapeToClose()
        me:UpdateModernModeText()
    end
end

function me:UpdateUI_FrameStyle()
    me:UpdateUI()
end

function me:UpdateUI_IconSizeFrame()
    -- Kept for compatibility with the old options/profile callback code.
end

function me:UpdateUI_FrameSize()
    -- Modern UI uses a deterministic card grid; frame size follows card/column settings.
end

function me:UpdateUI_ButtonGrid()
    if not me.ui or not me.db then return end
    local cols = me.ui._activeColumns or 5
    local cardW = RoundPixel(me.ui._cardWidth or MIN_CARD_W)
    local destinationCount = DestinationCount()
    for n = 1, destinationCount do
        local card = me.ui["button"..tostring(n)]
        card:ClearAllPoints()
        local row = math.floor((n - 1) / cols)
        local col = (n - 1) % cols
        local x = col * (cardW + CARD_GAP)
        local y = row * (CARD_H + CARD_GAP)
        card:SetPoint("TOPLEFT", me.ui.container, "TOPLEFT", x, -y)
        card:SetSize(cardW, CARD_H)
        -- Rounded textures are permanently anchored to the card edges. Re-anchoring
        -- all nine textures on every resize tick caused the visual border glitches
        -- seen in 22.4/22.5, so geometry is intentionally left untouched here.
    end
end

function me:UpdateUI_TextStyle()
    if not me.ui or not me.db then return end
    local showHints = me.db.profile.modernShowHints ~= false
    local destinationCount = DestinationCount()
    for n = 1, destinationCount do
        local card = me.ui["button"..tostring(n)]
        if card and card.action then
            if showHints then card.action:Show() else card.action:Hide() end
        end
    end
end

function me:UpdateModernModeText()
    if not me.ui then return end

    local grouped = IsInGroup()
    local faction = UnitFactionGroup("player") or ""
    local accent = GetFactionAccent()

    -- Events such as SPELLS_CHANGED/PLAYER_ENTERING_WORLD can fire while the
    -- UI is still being constructed. Keep this refresh safe during partial
    -- initialization instead of indexing a frame that does not exist yet.
    if me.ui.modeBadge then
        SetPanelBorder(me.ui.modeBadge, unpack(accent))
        if me.ui.modeBadge.text then
            me.ui.modeBadge.text:SetTextColor(unpack(accent))
            me.ui.modeBadge.text:SetText(string.upper(faction))
        end
    end

end

function me:UpdateUI_ButtonActions()
    if not me.ui or not me.db then return end

    local spells, order
    if UnitFactionGroup("player") == "Horde" then
        spells = me.hSpell
        order = me.db.profile.hordeSpellOrder
        if me.db.profile.learnOrder then me:Helper_LearnOrder("horde") end
    else
        spells = me.aSpell
        order = me.db.profile.allianceSpellOrder
        if me.db.profile.learnOrder then me:Helper_LearnOrder("alliance") end
    end

    local grouped = IsInGroup()
    local destinationCount = DestinationCount()
    me:UpdateModernModeText()

    -- Build a clean visual order that contains mage destinations only. This is
    -- deliberately independent from old SavedVariables so an older profile
    -- with the Hearthstone in the middle can never leave a hole in the grid.
    local destinationOrder = {}
    local hearthstoneDataIndex
    for _, dataIndex in ipairs(order or {}) do
        local data = spells[dataIndex]
        if data then
            if data.tid == HEARTHSTONE_SPELL_ID then
                hearthstoneDataIndex = dataIndex
            else
                destinationOrder[#destinationOrder + 1] = dataIndex
            end
        end
    end
    if not hearthstoneDataIndex then
        for dataIndex, data in ipairs(spells) do
            if data.tid == HEARTHSTONE_SPELL_ID then
                hearthstoneDataIndex = dataIndex
                break
            end
        end
    end

    local function StyleActionIcon(bg, texture, overlay, known)
        if known then
            texture:SetDesaturated(false)
            texture:SetVertexColor(1, 1, 1, 1)
            overlay:Hide()
            SetPanelBorder(bg, 0.20, 0.55, 0.62, 1)
        else
            texture:SetDesaturated(true)
            texture:SetVertexColor(0.62, 0.65, 0.72, 1)
            overlay:Show()
            SetPanelBorder(bg, 0.16, 0.18, 0.24, 1)
        end
    end

    for n = 1, destinationCount do
        local card = me.ui["button"..tostring(n)]
        local dataIndex = destinationOrder[n]
        local data = dataIndex and spells[dataIndex] or nil
        if not card then break end

        if not data then
            card:Hide()
        else
            local portalID = data.pid
            local teleportID = data.tid
            local canPortal = portalID and IsSpellKnown(portalID) or false
            local canTeleport = teleportID and IsSpellKnown(teleportID) or false
            local displayName = data.name

            card.portalID = portalID
            card.teleportID = teleportID
            card.isHearthstone = false
            card.canPortal = canPortal
            card.canTeleport = canTeleport
            card.destinationName = displayName
            card.sab.ID = dataIndex

            local available = canPortal or canTeleport
            card.isAvailable = available
            card.name:SetText(displayName)

            local leftID = grouped and portalID or teleportID
            local rightID = grouped and teleportID or portalID
            local leftKnown = grouped and canPortal or canTeleport
            local rightKnown = grouped and canTeleport or canPortal
            card.icon:SetTexture(GetSpellIcon(leftID) or FALLBACK_ICON)
            card.icon2:SetTexture(GetSpellIcon(rightID) or FALLBACK_ICON)
            card.icon2Bg:Show()
            card.rightTagBg:Show()
            card.leftTag:SetText("L")
            card.leftTagBg:SetWidth(18)

            StyleActionIcon(card.iconBg, card.icon, card.locked, leftKnown)
            StyleActionIcon(card.icon2Bg, card.icon2, card.locked2, rightKnown)

            if available then
                card.status:SetTextColor(unpack(COLOR.ready))
                card.status:SetText(L["READY"])
                SetPanelBorder(card.statusBg, 0.18, 0.48, 0.36, 1)
                SetPanelBackground(card.statusBg, 0.035, 0.12, 0.085, 0.96)
                SetPanelBorder(card, 0.18, 0.40, 0.42, 1)
            else
                card.status:SetTextColor(unpack(COLOR.locked))
                card.status:SetText(L["LOCKED"])
                SetPanelBorder(card.statusBg, 0.20, 0.22, 0.29, 1)
                SetPanelBackground(card.statusBg, 0.055, 0.065, 0.09, 0.95)
                SetPanelBorder(card, unpack(COLOR.border))
            end

            if grouped then
                card.action:SetText(L["L • Portal   R • Teleport"])
            else
                card.action:SetText(L["L • Teleport   R • Portal"])
            end

            if not InCombatLockdown() then
                card.sab:SetAttribute("type", nil)
                card.sab:SetAttribute("spell1", nil)
                card.sab:SetAttribute("spell2", nil)
                card.sab:SetAttribute("macrotext", nil)
                card.sab:SetAttribute("type", "spell")
                if leftID and leftKnown then card.sab:SetAttribute("spell1", leftID) end
                if rightID and rightKnown then card.sab:SetAttribute("spell2", rightID) end
            end

            card:Show()
        end
    end

    -- Hearthstone utility in the header. It is intentionally fixed and is not
    -- part of the destination grid or the sort order.
    local hs = me.ui.hearthstone
    if hs then
        local canUse = me:Helper_HasHearthstone()
        hs.canUse = canUse
        hs.icon:SetTexture(me:GetTravelIcon(nil, nil, true))
        hs.name:SetText(L["Hearthstone"])
        hs.bind:SetText(GetBindLocation() or "")
        if canUse then
            hs.icon:SetDesaturated(false)
            hs.icon:SetVertexColor(1, 1, 1, 1)
            SetPanelBorder(hs.iconBg, 0.20, 0.55, 0.62, 1)
            SetPanelBorder(hs, 0.18, 0.40, 0.42, 1)
        else
            hs.icon:SetDesaturated(true)
            hs.icon:SetVertexColor(0.62, 0.65, 0.72, 1)
            SetPanelBorder(hs.iconBg, 0.16, 0.18, 0.24, 1)
            SetPanelBorder(hs, unpack(COLOR.border))
        end
        if not InCombatLockdown() then
            hs.sab:SetAttribute("type", nil)
            hs.sab:SetAttribute("macrotext", nil)
            if canUse then
                hs.sab:SetAttribute("type", "macro")
                hs.sab:SetAttribute("macrotext", "/use [btn:1] item:"..ITEM_HEARTHSTONE.."; [btn:2] item:"..ITEM_HEARTHSTONE)
            end
        end
        hs:Show()
    end
end

-- Modern tooltip: shows exactly what each mouse button will do.
function me:DoScript_OnEnter(self)
    local card = self.sab and self or self:GetParent()
    if not card or not card.destinationName then return end

    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(card.destinationName, 1, 1, 1)

    if card.isHearthstone then
        GameTooltip:AddLine(" ")
        if card.canTeleport then
            GameTooltip:AddLine(L["Left/Right Click: Hearthstone"], COLOR.ready[1], COLOR.ready[2], COLOR.ready[3])
        else
            GameTooltip:AddLine(L["Hearthstone not found in your bags."], COLOR.locked[1], COLOR.locked[2], COLOR.locked[3])
        end
        GameTooltip:Show()
        return
    end

    local grouped = IsInGroup()
    local leftID = grouped and card.portalID or card.teleportID
    local rightID = grouped and card.teleportID or card.portalID
    local leftKnown = grouped and card.canPortal or card.canTeleport
    local rightKnown = grouped and card.canTeleport or card.canPortal
    local leftName = GetSpellName(leftID) or L["Unknown spell"]
    local rightName = GetSpellName(rightID) or L["Unknown spell"]

    GameTooltip:AddLine(" ")
    if leftKnown then
        GameTooltip:AddLine(string.format(L["Left-Click: %s"], leftName), 0.55, 0.82, 1)
    else
        GameTooltip:AddLine(string.format(L["Left-Click: %s"], leftName), 0.48, 0.50, 0.56)
    end
    if rightKnown then
        GameTooltip:AddLine(string.format(L["Right-Click: %s"], rightName), 0.55, 0.82, 1)
    else
        GameTooltip:AddLine(string.format(L["Right-Click: %s"], rightName), 0.48, 0.50, 0.56)
    end
    GameTooltip:Show()
end

function me:DoScript_OnLeave()
    GameTooltip:Hide()
end

-- Keep the learning-order behavior, but only count a real action click.
function me:DoScript_OnClick(self, button)
    local card = self and self:GetParent() or nil
    if not card then return end

    local canUse = false
    if card.isHearthstone then
        canUse = card.canTeleport
    else
        local grouped = IsInGroup()
        if button == "RightButton" then
            canUse = grouped and card.canTeleport or card.canPortal
        else
            canUse = grouped and card.canPortal or card.canTeleport
        end
    end
    if not canUse then return end

    if me.db and me.db.profile.learnOrder and self.ID then
        if UnitFactionGroup("player") == "Horde" then
            local c = me.db.profile.hordeCounter
            c[self.ID] = (c[self.ID] or 0) + 1
        else
            local c = me.db.profile.allianceCounter
            c[self.ID] = (c[self.ID] or 0) + 1
        end
    end
    if me.ui then me.ui:Hide() end
end

-- Refresh when group state, known spells or the Hearthstone inventory state changes.
function me.EventFrame:GROUP_ROSTER_UPDATE()
    if me.db then me:UpdateUI_ButtonActions() end
end
function me.EventFrame:SPELLS_CHANGED()
    if me.db then me:UpdateUI_ButtonActions() end
end
function me.EventFrame:BAG_UPDATE_DELAYED()
    if me.db then me:UpdateUI_ButtonActions() end
end
function me.EventFrame:PLAYER_ENTERING_WORLD()
    if me.db then me:UpdateUI_ButtonActions() end
end
function me.EventFrame:PLAYER_REGEN_ENABLED()
    if me.db then me:UpdateUI_ButtonActions() end
end
me.EventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
me.EventFrame:RegisterEvent("SPELLS_CHANGED")
me.EventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
me.EventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
me.EventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")

-- ============================================================================
-- Reorder window styling is implemented directly in Reorder.lua.
-- ============================================================================
