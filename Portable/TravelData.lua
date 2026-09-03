local ADDON_NAME, me = ...
local L = me.L

--[[
    Dynamic Mage travel data
    ------------------------
    Blizzard already maintains the Mage Teleport/Portal flyouts. Portable reads
    those flyouts directly so newly added destinations can appear without a
    Portable update that only adds spell IDs.

    The legacy table below is intentionally kept as a compatibility/fallback
    layer. It preserves the established Portable order and still gives us a
    working list if Blizzard's flyout data is temporarily unavailable while the
    UI is loading. New destinations discovered from WoW are appended
    automatically before the Hearthstone utility.
]]

local HEARTHSTONE_SPELL_ID = 8690
local ITEM_HEARTHSTONE = 6948

local MAGE_FLYOUTS = {
    Alliance = { teleport = 8, portal = 12 },
    Horde = { teleport = 1, portal = 11 },
}

me.MAGE_FLYOUTS = MAGE_FLYOUTS
me.HEARTHSTONE_SPELL_ID = HEARTHSTONE_SPELL_ID
me.ITEM_HEARTHSTONE = ITEM_HEARTHSTONE

-- Main.lua still contains the historical Portable list as a startup fallback.
-- Snapshot it once, then treat Blizzard's flyouts as authoritative. Future
-- destinations do NOT need to be added to that fallback list.
local function SnapshotLegacy(spells)
    local result = {}
    for _, data in ipairs(spells or {}) do
        if data and data.tid ~= HEARTHSTONE_SPELL_ID then
            result[#result + 1] = {
                pid = data.pid,
                tid = data.tid,
                name = data.name,
            }
        end
    end
    return result
end

local LEGACY = {
    Alliance = SnapshotLegacy(me.aSpell),
    Horde = SnapshotLegacy(me.hSpell),
}

local function CleanText(text)
    if type(text) ~= "string" then return nil end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    return text ~= "" and text or nil
end

local function DestinationFromSpellName(spellName)
    spellName = CleanText(spellName)
    if not spellName then return nil end

    -- WoW uses a colon between the action and destination in Mage travel
    -- spells. Support both the normal and full-width colon for CJK clients.
    local destination = spellName:match("[:：]%s*(.+)$")
    return CleanText(destination) or spellName
end

local function NormalizeDestination(text)
    text = CleanText(text)
    if not text then return nil end
    text = string.lower(text)
    text = text:gsub("[%s%p]+", "")
    return text ~= "" and text or nil
end

local function SpellName(spellID)
    if not spellID then return nil end
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(spellID)
        if info and info.name then return info.name end
    end
    if C_Spell and C_Spell.GetSpellName then
        return C_Spell.GetSpellName(spellID)
    end
    return nil
end

local function ReadFlyout(flyoutID)
    local result = {}
    if not flyoutID or type(GetFlyoutInfo) ~= "function" or type(GetFlyoutSlotInfo) ~= "function" then
        return result
    end

    local ok, flyoutName, flyoutDescription, numSlots = pcall(GetFlyoutInfo, flyoutID)
    if not ok or type(numSlots) ~= "number" or numSlots <= 0 then
        return result
    end

    for slot = 1, numSlots do
        local success, spellID, overrideSpellID, isKnown, spellName, slotSpecID = pcall(GetFlyoutSlotInfo, flyoutID, slot)
        if success and type(spellID) == "number" and spellID > 0 then
            spellName = CleanText(spellName) or SpellName(spellID) or SpellName(overrideSpellID)
            local destination = DestinationFromSpellName(spellName)
            result[#result + 1] = {
                id = spellID,
                overrideID = overrideSpellID,
                isKnown = isKnown and true or false,
                spellName = spellName,
                destination = destination,
                destinationKey = NormalizeDestination(destination),
                slot = slot,
                slotSpecID = slotSpecID,
            }
        end
    end

    return result
end

local function FindUnusedByID(entries, used, spellID)
    if not spellID then return nil, nil end
    for index, entry in ipairs(entries) do
        if not used[index] and entry.id == spellID then
            return entry, index
        end
    end
    return nil, nil
end

local function FindUnusedByKey(entries, used, key)
    if not key then return nil, nil end
    for index, entry in ipairs(entries) do
        if not used[index] and entry.destinationKey == key then
            return entry, index
        end
    end
    return nil, nil
end

local function FallbackName(legacy)
    local spellName = SpellName(legacy.tid) or SpellName(legacy.pid)
    local destination = DestinationFromSpellName(spellName)
    if destination then return destination end
    return CleanText(legacy.name) or "Unknown"
end

local function BuildFaction(faction)
    local flyouts = MAGE_FLYOUTS[faction]
    local teleports = ReadFlyout(flyouts and flyouts.teleport)
    local portals = ReadFlyout(flyouts and flyouts.portal)
    local usedTeleports = {}
    local usedPortals = {}
    local result = {}

    -- Preserve Portable's established order and pair known legacy destinations
    -- by exact spell ID. This also avoids relying on translated names for the
    -- existing spells.
    for _, legacy in ipairs(LEGACY[faction] or {}) do
        local teleport, teleportIndex = FindUnusedByID(teleports, usedTeleports, legacy.tid)
        local portal, portalIndex = FindUnusedByID(portals, usedPortals, legacy.pid)
        local legacyDestinationKey = NormalizeDestination(FallbackName(legacy))

        -- If Blizzard changes either Spell ID but keeps the destination name,
        -- recover the entry by WoW's localized destination text. This prevents
        -- duplicate rows after a Blizzard spell replacement.
        if not teleport then
            teleport, teleportIndex = FindUnusedByKey(teleports, usedTeleports, legacyDestinationKey)
        end
        if not portal then
            portal, portalIndex = FindUnusedByKey(portals, usedPortals,
                (teleport and teleport.destinationKey) or legacyDestinationKey)
        end
        if not teleport and portal then
            teleport, teleportIndex = FindUnusedByKey(teleports, usedTeleports, portal.destinationKey)
        end

        if teleportIndex then usedTeleports[teleportIndex] = true end
        if portalIndex then usedPortals[portalIndex] = true end

        local liveFlyoutAvailable = (#teleports > 0 or #portals > 0)
        local keepFallback = (not liveFlyoutAvailable)
            or (legacy.tid and IsSpellKnown(legacy.tid))
            or (legacy.pid and IsSpellKnown(legacy.pid))

        -- When the Blizzard flyouts are available, an old Portable fallback
        -- that is neither present in the flyouts nor actually known by the
        -- player is treated as retired instead of staying as a permanent
        -- LOCKED card. Known special spells outside the normal flyouts (for
        -- example class-hall travel) are still preserved.
        if teleport or portal or keepFallback then
            local teleportID = teleport and teleport.id or legacy.tid
            local portalID = portal and portal.id or legacy.pid
            local displayName = (teleport and teleport.destination) or (portal and portal.destination) or FallbackName(legacy)

            result[#result + 1] = {
                pid = portalID,
                tid = teleportID,
                name = displayName,
                legacyName = legacy.name,
                legacyTeleportID = legacy.tid,
                legacyPortalID = legacy.pid,
                destinationKey = NormalizeDestination(displayName),
                source = (teleport or portal) and "wow" or "fallback",
            }
        end
    end

    -- Append anything Blizzard added after the legacy Portable list. Pair the
    -- two flyouts by their localized destination text, so no spell IDs need to
    -- be added to Portable for future destinations.
    for teleportIndex, teleport in ipairs(teleports) do
        if not usedTeleports[teleportIndex] then
            local portal, portalIndex = FindUnusedByKey(portals, usedPortals, teleport.destinationKey)
            usedTeleports[teleportIndex] = true
            if portalIndex then usedPortals[portalIndex] = true end

            result[#result + 1] = {
                pid = portal and portal.id or nil,
                tid = teleport.id,
                name = teleport.destination or teleport.spellName or tostring(teleport.id),
                destinationKey = teleport.destinationKey,
                source = "wow",
                autoDiscovered = true,
            }
        end
    end

    -- Portal-only entries are rare, but keeping them makes the discovery code
    -- future-proof if Blizzard ever ships one without a matching Teleport.
    for portalIndex, portal in ipairs(portals) do
        if not usedPortals[portalIndex] then
            usedPortals[portalIndex] = true
            result[#result + 1] = {
                pid = portal.id,
                tid = nil,
                name = portal.destination or portal.spellName or tostring(portal.id),
                destinationKey = portal.destinationKey,
                source = "wow",
                autoDiscovered = true,
            }
        end
    end

    -- The regular Hearthstone stays a fixed Portable utility. Keeping it as the
    -- final data row preserves compatibility with the existing order/profile
    -- code while the Modern UI continues to render it outside the spell grid.
    result[#result + 1] = {
        pid = HEARTHSTONE_SPELL_ID,
        tid = HEARTHSTONE_SPELL_ID,
        name = (L and L["Hearthstone"]) or "Hearthstone",
        legacyKey = "Hearthstone",
        source = "utility",
    }

    return result
end

local function Signature(spells)
    local parts = {}
    for _, data in ipairs(spells or {}) do
        parts[#parts + 1] = tostring(data.tid or 0) .. ":" .. tostring(data.pid or 0)
    end
    return table.concat(parts, ",")
end

function me:GetMageSpellTable(faction)
    faction = faction or UnitFactionGroup("player") or "Alliance"
    return faction == "Horde" and (me.hSpell or {}) or (me.aSpell or {})
end

function me:GetAllMageDestinationCount(faction)
    local count = 0
    for _, data in ipairs(me:GetMageSpellTable(faction)) do
        if data and data.tid ~= HEARTHSTONE_SPELL_ID then
            count = count + 1
        end
    end
    return count
end

-- Visibility.lua may override this with the number of currently visible cards.
-- The complete count remains available through GetAllMageDestinationCount().
function me:GetMageDestinationCount(faction)
    return self:GetAllMageDestinationCount(faction)
end

function me:GetHearthstoneDataIndex(faction)
    local spells = me:GetMageSpellTable(faction)
    for index, data in ipairs(spells) do
        if data and data.tid == HEARTHSTONE_SPELL_ID then
            return index
        end
    end
    return #spells
end

function me:FindTravelEntryBySpellID(spellID, faction)
    spellID = tonumber(spellID)
    if not spellID then return nil, nil end

    local function findIn(spells)
        for index, data in ipairs(spells or {}) do
            if data and data.tid ~= HEARTHSTONE_SPELL_ID and (data.tid == spellID or data.pid == spellID) then
                return data, index
            end
        end
    end

    if faction then
        return findIn(me:GetMageSpellTable(faction))
    end

    local data, index = findIn(me:GetMageSpellTable(UnitFactionGroup("player")))
    if data then return data, index end
    data, index = findIn(me.aSpell)
    if data then return data, index end
    return findIn(me.hSpell)
end

function me:IsMageTeleportSpell(spellID)
    spellID = tonumber(spellID)
    if not spellID then return false end
    for _, spells in ipairs({ me.aSpell or {}, me.hSpell or {} }) do
        for _, data in ipairs(spells) do
            if data and data.tid ~= HEARTHSTONE_SPELL_ID and data.tid == spellID then
                return true, data
            end
        end
    end
    return false
end

local function SyncOrderAndCounters(faction)
    if not me.db or not me.db.profile then return end

    local profile = me.db.profile
    local spells = me:GetMageSpellTable(faction)
    local count = #spells
    local hearthstoneIndex = me:GetHearthstoneDataIndex(faction)
    local orderKey = faction == "Horde" and "hordeSpellOrder" or "allianceSpellOrder"
    local counterKey = faction == "Horde" and "hordeCounter" or "allianceCounter"

    profile[orderKey] = type(profile[orderKey]) == "table" and profile[orderKey] or {}
    profile[counterKey] = type(profile[counterKey]) == "table" and profile[counterKey] or {}

    local cleanOrder, seen = {}, {}
    for _, index in ipairs(profile[orderKey]) do
        if type(index) == "number" and index >= 1 and index <= count and index ~= hearthstoneIndex and not seen[index] then
            cleanOrder[#cleanOrder + 1] = index
            seen[index] = true
        end
    end
    for index = 1, count do
        if index ~= hearthstoneIndex and not seen[index] then
            cleanOrder[#cleanOrder + 1] = index
            seen[index] = true
        end
    end
    cleanOrder[#cleanOrder + 1] = hearthstoneIndex
    profile[orderKey] = cleanOrder

    for index = 1, count do
        if profile[counterKey][index] == nil then
            profile[counterKey][index] = 0
        end
    end
end

function me:SyncTravelProfile()
    SyncOrderAndCounters("Alliance")
    SyncOrderAndCounters("Horde")
end

local function LearnOrderForFaction(faction)
    if not me.db or not me.db.profile then return end

    local profile = me.db.profile
    local spells = me:GetMageSpellTable(faction)
    local hearthstoneIndex = me:GetHearthstoneDataIndex(faction)
    local orderKey = faction == "Horde" and "hordeSpellOrder" or "allianceSpellOrder"
    local counterKey = faction == "Horde" and "hordeCounter" or "allianceCounter"
    local counters = type(profile[counterKey]) == "table" and profile[counterKey] or {}
    local indices = {}

    for index, data in ipairs(spells) do
        if index ~= hearthstoneIndex and data and data.tid ~= HEARTHSTONE_SPELL_ID then
            indices[#indices + 1] = index
        end
    end

    table.sort(indices, function(a, b)
        local ca = tonumber(counters[a]) or 0
        local cb = tonumber(counters[b]) or 0
        if ca == cb then return a < b end
        return ca > cb
    end)

    indices[#indices + 1] = hearthstoneIndex
    profile[orderKey] = indices
end

-- Main.lua historically sized these helpers from hard-coded default arrays.
-- Override them so resets/learning keep working when Blizzard adds destinations.
function me:Helper_LearnOrder(faction)
    if faction == "alliance" then
        LearnOrderForFaction("Alliance")
    elseif faction == "horde" then
        LearnOrderForFaction("Horde")
    else
        me:print("error", L["Invalid Faction in Helper_LearnOrder"])
    end
end

function me:Helper_ResetLearning(faction)
    if not me.db or not me.db.profile then return end

    local function reset(oneFaction)
        local counterKey = oneFaction == "Horde" and "hordeCounter" or "allianceCounter"
        local counters = {}
        for index = 1, #me:GetMageSpellTable(oneFaction) do counters[index] = 0 end
        me.db.profile[counterKey] = counters
    end

    if faction == "alliance" then
        reset("Alliance")
    elseif faction == "horde" then
        reset("Horde")
    elseif faction == "both" then
        reset("Alliance")
        reset("Horde")
    else
        me:print("error", L["Invalid Faction in Helper_ResetLearning."])
    end
end

function me:Helper_ResetOrder(faction)
    if not me.db or not me.db.profile then return end

    local function reset(oneFaction)
        local orderKey = oneFaction == "Horde" and "hordeSpellOrder" or "allianceSpellOrder"
        local spells = me:GetMageSpellTable(oneFaction)
        local hearthstoneIndex = me:GetHearthstoneDataIndex(oneFaction)
        local newOrder = {}
        for index, data in ipairs(spells) do
            if index ~= hearthstoneIndex and data and data.tid ~= HEARTHSTONE_SPELL_ID then
                newOrder[#newOrder + 1] = index
            end
        end
        newOrder[#newOrder + 1] = hearthstoneIndex
        me.db.profile[orderKey] = newOrder
    end

    if faction == "alliance" then
        reset("Alliance")
    elseif faction == "horde" then
        reset("Horde")
    elseif faction == "both" then
        reset("Alliance")
        reset("Horde")
    else
        me:print("error", L["Invalid Faction in Helper_ResetOrder."])
    end
end

function me:RefreshTravelData()
    local oldAlliance = Signature(me.aSpell)
    local oldHorde = Signature(me.hSpell)

    me.aSpell = BuildFaction("Alliance")
    me.hSpell = BuildFaction("Horde")

    local playerFaction = UnitFactionGroup("player") or "Alliance"
    local playerSpells = me:GetMageSpellTable(playerFaction)
    me.MAX_BUTTONS = #playerSpells
    me.MAX_DESTINATIONS = me:GetAllMageDestinationCount(playerFaction)
    me.HEARTHSTONE_INDEX = me:GetHearthstoneDataIndex(playerFaction)

    local changed = oldAlliance ~= Signature(me.aSpell) or oldHorde ~= Signature(me.hSpell)
    if me.db then
        me:SyncTravelProfile()
    end
    return changed
end

local refreshQueued = false
local function QueueRefresh()
    if refreshQueued then return end
    refreshQueued = true
    C_Timer.After(0.20, function()
        refreshQueued = false
        local changed = me:RefreshTravelData()

        if me.db then
            me:SyncTravelProfile()
        end

        if me.ui and me.UpdateUI_ButtonActions and not InCombatLockdown() then
            local needed = me:GetAllMageDestinationCount(UnitFactionGroup("player"))
            local hasEnoughCards = needed == 0 or me.ui["button" .. tostring(needed)] ~= nil

            if hasEnoughCards then
                -- Refresh known/locked state even if only the player's learned
                -- spells changed and the destination signature stayed the same.
                if changed and me.UpdateUI then me:UpdateUI() end
                me:UpdateUI_ButtonActions()
            elseif not me._travelReloadWarned then
                -- A genuinely new flyout slot appeared after the UI had already
                -- been constructed (for example through a live Blizzard hotfix).
                -- Normal logins discover it before UI creation; this is only the
                -- safe in-session fallback for secure button/frame creation.
                me._travelReloadWarned = true
                me:print("warning", L["New Mage travel destination detected. Use /reload once to add its Portable button."])
            end
        end

        if me.Provider and me.Provider.RefreshAllData then
            me.Provider:RefreshAllData()
        end
    end)
end

-- Override Main.lua's compatibility tables immediately, before ADDON_LOADED
-- creates the UI. This is what makes new Blizzard flyout entries available on
-- the same login/reload without editing Portable's spell list.
me:RefreshTravelData()

local eventFrame = CreateFrame("Frame", ADDON_NAME .. "TravelDataEventFrame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("SPELLS_CHANGED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        C_Timer.After(0, function()
            me:RefreshTravelData()
            me:SyncTravelProfile()
        end)
        return
    end

    if event == "PLAYER_REGEN_ENABLED" then
        if me.ui and me.UpdateUI_ButtonActions then
            me:UpdateUI_ButtonActions()
        end
        return
    end

    QueueRefresh()
end)
