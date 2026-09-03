local ADDON_NAME, PortablePins = ...

-- MapCanvas DataProvider using WoW's live Mage travel data.
-- Existing hand-tuned coordinates remain as compatibility hints, but new
-- Teleports/Portals no longer require a CITIES/MAP_OVERRIDES entry.

PortablePins.Provider = CreateFromMixins(MapCanvasDataProviderMixin)

local HEARTHSTONE_SPELL_ID = 8690

-- ==================== MULTI-LEVEL PIN PROJECTION ====================

---@type table<number, table<number, boolean>>
local ancestorCache = {}

---@param mapId number
---@return table<number, boolean>
local function BuildAncestorSet(mapId)
    if ancestorCache[mapId] then
        return ancestorCache[mapId]
    end

    local ancestors = {}
    local current = mapId
    for _ = 1, 25 do
        local info = C_Map.GetMapInfo(current)
        if not info or not info.parentMapID or info.parentMapID == 0 then
            break
        end
        ancestors[info.parentMapID] = true
        current = info.parentMapID
    end

    ancestorCache[mapId] = ancestors
    return ancestors
end

---@type table<number, boolean>
local descendantCache = {}

---@param childMapId number
---@param parentMapId number
---@return boolean
local function IsDescendantOf(childMapId, parentMapId)
    if childMapId == parentMapId then
        return true
    end

    local cacheKey = childMapId * 100000 + parentMapId
    if descendantCache[cacheKey] ~= nil then
        return descendantCache[cacheKey]
    end

    local ancestors = BuildAncestorSet(childMapId)
    local result = ancestors[parentMapId] or false
    descendantCache[cacheKey] = result
    return result
end

local function NormalizeCoord(v)
    v = tonumber(v)
    if not v then return nil end
    if v > 1.01 then return v / 100 end
    return v
end

---@param entryMapId number
---@param entryX number
---@param entryY number
---@param targetMapId number
---@return number|nil
---@return number|nil
local function TransformCoordinates(entryMapId, entryX, entryY, targetMapId)
    if not entryMapId or not targetMapId then return nil, nil end

    entryX = NormalizeCoord(entryX)
    entryY = NormalizeCoord(entryY)
    if not entryX or not entryY then return nil, nil end

    if entryMapId == targetMapId then
        return entryX, entryY
    end

    if IsDescendantOf(entryMapId, targetMapId) then
        local minX, maxX, minY, maxY = C_Map.GetMapRectOnMap(entryMapId, targetMapId)
        if minX and maxX and minY and maxY then
            return minX + entryX * (maxX - minX), minY + entryY * (maxY - minY)
        end
    end

    if IsDescendantOf(targetMapId, entryMapId) then
        local minX, maxX, minY, maxY = C_Map.GetMapRectOnMap(targetMapId, entryMapId)
        if minX and maxX and minY and maxY then
            local width, height = maxX - minX, maxY - minY
            if width > 0 and height > 0 then
                local projX = (entryX - minX) / width
                local projY = (entryY - minY) / height
                if projX >= -0.05 and projX <= 1.05 and projY >= -0.05 and projY <= 1.05 then
                    return projX, projY
                end
            end
        end
    end

    -- Cross-tree fallback. Some world/continent maps do not expose a complete
    -- parent chain, while world-position conversion can still translate them.
    if C_Map.GetWorldPosFromMapPos and C_Map.GetMapPosFromWorldPos and CreateVector2D then
        local continentID, worldPos = C_Map.GetWorldPosFromMapPos(entryMapId, CreateVector2D(entryX, entryY))
        if continentID and worldPos then
            local _, mapPos = C_Map.GetMapPosFromWorldPos(continentID, worldPos, targetMapId)
            if mapPos then
                local x, y = mapPos:GetXY()
                if x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
                    return x, y
                end
            end
        end
    end

    return nil, nil
end

-- ==================== LEGACY HINTS ====================
-- Data.lua remains useful as a curated first-run hint for the destinations
-- Portable already knows. It is no longer the authoritative spell list.

local legacyByTeleport = {}
local legacyByPortal = {}

local function RebuildLegacyIndex()
    wipe(legacyByTeleport)
    wipe(legacyByPortal)
    for _, city in ipairs(PortablePins.CITIES or {}) do
        if city.teleport then legacyByTeleport[city.teleport] = city end
        if city.portal then legacyByPortal[city.portal] = city end
    end
end

local function GetLegacyEntry(data)
    if not next(legacyByTeleport) and not next(legacyByPortal) then
        RebuildLegacyIndex()
    end
    return (data.tid and legacyByTeleport[data.tid]) or (data.pid and legacyByPortal[data.pid])
end

-- ==================== AUTOMATIC MAP RESOLUTION ====================
-- For brand-new Blizzard destinations we try to match the localized travel
-- destination name to WoW's localized map names. The first successful Teleport
-- later replaces this approximation with the actual learned arrival position.

local mapCandidates = nil
local resolvedDestinationMaps = {}

local function CleanName(text)
    if type(text) ~= "string" then return nil end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    return text ~= "" and text or nil
end

local function NormalizeName(text)
    text = CleanName(text)
    if not text then return nil end
    text = string.lower(text)
    text = text:gsub("[%s%p]+", "")
    return text ~= "" and text or nil
end

local function AddCandidate(list, seen, info)
    if not info or not info.mapID or seen[info.mapID] then return end
    if not info.name or info.name == "" then return end
    seen[info.mapID] = true
    list[#list + 1] = {
        mapID = info.mapID,
        name = info.name,
        normalized = NormalizeName(info.name),
        mapType = info.mapType,
    }
end

local function BuildMapCandidates()
    if mapCandidates then return mapCandidates end

    local list, seen = {}, {}
    local root = C_Map.GetMapInfo and C_Map.GetMapInfo(946) or nil
    AddCandidate(list, seen, root)

    local children = {}
    if C_Map.GetMapChildrenInfo then
        local ok, result = pcall(C_Map.GetMapChildrenInfo, 946, nil, true)
        if ok and type(result) == "table" then children = result end
    end
    for _, info in ipairs(children) do
        AddCandidate(list, seen, info)
    end

    -- Also seed maps already present in the compatibility data. This covers a
    -- few special/legacy maps that are not always returned as normal cosmic-map
    -- descendants on every client state.
    for _, city in ipairs(PortablePins.CITIES or {}) do
        if city.mapID then AddCandidate(list, seen, C_Map.GetMapInfo(city.mapID)) end
        if PortablePins.MAP_OVERRIDES and PortablePins.MAP_OVERRIDES[city.city] then
            for mapID in pairs(PortablePins.MAP_OVERRIDES[city.city]) do
                AddCandidate(list, seen, C_Map.GetMapInfo(mapID))
            end
        end
    end

    mapCandidates = list
    return mapCandidates
end

local function ResolveDestinationMap(data)
    local cacheKey = data.tid or data.pid or data.destinationKey or data.name
    if cacheKey and resolvedDestinationMaps[cacheKey] ~= nil then
        return resolvedDestinationMaps[cacheKey] or nil
    end

    local wanted = NormalizeName(data.name)
    if not wanted then
        if cacheKey then resolvedDestinationMaps[cacheKey] = false end
        return nil
    end

    local bestMapID, bestScore = nil, -1
    for _, candidate in ipairs(BuildMapCandidates()) do
        local mapName = candidate.normalized
        if mapName then
            local score = -1
            if mapName == wanted then
                score = 1000
            elseif #mapName >= 4 and #wanted >= 4 then
                if wanted:find(mapName, 1, true) or mapName:find(wanted, 1, true) then
                    score = 650 - math.abs(#wanted - #mapName)
                end
            end

            if score >= 0 then
                if C_Map.IsCityMap and C_Map.IsCityMap(candidate.mapID) then
                    score = score + 80
                elseif Enum and Enum.UIMapType and candidate.mapType == Enum.UIMapType.Zone then
                    score = score + 20
                end

                if score > bestScore then
                    bestScore = score
                    bestMapID = candidate.mapID
                end
            end
        end
    end

    if cacheKey then resolvedDestinationMaps[cacheKey] = bestMapID or false end
    return bestMapID
end

local function GetManualCoordinates(legacy, displayName, mapId)
    local coords = PortablePinsDB and PortablePinsDB.coords
    if not coords then return nil, nil end

    local keys = {
        legacy and legacy.city,
        displayName,
    }
    for _, key in ipairs(keys) do
        if key and coords[key] and coords[key][mapId] and coords[key][mapId].x then
            return coords[key][mapId].x, coords[key][mapId].y
        end
    end
    return nil, nil
end

local function GetLearnedCoordinates(data, mapId)
    if not data.tid or data.tid == HEARTHSTONE_SPELL_ID then return nil, nil end
    local learned = PortablePinsDB and PortablePinsDB.learned and PortablePinsDB.learned[data.tid]
    if not learned or not learned.mapID or learned.x == nil or learned.y == nil then
        return nil, nil
    end
    return TransformCoordinates(learned.mapID, learned.x, learned.y, mapId)
end

local function GetCoordinatesForData(data, mapId)
    local legacy = GetLegacyEntry(data)
    local displayName = data.name or (legacy and legacy.city) or "Unknown"

    -- 1) Exact position learned automatically after the player actually used
    --    this Teleport. This continually self-corrects if Blizzard moves it.
    local x, y = GetLearnedCoordinates(data, mapId)
    if x and y then return x, y end

    -- 2) Preserve old user overrides, if any.
    x, y = GetManualCoordinates(legacy, displayName, mapId)
    if x and y then return x, y end

    -- 3) Keep the old hand-tuned per-map corrections as compatibility hints.
    if legacy and PortablePins.MAP_OVERRIDES and PortablePins.MAP_OVERRIDES[legacy.city] then
        local override = PortablePins.MAP_OVERRIDES[legacy.city][mapId]
        if override then return override.x, override.y end
    end

    -- 4) Existing Portable base position.
    if legacy and legacy.mapID and legacy.x and legacy.y then
        x, y = TransformCoordinates(legacy.mapID, legacy.x, legacy.y, mapId)
        if x and y then return x, y end
    end

    -- 5) Brand-new destination: resolve its map by WoW's localized map name and
    --    use the center until the first real Teleport teaches us the exact spot.
    local destinationMapID = ResolveDestinationMap(data)
    if destinationMapID then
        x, y = TransformCoordinates(destinationMapID, 0.5, 0.5, mapId)
        if x and y then return x, y end
    end

    return nil, nil
end

-- ==================== PROVIDER ====================

function PortablePins.Provider:RemoveAllData()
    if self:GetMap() and PortablePins.PIN_TEMPLATE then
        self:GetMap():RemoveAllPinsByTemplate(PortablePins.PIN_TEMPLATE)
    end
end

function PortablePins.Provider:RefreshAllData(fromOnShow)
    if not self:GetMap() then return end

    self:RemoveAllData()

    if not (PortablePinsDB and PortablePinsDB.showPortals) then return end

    if PortablePins.EnsurePinPoolRegistered and not PortablePins:EnsurePinPoolRegistered() then
        return
    end

    local mapId = self:GetMap():GetMapID()
    if not mapId then return end

    local faction = UnitFactionGroup("player") or "Alliance"
    local spells
    if PortablePins.GetMageSpellTable then
        spells = PortablePins:GetMageSpellTable(faction)
    else
        spells = faction == "Horde" and PortablePins.hSpell or PortablePins.aSpell
    end

    for _, data in ipairs(spells or {}) do
        local individualPinEnabled = true
        if data and PortablePins.IsDestinationMapPinVisible then
            individualPinEnabled = PortablePins:IsDestinationMapPinVisible(data, faction)
        end

        if data and data.tid ~= HEARTHSTONE_SPELL_ID and individualPinEnabled then
            local teleportID = data.tid
            local portalID = data.pid
            local hasTeleport = teleportID and IsSpellKnown(teleportID) or false
            local hasPortal = portalID and IsSpellKnown(portalID) or false

            if hasTeleport or hasPortal then
                local x, y = GetCoordinatesForData(data, mapId)
                x, y = NormalizeCoord(x), NormalizeCoord(y)

                if x and y then
                    self:GetMap():AcquirePin(PortablePins.PIN_TEMPLATE, {
                        x = x,
                        y = y,
                        teleport = teleportID,
                        portal = portalID,
                        city = data.name or "Unknown",
                    })
                end
            end
        end
    end
end

function PortablePins.Provider:OnShow()
    self:RefreshAllData(true)
end
