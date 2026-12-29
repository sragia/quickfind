---@class QF
local QF = select(2, ...)
local moduleName = 'presets'

---@class SpellDataItem : {spellID: number, name: string, iconID: string, description: string}

---@class Presets
local presets = QF:GetModule(moduleName)

---@class Cache
local cache = QF:GetModule('cache')

-- Stay well under the script timeout and keep login/frames responsive.
local BUILD_TIME_BUDGET_MS = 10

local PRESET_ORDER = {
    ['Portals'] = 1,
    ['Interface Panels'] = 2,
    ['Mounts'] = 3,
    ['Toys'] = 4,
    ['Bosses'] = 5
}

presets.houses = {} -- houseGUID -> HouseInfo
presets.loading = {} -- List entries whose data was already requested

local HOUSE_ICON = 975745

---The same toy in the Toys and in the Portals preset
local function twinOf(presetName, presetID)
    local id = tostring(presetID)
    if presetName == 'Toys' then return 'Portals', 'item:' .. id end
    local itemID = presetName == 'Portals' and id:match('^item:(%d+)$')
    if itemID then return 'Toys', tonumber(itemID) end
end

local function isOwned(self, entry)
    if entry.type == QF.LOOKUP_TYPE.SPELL then
        return C_SpellBook.IsSpellKnown(tonumber(entry.presetID))
    elseif entry.type == QF.LOOKUP_TYPE.TOY then
        return PlayerHasToy(entry.itemId)
    end
    return self:hasItem(entry.itemId)
end

local function addPresetInfo(data, ID, name)
    return QF.utils.shallowCloneMerge(data, {
        isPreset = true,
        presetName = name,
        presetID = ID,
        created = 999999999999999999999 -- Just so they show up at the end
    })
end

local function ensureBucket(name)
    QF.builtPresets[name] = QF.builtPresets[name] or {}
    return QF.builtPresets[name]
end

---Yield the in-progress build when this frame's time budget is spent.
---@param self Presets
presets.yield = function (self)
    if not coroutine.running() then return end
    if debugprofilestop() - (self._buildStart or 0) >= BUILD_TIME_BUDGET_MS then
        coroutine.yield()
    end
end

---Tell observers about entries added after the build, once per burst
---@param self Presets
presets.announceLateEntries = function (self)
    if self._buildCo or self._announcing then return end
    self._announcing = true
    C_Timer.After(0.5, function ()
        self._announcing = false
        self:SetValue('built', true)
    end)
end

---@param self Presets
---@param spellID number|string
---@return SpellDataItem|false
presets.getSpellData = function (self, spellID)
    if (cache:hasSpell(spellID)) then return cache:getSpellData(spellID) end

    if not C_Spell.DoesSpellExist(spellID) or not C_Spell.IsSpellDataCached(spellID) then return false end

    local spellInfo = C_Spell.GetSpellInfo(spellID)
    local spellData = {
        spellID = spellID,
        name = spellInfo.name,
        iconID = spellInfo.iconID,
        description = C_Spell.GetSpellDescription(spellID)
    }
    cache:saveSpellData(spellID, spellData)
    return spellData
end

---@param self Presets
---@param name string
---@param spellID number|string
---@return boolean added
presets.addSpellEntry = function (self, name, spellID)
    local spellData = self:getSpellData(spellID)
    if not spellData then return false end
    ensureBucket(name)[name .. spellID] = addPresetInfo({
        icon = spellData.iconID,
        name = spellData.name,
        spellId = spellID,
        type = QF.LOOKUP_TYPE.SPELL,
        tags = spellData.description
    }, spellID, name)
    return true
end

---@param self Presets
---@param name string
---@param spellID number|string
presets.addSpellEntryOnLoad = function (self, name, spellID)
    -- The load event reports numbers, presets and saved data use text
    local spell = Spell:CreateFromSpellID(tonumber(spellID))
    if spell:IsSpellEmpty() then return end
    spell:ContinueOnSpellLoad(function ()
        if self:addSpellEntry(name, spellID) then
            self:announceLateEntries()
        end
    end)
end

---@param self Presets
---@param name string
---@param toyID number
---@param presetID? string defaults to toyID
---@param tags? string
---@return boolean added
presets.addToyEntry = function (self, name, toyID, presetID, tags)
    presetID = presetID or toyID
    if not C_ToyBox.IsToyUsable(toyID) then return false end
    local toyData = cache:getToyData(toyID)
    if not toyData or not toyData.toyName then
        local itemID, toyName, icon = C_ToyBox.GetToyInfo(toyID)
        if not toyName then return false end
        toyData = {
            itemID = itemID,
            toyName = toyName,
            icon = icon
        }
        cache:saveToyData(toyID, toyData)
    end
    ensureBucket(name)[name .. presetID] = addPresetInfo({
        icon = toyData.icon,
        name = toyData.toyName,
        type = QF.LOOKUP_TYPE.TOY,
        itemId = toyData.itemID,
        tags = tags
    }, presetID, name)
    return true
end

---@param self Presets
---@param name string
---@param toyID number
---@param presetID? string
---@param tags? string
presets.addToyEntryOnLoad = function (self, name, toyID, presetID, tags)
    local item = Item:CreateFromItemID(toyID)
    if item:IsItemEmpty() or item:IsItemDataCached() then return end
    item:ContinueOnItemLoad(function ()
        if self:addToyEntry(name, toyID, presetID, tags) then
            self:announceLateEntries()
        end
    end)
end

---@param self Presets
---@param name string
---@param itemID number
---@param presetID string
---@param tags string
---@return boolean added
presets.addItemEntry = function (self, name, itemID, presetID, tags)
    local itemName = C_Item.GetItemNameByID(itemID)
    if not itemName then return false end
    ensureBucket(name)[name .. presetID] = addPresetInfo({
        icon = C_Item.GetItemIconByID(itemID),
        name = itemName,
        type = QF.LOOKUP_TYPE.ITEM,
        itemId = itemID,
        tags = tags
    }, presetID, name)
    return true
end

---@param self Presets
---@param name string
---@param itemID number
---@param presetID string
---@param tags string
presets.addItemEntryOnLoad = function (self, name, itemID, presetID, tags)
    local item = Item:CreateFromItemID(itemID)
    if item:IsItemEmpty() or item:IsItemDataCached() then return end
    item:ContinueOnItemLoad(function ()
        if self:addItemEntry(name, itemID, presetID, tags) then
            self:announceLateEntries()
        end
    end)
end

---In the bags or worn
---@param self Presets
---@param itemID number|string
---@return boolean
presets.hasItem = function (self, itemID)
    return C_Item.GetItemCount(itemID) > 0 or C_Item.IsEquippedItem(itemID)
end

local function addListEntry(self, name, entry)
    if entry.type == QF.LOOKUP_TYPE.SPELL then
        return self:addSpellEntry(name, entry.presetID)
    elseif entry.type == QF.LOOKUP_TYPE.TOY then
        return self:addToyEntry(name, entry.itemId, entry.presetID, entry.tags)
    end
    return self:addItemEntry(name, entry.itemId, entry.presetID, entry.tags)
end

local function loadListEntry(self, name, entry)
    if entry.type == QF.LOOKUP_TYPE.SPELL then
        self:addSpellEntryOnLoad(name, entry.presetID)
    elseif entry.type == QF.LOOKUP_TYPE.TOY then
        self:addToyEntryOnLoad(name, entry.itemId, entry.presetID, entry.tags)
    else
        self:addItemEntryOnLoad(name, entry.itemId, entry.presetID, entry.tags)
    end
end

local function houseText(house, several)
    local name = 'Teleport to House'
    if several then
        name = name .. ' (' .. (house.neighborhoodName or house.houseName or house.plotID) .. ')'
    end
    local words = { 'home, housing, plot' }
    if house.houseName then table.insert(words, house.houseName) end
    if house.neighborhoodName then table.insert(words, house.neighborhoodName) end
    return name, table.concat(words, ', ')
end

---@param self Presets
---@param infos table[] HouseInfo
presets.setHouses = function (self, infos)
    self.houses = {}
    for _, info in ipairs(infos) do
        if info.houseGUID and info.neighborhoodGUID then
            self.houses[info.houseGUID] = info
        end
    end
end

---@param self Presets
---@param name string
---@return boolean changed
presets.syncHouses = function (self, name)
    local bucket = ensureBucket(name)
    local first = next(self.houses)
    local several = first ~= nil and next(self.houses, first) ~= nil
    local changed, wanted = false, {}
    for guid, house in pairs(self.houses) do
        local presetID = 'house:' .. guid
        local key = name .. presetID
        local entryName, tags = houseText(house, several)
        local old = bucket[key]
        wanted[key] = true
        if not old or old.name ~= entryName or old.tags ~= tags then
            bucket[key] = addPresetInfo({
                icon = HOUSE_ICON,
                name = entryName,
                type = QF.LOOKUP_TYPE.HOUSE,
                houseGUID = guid,
                tags = tags
            }, presetID, name)
            changed = true
        end
    end
    for key, entry in pairs(bucket) do
        if entry.type == QF.LOOKUP_TYPE.HOUSE and not wanted[key] then
            bucket[key] = nil
            changed = true
        end
    end
    return changed
end

---Bring a list preset in line with what the character has
---@param self Presets
---@param name string
---@return boolean changed
presets.syncList = function (self, name)
    local bucket = ensureBucket(name)
    local changed = false
    for _, entry in ipairs(QF.presets[name].data) do
        local key = name .. entry.presetID
        if entry.always or isOwned(self, entry) then
            if not bucket[key] then
                if addListEntry(self, name, entry) then
                    changed = true
                elseif not self.loading[key] then
                    self.loading[key] = true
                    loadListEntry(self, name, entry)
                end
            end
        elseif bucket[key] then
            bucket[key] = nil
            changed = true
        end
        self:yield()
    end
    if name == 'Portals' then
        changed = self:syncHouses(name) or changed
    end
    return changed
end

---@param self Presets
presets.queueSync = function (self)
    if self._syncQueued then return end
    self._syncQueued = true
    C_Timer.After(0.5, function ()
        self._syncQueued = false
        if self._buildCo then
            self:queueSync()
        elseif self:syncList('Portals') then
            self:announceLateEntries()
        end
    end)
end

---@param self Presets
presets.buildAll = function (self)
    for name, data in pairs(QF.presets) do
        local bucket = ensureBucket(name)
        if data.list then
            self:syncList(name)
        elseif (data.type == QF.LOOKUP_TYPE.SPELL) then
            for _, spellID in pairs(data.data) do
                if not bucket[name .. spellID] and not self:addSpellEntry(name, spellID) then
                    self:addSpellEntryOnLoad(name, spellID)
                end
                self:yield()
            end
        elseif (data.type == QF.LOOKUP_TYPE.MOUNT) then
            if (data.all) then
                local mountIDs = C_MountJournal.GetMountIDs()
                for i = 1, #mountIDs do
                    local mountName, spellID, icon, _, isUsable =
                        C_MountJournal.GetMountInfoByID(mountIDs[i])
                    if (isUsable) then
                        bucket[name .. spellID] = addPresetInfo({
                            icon = icon,
                            name = mountName,
                            mountName = mountName,
                            tags = '',
                            type = QF.LOOKUP_TYPE.MOUNT
                        }, spellID, name)
                    end
                    self:yield()
                end
            end
        elseif (data.type == QF.LOOKUP_TYPE.TOY) then
            if (data.all) then
                local numToys = C_ToyBox.GetNumToys()
                for i = 1, numToys do
                    local toyID = C_ToyBox.GetToyFromIndex(i)
                    if toyID > 0 and PlayerHasToy(toyID) and not self:addToyEntry(name, toyID) then
                        self:addToyEntryOnLoad(name, toyID)
                    end
                    self:yield()
                end
            end
        elseif (data.type == QF.LOOKUP_TYPE.LUA) then
            if (data.built) then
                local built = data.getBuiltData()
                for _, item in pairs(built) do
                    bucket[name .. item.id] = addPresetInfo(item, item.id, name)
                    self:yield()
                end
            end
        end
    end
end

---@param self Presets
presets.resumeBuild = function (self)
    if not self._buildCo or coroutine.status(self._buildCo) == 'dead' then
        self._buildCo = nil
        self._buildScheduled = false
        return
    end

    self._buildStart = debugprofilestop()
    local ok, err = coroutine.resume(self._buildCo)
    if not ok then
        self._buildCo = nil
        self._buildScheduled = false
        geterrorhandler()(err)
        return
    end

    if self._buildCo and coroutine.status(self._buildCo) ~= 'dead' then
        C_Timer.After(0, function () self:resumeBuild() end)
    else
        self._buildCo = nil
        self._buildScheduled = false
        self:SetValue('built', true)
    end
end

---Build preset suggestions across frames so a cold cache cannot hitch or time out.
---@param self Presets
presets.build = function (self)
    if self._buildCo and coroutine.status(self._buildCo) ~= 'dead' then
        return
    end
    self._buildCo = coroutine.create(function ()
        self:buildAll()
    end)
    if not self._buildScheduled then
        self._buildScheduled = true
        C_Timer.After(0, function () self:resumeBuild() end)
    end
end

---@param self Presets
---@param preset table
presets.addToData = function (self, preset)
    local id = QF.utils.generateNewId()
    QF:SaveData(id, QF.utils.shallowCloneMerge(preset, {
        id = id,
        created = time(),
        isPreset = false
    }))
    return id
end

---Is Preset already added to data
---@param self Presets
---@param presetID string
---@param presetName string
---@return boolean
presets.isAddedToData = function (self, presetID, presetName)
    local twinName, twinID = twinOf(presetName, presetID)
    -- Portals also gives way to an own entry for the same spell or item
    local spellID, itemID
    if presetName == 'Portals' then
        spellID = tonumber(presetID)
        itemID = tonumber(tostring(presetID):match('^item:(%d+)$'))
    end
    for _, v in pairs(QF.data) do
        if v.presetName and ((v.presetName == presetName and v.presetID == presetID)
                or (v.presetName == twinName and v.presetID == twinID)) then
            return true
        end
        if spellID and v.type == QF.LOOKUP_TYPE.SPELL and tonumber(v.spellId) == spellID then
            return true
        end
        if itemID and (v.type == QF.LOOKUP_TYPE.ITEM or v.type == QF.LOOKUP_TYPE.TOY)
            and tonumber(v.itemId) == itemID then
            return true
        end
    end
    return false
end

---Disable specific preset
---@param self Presets
---@param presetName string
---@param presetID string
presets.setDisabledPreset = function (self, presetName, presetID)
    QF.disabledPresets[presetName] = QF.disabledPresets[presetName] or {}
    QF.disabledPresets[presetName][presetID] = true
    QF.disabledPresets:SetValue(presetName, QF.disabledPresets[presetName])
end

---Show a hidden preset entry again
---@param self Presets
---@param presetName string
---@param presetID string
presets.showEntry = function (self, presetName, presetID)
    local function show(name, id)
        if not QF.disabledPresets[name] then return end
        QF.disabledPresets[name][id] = nil
        QF.disabledPresets:SetValue(name, QF.disabledPresets[name])
    end
    show(presetName, presetID)
    local twinName, twinID = twinOf(presetName, presetID)
    if twinName then show(twinName, twinID) end
end

---Is specific preset disabled
---@param self Presets
---@param presetName string
---@param presetID string
---@return boolean
presets.isDisabledPreset = function (self, presetName, presetID)
    local function isHidden(name, id)
        return QF.disabledPresets[name] and QF.disabledPresets[name][id]
    end
    local twinName, twinID = twinOf(presetName, presetID)
    return isHidden(presetName, presetID) or (twinName and isHidden(twinName, twinID))
end

local function hasTwinBuilt(presetName, presetID)
    local twinName, twinID = twinOf(presetName, presetID)
    local bucket = twinName and QF.builtPresets[twinName]
    return bucket and bucket[twinName .. twinID] ~= nil
end

---A toy that search already lists from Portals
---@param self Presets
---@param data table
---@return boolean
presets.isShownByPortals = function (self, data)
    return data.presetName == 'Toys' and self:isEnabled('Portals') and hasTwinBuilt('Toys', data.presetID)
end

---Entries the player has hidden
---@param self Presets
---@return table[]
presets.getHidden = function (self)
    local hidden = {}
    for name in pairs(QF.presets) do
        for _, data in pairs(QF.builtPresets[name] or {}) do
            if self:isDisabledPreset(name, data.presetID)
                and not (name == 'Toys' and hasTwinBuilt(name, data.presetID)) then
                table.insert(hidden, data)
            end
        end
    end
    return hidden
end

---Reset all or specific disabled presets
---@param self Presets
---@param presetName? string
presets.resetDisabled = function (self, presetName)
    if presetName then
        QF.disabledPresets:SetValue(presetName, {})
    else
        for key, t in pairs(QF.disabledPresets) do
            if (key ~= 'observable' and type(t) == 'table') then
                QF.disabledPresets:SetValue(key, {})
            end
        end
    end
end

---Does preset has any disabled presets
---@param self Presets
---@param presetName string
---@return boolean
presets.hasAnyDisabled = function (self, presetName)
    return QF.disabledPresets[presetName] and
        not QF.utils.isEmpty(QF.disabledPresets[presetName])
end

---Get available presets
---@param self Presets
---@return table
presets.getAvailable = function (self)
    local available = {}
    for name, data in pairs(QF.presets) do
        table.insert(available, { name = name, description = data.description })
    end
    table.sort(available, function (a, b)
        local first, second = PRESET_ORDER[a.name] or math.huge, PRESET_ORDER[b.name] or math.huge
        if first ~= second then return first < second end
        return a.name < b.name
    end)

    return available
end

---@param self Presets
presets.init = function (self)
    -- Build at least initial presets
    -- Add some arbitrary delay cuz i cba
    C_Timer.After(5, function ()
        presets:build()

        for _, event in ipairs({ 'BAG_UPDATE_DELAYED', 'SPELLS_CHANGED', 'TOYS_UPDATED' }) do
            QF.handler:registerCallback(event, 'presets', function () presets:queueSync() end)
        end
        if not QF.IsForever() then
            QF.handler:registerCallback('PLAYER_HOUSE_LIST_UPDATED', 'presets', function (_, infos)
                presets:setHouses(infos)
                presets:queueSync()
            end)
            -- Only once, Blizzard's housing dashboard listens to the same event
            C_Housing.GetPlayerOwnedHouses()
        end
    end)
end

---@param self Presets
---@param name string
presets.enable = function (self, name) QF.enabledPresets[name] = true end

---@param self Presets
---@param name string
presets.disable = function (self, name) QF.enabledPresets[name] = false end

presets.isEnabled = function (self, name) return QF.enabledPresets[name] end
