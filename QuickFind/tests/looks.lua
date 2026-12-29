local addonName, QF = ...

local finder = QF:GetModule('finder')
local suggestions = QF:GetModule('suggestions')
local looks = QF:GetModule('finder-looks')

local PANEL_STYLES = { 'MODERN', 'TOP_PICK', 'SPELLBOOK', 'DELVE_CARD' }

local function addEntries(count)
    QF.data = {}
    for i = 1, count do
        QF.data['t' .. i] = { type = 'MOUNT', mountName = 'Mount ' .. i, name = ('Testmount %02d'):format(i), tags = '', icon = 134400, created = i }
    end
end

local function open(style, text)
    Mecha.LeaveCombat()
    QF.settings:SetValue('style', QF.styles[style])
    finder:ShowFinder()
    Mecha.AdvanceTime(0.5)
    if text then
        Mecha.Type(text)
        Mecha.AdvanceTime(0.05)
    end
end

local function close()
    finder:HideFinder()
    Mecha.AdvanceTime(0.5)
end

local function near(expected, actual)
    assertTrue(math.abs(expected - actual) < 0.1)
end

local function assertOneSelected(index)
    for i, row in ipairs(suggestions.rows) do
        assertEquals(i == index and 1 or 0, row.weight)
    end
    assertEquals(suggestions.rows[index], suggestions.selectedRow)
end

test('every panel look shows results inside its panel', function()
    addEntries(30)
    for _, style in ipairs(PANEL_STYLES) do
        open(style, 'testmount')
        local rows = suggestions.rows
        assertEquals(QF.settings.maxSuggestions, #rows)
        assertOneSelected(1)
        near(finder.panel:GetTop() - finder.panel.look.top, rows[1]:GetTop())
        near(finder.panel:GetBottom() + finder.panel.look.bottom, rows[#rows]:GetBottom())
        near(finder.panel:GetLeft() + finder.panel.look.rowX, rows[1]:GetLeft())
        assertTrue(rows[1]:GetFrameLevel() > finder.panel:GetFrameLevel())
        close()
        assertFalse(finder.container:IsShown())
        assertFalse(suggestions.suggestionContainer:IsShown())
    end
end)

test('without results a panel shows a message and Enter does nothing', function()
    addEntries(3)
    local before = GetBindingAction('ENTER', true)
    for _, style in ipairs(PANEL_STYLES) do
        open(style)
        assertEquals(0, #suggestions.rows)
        assertEquals('What are you looking for?', finder.panel.title:GetText())
        Mecha.Type('testmount')
        assertNotEquals(before, GetBindingAction('ENTER', true))
        assertEquals('', finder.panel.title:GetText() or '')
        Mecha.Type('zz|')
        assertEquals(0, #suggestions.rows)
        assertMatches(finder.panel.title:GetText(), 'No results for')
        assertEquals(before, GetBindingAction('ENTER', true))
        close()
    end
end)

test('Top Pick grows the selected row and keeps the size of the list', function()
    addEntries(5)
    open('TOP_PICK', 'testmount')
    local rows, look = suggestions.rows, finder.panel.look
    local bottom = rows[5]:GetBottom()
    near(look.rowHeight + look.grow, rows[1]:GetHeight())
    suggestions:SelectNext()
    assertEquals(rows[2], suggestions.selectedRow)
    for _ = 1, 4 do
        Mecha.AdvanceTime(0.03)
        near(2 * look.rowHeight + look.grow, rows[1]:GetHeight() + rows[2]:GetHeight())
        near(bottom, rows[5]:GetBottom())
    end
    -- Turning around in the middle of the animation
    suggestions:SelectNext(true)
    suggestions:SelectNext(true)
    Mecha.AdvanceTime(0.5)
    assertOneSelected(5)
    near(bottom, rows[5]:GetBottom())
    assertNil(suggestions.growth)
    close()
end)

test('the keyboard wraps around and the mouse moves the same selection', function()
    addEntries(4)
    open('MODERN', 'testmount')
    suggestions:SelectNext(true)
    assertOneSelected(4)
    suggestions:SelectNext()
    assertOneSelected(1)
    Mecha.Hover(suggestions.rows[3])
    Mecha.AdvanceTime(0.05)
    assertOneSelected(3)
    close()
end)

test('combat closes a panel without blocked actions', function()
    addEntries(5)
    for _, style in ipairs(PANEL_STYLES) do
        open(style, 'testmount')
        suggestions:SelectNext()
        assertNotBlocked(function()
            Mecha.EnterCombat()
            Mecha.AdvanceTime(1)
        end)
        assertFalse(finder.container:IsShown())
        assertFalse(suggestions.suggestionContainer:IsShown())
        open(style)
        assertEquals(0, #suggestions.rows)
        close()
    end
end)

test('closing after combat has started does nothing blocked', function()
    addEntries(5)
    local enter = GetBindingAction('ENTER', true)
    for _, style in ipairs({ 'DEFAULT', 'MODERN' }) do
        open(style, 'testmount')
        Mecha.EnterCombat()
        -- The release of a click that started the combat closes search again
        assertNotBlocked(function() finder:HideFinder() end)
        assertEquals(enter, GetBindingAction('ENTER', true))
        close()
    end
end)

test('Default and Compact work after a panel look', function()
    addEntries(5)
    open('SPELLBOOK', 'testmount')
    close()
    open('DEFAULT', 'testmount')
    assertNil(finder.panel)
    assertEquals(5, #suggestions.activeButtons)
    assertEquals(0, #suggestions.rows)
    assertTrue(finder.editBox.Background:IsShown())
    local _, size = finder.editBox:GetFont()
    near(9, size)
    close()
end)

test('the number of rows is limited to what fits on the screen', function()
    local look = looks.list[QF.styles.TOP_PICK]
    local height = look.top + look.bottom + look.grow
    assertEquals(3, looks:GetMaxRows(look, height + 3 * look.rowHeight + 2 * look.gap))
    assertEquals(2, looks:GetMaxRows(look, height + 3 * look.rowHeight + 2 * look.gap - 1))
    assertEquals(1, looks:GetMaxRows(look, 10))
end)

test('the preview shows every look and binds nothing', function()
    Mecha.LeaveCombat()
    local options, settings = QF:GetModule('options-core'), QF:GetModule('options-settings')
    local enter = GetBindingAction('ENTER', true)
    options:ShowFrame()
    Mecha.FinishAnimations()
    options:SetView('settings')
    for _, card in ipairs(settings.cards) do
        Mecha.Click(card)
        assertEquals(card.style, QF.settings.style)
        local look = looks:Get()
        assertEquals(look == nil, settings.box:IsShown())
        for key, panel in pairs(settings.previewPanels) do
            assertEquals(key == look, panel:IsShown())
        end
        assertTrue(not look or settings.previewPanels[look] ~= nil)
    end
    assertEquals(enter, GetBindingAction('ENTER', true))
end)
