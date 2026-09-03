local ADDON_NAME = ...

--[[
    Portable settings layout safety net (24.3)
    ------------------------------------------
    Options.lua now defines full-width controls directly. This file remains as
    a small compatibility safety net for dynamically registered option tables
    such as Destinations and Profiles.
]]

local function ForceFullWidthRecursive(option)
    if type(option) ~= "table" then return end

    if option.type ~= "group" and option.type ~= "header" then
        option.width = "full"
    elseif option.type == "group" and option.inline then
        option.width = "full"
    end

    if type(option.args) == "table" then
        for _, child in pairs(option.args) do
            ForceFullWidthRecursive(child)
        end
    end
end

local function ApplyTo(appName)
    local registry = LibStub("AceConfigRegistry-3.0", true)
    if not registry or not registry.GetOptionsTable then return false end

    local ok, root = pcall(registry.GetOptionsTable, registry, appName)
    if not ok or type(root) ~= "table" then return false end

    ForceFullWidthRecursive(root)
    if registry.NotifyChange then registry:NotifyChange(appName) end
    return true
end

local attempts = 0
local function TryApplyAll()
    attempts = attempts + 1
    local mainReady = ApplyTo(ADDON_NAME)
    local destinationsReady = ApplyTo(ADDON_NAME .. "DestinationVisibility")

    -- The destination table is registered separately and can appear a fraction
    -- later than the main table. Retry briefly so both are covered.
    if (not mainReady or not destinationsReady) and attempts < 20 then
        C_Timer.After(0.10, TryApplyAll)
    end
end

local frame = CreateFrame("Frame", ADDON_NAME .. "SettingsLayoutEventFrame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(_, event, addonName)
    if event == "ADDON_LOADED" and addonName ~= ADDON_NAME then return end
    attempts = 0
    C_Timer.After(0, TryApplyAll)
end)
