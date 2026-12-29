local addonName, QF = ...

local options = QF:GetModule('options-core')
local gamePage = QF:GetModule('options-game-page')
local model = QF:GetModule('options-model')
local finder = QF:GetModule('finder')
local suggestions = QF:GetModule('suggestions')
local welcome = QF:GetModule('welcome-frame')

local NAME = 'QuickFind Settings'

local function hideWelcome()
    if welcome.window then welcome.window:Hide() end
end

local function disablePresets()
    for name in pairs(QF.enabledPresets) do QF.enabledPresets[name] = false end
end

local function hideOptions()
    if options.window and options.window:IsShown() then
        options:HideFrame()
        Mecha.FinishAnimations()
    end
end

local function search(style, text)
    QF.settings:SetValue('style', style)
    finder:ShowFinder()
    Mecha.AdvanceTime(0.5)
    Mecha.Type(text)
    Mecha.AdvanceTime(0.1)
    if style == QF.styles.DEFAULT or style == QF.styles.COMPACT then
        return suggestions.activeButtons[1]
    end
    return suggestions.rows[1]
end

local function closeSearch()
    finder:HideFinder()
    Mecha.AdvanceTime(0.5)
end

test('the game settings have one QuickFind page', function()
    local found = {}
    for _, category in pairs(SettingsPanel:GetAllCategories()) do
        if category:GetName() == 'QuickFind' then table.insert(found, category) end
    end
    assertEquals(1, #found)
    assertEquals(gamePage.categoryID, found[1]:GetID())
    local callbacks = QF.handler.callbacks.PLAYER_ENTERING_WORLD
    assertNil(callbacks and callbacks['options-game-page'])
end)

test('the button on the page opens the window, also in combat', function()
    hideWelcome()
    Settings.OpenToCategory(gamePage.categoryID)
    assertTrue(gamePage.frame:IsVisible())
    Mecha.Click(gamePage.open)
    Mecha.FinishAnimations()
    assertTrue(options.window:IsShown())

    hideOptions()
    assertFalse(options.window:IsShown())
    Mecha.EnterCombat()
    assertNotBlocked(function() Mecha.Click(gamePage.open) end)
    Mecha.FinishAnimations()
    assertTrue(options.window:IsShown())
    Mecha.LeaveCombat()
end)

test('one Escape closes the window and the game settings', function()
    hideWelcome()
    Settings.OpenToCategory(gamePage.categoryID)
    Mecha.Click(gamePage.open)
    Mecha.FinishAnimations()
    options:SetView('settings')
    Mecha.PressKey('ESCAPE')
    Mecha.AdvanceTime(1)
    assertFalse(options.window:IsShown())
    assertFalse(SettingsPanel:IsShown())
    assertFalse(GameMenuFrame:IsShown())
end)

test('the search finds the settings with every preset off, in every style', function()
    hideWelcome()
    hideOptions()
    QF.data = {}
    disablePresets()
    for _, style in pairs(QF.styles) do
        for _, text in ipairs({ 'options', 'qf' }) do
            assertEquals(NAME, search(style, text).suggestion.data.name)
            closeSearch()
        end
        local first = search(style, 'settings')
        assertEquals(NAME, first.suggestion.data.name)
        assertEquals('CLICK QuickFindSuggestion:LeftButton', GetBindingAction('ENTER', true))
        assertNotBlocked(function() Mecha.Click(first) end)
        Mecha.AdvanceTime(1)
        assertTrue(options.window:IsShown())
        assertFalse(finder.container:IsShown())
        assertNil(next(QF.data))
        hideOptions()
    end
end)

test('Interface Panels do not list the page, and the entry is only in the search', function()
    hideWelcome()
    QF.data = {}
    QF.enabledPresets['Interface Panels'] = true
    Mecha.AdvanceTime(8)
    assertNotNil(next(QF.builtPresets['Interface Panels']))
    for _, entry in pairs(QF.builtPresets['Interface Panels']) do
        assertNotEquals('Open QuickFind settings', entry.name)
    end
    assertEquals(NAME, search(QF.styles.DEFAULT, 'settings').suggestion.data.name)
    closeSearch()
    for _, section in ipairs(model:GetView('everything', NAME)) do
        for _, item in ipairs(section.items) do
            assertNotEquals(NAME, item.data.name)
        end
    end
end)
