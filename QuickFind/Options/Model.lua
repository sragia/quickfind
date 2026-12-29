---@class QF
local QF = select(2, ...)

---@class OptionsItem
---@field key string
---@field data table
---@field kind 'entry'|'candidate'
---@field own boolean
---@field fromBags? boolean
---@field byId? number
---@field subName? string

---@class OptionsModel
local model = QF:GetModule('options-model')

-- Item and spell data is requested once per ID
model.requested = {}

local TYPE_NAMES = {
    [QF.LOOKUP_TYPE.SPELL] = 'Spell',
    [QF.LOOKUP_TYPE.TOY] = 'Toy',
    [QF.LOOKUP_TYPE.ITEM] = 'Item',
    [QF.LOOKUP_TYPE.MOUNT] = 'Mount',
    [QF.LOOKUP_TYPE.LUA] = 'Script',
    [QF.LOOKUP_TYPE.HOUSE] = 'House'
}

local function identity(data)
    if data.type == QF.LOOKUP_TYPE.SPELL then
        return data.spellId and 'SPELL:' .. tostring(data.spellId)
    elseif data.type == QF.LOOKUP_TYPE.ITEM or data.type == QF.LOOKUP_TYPE.TOY then
        return data.itemId and 'ITEM:' .. tostring(data.itemId)
    elseif data.type == QF.LOOKUP_TYPE.MOUNT then
        return data.mountName and 'MOUNT:' .. data.mountName
    elseif data.type == QF.LOOKUP_TYPE.HOUSE then
        return data.houseGUID and 'HOUSE:' .. data.houseGUID
    elseif data.type == QF.LOOKUP_TYPE.LUA then
        if data.presetName then
            return 'LUA:' .. data.presetName .. ':' .. tostring(data.presetID)
        end
        return data.id and 'LUA:' .. tostring(data.id)
    end
end

local function isHalfMade(data)
    return not data.type
        or (data.type == QF.LOOKUP_TYPE.SPELL and not data.spellId)
        or ((data.type == QF.LOOKUP_TYPE.ITEM or data.type == QF.LOOKUP_TYPE.TOY) and not data.itemId)
        or (data.type == QF.LOOKUP_TYPE.MOUNT and not data.mountName)
end

local function makeEntry(key, data)
    return { key = key, data = data, kind = 'entry', own = not data.isPreset }
end

local function makeCandidate(data, id)
    return { key = 'candidate:' .. id, data = data, kind = 'candidate', own = not data.isPreset }
end

model.Identity = function (self, data)
    return identity(data)
end

model.TypeName = function (self, data)
    return TYPE_NAMES[data.type] or 'Entry'
end

model.IsHalfMade = function (self, data)
    return isHalfMade(data)
end

model.Invalidate = function (self)
    self.entries = nil
    self.candidates = nil
end

model.GetEntries = function (self)
    if not self.entries then
        self.entries = {}
        for key, data in pairs(QF:getAllSuggestions(nil, nil, true)) do
            table.insert(self.entries, makeEntry(key, data))
        end
    end
    return self.entries
end

local function presetCandidates(add)
    ---@class Presets
    local presets = QF:GetModule('presets')
    for _, preset in ipairs(presets:getAvailable()) do
        if not presets:isEnabled(preset.name) then
            for _, data in pairs(QF.builtPresets[preset.name] or {}) do
                if not presets:isDisabledPreset(preset.name, data.presetID)
                    and not presets:isAddedToData(data.presetID, preset.name) then
                    add(data)
                end
            end
        end
    end
end

local function spellCandidates(add)
    local bank = Enum.SpellBookSpellBank.Player
    local hideLowRanks = QF.IsForever() and not GetCVarBool('ShowAllSpellRanks')
    local function isHidden(spellID)
        return hideLowRanks and not C_ActionBar.IsHighestSpellRank(spellID)
    end
    for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
        local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
        if info and not info.shouldHide and not info.offSpecID then
            for slot = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                local item = C_SpellBook.GetSpellBookItemInfo(slot, bank)
                if item and not item.isPassive and not item.isOffSpec
                    and item.itemType ~= Enum.SpellBookItemType.FutureSpell then
                    if item.itemType == Enum.SpellBookItemType.Spell then
                        if not isHidden(item.actionID) then
                            add({
                                type = QF.LOOKUP_TYPE.SPELL,
                                spellId = item.actionID,
                                name = item.name,
                                icon = item.iconID
                            }, { subName = item.subName })
                        end
                    elseif item.itemType == Enum.SpellBookItemType.Flyout then
                        local _, _, numSlots, isKnown = GetFlyoutInfo(item.actionID)
                        for i = 1, isKnown and numSlots or 0 do
                            local spellID, _, isKnownSlot, spellName = GetFlyoutSlotInfo(item.actionID, i)
                            if isKnownSlot and spellName and spellName ~= '' and not isHidden(spellID) then
                                add({
                                    type = QF.LOOKUP_TYPE.SPELL,
                                    spellId = spellID,
                                    name = spellName,
                                    icon = C_Spell.GetSpellTexture(spellID)
                                })
                            end
                        end
                    end
                end
            end
        end
    end
end

local function bagCandidates(add)
    for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemName and C_Item.GetItemSpell(info.itemID) then
                add({
                    type = QF.LOOKUP_TYPE.ITEM,
                    itemId = info.itemID,
                    name = info.itemName,
                    icon = info.iconFileID
                }, { fromBags = true })
            end
        end
    end
end

model.GetCandidates = function (self)
    if self.candidates then
        return self.candidates
    end

    local seen = {}
    for _, entry in ipairs(self:GetEntries()) do
        local id = identity(entry.data)
        if id then seen[id] = true end
    end

    local candidates = {}
    local function add(data, extra)
        local id = identity(data)
        if not id or seen[id] then return end
        seen[id] = true
        local candidate = makeCandidate(data, id)
        for k, v in pairs(extra or {}) do
            candidate[k] = v
        end
        table.insert(candidates, candidate)
    end

    presetCandidates(add)
    spellCandidates(add)
    bagCandidates(add)

    self.candidates = candidates
    return candidates
end

local function refreshFor(query)
    C_Timer.After(0, function ()
        ---@class OptionsCore
        local options = QF:GetModule('options-core')
        if options.window and options.window:IsShown() and options.query == query then
            options:Refresh()
        end
    end)
end

local function requestOnce(self, key, load)
    if self.requested[key] then return end
    self.requested[key] = true
    local query = QF:GetModule('options-core').query
    load(function () refreshFor(query) end)
end

local function mountData(mountID)
    local name, spellID, icon = C_MountJournal.GetMountInfoByID(mountID)
    if not name then return nil end
    return { type = QF.LOOKUP_TYPE.MOUNT, mountName = name, name = name, icon = icon }, spellID
end

model.LookupSpell = function (self, id)
    if not C_Spell.DoesSpellExist(id) then return nil end

    local mountID = C_MountJournal.GetMountFromSpell(id)
    if mountID then
        return (mountData(mountID))
    end

    if not C_Spell.IsSpellDataCached(id) then
        requestOnce(self, 'spell' .. id, function (done)
            Spell:CreateFromSpellID(id):ContinueOnSpellLoad(done)
        end)
        return nil
    end

    local info = C_Spell.GetSpellInfo(id)
    if not info then return nil end
    return { type = QF.LOOKUP_TYPE.SPELL, spellId = id, name = info.name, icon = info.iconID }
end

model.LookupItem = function (self, id)
    if not C_Item.DoesItemExistByID(id) then return nil end

    local mountID = C_MountJournal.GetMountFromItem(id)
    if mountID then
        return (mountData(mountID))
    end

    local name = C_Item.GetItemNameByID(id)
    if not name then
        requestOnce(self, 'item' .. id, function (done)
            Item:CreateFromItemID(id):ContinueOnItemLoad(done)
        end)
        return nil
    end

    return {
        type = PlayerHasToy(id) and QF.LOOKUP_TYPE.TOY or QF.LOOKUP_TYPE.ITEM,
        itemId = id,
        name = name,
        icon = C_Item.GetItemIconByID(id)
    }
end

---Entry data for what is on the cursor, nil when it can't be added
model.FromCursor = function (self)
    local cursorType, info, _, spellID = GetCursorInfo()
    if cursorType == 'spell' then
        return self:LookupSpell(spellID)
    elseif cursorType == 'item' then
        return self:LookupItem(info)
    elseif cursorType == 'mount' then
        return (mountData(info))
    end
end

local function findExisting(data)
    local id = identity(data)
    if not id then return nil end
    for key, existing in pairs(QF:getAllSuggestions(nil, nil, true)) do
        if identity(existing) == id then
            return key
        end
    end
end

---@return string key
---@return boolean existed
model.Add = function (self, data)
    local existing = findExisting(data)
    if existing then
        return existing, true
    end

    if data.presetName then
        return QF:GetModule('presets'):addToData(data), false
    end

    local id = QF.utils.generateNewId()
    QF:SaveData(id, QF.utils.shallowCloneMerge(data, { id = id, created = time() }))
    return id, false
end

model.GetSourceText = function (self, item)
    local data = item.data
    if isHalfMade(data) then
        return 'Not set up'
    end
    if item.byId then
        return (data.type == QF.LOOKUP_TYPE.SPELL and 'Spell ' or 'Item ') .. item.byId
    end
    if item.fromBags then
        return 'Bags'
    end
    if item.subName and item.subName ~= '' then
        for _, other in ipairs(self:GetCandidates()) do
            if other ~= item and other.data.name == data.name then
                return 'Spell (' .. item.subName .. ')'
            end
        end
    end
    if data.presetName and (data.type == QF.LOOKUP_TYPE.LUA or (data.isPreset and item.kind ~= 'candidate')) then
        return data.presetName
    end
    return self:TypeName(data)
end

local function matchScore(query, data)
    local match = QF.utils.suggestMatch(query, { data })[1]
    return match and match.score
end

local function sortItems(items, scores)
    table.sort(items, function (a, b)
        if scores then
            local first, second = scores[a] or math.huge, scores[b] or math.huge
            if first ~= second then return first < second end
        elseif a.own ~= b.own then
            return a.own
        end
        local first, second = (a.data.name or ''):lower(), (b.data.name or ''):lower()
        if first ~= second then return first < second end
        return a.key < b.key
    end)
    return items
end

local function filtered(items, query)
    if query == '' then
        return sortItems(items)
    end
    local result, scores = {}, {}
    for _, item in ipairs(items) do
        scores[item] = matchScore(query, item.data)
        if scores[item] then
            table.insert(result, item)
        end
    end
    return sortItems(result, scores)
end

local function contains(list, item)
    for _, other in ipairs(list) do
        if other == item then return true end
    end
    return false
end

local function findByIdentity(items, id)
    for _, item in ipairs(items) do
        if identity(item.data) == id then
            return item
        end
    end
end

local function everything(self, query)
    local found = filtered(self:GetEntries(), query)
    local candidates = {}

    if query ~= '' then
        local lower = query:lower()
        local scores = {}
        for _, candidate in ipairs(self:GetCandidates()) do
            local start = string.find((candidate.data.name or ''):lower(), lower, 1, true)
            if start then
                scores[candidate] = start
                table.insert(candidates, candidate)
            end
        end
        sortItems(candidates, scores)
    end

    if query:match('^%d+$') and #query <= 9 then
        local id = tonumber(query)
        local lookups = { self:LookupSpell(id) or false, self:LookupItem(id) or false }
        local front = 1
        for _, data in ipairs(lookups) do
            if data then
                local key = identity(data)
                local entry = findByIdentity(self:GetEntries(), key)
                if entry then
                    if not contains(found, entry) then
                        table.insert(found, entry)
                    end
                else
                    local candidate = findByIdentity(self:GetCandidates(), key)
                    if not candidate then
                        candidate = makeCandidate(data, key)
                        candidate.byId = id
                    end
                    if not contains(candidates, candidate) then
                        table.insert(candidates, front, candidate)
                        front = front + 1
                    end
                end
            end
        end
    end

    return {
        { title = 'In your search', items = found },
        { title = 'Not in your search yet', items = candidates }
    }
end

local function presetItems(name)
    ---@class Presets
    local presets = QF:GetModule('presets')
    local enabled = presets:isEnabled(name)
    local items = {}
    for key, data in pairs(QF.builtPresets[name] or {}) do
        if not presets:isDisabledPreset(name, data.presetID) and not presets:isAddedToData(data.presetID, name) then
            if enabled then
                table.insert(items, makeEntry(key, data))
            else
                table.insert(items, makeCandidate(data, key))
            end
        end
    end
    return items
end

---@param view string 'everything', 'mine', 'hidden' or 'preset:<name>'
---@param query string
---@return { title?: string, items: OptionsItem[] }[]
model.GetView = function (self, view, query)
    local sections
    local presetName = view:match('^preset:(.+)$')

    if view == 'everything' then
        sections = everything(self, query)
    elseif view == 'mine' then
        local own = {}
        for _, entry in ipairs(self:GetEntries()) do
            if entry.own then table.insert(own, entry) end
        end
        sections = { { items = filtered(own, query) } }
    elseif view == 'hidden' then
        local hidden = {}
        for _, data in ipairs(QF:GetModule('presets'):getHidden()) do
            local item = makeEntry('hidden:' .. data.presetName .. data.presetID, data)
            item.kind = 'hidden'
            table.insert(hidden, item)
        end
        sections = { { items = filtered(hidden, query) } }
    elseif presetName then
        sections = { { title = QF.presets[presetName].description, items = filtered(presetItems(presetName), query) } }
    else
        sections = {}
    end

    local result = {}
    for _, section in ipairs(sections) do
        if #section.items > 0 then
            table.insert(result, section)
        end
    end
    return result
end

model.Counts = function (self)
    ---@class Presets
    local presets = QF:GetModule('presets')
    local counts = { everything = 0, mine = 0, hidden = #presets:getHidden(), presets = {} }
    for _, entry in ipairs(self:GetEntries()) do
        counts.everything = counts.everything + 1
        if entry.own then
            counts.mine = counts.mine + 1
        end
    end
    for _, preset in ipairs(presets:getAvailable()) do
        local n = 0
        for _, data in pairs(QF.builtPresets[preset.name] or {}) do
            if not presets:isDisabledPreset(preset.name, data.presetID)
                and not presets:isAddedToData(data.presetID, preset.name) then
                n = n + 1
            end
        end
        counts.presets[preset.name] = n
    end
    return counts
end
