local addonName, QF = ...

local options = QF:GetModule('options-core')
local model = QF:GetModule('options-model')
local list = QF:GetModule('options-list')
local editPanel = QF:GetModule('options-edit')
local editor = QF:GetModule('options-script')
local presets = QF:GetModule('presets')
local toast = QF:GetModule('options-toast')

local function open()
    Mecha.AdvanceTime(8)
    options:ShowFrame()
    Mecha.FinishAnimations()
    options:SetView('everything')
    options.search:SetText('')
    options:SetQuery('')
end

local function type_(field, text)
    field.editBox:SetText('')
    field.editBox:SetFocus()
    Mecha.Type(text)
end

local function count()
    local n = 0
    for _ in pairs(QF.data) do n = n + 1 end
    return n
end

local function item(name)
    for _, line in ipairs(list.items) do
        if line.item.data.name == name then return line.item end
    end
end

local function talents()
    presets:enable('Interface Panels')
    options:Refresh()
    options:SetQuery('Open Talents')
    return item('Open Talents')
end

local function addOwn(data)
    local key = model:Add(data)
    options:Refresh()
    return key
end

local function events()
    local n = 0
    for _, event in ipairs({ 'CURSOR_CHANGED', 'BAG_UPDATE_DELAYED', 'SPELLS_CHANGED', 'PLAYER_REGEN_DISABLED' }) do
        local callbacks = QF.handler.callbacks[event]
        if callbacks and callbacks.options then n = n + 1 end
    end
    return n
end

test('events are only registered while the window is open', function()
    open()
    assertEquals(4, events())
    options:HideFrame()
    Mecha.FinishAnimations()
    assertFalse(options.window:IsShown())
    assertEquals(0, events())
    options:ShowFrame()
    assertEquals(4, events())
    options.window:Hide()
    assertEquals(0, events())
end)

test('a preset entry is copied at its first change only', function()
    open()
    local entry = talents()
    local before = count()
    options:Edit(entry)
    editPanel:Close()
    assertEquals(before, count())

    options:Edit(entry)
    type_(editPanel.name, 'Talents')
    assertEquals(before + 1, count())
    assertEquals('Talents', QF.data[editPanel.key].name)
    assertEquals('Interface Panels', QF.data[editPanel.key].presetName)

    Mecha.Click(editPanel.delete)
    Mecha.Click(editPanel.keep)
    assertEquals(before + 1, count())
    Mecha.Click(editPanel.delete)
    Mecha.Click(editPanel.confirm)
    assertEquals(before, count())
    assertFalse(editPanel:IsOpen())
    assertNotNil(talents())
end)

test('entries saved by the old version can be edited and deleted', function()
    QF.data.old1 = { id = 'old1', created = 1 }
    QF.data.old2 = { id = 'old2', created = 2, type = 'SPELL', spellId = '116', name = 'Old spell',
        icon = '135846', isNew = true }
    QF.data.old3 = { id = 'old3', created = 3, type = 'ITEM', name = 'Old item',
        icon = 'Interface/Icons/INV_Misc_Rune_01' }
    open()
    options:SetView('mine')
    assertCount(3, list.items)
    for _, key in ipairs({ 'old1', 'old2', 'old3' }) do
        options:Edit({ key = key, data = QF.data[key] })
        type_(editPanel.tags, 'word')
        assertEquals('word', QF.data[key].tags)
        Mecha.Click(editPanel.delete)
        Mecha.Click(editPanel.confirm)
        assertNil(QF.data[key])
    end
end)

test('a script is only saved without syntax errors', function()
    open()
    Mecha.Click(options.writeScript)
    local key = editPanel.key
    assertEquals('', QF.data[key].lua)
    Mecha.Click(editPanel.script)
    editor.input:SetText('local a = 1\nlocal b = = 2')
    editor:Save()
    assertTrue(editor:IsOpen())
    assertMatches(editor.error:GetText(), 'Line 2:')
    assertEquals('', QF.data[key].lua)
    editor.input:SetText('print(1)')
    editor:Save()
    assertFalse(editor:IsOpen())
    assertTrue(editPanel:IsOpen())
    assertEquals('print(1)', QF.data[key].lua)
end)

test('looking at a script does not change it', function()
    open()
    local scripts = {
        '',
        'print(1)',
        'if a then\nprint("x|cff")\nend',
        'local f = function ()\n\tif x then\n\t\tbar(1)\n\tend\nend\nf()  \n',
        'local t = [[\n   a\n b]]\nreturn t -- end',
        '\n\nfoo()\n\n\n\n'
    }
    for _, script in ipairs(scripts) do
        local key = addOwn({ type = 'LUA', name = 'Mine', lua = script })
        editor:Open(key, QF.data[key])
        assertFalse(editor:HasChanges())
        Mecha.AdvanceTime(1)
        assertFalse(editor:HasChanges())
        options:SetView('mine')
        assertEquals('mine', options.view)
        assertFalse(editor:IsOpen())
        options:SetView('everything')
        assertEquals(script, QF.data[key].lua)
    end
end)

test('every preset script opens unchanged and Save adds no copy', function()
    open()
    presets:enable('Interface Panels')
    presets:enable('Bosses')
    options:Refresh()
    Mecha.AdvanceTime(8)
    local before, seen, opened = count(), {}, 0
    for _, name in ipairs({ 'Interface Panels', 'Bosses' }) do
        local perPreset = 0
        for key, data in pairs(QF.builtPresets[name]) do
            if data.lua and not seen[data.lua] and perPreset < 40 then
                seen[data.lua] = true
                perPreset = perPreset + 1
                opened = opened + 1
                editor:Open(key, data)
                Mecha.AdvanceTime(0.5)
                assertFalse(editor:HasChanges())
                editor:Save()
                assertFalse(editor:IsOpen())
            end
        end
    end
    assertTrue(opened > 10)
    assertEquals(before, count())
end)

test('a typed script change is kept until it is saved or cancelled', function()
    open()
    local key = addOwn({ type = 'LUA', name = 'Mine', lua = 'local a = [[\n b]]' })
    editor:Open(key, QF.data[key])
    Mecha.AdvanceTime(1)
    editor.input:SetText('local a = [[\n   b]]')
    Mecha.AdvanceTime(1)
    assertTrue(editor:HasChanges())
    options:SetView('mine')
    assertEquals('everything', options.view)
    assertTrue(editor:IsOpen())
    editor:Save()
    assertFalse(editor:IsOpen())
    assertMatches(QF.data[key].lua, '^local a = %[%[\n   b%]%]%s*$')
end)

test('keys work from the search field', function()
    open()
    addOwn({ type = 'SPELL', spellId = 116, name = 'Zed one', icon = 1 })
    addOwn({ type = 'SPELL', spellId = 133, name = 'Zed two', icon = 1 })
    options.search:SetFocus()
    Mecha.Type('Zed')
    assertEquals('Zed one', item('Zed one').data.name)
    assertEquals(list.items[1].item.key, list.selected)
    assertNotBlocked(function() Mecha.PressKey('DOWN') end)
    assertEquals(list.items[2].item.key, list.selected)
    Mecha.PressKey('UP')
    assertEquals(list.items[1].item.key, list.selected)
    Mecha.PressKey('TAB')
    assertEquals(list.items[2].item.key, list.selected)
    Mecha.PressKey('ENTER')
    assertTrue(editPanel:IsOpen())
    assertEquals(list.items[2].item.key, editPanel.key)
    options.search:SetFocus()
    Mecha.PressKey('ESCAPE')
    assertEquals('', options.search:GetText())
    Mecha.PressKey('ESCAPE')
    Mecha.FinishAnimations()
    assertFalse(options.window:IsShown())
end)

test('keys work in combat', function()
    open()
    Mecha.EnterCombat()
    assertNotBlocked(function()
        options.search:SetFocus()
        Mecha.Type('hearth')
        Mecha.PressKey('DOWN')
        Mecha.PressKey('TAB')
        Mecha.PressKey('ENTER')
        Mecha.PressKey('ESCAPE')
        Mecha.PressKey('ESCAPE')
    end)
    Mecha.LeaveCombat()
end)

test('dropping adds one entry', function()
    open()
    local before = count()
    C_Item.PickupItem(4540)
    Mecha.AdvanceTime(0.1)
    assertTrue(options.dropZone:IsShown())
    options.dropZone:GetScript('OnReceiveDrag')(options.dropZone)
    assertNil(GetCursorInfo())
    assertEquals(before + 1, count())
    assertTrue(toast.frame:IsVisible())
    assertEquals('Added to your search', toast.title:GetText())
    C_Item.PickupItem(4540)
    options.dropZone:GetScript('OnReceiveDrag')(options.dropZone)
    assertEquals(before + 1, count())
    assertEquals('Already in your search', toast.title:GetText())
end)

test('the icon picker stays closed in combat', function()
    open()
    local key = addOwn({ type = 'SPELL', spellId = 116, name = 'Zed', icon = 1 })
    options:Edit({ key = key, data = QF.data[key] })
    Mecha.Click(editPanel.chooseIcon)
    assertTrue(QuickFindIconSelectorPopup:IsShown())
    assertNotBlocked(function() Mecha.EnterCombat() end)
    assertFalse(QuickFindIconSelectorPopup:IsShown())
    assertNotBlocked(function()
        Mecha.Click(editPanel.chooseIcon)
        Mecha.Click(editPanel.icon.iconButton)
    end)
    assertFalse(QuickFindIconSelectorPopup:IsShown())
    assertTrue(editPanel.combatText:IsShown())
    Mecha.LeaveCombat()
end)

test('the list only builds the rows it can show', function()
    for i = 1, 200 do
        QF.data['many' .. i] = { id = 'many' .. i, created = i, type = 'SPELL', spellId = 1000 + i,
            name = string.format('Entry %03d', i), icon = 1 }
    end
    open()
    assertTrue(#list.items >= 200)
    list.scroll:SetVerticalScroll(100000)
    local last = list.items[#list.items].item
    local shown = false
    for _, row in ipairs(list.rows) do
        if row:IsShown() and row.item == last then shown = true end
    end
    assertTrue(shown)
    assertTrue(#list.rows < 20)
end)

test('a preset icon path stays visible in the edit panel', function()
    open()
    local entry = talents()
    options:Edit(entry)
    assertEquals(entry.data.icon, editPanel.icon.preview:GetTexture())
end)

test('the settings page is up to date when the window opens again', function()
    open()
    options:SetView('settings')
    options.window:Hide()
    SetBinding('CTRL-SHIFT-F8', 'Open Suggestions')
    SetBinding('CTRL-P')
    options:ShowFrame()
    local settings = QF:GetModule('options-settings')
    assertEquals(GetBindingKey('Open Suggestions'), settings.keybind.keybind:GetText())
end)

test('png icons are loaded with their extension', function()
    for _, path in pairs(QF.textures.ui) do
        assertTrue(path:find('%.png$') ~= nil)
    end
end)

test('the notice names the preset and goes away by itself', function()
    open()
    local entry = talents()
    options:AddEntry(entry.data)
    assertEquals('Already in your search', toast.title:GetText())
    assertEquals('Open Talents, from Interface Panels', toast.detail:GetText())
    Mecha.AdvanceTime(3)
    assertTrue(toast.frame:IsVisible())
    options:AddEntry(entry.data)
    Mecha.AdvanceTime(3)
    assertTrue(toast.frame:IsVisible())
    Mecha.AdvanceTime(3)
    assertFalse(toast.frame:IsShown())
end)

test('the notice shows on the settings page and closes with the window', function()
    open()
    options:SetView('settings')
    C_Item.PickupItem(6948)
    Mecha.AdvanceTime(0.1)
    options.dropZone:GetScript('OnReceiveDrag')(options.dropZone)
    assertTrue(toast.frame:IsVisible())
    options.window:Hide()
    assertFalse(toast.frame:IsShown())
end)

test('box art is smaller than the smallest frame that uses it', function()
    open()
    for _, frame in ipairs({ options.searchFrame, options.close, toast.frame }) do
        assertEquals(QF.textures.box.border, frame.DialogBorder:GetTexture())
        assertEquals(6, (frame.DialogBorder:GetTextureSliceMargins()))
        assertTrue(frame:GetHeight() >= 16 and frame:GetWidth() >= 16)
    end
end)
