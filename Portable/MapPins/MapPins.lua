local ADDON_NAME, PortablePins = ...

local L = PortablePins.L or {}
setmetatable(L, { __index = function(_, k) return k end })

-- =========================
-- DEFAULTS
-- =========================
local DEFAULT_PIN_SIZE = 28

PortablePinsDB = PortablePinsDB or {
    coords      = {},
    learned     = {},
    showPortals = true,
    pinSize     = DEFAULT_PIN_SIZE,
}

if type(PortablePinsDB.coords) ~= "table" then
    PortablePinsDB.coords = {}
end
if type(PortablePinsDB.learned) ~= "table" then
    PortablePinsDB.learned = {}
end
if PortablePinsDB.showPortals == nil then
    PortablePinsDB.showPortals = true
end
if PortablePinsDB.pinSize == nil then
    PortablePinsDB.pinSize = DEFAULT_PIN_SIZE
end

PortablePins.name = ADDON_NAME

local function IsEnabled()
    return PortablePinsDB.showPortals
end

local function ToggleEnabled()
    PortablePinsDB.showPortals = not PortablePinsDB.showPortals
    if PortablePins.Provider then
        PortablePins.Provider:RefreshAllData()
    end
end

local function InitHook()
    if Menu and Menu.ModifyMenu then
        Menu.ModifyMenu("MENU_WORLD_MAP_TRACKING", function(owner, rootDescription, contextData)
            rootDescription:CreateDivider()
            rootDescription:CreateTitle(L["PortablePins"])
            rootDescription:CreateCheckbox(L["Mage Portals"], IsEnabled, ToggleEnabled)
        end)
        return
    end

    if WorldMapTrackingOptionsButtonMixin then
        hooksecurefunc(WorldMapTrackingOptionsButtonMixin, "GenerateMenu", function(self, dropdown, rootDescription)
            rootDescription:CreateCheckbox(L["Mage Portals"], IsEnabled, ToggleEnabled)
        end)
    end
end

local function TryRegister()
    if not WorldMapFrame or not PortablePins.Provider then
        C_Timer.After(1, TryRegister)
        return
    end

    InitHook()

    local panel = CreateFrame("Frame")
    panel.name = L["PortablePins"]

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(L["PortablePins"])

    local slider = CreateFrame("Slider", nil, panel, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -20)
    slider:SetMinMaxValues(20, 140)
    slider:SetValueStep(2)
    slider:SetObeyStepOnDrag(true)
    slider:SetWidth(260)

    slider.Low:SetText("20")
    slider.High:SetText("140")

    local function UpdateSliderLabel(value)
        value = math.floor((tonumber(value) or DEFAULT_PIN_SIZE) + 0.5)
        slider.Text:SetText(string.format("%s: %d", L["Map Pin Size"], value))
    end

    slider:SetValue(PortablePinsDB.pinSize)
    UpdateSliderLabel(PortablePinsDB.pinSize)

    slider:SetScript("OnValueChanged", function(self, value)
        value = math.floor(value + 0.5)
        PortablePinsDB.pinSize = value
        UpdateSliderLabel(value)

        if PortablePins.Provider and PortablePins.Provider.RefreshAllData then
            PortablePins.Provider:RefreshAllData()
        end
    end)

    -- =========================
    -- Show / Hide Map Pins Checkbox
    -- =========================
    local checkbox = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
    checkbox:SetPoint("TOPLEFT", slider, "BOTTOMLEFT", 0, -25)

    checkbox.Text:SetText(L["Show Map Pins"])
    checkbox:SetChecked(PortablePinsDB.showPortals)

    checkbox:SetScript("OnClick", function(self)
        PortablePinsDB.showPortals = self:GetChecked()
        if PortablePins.Provider then
            PortablePins.Provider:RefreshAllData()
        end
    end)

    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
    else
        InterfaceOptions_AddCategory(panel)
    end

    if PortablePins.EnsurePinPoolRegistered then
        PortablePins:EnsurePinPoolRegistered()
    end

    WorldMapFrame:AddDataProvider(PortablePins.Provider)
end

C_Timer.After(2, TryRegister)

-- =========================
-- AUTOMATIC TELEPORT PIN LEARNING
-- =========================
-- Once the player successfully casts a Mage Teleport, remember the real map
-- and arrival position. That learned location has priority over all static
-- hints, so map pins keep correcting themselves through future map changes.

local pendingTeleportSpellID = nil
local learnGeneration = 0

local function CapturePendingTeleport(attempt, generation)
    if generation ~= learnGeneration or not pendingTeleportSpellID then return end
    attempt = attempt or 1

    local mapID = C_Map.GetBestMapForUnit("player")
    local position = mapID and C_Map.GetPlayerMapPosition(mapID, "player")
    if mapID and position then
        local x, y = position:GetXY()
        if x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
            PortablePinsDB.learned[pendingTeleportSpellID] = {
                mapID = mapID,
                x = x,
                y = y,
                updated = GetServerTime and GetServerTime() or nil,
            }
            pendingTeleportSpellID = nil

            if PortablePins.Provider and PortablePins.Provider.RefreshAllData then
                PortablePins.Provider:RefreshAllData()
            end
            return
        end
    end

    if attempt < 6 then
        C_Timer.After(1, function()
            CapturePendingTeleport(attempt + 1, generation)
        end)
    else
        pendingTeleportSpellID = nil
    end
end

local learnFrame = CreateFrame("Frame", ADDON_NAME .. "MapPinLearningFrame")
learnFrame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
learnFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
learnFrame:SetScript("OnEvent", function(_, event, unitTarget, castGUID, spellID)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if unitTarget ~= "player" then return end

        local isTeleport, entry
        if PortablePins.IsMageTeleportSpell then
            isTeleport, entry = PortablePins:IsMageTeleportSpell(spellID)
        end
        if not isTeleport then return end

        pendingTeleportSpellID = (entry and entry.tid) or spellID
        learnGeneration = learnGeneration + 1
        local generation = learnGeneration
        C_Timer.After(1.5, function()
            CapturePendingTeleport(1, generation)
        end)
        return
    end

    if event == "PLAYER_ENTERING_WORLD" and pendingTeleportSpellID then
        local generation = learnGeneration
        C_Timer.After(0.75, function()
            CapturePendingTeleport(1, generation)
        end)
    end
end)
