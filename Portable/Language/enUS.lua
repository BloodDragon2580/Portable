--[[ ==========================================================================
	© Feyawen Ariana 2007-2015
		If you use my code, please give me credit.
		
		
	enUS - English (United States)
	
	All English language clients return "enUS" now, so we don't need to check
	for "enGB" (English - Great Brittan / United Kingdom) anymore.
	
	The AddOn is written in this language so we don't need this line;
		if (GetLocale() ~= "enUS") then return end
========================================================================== ]]--
local myName, me = ...
local L = me.L

--[[
	Even though the AddOn is written in this language, some text overrides
	can be used as a sort of shorthand which can be useful for long text or
	commonly used text.
		Example;
			L["longText"] = "This is a long string of characters."
		
		In the AddOn, now we can simply use L["longText"] and it will be
		replaced with; This is a long string of characters.
]]--

L[myName] = "|cffd6266cPortable|cff808080: |r"	-- Provide a "friendly name" of our AddOn to prefix any output messages.
L["Show Minimap Icon (Mage only)"] = "Show Minimap Icon (Mage only)"
L["Shows the Portable minimap icon. Only visible for Mages."] = "Shows the Portable minimap icon. Only visible for Mages."

L["PortablePins"] = "|cffd6266cPortablePins|r"
L["Mage Portals"] = "Mage Portals"
L["Map Pin Size"] = "Map Pin Size"
L["Left-Click: %s"] = "Left-Click: %s"
L["Right-Click: %s"] = "Right-Click: %s"
L["Adjust the size of the portal icons on the World Map."] = "Adjust the size of the portal icons on the World Map."
L["Show Map Pins"] = "Show map pins"

L["Old Silvermoon City"] = "Old Silvermoon City"

-- Modern UI (22.0)
L["Mage Travel Network"] = "Mage Travel Network"
L["SETTINGS"] = "SETTINGS"
L["SORT"] = "SORT"
L["READY"] = "READY"
L["LOCKED"] = "LOCKED"
L["L • Teleport   R • Portal"] = "L • Teleport   R • Portal"
L["L • Portal   R • Teleport"] = "L • Portal   R • Teleport"
L["L/R • Hearthstone"] = "L/R • Hearthstone"
L["Solo mode: Left-click Teleport • Right-click Portal"] = "Solo mode: Left-click Teleport • Right-click Portal"
L["Group mode: Left-click Portal • Right-click Teleport"] = "Group mode: Left-click Portal • Right-click Teleport"
L["Left/Right Click: Hearthstone"] = "Left/Right Click: Hearthstone"
L["Hearthstone not found in your bags."] = "Hearthstone not found in your bags."
L["Unknown spell"] = "Unknown spell"
L["Appearance"] = "Appearance"
L["Modern Interface"] = "Modern Interface"
L["UI Scale"] = "UI Scale"
L["Changes the size of the Portable window."] = "Changes the size of the Portable window."
L["Cards per row"] = "Cards per row"
L["Changes how many destinations are displayed in each row."] = "Changes how many destinations are displayed in each row."
L["Show click hints"] = "Show click hints"
L["Shows the left/right mouse action at the bottom of each destination card."] = "Shows the left/right mouse action at the bottom of each destination card."
L["Destination Order"] = "Destination Order"
L["Open Spell Order"] = "Open Spell Order"
L["Drag and drop destinations to change their order."] = "Drag and drop destinations to change their order."
L["Learn frequently used order"] = "Learn frequently used order"
L["Automatically moves frequently used destinations toward the front."] = "Automatically moves frequently used destinations toward the front."
L["Reset order"] = "Reset order"
L["General"] = "General"
L["Close with Escape"] = "Close with Escape"
L["Allows the Portable window to be closed with the Escape key."] = "Allows the Portable window to be closed with the Escape key."
L["Spell and item icons are loaded automatically from the WoW client. No destination artwork has to be maintained manually."] = "Spell and item icons are loaded automatically from the WoW client. No destination artwork has to be maintained manually."
L["Profiles"] = "Profiles"
L["Left-Click to Toggle Main Frame."] = "Left-Click to Toggle Main Frame."
L["Right-Click for Options."] = "Right-Click for Options."

L["Window width"] = "Window width"
L["Set the preferred width of the Portable window. You can also drag the resize grip in the bottom-right corner."] = "Set the preferred width of the Portable window. You can also drag the resize grip in the bottom-right corner."
L["Drag to resize Portable"] = "Drag to resize Portable"
