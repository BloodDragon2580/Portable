local _, me = ...
local L = me.L

-- Portable 24.1 visibility/settings strings.
-- English is the fallback for all locales; German is kept fully translated.
local EN = {
    ["Destinations"] = "Destinations",
    ["Travel & Map Pins"] = "Travel & Map Pins",
    ["Destination Visibility"] = "Destination Visibility",
    ["Choose which Mage destinations are shown in Portable and on the world map."] = "Choose which Mage destinations are shown in Portable and on the world map.",
    ["World Map Pins"] = "World Map Pins",
    ["Show all Mage travel pins on the world map."] = "Show all Mage travel pins on the world map.",
    ["Show in Portable"] = "Show in Portable",
    ["Show this destination in the Portable travel window."] = "Show this destination in the Portable travel window.",
    ["Show map pin"] = "Show map pin",
    ["Show this destination as a pin on the world map."] = "Show this destination as a pin on the world map.",
    ["Reset visibility"] = "Reset visibility",
    ["Show every destination in Portable and re-enable every individual map pin."] = "Show every destination in Portable and re-enable every individual map pin.",
    ["No destinations enabled"] = "No destinations enabled",
    ["Enable destinations in Portable Settings > Destinations."] = "Enable destinations in Portable Settings > Destinations.",
    ["Current faction: %s"] = "Current faction: %s",
}

local DE = {
    ["Destinations"] = "Ziele",
    ["Travel & Map Pins"] = "Reiseziele & Karten-Pins",
    ["Destination Visibility"] = "Sichtbarkeit der Reiseziele",
    ["Choose which Mage destinations are shown in Portable and on the world map."] = "Lege fest, welche Magier-Reiseziele in Portable und auf der Weltkarte angezeigt werden.",
    ["World Map Pins"] = "Weltkarten-Pins",
    ["Show all Mage travel pins on the world map."] = "Zeigt die aktivierten Magier-Reiseziele als Pins auf der Weltkarte an.",
    ["Show in Portable"] = "In Portable anzeigen",
    ["Show this destination in the Portable travel window."] = "Zeigt dieses Reiseziel im Portable-Fenster an.",
    ["Show map pin"] = "Karten-Pin anzeigen",
    ["Show this destination as a pin on the world map."] = "Zeigt dieses Reiseziel als Pin auf der Weltkarte an.",
    ["Reset visibility"] = "Sichtbarkeit zurücksetzen",
    ["Show every destination in Portable and re-enable every individual map pin."] = "Zeigt wieder alle Reiseziele in Portable an und aktiviert alle einzelnen Karten-Pins.",
    ["No destinations enabled"] = "Keine Reiseziele aktiviert",
    ["Enable destinations in Portable Settings > Destinations."] = "Aktiviere Reiseziele unter Portable Einstellungen > Ziele.",
    ["Current faction: %s"] = "Aktuelle Fraktion: %s",
}

for key, value in pairs(EN) do
    L[key] = value
end

if GetLocale() == "deDE" then
    for key, value in pairs(DE) do
        L[key] = value
    end
end
