local myName, me = ...
local L = me.L

me.Options = {}

local function Rebuild()
    me:UpdateOptions()
    me:UpdateUI_ButtonActions()
end

-- AceConfig normally packs multiple controls into one row when no explicit
-- width is supplied. That clips longer localized labels (German, French,
-- Russian, etc.). Portable deliberately uses one full-width row per setting so
-- every supported locale remains readable.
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

local options = {
    type = "group",
    args = {
        about = {
            order = 0,
            type = "group",
            name = L["About"],
            args = {
                title = {
                    order = 1,
                    type = "description",
                    name = "|cffff4f8bPortable|r  |cff8993a8"..L["Mage Travel Network"].."|r\n",
                    fontSize = "large",
                    width = "full",
                },
                info = {
                    order = 2,
                    type = "description",
                    name = string.format("|cffc7ccda%s|r |cffffffff%s|r    |cffc7ccda%s|r |cffffffff%s|r\n\n%s",
                        L["Version"], me:GetAddOnInfo("Version") or "?",
                        L["Author"], me:GetAddOnInfo("Author") or "?",
                        L["Spell and item icons are loaded automatically from the WoW client. No destination artwork has to be maintained manually."]
                    ),
                    width = "full",
                },
            },
        },

        appearance = {
            order = 1,
            type = "group",
            name = L["Appearance"],
            args = {
                header = { order = 1, type = "header", name = L["Modern Interface"] },
                scale = {
                    order = 2,
                    type = "range",
                    name = L["UI Scale"],
                    desc = L["Changes the size of the Portable window."],
                    width = "full",
                    min = 0.75, max = 1.35, step = 0.05,
                    get = function() return me.db.profile.modernScale or 1 end,
                    set = function(_, v) me.db.profile.modernScale = v; Rebuild() end,
                },
                width = {
                    order = 3,
                    type = "range",
                    name = L["Window width"],
                    desc = L["Set the preferred width of the Portable window. You can also drag the resize grip in the bottom-right corner."],
                    width = "full",
                    min = 700, max = 1280, step = 10,
                    get = function() return me.db.profile.modernWidth or 980 end,
                    set = function(_, v) me.db.profile.modernWidth = v; Rebuild() end,
                },
                columns = {
                    order = 4,
                    type = "range",
                    name = L["Cards per row"],
                    desc = L["Changes how many destinations are displayed in each row."],
                    width = "full",
                    min = 4, max = 6, step = 1,
                    get = function() return me.db.profile.modernColumns or 5 end,
                    set = function(_, v) me.db.profile.modernColumns = v; Rebuild() end,
                },
                hints = {
                    order = 5,
                    type = "toggle",
                    name = L["Show click hints"],
                    desc = L["Shows the left/right mouse action at the bottom of each destination card."],
                    width = "full",
                    get = function() return me.db.profile.modernShowHints ~= false end,
                    set = function(_, v) me.db.profile.modernShowHints = v; Rebuild() end,
                },
            },
        },

        spells = {
            order = 2,
            type = "group",
            name = L["Spell Order"],
            args = {
                header = { order = 1, type = "header", name = L["Destination Order"] },
                reorder = {
                    order = 2,
                    type = "execute",
                    name = L["Open Spell Order"],
                    desc = L["Drag and drop destinations to change their order."],
                    width = "full",
                    func = function() me:ShowReorderUI(strlower(UnitFactionGroup("player"))) end,
                },
                learning = {
                    order = 3,
                    type = "toggle",
                    name = L["Learn frequently used order"],
                    desc = L["Automatically moves frequently used destinations toward the front."],
                    width = "full",
                    get = function() return me.db.profile.learnOrder end,
                    set = function(_, v) me.db.profile.learnOrder = v; Rebuild() end,
                },
                reset = {
                    order = 4,
                    type = "execute",
                    name = L["Reset order"],
                    width = "full",
                    confirm = true,
                    func = function()
                        me:Helper_ResetOrder("both")
                        me:Helper_ResetLearning("both")
                        Rebuild()
                    end,
                },
            },
        },

        extras = {
            order = 3,
            type = "group",
            name = L["General"],
            args = {
                header = { order = 1, type = "header", name = L["General"] },
                escape = {
                    order = 2,
                    type = "toggle",
                    name = L["Close with Escape"],
                    desc = L["Allows the Portable window to be closed with the Escape key."],
                    width = "full",
                    get = function() return me.db.profile.keyEscape end,
                    set = function(_, v) me.db.profile.keyEscape = v; me:Helper_EscapeToClose() end,
                },
                minimap = {
                    order = 3,
                    type = "toggle",
                    name = L["Show Minimap Icon (Mage only)"],
                    desc = L["Shows the Portable minimap icon. Only visible for Mages."],
                    width = "full",
                    get = function()
                        return not (me.db.profile.PortableMiniMapButton and me.db.profile.PortableMiniMapButton.hide)
                    end,
                    set = function(_, v)
                        me.db.profile.PortableMiniMapButton = me.db.profile.PortableMiniMapButton or {}
                        me.db.profile.PortableMiniMapButton.hide = not v
                        me:UpdateMinimapVisibility()
                    end,
                    disabled = function()
                        local _, class = UnitClass("player")
                        return class ~= "MAGE"
                    end,
                },
            },
        },
    },
}

-- Make the hand-written Portable pages locale-safe before they are registered.
ForceFullWidthRecursive(options)

function me.Options:Initialize()
    options.args.profile = LibStub("AceDBOptions-3.0"):GetOptionsTable(me.db)
    options.args.profile.order = 4
    options.args.profile.name = L["Profiles"]

    -- AceDBOptions creates this page dynamically, so apply the same rule here
    -- as well. This prevents its copy/reset/profile labels from being clipped in
    -- languages with longer text.
    ForceFullWidthRecursive(options.args.profile)

    LibStub("AceConfig-3.0"):RegisterOptionsTable(myName, options)

    local ACD = LibStub("AceConfigDialog-3.0")
    me.Options.categoryIDs = me.Options.categoryIDs or {}

    local visiblePortable = "|cffff4f8bPortable|r"
    local _, mainID = ACD:AddToBlizOptions(myName, visiblePortable, nil, "about")
    local _, appearanceID = ACD:AddToBlizOptions(myName, visiblePortable.." |cff8f98aa•|r "..L["Appearance"], visiblePortable, "appearance")
    local _, spellsID = ACD:AddToBlizOptions(myName, visiblePortable.." |cff8f98aa•|r "..L["Spell Order"], visiblePortable, "spells")
    local _, extrasID = ACD:AddToBlizOptions(myName, visiblePortable.." |cff8f98aa•|r "..L["General"], visiblePortable, "extras")
    local _, profilesID = ACD:AddToBlizOptions(myName, visiblePortable.." |cff8f98aa•|r "..L["Profiles"], visiblePortable, "profile")

    me.Options.categoryIDs.main = mainID
    me.Options.categoryIDs.frame = appearanceID
    me.Options.categoryIDs.appearance = appearanceID
    me.Options.categoryIDs.spells = spellsID
    me.Options.categoryIDs.extras = extrasID
    me.Options.categoryIDs.profiles = profilesID
end
