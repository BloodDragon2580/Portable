local myName, me = ...
local L = me.L

local listFaction = ""
local order = {}
local spells = nil
local draggingIndex = nil
local hoverIndex = nil
local ROW_H = 42
local ROW_GAP = 5
local LIST_TOP_PAD = 10
local REORDER_HEADER_H = 78
local REORDER_CONTENT_GAP = 10
local REORDER_FOOTER_H = 40

local function SortableCount()
    if me.GetMageDestinationCount then
        return me:GetMageDestinationCount()
    end
    return me.MAX_DESTINATIONS or math.max(0, (me.MAX_BUTTONS or 19) - 1)
end

local function HearthstoneIndex()
    return me.HEARTHSTONE_INDEX or me.MAX_BUTTONS or 19
end

local function M()
    return me.ModernUI
end

local function SetRowState(row, state)
    local ui = M()
    if not ui or not row then return end
    local C = ui.Colors
    if state == "drag" then
        ui.SetPanelBackground(row, 0.075, 0.115, 0.105, 0.98)
        ui.SetPanelBorder(row, 0.23, 0.85, 0.55, 1)
    elseif state == "drop" then
        ui.SetPanelBackground(row, 0.12, 0.105, 0.055, 0.98)
        ui.SetPanelBorder(row, 0.98, 0.74, 0.18, 1)
    elseif state == "hover" then
        ui.SetPanelBackground(row, unpack(C.panelHover))
        ui.SetPanelBorder(row, unpack(C.accent))
    else
        ui.SetPanelBackground(row, unpack(C.panel))
        ui.SetPanelBorder(row, 0.14, 0.17, 0.23, 1)
    end
end

function me:ShowReorderUI(mode)
    if me.rui and me.rui:IsVisible() then return end

    wipe(order)
    spells = nil

    local sourceOrder
    if mode == "alliance" then
        sourceOrder = me.db.profile.allianceSpellOrder
        spells = me.aSpell
    elseif mode == "horde" then
        sourceOrder = me.db.profile.hordeSpellOrder
        spells = me.hSpell
    else
        me:print("error", L["Invalid Order List Faction Mode in ShowReorderUI"])
        return
    end

    -- Only mage destinations belong in the sorting window. The Hearthstone is
    -- a fixed footer utility and therefore intentionally excluded.
    local hsIndex = HearthstoneIndex()
    for _, dataIndex in ipairs(sourceOrder or {}) do
        if dataIndex ~= hsIndex and #order < SortableCount() then
            order[#order + 1] = dataIndex
        end
    end

    listFaction = mode
    if not me.rui then me:CreateUI_Reorder() end
    me:UpdateUI_Reorder()
    me.rui:Show()
end

function me:Apply_Reorder()
    local count = SortableCount()
    local hsIndex = HearthstoneIndex()
    if listFaction == "alliance" then
        for n = 1, count do me.db.profile.allianceSpellOrder[n] = order[n] end
        me.db.profile.allianceSpellOrder[count + 1] = hsIndex
    elseif listFaction == "horde" then
        for n = 1, count do me.db.profile.hordeSpellOrder[n] = order[n] end
        me.db.profile.hordeSpellOrder[count + 1] = hsIndex
    else
        me:print("error", L["Invalid Order List Faction Mode in Apply_Reorder"])
        return
    end
    me:UpdateOptions()
    me:UpdateUI_ButtonActions()
end

local function CreateBottomButton(parent, name, text, width)
    local ui = M()
    local btn = ui.CreateTextButton(parent, name, text, width)
    btn:SetHeight(30)
    return btn
end

function me:CreateUI_Reorder()
    local ui = M()
    if not ui then return end
    local C = ui.Colors
    local pad = 18

    -- Modal shade keeps the order window visually separate from the main travel hub.
    me.ruiShade = CreateFrame("Button", myName.."ReorderShade", UIParent)
    me.ruiShade:Hide()
    me.ruiShade:EnableMouse(true)
    me.ruiShade:SetFrameStrata("FULLSCREEN_DIALOG")
    me.ruiShade:SetFrameLevel(180)
    me.ruiShade.bg = me.ruiShade:CreateTexture(nil, "BACKGROUND")
    me.ruiShade.bg:SetAllPoints()
    me.ruiShade.bg:SetColorTexture(0, 0, 0, 0.48)

    me.rui = CreateFrame("Frame", myName.."ReorderUI", UIParent, "BackdropTemplate")
    me.rui:Hide()
    me.rui:EnableMouse(true)
    me.rui:SetMovable(true)
    me.rui:SetClampedToScreen(true)
    me.rui:SetToplevel(true)
    me.rui:SetFrameStrata("FULLSCREEN_DIALOG")
    me.rui:SetFrameLevel(200)
    me.rui:SetSize(560, 620)
    me.rui:SetPoint("CENTER")
    ui.SetBackdrop(me.rui, C.bg, { 0.28, 0.31, 0.40, 1 }, 2, 15)

    -- Do not use a solid oversized shadow frame here. It extended 10 pixels
    -- below the dialog and looked like unused space under the bottom controls.

    me.rui.accent = me.rui:CreateTexture(nil, "ARTWORK")
    me.rui.accent:SetColorTexture(unpack(C.accent))
    me.rui.accent:SetPoint("TOPLEFT", 16, -1)
    me.rui.accent:SetPoint("TOPRIGHT", -16, -1)
    me.rui.accent:SetHeight(2)

    me.rui.headerArea = CreateFrame("Frame", nil, me.rui)
    me.rui.headerArea:SetPoint("TOPLEFT", me.rui, "TOPLEFT", 0, 0)
    me.rui.headerArea:SetPoint("TOPRIGHT", me.rui, "TOPRIGHT", 0, 0)
    me.rui.headerArea:SetHeight(REORDER_HEADER_H)
    me.rui.headerArea:SetFrameLevel(me.rui:GetFrameLevel() + 12)

    me.rui.title = me.rui.headerArea:CreateFontString(nil, "OVERLAY")
    me.rui.title:SetPoint("TOPLEFT", me.rui.headerArea, "TOPLEFT", pad, -18)
    ui.ApplyFont(me.rui.title, 21, "")
    me.rui.title:SetTextColor(unpack(C.text))
    me.rui.title:SetText(L["Destination Order"])

    me.rui.info = me.rui.headerArea:CreateFontString(nil, "OVERLAY")
    me.rui.info:SetPoint("TOPLEFT", me.rui.title, "BOTTOMLEFT", 0, -7)
    me.rui.info:SetPoint("TOPRIGHT", me.rui.headerArea, "TOPRIGHT", -pad, -44)
    ui.ApplyFont(me.rui.info, 11, "")
    me.rui.info:SetTextColor(unpack(C.subtext))
    me.rui.info:SetText(L["Drag and Drop a List Item to Reorder the Spells."])

    me.rui.close = CreateBottomButton(me.rui.headerArea, myName.."ReorderClose", "X", 34)
    me.rui.close:SetPoint("TOPRIGHT", me.rui.headerArea, "TOPRIGHT", -pad, -16)
    me.rui.close:SetScript("OnClick", function() me.rui:Hide() end)

    me.rui.container = CreateFrame("Frame", myName.."ReorderUIContainer", me.rui, "BackdropTemplate")
    me.rui.container:SetPoint("TOPLEFT", me.rui, "TOPLEFT", pad, -(REORDER_HEADER_H + REORDER_CONTENT_GAP))
    me.rui.container:SetPoint("BOTTOMRIGHT", me.rui, "BOTTOMRIGHT", -pad, REORDER_FOOTER_H)
    ui.SetBackdrop(me.rui.container, { 0.045, 0.055, 0.078, 0.96 }, { 0.13, 0.15, 0.21, 1 }, 1, 11)

    me.rui.scrollFrame = CreateFrame("ScrollFrame", myName.."ReorderUIScroll", me.rui.container, "UIPanelScrollFrameTemplate")
    me.rui.scrollFrame:SetPoint("TOPLEFT", me.rui.container, "TOPLEFT", 10, -10)
    me.rui.scrollFrame:SetPoint("BOTTOMRIGHT", me.rui.container, "BOTTOMRIGHT", -28, 10)

    local sb = me.rui.scrollFrame.ScrollBar or _G[me.rui.scrollFrame:GetName().."ScrollBar"]
    if sb then
        sb:ClearAllPoints()
        sb:SetPoint("TOPRIGHT", me.rui.container, "TOPRIGHT", -8, -16)
        sb:SetPoint("BOTTOMRIGHT", me.rui.container, "BOTTOMRIGHT", -8, 16)
        sb:SetWidth(10)
        local thumb = sb:GetThumbTexture()
        for _, region in ipairs({ sb:GetRegions() }) do
            if region ~= thumb and region.SetAlpha then region:SetAlpha(0) end
        end
        local up = sb.ScrollUpButton or _G[sb:GetName().."ScrollUpButton"]
        local down = sb.ScrollDownButton or _G[sb:GetName().."ScrollDownButton"]
        if up then up:Hide() end
        if down then down:Hide() end
        if thumb then
            thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
            thumb:SetVertexColor(0.48, 0.53, 0.65, 0.85)
            thumb:SetWidth(6)
        end
    end

    me.rui.scrollChild = CreateFrame("Frame", myName.."ReorderUIScrollChild", me.rui.scrollFrame)
    me.rui.scrollChild:SetPoint("TOPLEFT")
    me.rui.scrollChild:SetPoint("TOPRIGHT")
    me.rui.scrollFrame:SetScrollChild(me.rui.scrollChild)

    me.rui.scrollFrame:EnableMouseWheel(true)
    me.rui.scrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math.max(0, (me.rui.scrollChild:GetHeight() or 0) - self:GetHeight())
        local nextScroll = math.max(0, math.min(maxScroll, (self:GetVerticalScroll() or 0) - delta * 44))
        self:SetVerticalScroll(nextScroll)
    end)

    me.rui.list = {}
    local sortableCount = SortableCount()
    for n = 1, sortableCount do
        local row = CreateFrame("Button", myName.."ReorderUIList"..n, me.rui.scrollChild, "BackdropTemplate")
        me.rui.list[n] = row
        row:SetID(n)
        row:SetHeight(ROW_H)
        row:RegisterForClicks("LeftButtonDown", "LeftButtonUp")
        ui.SetBackdrop(row, C.panel, { 0.14, 0.17, 0.23, 1 }, 1, 9)

        row.num = CreateFrame("Frame", nil, row, "BackdropTemplate")
        row.num:SetSize(28, 28)
        row.num:SetPoint("LEFT", row, "LEFT", 8, 0)
        ui.SetBackdrop(row.num, { 0.04, 0.05, 0.075, 1 }, { 0.20, 0.23, 0.31, 1 }, 1, 8)
        row.num.text = row.num:CreateFontString(nil, "OVERLAY")
        row.num.text:SetPoint("CENTER")
        ui.ApplyFont(row.num.text, 11, "")
        row.num.text:SetTextColor(unpack(C.subtext))
        row.num.text:SetText(n)

        row.iconBg = CreateFrame("Frame", nil, row, "BackdropTemplate")
        row.iconBg:SetSize(30, 30)
        row.iconBg:SetPoint("LEFT", row.num, "RIGHT", 8, 0)
        ui.SetBackdrop(row.iconBg, { 0.03, 0.04, 0.06, 1 }, { 0.18, 0.21, 0.28, 1 }, 1, 8)
        row.icon = row.iconBg:CreateTexture(nil, "ARTWORK")
        row.icon:SetPoint("TOPLEFT", 3, -3)
        row.icon:SetPoint("BOTTOMRIGHT", -3, 3)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        row.text = row:CreateFontString(nil, "OVERLAY")
        row.text:SetPoint("LEFT", row.iconBg, "RIGHT", 10, 0)
        row.text:SetPoint("RIGHT", row, "RIGHT", -14, 0)
        ui.ApplyFont(row.text, 12, "")
        row.text:SetTextColor(unpack(C.text))
        row.text:SetJustifyH("LEFT")

        row:SetScript("OnEnter", function(self)
            if draggingIndex and draggingIndex ~= self:GetID() then
                hoverIndex = self:GetID()
                SetRowState(self, "drop")
            elseif draggingIndex ~= self:GetID() then
                SetRowState(self, "hover")
            end
        end)
        row:SetScript("OnLeave", function(self)
            if draggingIndex == self:GetID() then return end
            if hoverIndex == self:GetID() then hoverIndex = nil end
            SetRowState(self, "normal")
        end)
        row:SetScript("OnMouseDown", function(self, button)
            if button ~= "LeftButton" then return end
            draggingIndex = self:GetID()
            hoverIndex = nil
            SetRowState(self, "drag")
        end)
        row:SetScript("OnMouseUp", function(self, button)
            if button ~= "LeftButton" or not draggingIndex then return end
            local over = hoverIndex
            if not over then
                for i = 1, SortableCount() do
                    if me.rui.list[i]:IsMouseOver() then over = i break end
                end
            end
            local from = draggingIndex
            draggingIndex, hoverIndex = nil, nil
            for i = 1, SortableCount() do SetRowState(me.rui.list[i], "normal") end
            if over and over ~= from then me:Do_ReorderList(from, over) end
        end)
    end

    me.rui.okay = CreateBottomButton(me.rui, myName.."ReorderOkay", L["Okay"], 92)
    me.rui.apply = CreateBottomButton(me.rui, myName.."ReorderApply", L["Apply"], 92)
    me.rui.cancel = CreateBottomButton(me.rui, myName.."ReorderCancel", L["Cancel"], 92)
    me.rui.okay:SetPoint("BOTTOMLEFT", me.rui, "BOTTOMLEFT", pad, 5)
    me.rui.apply:SetPoint("LEFT", me.rui.okay, "RIGHT", 8, 0)
    me.rui.cancel:SetPoint("BOTTOMRIGHT", me.rui, "BOTTOMRIGHT", -pad, 5)

    me.rui.okay:SetScript("OnClick", function()
        me:Apply_Reorder(); me:Apply_Reorder()
        me.db.profile.learnOrder = false
        me.rui:Hide()
    end)
    me.rui.apply:SetScript("OnClick", function()
        me:Apply_Reorder(); me:Apply_Reorder()
        me.db.profile.learnOrder = false
    end)
    me.rui.cancel:SetScript("OnClick", function() me.rui:Hide() end)

    me.rui.dragArea = CreateFrame("Frame", nil, me.rui)
    me.rui.dragArea:SetPoint("TOPLEFT", me.rui, "TOPLEFT", 8, -6)
    me.rui.dragArea:SetPoint("TOPRIGHT", me.rui, "TOPRIGHT", -52, -6)
    me.rui.dragArea:SetHeight(REORDER_HEADER_H - 12)
    me.rui.dragArea:EnableMouse(true)
    me.rui.dragArea:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then me.rui:StartMoving() end
    end)
    me.rui.dragArea:SetScript("OnMouseUp", function() me.rui:StopMovingOrSizing() end)

    me.rui:SetScript("OnShow", function(self)
        self:ClearAllPoints()
        if me.ui and me.ui:IsShown() then
            self:SetPoint("CENTER", me.ui, "CENTER", 0, 0)
            me.ruiShade:ClearAllPoints()
            me.ruiShade:SetPoint("TOPLEFT", me.ui, "TOPLEFT", -6, 6)
            me.ruiShade:SetPoint("BOTTOMRIGHT", me.ui, "BOTTOMRIGHT", 6, -6)
        else
            self:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
            me.ruiShade:ClearAllPoints()
            me.ruiShade:SetAllPoints(UIParent)
        end
        me.ruiShade:Show()
        self:Raise()
    end)
    me.rui:SetScript("OnHide", function(self)
        self:StopMovingOrSizing()
        if me.ruiShade then me.ruiShade:Hide() end
    end)
    me.rui.scrollFrame:SetScript("OnSizeChanged", function(self)
        if me.rui and me.rui.scrollChild then me.rui.scrollChild:SetWidth(self:GetWidth()) end
    end)
end

function me:UpdateUI_Reorder()
    if not me.rui or not spells then return end
    local sortableCount = SortableCount()
    for n = 1, sortableCount do
        local data = spells[order[n]]
        local row = me.rui.list[n]
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", me.rui.scrollChild, "TOPLEFT", 0, -(LIST_TOP_PAD + ((n - 1) * (ROW_H + ROW_GAP))))
        row:SetPoint("TOPRIGHT", me.rui.scrollChild, "TOPRIGHT", 0, -(LIST_TOP_PAD + ((n - 1) * (ROW_H + ROW_GAP))))
        row.num.text:SetText(n)
        row.text:SetText(data and data.name or "")
        local iconID = data and (data.tid or data.pid)
        row.icon:SetTexture((M().GetSpellIcon(iconID)) or 134400)
        SetRowState(row, "normal")
        row:Show()
    end

    me.rui.scrollChild:SetHeight(LIST_TOP_PAD + (sortableCount * (ROW_H + ROW_GAP)) - ROW_GAP + 4)
    local maxScroll = math.max(0, me.rui.scrollChild:GetHeight() - me.rui.scrollFrame:GetHeight())
    if (me.rui.scrollFrame:GetVerticalScroll() or 0) > maxScroll then
        me.rui.scrollFrame:SetVerticalScroll(maxScroll)
    end
end

function me:Do_ReorderList(fromIndex, toIndex)
    if not fromIndex or not toIndex or fromIndex == toIndex then
        me:UpdateUI_Reorder()
        return
    end

    local item = order[fromIndex]
    if toIndex > fromIndex then
        for n = fromIndex, toIndex - 1 do order[n] = order[n + 1] end
    else
        for n = fromIndex, toIndex + 1, -1 do order[n] = order[n - 1] end
    end
    order[toIndex] = item
    me:UpdateUI_Reorder()
end
