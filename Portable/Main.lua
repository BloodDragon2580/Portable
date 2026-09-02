local myName, me = ...
local L = me.L

-- Bindings
BINDING_HEADER_Portable = L["Portable"]
BINDING_NAME_PortableToggle = L["Toggle Frame"]

--	Default values for all options.
local defaults = {
	profile = {
		-- Modern UI
		modernScale = 1.0,
		modernWidth = 980,
		modernColumns = 5,
		modernShowHints = true,

		-- Spell ordering
		learnOrder = false,
		allianceCounter = { 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 },
		hordeCounter =  { 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 },
		allianceSpellOrder = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19 },
		hordeSpellOrder =  { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19 },

		-- General
		keyEscape = true,
		PortableMiniMapButton = { hide = false, minimapPos = 180 },
	},
}

-- Alliance Portal/Teleport Spell IDs + Friendly Names
me.aSpell = {}
me.aSpell = {
	{ pid = 10059, tid = 3561, name = L["Stormwind"] }, --1
	{ pid = 11416, tid = 3562, name = L["Ironforge"] },	--2
	{ pid = 11419, tid = 3565, name = L["Darnassus"] },	--3
	{ pid = 32266, tid = 32271, name = L["Exodar"] }, --4
	{ pid = 49360, tid = 49359, name = L["Theramore"] },	--5
	{ pid = 33691, tid = 33690, name = L["Shattrath"] },	--6
	{ pid = 53142, tid = 53140, name = L["Dalaran - Northrend"] },	--7
	{ pid = 88345, tid = 88342, name = L["Tol Barad"] },	--8
	{ pid = 132620, tid = 132621, name = L["Vale of Eternal Blossoms"] },	--9
	{ pid = 176246, tid = 176248, name = L["Stormshield"] },	--10
	{ pid = 224871, tid = 224869, name = L["Dalaran - Broken Isles"] },	--11
	{ pid = 193759, tid = 193759, name = L["Hall of the Guardian"] },	--12
	{ pid = 281400, tid = 281403, name = L["Boralus"] },	--13
	{ pid = 344597, tid = 344587, name = L["Oribos"] },	--14
	{ pid = 395289, tid = 395277, name = L["Valdrakken"] },	--15
	{ pid = 446534, tid = 446540, name = L["Dornogal"] },	--16
	{ pid = 120146, tid = 120145, name = L["Old Dalaran"] },	--17
	{ pid = 1259194, tid = 1259190, name = L["Silvermoon City"] },	--18 (Midnight)
	{ pid = 8690, tid = 8690, name = L["Hearthstone"] },	--19
}

-- Horde Portal/Teleport Spell ID's + Friendly Names
me.hSpell = {}
me.hSpell = {
	{ pid = 11417, tid = 3567, name = L["Orgrimmar"] },	--1
	{ pid = 11418, tid = 3563, name = L["Undercity"] },	--2
	{ pid = 11420, tid = 3566, name = L["Thunder Bluff"] },	--3
	{ pid = 32267, tid = 32272, name = L["Old Silvermoon City"] },	--4
	{ pid = 49361, tid = 49358, name = L["Stonard"] },	--5
	{ pid = 35717, tid = 35715, name = L["Shattrath"] },	--6
	{ pid = 53142, tid = 53140, name = L["Dalaran - Northrend"] },	--7
	{ pid = 88346, tid = 88344, name = L["Tol Barad"] },	--8
	{ pid = 132626, tid = 132627, name = L["Vale of Eternal Blossoms"] },	--9
	{ pid = 176244, tid = 176242, name = L["Warspear"] },	--10
	{ pid = 224871, tid = 224869, name = L["Dalaran - Broken Isles"] },	--11
	{ pid = 193759, tid = 193759, name = L["Hall of the Guardian"] },	--12
	{ pid = 281402, tid = 281404, name = L["Dazaralor"] },	--13
	{ pid = 344597, tid = 344587, name = L["Oribos"] },	--14
	{ pid = 395289, tid = 395277, name = L["Valdrakken"] },	--15
	{ pid = 446534, tid = 446540, name = L["Dornogal"] },	--16
	{ pid = 120146, tid = 120145, name = L["Old Dalaran"] },	--17
	{ pid = 1259194, tid = 1259190, name = L["Silvermoon City"] },	--18 (Midnight)
	{ pid = 8690, tid = 8690, name = L["Hearthstone"] },	--19	
}

-- The regular Hearthstone is the only item intentionally supported by Portable.
-- Hearthstone item: 6948 (spell ID 8690 is used only to identify the special button).

-- Local Variables
local HEARTHSTONEID = 8690		-- Spell ID used to identify hearthstone special button
local ITEM_HEARTHSTONE = 6948	-- Item ID for the Hearthstone

me.MAX_BUTTONS = #(me.aSpell)

-- Count real mage destinations from the data itself. Do not derive the grid
-- height from an old button count, because the Hearthstone is a separate
-- utility and must never reserve a phantom destination row.
function me:GetMageDestinationCount()
	local count = 0
	for _, data in ipairs(me.aSpell or {}) do
		if data and data.tid ~= HEARTHSTONEID then
			count = count + 1
		end
	end
	return count
end

me.MAX_DESTINATIONS = me:GetMageDestinationCount()
me.HEARTHSTONE_INDEX = me.MAX_BUTTONS


--[[
	Event Handling Frame.
]]--
me.EventFrame = CreateFrame("Frame", myName.."EventFrame", UIParent)
local Event = me.EventFrame
Event:Hide()
Event:SetScript("OnEvent", function(self, event, ...)
	if (self[event]) then
		self[event](self, ...)
	end
end)
Event:RegisterEvent("ADDON_LOADED")

--[[
	Event: AddOn Loaded
		Initialize the Options Database and Call the Config function (separate lua file)
]]--
function Event:ADDON_LOADED(addonName)
	if (addonName ~= myName) then return end
	Event:UnregisterEvent("ADDON_LOADED")	-- Don't care about other addon being loaded
	
	-- Initialize our Options into the AceDB library
	me.db = LibStub("AceDB-3.0"):New(myName.."DB", defaults, true)

	-- Defensive fix for users upgrading from older versions:
	-- ensure learning counters exist for all buttons (MAX_BUTTONS).
	-- (AceDB keeps old saved tables and will not automatically extend array parts.)
	if (me.db and me.db.profile) then
		local function ensureCounter(tbl)
			if (type(tbl) ~= "table") then return nil end
			for i = 1, (me.MAX_BUTTONS or 18) do
				if (tbl[i] == nil) then tbl[i] = 0 end
			end
			return tbl
		end
		me.db.profile.allianceCounter = ensureCounter(me.db.profile.allianceCounter) or { }
		me.db.profile.hordeCounter = ensureCounter(me.db.profile.hordeCounter) or { }
	end

-- Ensure spell order tables include all buttons (MAX_BUTTONS). Older profiles may be short.
local function ensureOrder(tbl)
	if (type(tbl) ~= "table") then return nil end
	local seen = {}
	for i = 1, #tbl do
		local v = tbl[i]
		if (type(v) == "number") then seen[v] = true end
	end
	for i = 1, (me.MAX_BUTTONS or #tbl) do
		if (not seen[i]) then
			tbl[#tbl + 1] = i
			seen[i] = true
		end
	end
	while (#tbl > (me.MAX_BUTTONS or #tbl)) do
		table.remove(tbl)
	end

	-- The Hearthstone is a fixed utility button in the footer, not a sortable
	-- mage destination. Keep its data index at the end of old/new profiles so
	-- the 18 real mage destinations always form a contiguous grid.
	local hearthstoneIndex = me.HEARTHSTONE_INDEX or me.MAX_BUTTONS
	if hearthstoneIndex then
		for i = #tbl, 1, -1 do
			if tbl[i] == hearthstoneIndex then table.remove(tbl, i) end
		end
		tbl[#tbl + 1] = hearthstoneIndex
	end
	return tbl
end
me.db.profile.allianceSpellOrder = ensureOrder(me.db.profile.allianceSpellOrder) or {}
me.db.profile.hordeSpellOrder = ensureOrder(me.db.profile.hordeSpellOrder) or {}

	
	-- When changes to the profile happen, update appearance options
	local function doUpdate() me:UpdateOptions(); me:UpdateUI_ButtonActions(); end
	me.db:RegisterCallback("OnNewProfile", doUpdate)
	me.db:RegisterCallback("OnProfileChanged", doUpdate)
	me.db:RegisterCallback("OnProfileReset", doUpdate)
	
	-- Create the UI
	me:CreateUI()
	
	-- Initialize our Options UI
	me.Options:Initialize()
	
	-- Update any appearance options used by the Add-on
	me:UpdateOptions()

	-- Data Broker
	me:CreateUI_Broker()

	-- Minimap-Icon für Magier registrieren/anzeigen
	me:Minimap_Register()

	-- Info
	me:print(format(L["Version |cffffff00%s |cff00ff00Loaded|r.  Use |cffffff00%s|r to Toggle UI |cffa0a0a0(or use a Key Binding)|r, |cffffff00%s %s|r for Command List."], me:GetAddOnInfo("Version"), L["/portable"], L["/portable"], L["help"]))
end

--[[
	Callback of the AceDB profile changes.
	Used to update graphical alterations to the UI.
]]--
function me:UpdateOptions()
	me.UpdateUI()
end

--[[ ==========================================================================
	Modern UI
	The complete visual layer is implemented in ModernUI.lua.
	The legacy artwork-based frame/button implementation was removed in 22.0.
========================================================================== ]]--

--[[ ==========================================================================
	Helpers
========================================================================== ]]--


-- Set the Spell Order to the Learning Spell Order
function me:Helper_LearnOrder(faction)
	local n, k, total
	local order = {}
	local neworder = {}
	local sorted = {}
	local used = {}
	
	if (faction == "alliance") then
		-- Sort the array by highest number of click count to lowest
		total = me.MAX_DESTINATIONS or (#(defaults.profile.allianceSpellOrder) - 1)
		for n = 1, total do
			order[n] = me.db.profile.allianceCounter[n]
			sorted[n] = order[n]
			used[n] = false
		end
		sort(sorted, function(a,b) return a>b end)
		
		-- figure out which key goes to which number
		for n = 1, total do
			for k = 1, total do
				if (sorted[n] == order[k]) and (used[k] == false) then
					neworder[n] = k
					used[k] = true
					break
				end
			end
		end
		
		-- Set the new spell order
		for n = 1, total do
			me.db.profile.allianceSpellOrder[n] = neworder[n]
		end
		me.db.profile.allianceSpellOrder[total + 1] = me.HEARTHSTONE_INDEX or me.MAX_BUTTONS
		
	elseif (faction == "horde") then
		-- Sort the array by highest number of click count to lowest
		total = me.MAX_DESTINATIONS or (#(defaults.profile.hordeSpellOrder) - 1)
		for n = 1, total do
			order[n] = me.db.profile.hordeCounter[n]
			sorted[n] = order[n]
			used[n] = false
		end
		sort(sorted, function(a,b) return a>b end)
		
		-- figure out which key goes to which number
		for n = 1, total do
			for k = 1, total do
				if (sorted[n] == order[k]) and (used[k] == false) then
					neworder[n] = k
					used[k] = true
					break
				end
			end
		end
		
		-- Set the new spell order
		for n = 1, total do
			me.db.profile.hordeSpellOrder[n] = neworder[n]
		end
		me.db.profile.hordeSpellOrder[total + 1] = me.HEARTHSTONE_INDEX or me.MAX_BUTTONS
		
	else
		me:print("error", L["Invalid Faction in Helper_LearnOrder"])
	end
end

-- Reset the Learning Spell Order
function me:Helper_ResetLearning(faction)
	local n, total
	if (faction == "alliance") then
		total = #(defaults.profile.allianceCounter)
		for n = 1, total do
			me.db.profile.allianceCounter[n] = defaults.profile.allianceCounter[n]
		end
	elseif (faction == "horde") then
		total = #(defaults.profile.hordeCounter)
		for n = 1, total do
			me.db.profile.hordeCounter[n] = defaults.profile.hordeCounter[n]
		end
	elseif (faction == "both") then
		total = #(defaults.profile.allianceCounter)
		for n = 1, total do
			me.db.profile.allianceCounter[n] = defaults.profile.allianceCounter[n]
			me.db.profile.hordeCounter[n] = defaults.profile.hordeCounter[n]
		end
	else
		me:print("error", L["Invalid Faction in Helper_ResetLearning."])
	end
end

-- Reset a Faction's Spell Order
function me:Helper_ResetOrder(faction)
	local n, total
	if (faction == "alliance") then
		total = #(defaults.profile.allianceSpellOrder)
		for n = 1, total do
			me.db.profile.allianceSpellOrder[n] = defaults.profile.allianceSpellOrder[n]
		end
	elseif (faction == "horde") then
		total = #(defaults.profile.hordeSpellOrder)
		for n = 1, total do
			me.db.profile.hordeSpellOrder[n] = defaults.profile.hordeSpellOrder[n]
		end
	elseif (faction == "both") then
		total = #(defaults.profile.allianceSpellOrder)
		for n = 1, total do
			me.db.profile.allianceSpellOrder[n] = defaults.profile.allianceSpellOrder[n]
			me.db.profile.hordeSpellOrder[n] = defaults.profile.hordeSpellOrder[n]
		end
	else
		me:print("error", L["Invalid Faction in Helper_ResetOrder."])
	end
end

-- Portable intentionally supports only one item: the regular Hearthstone.
function me:Helper_HasHearthstone()
	local bag, slot
	for bag = 0, NUM_BAG_SLOTS do
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			if (C_Container.GetContainerItemID(bag, slot)) == ITEM_HEARTHSTONE then
				return true
			end
		end
	end
	return false
end


-- Show the Configuration
function me:Helper_ShowConfig()
	-- Dragonflight+ Settings API expects a numeric categoryID (or category object).
	-- Our option panels are registered via AceConfigDialog:AddToBlizOptions, and we
	-- store the returned IDs in me.Options.categoryIDs (see Options.lua).
	local ids = me.Options and me.Options.categoryIDs
	local subID = ids and ids.frame
	local mainID = ids and ids.main

	-- By selecting a sub-category first, the Options Tree will be open when we select the main category.
	if subID then
		Settings.OpenToCategory(subID)
	else
		-- Fallback: try opening by addon title (works on some clients / older API)
		Settings.OpenToCategory(me:GetAddOnInfo("Title"))
	end

	-- Select the main category (which is setup as an About frame)
	if mainID then
		Settings.OpenToCategory(mainID)
	else
		Settings.OpenToCategory(me:GetAddOnInfo("Title"))
	end
end

-- Enable/Disable close with ESCape key
function me:Helper_EscapeToClose()
	if (me.db.profile.keyEscape) then		-- Enable ESCape
		-- Only add use to the Special Frames if we're not already there
		local i = me:Helper_IsSpecialFrame()
		if (not i) then
			tinsert(UISpecialFrames, me.ui:GetName())
		end
	else	-- Disable ESCape
		-- Find and remove us from the Special Frames
		local i = me:Helper_IsSpecialFrame()
		if (i) then
			tremove(UISpecialFrames, i)
		end
	end
end
function me:Helper_IsSpecialFrame()
	local n, name = 0, me.ui:GetName()
	for n = 1, #(UISpecialFrames) do
		if (UISpecialFrames[n] == name) then
			return n
		end
	end
	return nil
end

-- Widget handlers are implemented in ModernUI.lua.

--[[ ==========================================================================
	Simple Command Line
========================================================================== ]]--
SlashCmdList["PORTABLE"] = function(command)
	if (command) and (command ~= "") then
		if (command == L["config"]) then
			me:Helper_ShowConfig()
		elseif (command == L["sort"]) then
			me:ShowReorderUI(strlower(UnitFactionGroup("player")))
		elseif (command == L["show"]) then
			if (not me.ui:IsVisible()) then me.ui:Show() end
		elseif (command == L["hide"]) then
			if (me.ui:IsVisible()) then me.ui:Hide() end
		elseif (command == L["showminimapbutton"]) then
			me.db.profile.PortableMiniMapButton = me.db.profile.PortableMiniMapButton or {}
			me.db.profile.PortableMiniMapButton.hide = false
			me:UpdateMinimapVisibility()
		elseif (command == L["hideminimapbutton"]) then
			me.db.profile.PortableMiniMapButton = me.db.profile.PortableMiniMapButton or {}
			me.db.profile.PortableMiniMapButton.hide = true
			me:UpdateMinimapVisibility()
		elseif (command == L["toggle"]) then
			if (me.ui:IsVisible()) then me.ui:Hide() else me.ui:Show() end
		elseif (command == L["help"]) or (command == L["?"]) then
			me:Slash_Help()
		else
			me:print("warning", format(L["|cffffffffInvalid Command |cffffff00\"|cffff8800%s|cffffff00\"|r."], command))
		end
	else
		if (me.ui:IsVisible()) then me.ui:Hide() else me.ui:Show() end
	end
end
SLASH_PORTABLE1 = L["/portable"]


function me:Slash_Help()
	me:print(format(L["Usage: |cffffff00%s |cffff8800[command]"], L["/portable"]))
	me:print(L["|cff00ff00No command will toggle the Portable UI."])
	me:print(L["Optional Commands:"])
	me:print(format(L["    |cffff8800%s|r : Show the Portable Configuration UI."], L["config"]))
	me:print(format(L["    |cffff8800%s|r : Show the Portable UI."], L["show"]))
	me:print(format(L["    |cffff8800%s|r : Hide the Portable UI."], L["hide"]))
	me:print(format(L["    |cffff8800%s|r : Show Portable Minimap."], L["showminimapbutton"]))
	me:print(format(L["    |cffff8800%s|r : Hide Portable Minimap."], L["hideminimapbutton"]))
	me:print(format(L["    |cffff8800%s|r : Toggle the Portable UI."], L["toggle"]))
	me:print(format(L["    |cffff8800%s|r : Show the Manage Spell Order UI for %s."], L["sort"], UnitFactionGroup("player")))
	me:print(format(L["    |cffff8800%s|r : Show usage and command list."], L["help"]))
end
