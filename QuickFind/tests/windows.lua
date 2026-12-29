local addonName, QF = ...

local options = QF:GetModule('options-core')
local settings = QF:GetModule('options-settings')
local welcome = QF:GetModule('welcome-frame')

local function assertColor(expected, texture)
    local r, g, b = texture:GetVertexColor()
    for i, value in ipairs({ r, g, b }) do
        assertTrue(math.abs(expected[i] - value) < 0.01)
    end
end

local function openSettings()
    options:ShowFrame()
    Mecha.FinishAnimations()
    options:SetView('settings')
    return settings
end

test('welcome window uses the QuickFind theme', function()
    welcome:Show()
    assertTrue(welcome.window:IsShown())
    assertColor(QF.theme.background, welcome.window.Texture)
    assertFalse(welcome.window.headerTex:IsShown())
end)

test('opening the configuration closes the welcome window', function()
    welcome:Show()
    Mecha.FinishAnimations()
    Mecha.Click(welcome.openConfigBtn)
    Mecha.FinishAnimations()
    assertFalse(welcome.window:IsShown())
    assertTrue(options.window:IsShown())
end)

test('the slash command closes the welcome window', function()
    welcome:Show()
    Mecha.FinishAnimations()
    SlashCmdList.QF('')
    Mecha.FinishAnimations()
    assertFalse(welcome.window:IsShown())
    assertTrue(options.window:IsShown())
end)

test('a second slash command leaves the window open', function()
    SlashCmdList.QF('')
    Mecha.FinishAnimations()
    SlashCmdList.QF('')
    Mecha.FinishAnimations()
    assertTrue(options.window:IsShown())
    assertEquals(QuickFindOptions, options.window)
end)

test('settings inputs show and save the values', function()
    local page = openSettings()
    assertEquals(QF.settings.scale, page.scale.value)
    page.scale:SetValue('value', 2)
    assertEquals(2, QF.settings.scale)
    page.maxSuggestions:SetValue('value', 7)
    assertEquals(7, QF.settings.maxSuggestions)
    Mecha.Click(page.cards[2])
    assertEquals(QF.styles.COMPACT, QF.settings.style)
    assertTrue(page.cards[2].check:IsShown())
end)

test('reset to defaults', function()
    local page = openSettings()
    page.scale:SetValue('value', 2)
    page.maxSuggestions:SetValue('value', 7)
    Mecha.Click(page.cards[2])
    Mecha.Click(page.reset)
    assertEquals(QF.default.scale, QF.settings.scale)
    assertEquals(QF.default.maxSuggestions, QF.settings.maxSuggestions)
    assertEquals(QF.styles.DEFAULT, QF.settings.style)
    assertEquals(QF.default.scale, page.scale.value)
end)

test('the preview follows the settings and binds nothing', function()
    local enter = GetBindingAction('ENTER', true)
    local page = openSettings()
    local function shownRows()
        local n = 0
        for _, row in ipairs(page.previewRows) do
            if row:IsShown() then n = n + 1 end
        end
        return n
    end
    assertEquals(QF.default.maxSuggestions, shownRows())
    page.maxSuggestions:SetValue('value', 12)
    assertEquals(12, shownRows())
    page.scale:SetValue('value', 2)
    assertTrue(math.abs(page.host:GetScale() - 1.4) < 0.001)
    Mecha.Click(page.cards[2])
    assertEquals(20, Round(page.previewRows[1]:GetHeight()))
    assertEquals(enter, GetBindingAction('ENTER', true))
end)

test('the preview leaves the same gap under the search box as the search', function()
    local finder, suggestions = QF:GetModule('finder'), QF:GetModule('suggestions')
    local page = openSettings()
    QF.data = { gap = { type = 'MOUNT', mountName = 'm', name = 'Testmount', tags = '', icon = 134400, created = 1 } }
    for _, style in ipairs({ QF.styles.DEFAULT, QF.styles.COMPACT }) do
        QF.settings:SetValue('style', style)
        finder:ShowFinder()
        Mecha.AdvanceTime(0.5)
        Mecha.Type('testmount')
        Mecha.FinishAnimations()
        local gap = finder.editBox:GetBottom() - suggestions.activeButtons[1]:GetTop()
        finder:HideFinder()
        Mecha.AdvanceTime(0.5)
        page:UpdatePreview()
        local preview = page.box:GetBottom() - page.previewRows[1]:GetTop()
        assertTrue(math.abs(gap - preview) < 0.1)
    end
end)

test('a refused keybind restores the button and says why', function()
    Mecha.LeaveCombat()
    local page = openSettings()
    local btn = page.keybind
    local label = btn.keybind:GetText()
    btn:StartListening()
    btn.newKey = 'W'
    btn:StopListening()
    assertEquals(label, btn.keybind:GetText())
    assertFalse(btn.isListening)
    assertMatches(page.hotkeyHint:GetText(), 'Already used for')
end)

test('an accepted keybind is bound and shown', function()
    Mecha.LeaveCombat()
    local btn = openSettings().keybind
    btn:StartListening()
    btn.newKey = 'CTRL-SHIFT-F9'
    btn:StopListening()
    assertEquals('CTRL-SHIFT-F9', btn.keybind:GetText())
    assertEquals('Open Suggestions', GetBindingAction('CTRL-SHIFT-F9'))
    Mecha.Click(settings.clear)
    assertEquals('Not Bound', btn.keybind:GetText())
    assertNil(GetBindingKey('Open Suggestions'))
end)

test('the hotkey cannot be changed in combat', function()
    local page = openSettings()
    Mecha.EnterCombat()
    assertNotBlocked(function()
        Mecha.Click(page.keybind)
    end)
    assertFalse(page.keybind.isListening == true)
    assertMatches(page.hotkeyHint:GetText(), 'in combat')
    page:ShowHotkeyMessage()
    assertNotBlocked(function()
        Mecha.Click(page.clear)
    end)
    assertMatches(page.hotkeyHint:GetText(), 'in combat')
    Mecha.LeaveCombat()
end)

test('entering combat stops listening and keeps the old key', function()
    local btn = openSettings().keybind
    btn:StartListening()
    btn.newKey = 'CTRL-SHIFT-F9'
    btn:StopListening()
    btn:StartListening()
    btn.newKey = 'CTRL-SHIFT-F10'
    assertNotBlocked(function()
        Mecha.EnterCombat()
    end)
    assertFalse(btn.isListening)
    assertEquals('CTRL-SHIFT-F9', btn.keybind:GetText())
    assertEquals('Open Suggestions', GetBindingAction('CTRL-SHIFT-F9'))
    Mecha.LeaveCombat()
end)
