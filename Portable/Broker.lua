local myName, me = ...
local L = me.L

local FALLBACK_ICON = 134400
local function BrokerIcon()
    return C_Spell.GetSpellTexture(344597) or C_Spell.GetSpellTexture(3561) or FALLBACK_ICON
end

me.LDB = LibStub:GetLibrary("LibDataBroker-1.1")
me.brokerFeed = me.LDB:NewDataObject(myName, {
    type = "data source",
    text = L["Portable"],
    icon = BrokerIcon(),
})

function me.brokerFeed:OnEnter()
    GameTooltip:SetOwner(self, "ANCHOR_NONE")
    GameTooltip:SetPoint("TOPLEFT", self, "BOTTOMLEFT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(L["Portable"], 0.95, 0.97, 1)
    GameTooltip:AddLine(L["Mage Travel Network"], 0.63, 0.68, 0.78)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L["Left-Click to Toggle Main Frame."], 0.75, 0.80, 0.90)
    GameTooltip:AddLine(L["Right-Click for Options."], 0.75, 0.80, 0.90)
    GameTooltip:Show()
end

function me.brokerFeed:OnLeave()
    GameTooltip:Hide()
end

function me.brokerFeed:OnClick(button)
    if button == "LeftButton" then
        if me.ui then
            if me.ui:IsVisible() then me.ui:Hide() else me.ui:Show() end
        end
    elseif button == "RightButton" then
        me:Helper_ShowConfig()
    end
    GameTooltip:Hide()
end

-- Kept as no-op compatibility functions for older callers.
function me:CreateUI_Broker() end
function me:UpdateUI_Broker() end
function me:ShowUI_Broker() end
function me:HideUI_Broker() GameTooltip:Hide() end

function me:UpdateMinimapVisibility()
    local LDI = LibStub("LibDBIcon-1.0", true)
    if not LDI then return end

    local _, class = UnitClass("player")
    if class ~= "MAGE" then
        LDI:Hide(myName)
        return
    end

    if me.db and me.db.profile and me.db.profile.PortableMiniMapButton
       and me.db.profile.PortableMiniMapButton.hide then
        LDI:Hide(myName)
    else
        LDI:Show(myName)
    end
end

function me:Minimap_Register()
    local LDI = LibStub("LibDBIcon-1.0", true)
    if not LDI or not me.brokerFeed or not me.db then return end

    me.brokerFeed.icon = BrokerIcon()
    me.db.profile.PortableMiniMapButton = me.db.profile.PortableMiniMapButton or {
        hide = false,
        minimapPos = 180,
    }

    if not LDI:IsRegistered(myName) then
        LDI:Register(myName, me.brokerFeed, me.db.profile.PortableMiniMapButton)
    end

    me:UpdateMinimapVisibility()
end
