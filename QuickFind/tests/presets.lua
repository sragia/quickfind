local _, QF = ...

local options = QF:GetModule('options-core')
local presets = QF:GetModule('presets')

local SPELL = 131204
local TOY = C_ToyBox.GetToyFromIndex(1)

local loaded, requested = {}, {}

-- The game has not loaded this ID yet and only answers when the test does
local function holdBack(listener, api, isCachedName, id)
    local isCached, load = api[isCachedName], listener.api.accessor
    api[isCachedName] = function(value)
        if tonumber(value) == id then return loaded[id] or false end
        return isCached(value)
    end
    listener.api.accessor = function(value)
        if tonumber(value) == id then
            requested[id] = value
        else
            load(value)
        end
    end
end

local function answer(listener, id, success)
    loaded[id] = success
    listener:GetScript('OnEvent')(listener, listener.api.event, id, success)
end

holdBack(SpellEventListener, C_Spell, 'IsSpellDataCached', SPELL)
holdBack(ItemEventListener, C_Item, 'IsItemDataCachedByID', TOY)

local isToyUsable, getToyInfo = C_ToyBox.IsToyUsable, C_ToyBox.GetToyInfo
C_ToyBox.IsToyUsable = function(id)
    if id == TOY and not loaded[TOY] then return nil end
    return isToyUsable(id)
end
C_ToyBox.GetToyInfo = function(id)
    if id == TOY and not loaded[TOY] then return id end
    return getToyInfo(id)
end

local function countText(name)
    return tonumber(QF:GetModule('options-sidebar').rows['preset:' .. name].count:GetText())
end

local refreshes = 0
presets:Observe('built', function() refreshes = refreshes + 1 end)

-- Saved by versions that kept toys without a name
QF.cache.toys[TOY] = { itemID = TOY }

test('a spell that loads after the build is added right away', function()
    Mecha.AdvanceTime(8)
    options:ShowFrame()
    local key = 'Instance Portals' .. SPELL
    assertNil(QF.builtPresets['Instance Portals'][key])
    assertEquals(SPELL, requested[SPELL])
    local before = countText('Instance Portals')

    answer(SpellEventListener, SPELL, true)
    local entry = QF.builtPresets['Instance Portals'][key]
    assertEquals(C_Spell.GetSpellName(SPELL), entry.name)
    -- Saved hidden and added entries refer to the text ID
    assertEquals(tostring(SPELL), entry.presetID)
    assertNotNil(QF.cache.spells[tostring(SPELL)])

    Mecha.AdvanceTime(1)
    assertEquals(before + 1, countText('Instance Portals'))
end)

test('a toy that loads after the build is added right away', function()
    local key = 'Toys' .. TOY
    assertNil(QF.builtPresets.Toys[key])
    assertEquals(TOY, requested[TOY])
    local before = countText('Toys')

    answer(ItemEventListener, TOY, true)
    local name = select(2, C_ToyBox.GetToyInfo(TOY))
    assertEquals(name, QF.builtPresets.Toys[key].name)
    assertEquals(name, QF.cache.toys[TOY].toyName)

    Mecha.AdvanceTime(1)
    assertEquals(before + 1, countText('Toys'))
end)

test('entries that load together refresh the window once', function()
    local before = refreshes
    presets:announceLateEntries()
    presets:announceLateEntries()
    Mecha.AdvanceTime(1)
    assertEquals(before + 1, refreshes)
end)
