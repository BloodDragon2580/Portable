local ADDON_NAME, me = ...
local L = me.L

--[[
    Portable destination visibility (24.5)
    --------------------------------------
    Keeps the dynamically discovered travel list intact while letting the user
    decide which destination cards and which individual map pins are visible.

    Important: hidden destinations are never deleted from the spell order or
    learning counters. Re-enabling a destination therefore restores it in the
    same logical order it had before.
]]

local HEARTHSTONE_SPELL_ID = me.HEARTHSTONE_SPELL_ID or 8690
local CONFIG_NAME = ADDON_NAME .. "DestinationVisibility"
local registered = false
local options

local function NormalizeFaction(faction)
    faction = faction or UnitFactionGroup("player") or "Alliance"
    return faction == "Horde" and "Horde" or "Alliance"
end

function me:GetTravelDestinationVisibilityKey(data)
    if not data then return nil end

    -- Existing destinations carry the historical Portable key, which stays
    -- stable across client locales and even survives most Blizzard Spell-ID
    -- replacements. Auto-discovered future destinations use their Teleport ID.
    if data.legacyTeleportID or data.legacyPortalID then
        return "legacy:" .. tostring(data.legacyTeleportID or 0) .. ":" .. tostring(data.legacyPortalID or 0)
    end
    if data.tid and data.tid ~= HEARTHSTONE_SPELL_ID then
        return "teleport:" .. tostring(data.tid)
    end
    if data.pid and data.pid ~= HEARTHSTONE_SPELL_ID then
        return "portal:" .. tostring(data.pid)
    end
    if data.destinationKey then
        return "destination:" .. tostring(data.destinationKey)
    end
    return data.name and ("name:" .. tostring(data.name)) or nil
end

local function EnsureProfileTables()
    if not me.db or not me.db.profile then return nil end
    local profile = me.db.profile
    profile.hiddenDestinations = type(profile.hiddenDestinations) == "table" and profile.hiddenDestinations or {}
    profile.hiddenMapPins = type(profile.hiddenMapPins) == "table" and profile.hiddenMapPins or {}
    profile.hiddenDestinations.Alliance = type(profile.hiddenDestinations.Alliance) == "table" and profile.hiddenDestinations.Alliance or {}
    profile.hiddenDestinations.Horde = type(profile.hiddenDestinations.Horde) == "table" and profile.hiddenDestinations.Horde or {}
    profile.hiddenMapPins.Alliance = type(profile.hiddenMapPins.Alliance) == "table" and profile.hiddenMapPins.Alliance or {}
    profile.hiddenMapPins.Horde = type(profile.hiddenMapPins.Horde) == "table" and profile.hiddenMapPins.Horde or {}
    return profile
end

-- Work with immutable visibility keys inside AceConfig callbacks.  Do not rely
-- on a travel-data table reference there: the main Portable UI temporarily
-- swaps/filters its runtime spell list while it is refreshed.  A stable key
-- makes an unchecked destination independently re-enableable at all times.
function me:IsTravelDestinationKeyVisible(key, faction)
    if not key then return true end
    local profile = EnsureProfileTables()
    if not profile then return true end
    faction = NormalizeFaction(faction)
    return profile.hiddenDestinations[faction][key] ~= true
end

function me:SetTravelDestinationKeyVisible(key, visible, faction)
    if not key then return end
    local profile = EnsureProfileTables()
    if not profile then return end
    faction = NormalizeFaction(faction)
    if visible then
        profile.hiddenDestinations[faction][key] = nil
    else
        profile.hiddenDestinations[faction][key] = true
    end
end

function me:IsDestinationMapPinKeyVisible(key, faction)
    if not key then return true end
    local profile = EnsureProfileTables()
    if not profile then return true end
    faction = NormalizeFaction(faction)
    return profile.hiddenMapPins[faction][key] ~= true
end

function me:SetDestinationMapPinKeyVisible(key, visible, faction)
    if not key then return end
    local profile = EnsureProfileTables()
    if not profile then return end
    faction = NormalizeFaction(faction)
    if visible then
        profile.hiddenMapPins[faction][key] = nil
    else
        profile.hiddenMapPins[faction][key] = true
    end
end

function me:IsTravelDestinationVisible(data, faction)
    if not data or data.tid == HEARTHSTONE_SPELL_ID then return false end
    return self:IsTravelDestinationKeyVisible(self:GetTravelDestinationVisibilityKey(data), faction)
end

function me:SetTravelDestinationVisible(data, visible, faction)
    if not data or data.tid == HEARTHSTONE_SPELL_ID then return end
    self:SetTravelDestinationKeyVisible(self:GetTravelDestinationVisibilityKey(data), visible, faction)
end

function me:IsDestinationMapPinVisible(data, faction)
    if not data or data.tid == HEARTHSTONE_SPELL_ID then return false end
    return self:IsDestinationMapPinKeyVisible(self:GetTravelDestinationVisibilityKey(data), faction)
end

function me:SetDestinationMapPinVisible(data, visible, faction)
    if not data or data.tid == HEARTHSTONE_SPELL_ID then return end
    self:SetDestinationMapPinKeyVisible(self:GetTravelDestinationVisibilityKey(data), visible, faction)
end

function me:GetVisibleMageDestinationCount(faction)
    faction = NormalizeFaction(faction)
    local count = 0
    for _, data in ipairs(self:GetMageSpellTable(faction) or {}) do
        if data and data.tid ~= HEARTHSTONE_SPELL_ID and self:IsTravelDestinationVisible(data, faction) then
            count = count + 1
        end
    end
    return count
end

-- TravelData provides the complete count. ModernUI historically calls
-- GetMageDestinationCount for layout, so return the visible count there while
-- allowing specific creation/reorder paths to request the complete count.
local originalCount = me.GetMageDestinationCount
function me:GetMageDestinationCount(faction)
    if self._portableVisibilityForceAllCount or (self.rui and self.rui:IsShown()) then
        if self.GetAllMageDestinationCount then
            return self:GetAllMageDestinationCount(faction)
        end
        return originalCount and originalCount(self, faction) or 0
    end
    return self:GetVisibleMageDestinationCount(faction)
end

-- Create enough secure cards for every discovered destination, including ones
-- currently hidden. This makes enabling/disabling instant and does not require
-- /reload merely because a user re-enabled a destination.
local originalCreateUIButtons = me.CreateUI_Buttons
if originalCreateUIButtons then
    function me:CreateUI_Buttons(...)
        self._portableVisibilityForceAllCount = true
        local results = { pcall(originalCreateUIButtons, self, ...) }
        self._portableVisibilityForceAllCount = nil
        if not results[1] then error(results[2]) end
        table.remove(results, 1)
        return unpack(results)
    end
end

-- The reorder dialog intentionally continues to show ALL destinations. Hidden
-- cards therefore keep their exact sorting position and can be re-enabled later
-- without losing the user's preferred order.
local originalShowReorderUI = me.ShowReorderUI
if originalShowReorderUI then
    function me:ShowReorderUI(...)
        self._portableVisibilityForceAllCount = true
        local results = { pcall(originalShowReorderUI, self, ...) }
        self._portableVisibilityForceAllCount = nil
        if not results[1] then error(results[2]) end
        table.remove(results, 1)
        return unpack(results)
    end
end

local function BuildVisibleRuntime(faction)
    faction = NormalizeFaction(faction)
    local spells = me:GetMageSpellTable(faction) or {}
    local profile = me.db and me.db.profile
    local orderKey = faction == "Horde" and "hordeSpellOrder" or "allianceSpellOrder"
    local fullOrder = profile and profile[orderKey] or {}
    local visibleSpells = {}
    local originalIndices = {}
    local seen = {}
    local hearthstoneData

    local function append(dataIndex)
        if seen[dataIndex] then return end
        seen[dataIndex] = true
        local data = spells[dataIndex]
        if not data then return end
        if data.tid == HEARTHSTONE_SPELL_ID then
            hearthstoneData = data
            return
        end
        if me:IsTravelDestinationVisible(data, faction) then
            visibleSpells[#visibleSpells + 1] = data
            originalIndices[#originalIndices + 1] = dataIndex
        end
    end

    for _, dataIndex in ipairs(fullOrder or {}) do append(dataIndex) end
    for dataIndex = 1, #spells do append(dataIndex) end

    if not hearthstoneData then
        for _, data in ipairs(spells) do
            if data and data.tid == HEARTHSTONE_SPELL_ID then
                hearthstoneData = data
                break
            end
        end
    end

    visibleSpells[#visibleSpells + 1] = hearthstoneData or {
        pid = HEARTHSTONE_SPELL_ID,
        tid = HEARTHSTONE_SPELL_ID,
        name = L["Hearthstone"],
        source = "utility",
    }

    local runtimeOrder = {}
    for index = 1, #visibleSpells do runtimeOrder[index] = index end

    return visibleSpells, runtimeOrder, originalIndices
end

local originalUpdateButtonActions = me.UpdateUI_ButtonActions
if originalUpdateButtonActions then
    function me:UpdateUI_ButtonActions(...)
        if not self.ui or not self.db then
            return originalUpdateButtonActions(self, ...)
        end

        local faction = NormalizeFaction(UnitFactionGroup("player"))
        local profile = self.db.profile
        local orderKey = faction == "Horde" and "hordeSpellOrder" or "allianceSpellOrder"

        -- Apply the learning sort to the COMPLETE list before filtering it for
        -- display, otherwise hiding a destination could silently alter its
        -- remembered position.
        if profile.learnOrder then
            self:Helper_LearnOrder(string.lower(faction))
        end

        local runtimeSpells, runtimeOrder, originalIndices = BuildVisibleRuntime(faction)
        local realSpells = faction == "Horde" and self.hSpell or self.aSpell
        local realOrder = profile[orderKey]
        local realLearnOrder = profile.learnOrder

        if faction == "Horde" then self.hSpell = runtimeSpells else self.aSpell = runtimeSpells end
        profile[orderKey] = runtimeOrder
        profile.learnOrder = false

        local results = { pcall(originalUpdateButtonActions, self, ...) }

        if faction == "Horde" then self.hSpell = realSpells else self.aSpell = realSpells end
        profile[orderKey] = realOrder
        profile.learnOrder = realLearnOrder

        if not results[1] then error(results[2]) end

        local visibleCount = #originalIndices
        for n = 1, visibleCount do
            local card = self.ui["button" .. tostring(n)]
            if card and card.sab then
                -- Preserve the original full-list index for the frequently-used
                -- counter even though the rendered list is compacted.
                card.sab.ID = originalIndices[n]
            end
        end

        local totalCount = self.GetAllMageDestinationCount and self:GetAllMageDestinationCount(faction)
            or (originalCount and originalCount(self, faction) or visibleCount)
        for n = visibleCount + 1, totalCount do
            local card = self.ui["button" .. tostring(n)]
            if card then card:Hide() end
        end

        -- Friendly empty state if a user deliberately disables every card.
        if self.ui.container then
            if not self.ui._visibilityEmptyText then
                local text = self.ui.container:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                text:SetPoint("CENTER", self.ui.container, "CENTER", 0, 4)
                text:SetJustifyH("CENTER")
                text:SetTextColor(0.63, 0.68, 0.78, 1)
                self.ui._visibilityEmptyText = text
            end
            if visibleCount == 0 then
                self.ui._visibilityEmptyText:SetText(L["No destinations enabled"] .. "\n" .. L["Enable destinations in Portable Settings > Destinations."])
                self.ui._visibilityEmptyText:Show()
            else
                self.ui._visibilityEmptyText:Hide()
            end
        end

        table.remove(results, 1)
        return unpack(results)
    end
end

function me:RefreshTravelVisibility()
    EnsureProfileTables()

    if self.ui and self.UpdateUI and not InCombatLockdown() then
        self:UpdateUI()
        self:UpdateUI_ButtonActions()
    end

    if self.Provider and self.Provider.RefreshAllData then
        self.Provider:RefreshAllData()
    end
end

function me:ResetTravelVisibility(faction)
    local profile = EnsureProfileTables()
    if not profile then return end
    faction = NormalizeFaction(faction)
    wipe(profile.hiddenDestinations[faction])
    wipe(profile.hiddenMapPins[faction])
    self:RefreshTravelVisibility()
end

local function RefreshMapPinsOnly()
    if me.Provider and me.Provider.RefreshAllData then
        me.Provider:RefreshAllData()
    end
end

local function OrderedDestinationIndices(faction)
    faction = NormalizeFaction(faction)
    local spells = me:GetMageSpellTable(faction) or {}
    local profile = me.db and me.db.profile
    local order = profile and profile[faction == "Horde" and "hordeSpellOrder" or "allianceSpellOrder"] or {}
    local result, seen = {}, {}

    for _, index in ipairs(order or {}) do
        local data = spells[index]
        if data and data.tid ~= HEARTHSTONE_SPELL_ID and not seen[index] then
            result[#result + 1] = index
            seen[index] = true
        end
    end
    for index, data in ipairs(spells) do
        if data and data.tid ~= HEARTHSTONE_SPELL_ID and not seen[index] then
            result[#result + 1] = index
        end
    end
    return result
end

local refreshPending = false
local function QueueVisibilityRefresh(refreshMainWindow, refreshMapPins)
    if refreshPending then return end
    refreshPending = true
    C_Timer.After(0, function()
        refreshPending = false

        -- Let AceConfig finish processing the checkbox click before Portable
        -- rebuilds any runtime spell/card data. Re-entering the UI refresh from
        -- inside OnValueChanged could leave an unchecked checkbox unable to
        -- toggle back on until the whole visibility table was reset.
        if refreshMainWindow then
            me:RefreshTravelVisibility()
        elseif refreshMapPins then
            RefreshMapPinsOnly()
        end

        local registry = LibStub("AceConfigRegistry-3.0", true)
        if registry then registry:NotifyChange(CONFIG_NAME) end
    end)
end

local function CreateDestinationVisibilityOption(data, dataIndex, faction, optionOrder)
    -- Function parameters are unique locals for this option instance.  This is
    -- intentionally a factory instead of closures created directly in the
    -- loop, so WoW's Lua 5.1 runtime can never make multiple checkboxes share
    -- a mutable loop value/reference.
    local visibilityKey = me:GetTravelDestinationVisibilityKey(data)
    local destinationName = data.name or tostring(data.tid or data.pid or dataIndex)
    local optionFaction = NormalizeFaction(faction)

    return {
        order = optionOrder,
        type = "group",
        inline = true,
        width = "full",
        name = destinationName,
        args = {
            portable = {
                order = 1,
                type = "toggle",
                name = L["Show in Portable"],
                desc = L["Show this destination in the Portable travel window."],
                width = "full",
                get = function()
                    return me:IsTravelDestinationKeyVisible(visibilityKey, optionFaction)
                end,
                set = function(_, value)
                    me:SetTravelDestinationKeyVisible(visibilityKey, value and true or false, optionFaction)
                    QueueVisibilityRefresh(true, true)
                end,
            },
            map = {
                order = 2,
                type = "toggle",
                name = L["Show map pin"],
                desc = L["Show this destination as a pin on the world map."],
                width = "full",
                get = function()
                    return me:IsDestinationMapPinKeyVisible(visibilityKey, optionFaction)
                end,
                set = function(_, value)
                    me:SetDestinationMapPinKeyVisible(visibilityKey, value and true or false, optionFaction)
                    QueueVisibilityRefresh(false, true)
                end,
            },
        },
    }
end

local function BuildDestinationOptions()
    local faction = NormalizeFaction(UnitFactionGroup("player"))
    local spells = me:GetMageSpellTable(faction) or {}
    local args = {
        info = {
            order = 1,
            type = "description",
            name = L["Choose which Mage destinations are shown in Portable and on the world map."] .. "\n" ..
                string.format(L["Current faction: %s"], faction),
            width = "full",
        },
        mapHeader = { order = 10, type = "header", name = L["World Map Pins"] },
        mapPins = {
            order = 11,
            type = "toggle",
            name = L["Show Map Pins"],
            desc = L["Show all Mage travel pins on the world map."],
            width = "full",
            get = function()
                return not PortablePinsDB or PortablePinsDB.showPortals ~= false
            end,
            set = function(_, value)
                PortablePinsDB = PortablePinsDB or {}
                PortablePinsDB.showPortals = value and true or false
                QueueVisibilityRefresh(false, true)
            end,
        },
        pinSize = {
            order = 12,
            type = "range",
            name = L["Map Pin Size"],
            width = "full",
            min = 20, max = 140, step = 2,
            get = function()
                return (PortablePinsDB and PortablePinsDB.pinSize) or 28
            end,
            set = function(_, value)
                PortablePinsDB = PortablePinsDB or {}
                PortablePinsDB.pinSize = math.floor((tonumber(value) or 28) + 0.5)
                QueueVisibilityRefresh(false, true)
            end,
        },
        destinationHeader = { order = 20, type = "header", name = L["Destination Visibility"] },
        reset = {
            order = 21,
            type = "execute",
            name = L["Reset visibility"],
            width = "full",
            desc = L["Show every destination in Portable and re-enable every individual map pin."],
            func = function() me:ResetTravelVisibility(faction) end,
        },
    }

    local order = 100
    for _, dataIndex in ipairs(OrderedDestinationIndices(faction)) do
        local data = spells[dataIndex]
        if data then
            args["destination" .. tostring(dataIndex)] = CreateDestinationVisibilityOption(data, dataIndex, faction, order)
            order = order + 1
        end
    end

    return args
end

local function BuildOptions()
    options = {
        type = "group",
        name = L["Travel & Map Pins"],
        args = BuildDestinationOptions(),
    }
    return options
end

function me:RefreshVisibilityOptions()
    if not registered or not options then return end
    options.args = BuildDestinationOptions()
    local registry = LibStub("AceConfigRegistry-3.0", true)
    if registry then registry:NotifyChange(CONFIG_NAME) end
end

local function RegisterOptions()
    if registered or not me.db then return end
    EnsureProfileTables()

    local AceConfig = LibStub("AceConfig-3.0", true)
    local ACD = LibStub("AceConfigDialog-3.0", true)
    if not AceConfig or not ACD then return end

    AceConfig:RegisterOptionsTable(CONFIG_NAME, BuildOptions())

    local visiblePortable = "|cffff4f8bPortable|r"
    local _, categoryID = ACD:AddToBlizOptions(
        CONFIG_NAME,
        visiblePortable .. " |cff8f98aa•|r " .. L["Destinations"],
        visiblePortable
    )

    if me.Options then
        me.Options.categoryIDs = me.Options.categoryIDs or {}
        me.Options.categoryIDs.destinations = categoryID
    end
    registered = true
end

local eventFrame = CreateFrame("Frame", ADDON_NAME .. "VisibilityEventFrame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("SPELLS_CHANGED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        C_Timer.After(0, function()
            RegisterOptions()
            me:RefreshTravelVisibility()
        end)
        return
    end

    C_Timer.After(event == "PLAYER_REGEN_ENABLED" and 0 or 0.45, function()
        me:RefreshVisibilityOptions()
        if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_REGEN_ENABLED" then
            me:RefreshTravelVisibility()
        end
    end)
end)
