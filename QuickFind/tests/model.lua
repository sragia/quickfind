local addonName, QF = ...

local model = QF:GetModule('options-model')
local presets = QF:GetModule('presets')

local function build()
    Mecha.AdvanceTime(8)
    model:Invalidate()
end

local function section(view, query, title)
    model:Invalidate()
    for _, part in ipairs(model:GetView(view, query)) do
        if part.title == title then return part.items end
    end
    return {}
end

local function find(items, field, value)
    for _, item in ipairs(items) do
        if tostring(item.data[field]) == tostring(value) then return item end
    end
end

test('a bag item is offered and added once', function()
    build()
    local candidate = find(section('everything', 'hearth', 'Not in your search yet'), 'itemId', 6948)
    assertNotNil(candidate)
    assertEquals('Bags', model:GetSourceText(candidate))
    local before = model:Counts()

    local key, existed = model:Add(candidate.data)
    assertFalse(existed)
    local saved = QF.data[key]
    assertEquals(QF.LOOKUP_TYPE.ITEM, saved.type)
    assertEquals(6948, saved.itemId)
    assertEquals(candidate.data.name, saved.name)
    assertNotNil(saved.icon)
    assertNotNil(find(section('everything', 'hearth', 'In your search'), 'itemId', 6948))
    assertNil(find(section('everything', 'hearth', 'Not in your search yet'), 'itemId', 6948))

    local after = model:Counts()
    assertEquals(before.everything + 1, after.everything)
    assertEquals(before.mine + 1, after.mine)
    local again, already = model:Add(candidate.data)
    assertEquals(key, again)
    assertTrue(already)
end)

test('IDs find items and spells', function()
    build()
    local bagItem = find(section('everything', '6948', 'Not in your search yet'), 'itemId', 6948)
        or find(section('everything', '6948', 'In your search'), 'itemId', 6948)
    assertNotNil(bagItem)
    assertNotNil(find(section('everything', '116', 'Not in your search yet'), 'spellId', 116))
    model:Invalidate()
    assertCount(0, model:GetView('everything', '999999999'))
end)

test('a switched off preset can be added from one by one', function()
    build()
    local name = 'Interface Panels'
    presets:enable(name)
    local entry = find(section('everything', 'Open Talents', 'In your search'), 'name', 'Open Talents')
    assertNotNil(entry)
    presets:disable(name)
    assertNil(find(section('everything', 'Open Talents', 'In your search'), 'name', 'Open Talents'))
    for _, data in pairs(QF:getAllSuggestions()) do
        assertNotEquals('Open Talents', data.name)
    end
    local candidate = find(section('everything', 'Open Talents', 'Not in your search yet'), 'name', 'Open Talents')
    assertNotNil(candidate)
    model:Add(candidate.data)
    presets:enable(name)
    local found = 0
    for _, item in ipairs(section('everything', 'Open Talents', 'In your search')) do
        if item.data.name == 'Open Talents' then found = found + 1 end
    end
    assertEquals(1, found)
end)

test('hidden entries are listed and can be shown again', function()
    build()
    presets:enable('Interface Panels')
    local entry = find(section('everything', 'Open Talents', 'In your search'), 'name', 'Open Talents')
    local before = model:Counts().hidden
    presets:setDisabledPreset(entry.data.presetName, entry.data.presetID)
    model:Invalidate()
    assertEquals(before + 1, model:Counts().hidden)
    assertNotNil(find(section('hidden', '', nil), 'name', 'Open Talents'))
    presets:showEntry(entry.data.presetName, entry.data.presetID)
    model:Invalidate()
    assertEquals(before, model:Counts().hidden)
    presets:setDisabledPreset(entry.data.presetName, entry.data.presetID)
    presets:resetDisabled()
    model:Invalidate()
    assertEquals(0, model:Counts().hidden)
end)

test('cursor contents become entries', function()
    build()
    C_Item.PickupItem(6948)
    local data = model:FromCursor()
    assertEquals(QF.LOOKUP_TYPE.ITEM, data.type)
    assertEquals(6948, data.itemId)
    ClearCursor()
    C_Spell.PickupSpell(116)
    data = model:FromCursor()
    assertEquals(QF.LOOKUP_TYPE.SPELL, data.type)
    assertEquals(116, data.spellId)
    ClearCursor()
    assertNil(model:FromCursor())
end)

test('presets come in a fixed order', function()
    local names = {}
    for _, preset in ipairs(presets:getAvailable()) do
        table.insert(names, preset.name)
    end
    assertEquals('Instance Portals,Interface Panels,Mounts,Toys,Bosses', table.concat(names, ','))
end)
