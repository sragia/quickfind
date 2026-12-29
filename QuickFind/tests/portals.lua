local _, QF = ...

local presets = QF:GetModule('presets')
local model = QF:GetModule('options-model')
local finder = QF:GetModule('finder')
local suggestions = QF:GetModule('suggestions')
local welcome = QF:GetModule('welcome-frame')

local HEARTHSTONE, TELEPORT_STORMWIND = 6948, 3561
local DARK_PORTAL, FLAME_STONE, ETHEREAL_PORTAL = 93672, 209035, 54452
local WRAP, CLOAK = 63206, 65274

local toys = { DARK_PORTAL, FLAME_STONE, ETHEREAL_PORTAL }
local owned, known, items, worn = {}, {}, { [HEARTHSTONE] = 1, [WRAP] = 1 }, {}
for _, id in ipairs(toys) do owned[id] = true end

PlayerHasToy = function (id) return owned[id] == true end
C_ToyBox.IsToyUsable = function (id) return owned[id] == true end
C_ToyBox.GetNumToys = function () return #toys end
C_ToyBox.GetToyFromIndex = function (i) return toys[i] end
C_ToyBox.GetToyInfo = function (id) return id, C_Item.GetItemNameByID(id) or ('Toy ' .. id), 134400 end
C_SpellBook.IsSpellKnown = function (id) return known[id] == true end
C_Item.GetItemCount = function (id) return items[id] or 0 end
C_Item.IsEquippedItem = function (id) return worn[id] == true end

local function fire(event, ...)
    QF.handler:GetScript('OnEvent')(QF.handler, event, ...)
    Mecha.AdvanceTime(1)
end

local function build()
    Mecha.AdvanceTime(8)
    model:Invalidate()
end

local function bucket(name, id)
    return QF.builtPresets[name][name .. id]
end

local function found(itemID)
    local n = 0
    for _, data in pairs(QF:getAllSuggestions()) do
        if data.itemId == itemID then n = n + 1 end
    end
    return n
end

local function hidden(itemID)
    local n = 0
    for _, data in ipairs(presets:getHidden()) do
        if data.itemId == itemID then n = n + 1 end
    end
    return n
end

test('the old preset name is carried over', function ()
    local enabled, disabled, data = QF.enabledPresets, QF.disabledPresets, QF.data
    for _, state in ipairs({ true, false, 'missing' }) do
        local value = state
        if state == 'missing' then value = nil end
        QF.enabledPresets = { ['Instance Portals'] = value }
        QF.disabledPresets = { ['Instance Portals'] = { ['131204'] = true }, Portals = { ['131205'] = true } }
        QF.data = { a = { presetName = 'Instance Portals', presetID = '131206' }, b = { name = 'own' } }
        for _ = 1, 2 do
            QF:RenamePreset('Instance Portals', 'Portals')
            assertEquals(value, QF.enabledPresets.Portals)
            assertNil(QF.enabledPresets['Instance Portals'])
            assertTrue(QF.disabledPresets.Portals['131204'])
            assertTrue(QF.disabledPresets.Portals['131205'])
            assertNil(QF.disabledPresets['Instance Portals'])
            assertEquals('Portals', QF.data.a.presetName)
            assertNil(QF.data.b.presetName)
        end
    end
    QF.enabledPresets, QF.disabledPresets, QF.data = enabled, disabled, data
end)

test('the Retail list has every entry once', function ()
    local entries = QF.presets.Portals.data
    assertCount(367, entries)
    local seen = {}
    for _, entry in ipairs(entries) do
        assertNil(seen[entry.presetID])
        seen[entry.presetID] = true
    end
    for _, id in ipairs({ 141605, 168862, 187339, 95567, 95568, 205255, 43824 }) do
        assertNil(seen['item:' .. id])
    end
end)

test('the list follows what the character has', function ()
    build()
    assertNotNil(bucket('Portals', 'item:' .. HEARTHSTONE))
    assertNil(bucket('Portals', TELEPORT_STORMWIND))
    known[TELEPORT_STORMWIND] = true
    fire('SPELLS_CHANGED')
    assertNotNil(bucket('Portals', TELEPORT_STORMWIND))
    assertNotNil(bucket('Portals', 'item:' .. WRAP))
    items[WRAP] = nil
    fire('BAG_UPDATE_DELAYED')
    assertNil(bucket('Portals', 'item:' .. WRAP))
    items[WRAP] = 1
    fire('BAG_UPDATE_DELAYED')
    assertNotNil(bucket('Portals', 'item:' .. WRAP))
end)

test('instance portals are listed when not learned', function ()
    build()
    assertNotNil(bucket('Portals', '131204'))
    assertFalse(C_SpellBook.IsSpellKnown(131204))
end)

test('a toy in both presets is one toy', function ()
    build()
    QF.data = {}
    local toysID, portalsID = DARK_PORTAL, 'item:' .. DARK_PORTAL
    presets:enable('Toys')
    presets:enable('Portals')
    assertNotNil(bucket('Toys', toysID))
    assertNotNil(bucket('Portals', portalsID))
    assertEquals(1, found(DARK_PORTAL))
    presets:disable('Portals')
    assertEquals(1, found(DARK_PORTAL))
    presets:enable('Portals')

    for _, hide in ipairs({ { 'Toys', toysID }, { 'Portals', portalsID } }) do
        presets:setDisabledPreset(hide[1], hide[2])
        assertEquals(0, found(DARK_PORTAL))
        assertEquals(1, hidden(DARK_PORTAL))
        local entry = presets:getHidden()[1]
        presets:showEntry(entry.presetName, entry.presetID)
        assertEquals(1, found(DARK_PORTAL))
        assertEquals(0, hidden(DARK_PORTAL))
    end

    QF.data = { own = { id = 'own', created = 1, type = 'ITEM', itemId = HEARTHSTONE, name = 'My stone' } }
    assertEquals(1, found(HEARTHSTONE))
    assertTrue(presets:isAddedToData('item:' .. HEARTHSTONE, 'Portals'))
    QF.data = {}
end)

test('the Hearthstone comes before the hearthstone toys', function ()
    build()
    local matches = QF.utils.suggestMatch('hearth', QF:getAllSuggestions())
    assertTrue(#matches > 1)
    assertEquals(HEARTHSTONE, matches[1].data.itemId)
end)

test('toys and items are used by ID, houses by their GUIDs', function ()
    Mecha.LeaveCombat()
    build()
    local button = suggestions.secureButton
    suggestions:SetOnClick(button, { data = bucket('Portals', 'item:' .. DARK_PORTAL) })
    assertEquals('toy', button:GetAttribute('type'))
    assertEquals(DARK_PORTAL, button:GetAttribute('toy'))
    suggestions:SetOnClick(button, { data = bucket('Portals', 'item:' .. HEARTHSTONE) })
    assertEquals('item', button:GetAttribute('type'))
    assertEquals('item:' .. HEARTHSTONE, button:GetAttribute('item'))

    fire('PLAYER_HOUSE_LIST_UPDATED',
        { { houseGUID = 'House-1', neighborhoodGUID = 'Hood-1', plotID = 7, neighborhoodName = 'Elm' } })
    local house = bucket('Portals', 'house:House-1')
    assertEquals('Teleport to House', house.name)
    assertNil(suggestions:GetMissingReason(house))
    suggestions:SetOnClick(button, { data = house })
    assertEquals('teleporthome', button:GetAttribute('type'))
    assertEquals('Hood-1', button:GetAttribute('house-neighborhood-guid'))
    assertEquals('House-1', button:GetAttribute('house-guid'))
    assertEquals(7, button:GetAttribute('house-plot-id'))

    fire('PLAYER_HOUSE_LIST_UPDATED', {
        { houseGUID = 'House-1', neighborhoodGUID = 'Hood-1', plotID = 7, neighborhoodName = 'Elm' },
        { houseGUID = 'House-2', neighborhoodGUID = 'Hood-2', plotID = 8 }
    })
    assertEquals('Teleport to House (Elm)', bucket('Portals', 'house:House-1').name)
    assertEquals('Teleport to House (8)', bucket('Portals', 'house:House-2').name)

    fire('PLAYER_HOUSE_LIST_UPDATED', {})
    assertNil(bucket('Portals', 'house:House-1'))
    assertEquals('No house found', suggestions:GetMissingReason(house))
    suggestions:SetOnClick(button, { data = house })
    assertEquals('', button:GetAttribute('type'))
end)

local function note(style, text)
    QF.settings:SetValue('style', style)
    finder:ShowFinder()
    Mecha.AdvanceTime(0.5)
    Mecha.Type(text)
    Mecha.AdvanceTime(0.1)
    local result
    if style == QF.styles.DEFAULT or style == QF.styles.COMPACT then
        result = suggestions.activeButtons[1].cdText:GetText()
    else
        result = suggestions.rows[1].note:GetText()
    end
    finder:HideFinder()
    Mecha.AdvanceTime(0.5)
    return result or ''
end

test('an item that is not worn says it is put on first', function ()
    Mecha.LeaveCombat()
    build()
    if welcome.window then welcome.window:Hide() end
    QF.data = {}
    items[CLOAK] = 1
    fire('BAG_UPDATE_DELAYED')
    local wrap, stone = bucket('Portals', 'item:' .. CLOAK), bucket('Portals', 'item:' .. HEARTHSTONE)
    for _, style in ipairs({ QF.styles.DEFAULT, QF.styles.COMPACT, QF.styles.MODERN }) do
        worn[CLOAK] = nil
        assertContains(note(style, wrap.name), 'Equips first')
        worn[CLOAK] = true
        assertNil(note(style, wrap.name):find('Equips first', 1, true))
        assertNil(note(style, stone.name):find('Equips first', 1, true))
    end
    assertNil(suggestions:GetHint(stone))
end)
