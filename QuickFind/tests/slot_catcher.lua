local _, QF = ...

local options = QF:GetModule('options-core')
local toast = QF:GetModule('options-toast')

local function open()
    Mecha.AdvanceTime(8)
    SetCVar('lockActionBars', '0')
    options:ShowFrame()
    Mecha.FinishAnimations()
end

local function count()
    local n = 0
    for _ in pairs(QF.data) do n = n + 1 end
    return n
end

local function offered()
    return options.slotCatcher ~= nil and options.slotCatcher:IsShown()
end

-- First, before the tests that use the action bar functions themselves and taint the bars
test('in combat the drop only adds the entry', function()
    open()
    local before = count()
    Mecha.Drag(ActionButton9, options.window)
    assertTrue(offered())
    assertNotBlocked(function()
        Mecha.EnterCombat()
        assertFalse(offered())
        options.dropZone:GetScript('OnReceiveDrag')(options.dropZone)
        options:HideFrame()
        Mecha.FinishAnimations()
        options:ShowFrame()
    end)
    assertEquals(before + 1, count())
    assertNil(GetCursorInfo())
    Mecha.LeaveCombat()
end)

test('an action dragged off a bar is offered its slot back', function()
    open()
    Mecha.Drag(ActionButton5, options.window)
    assertFalse(C_ActionBar.HasAction(5))
    assertTrue(offered())
    assertEquals(5, options.slotCatcher:GetAttribute('slot'))
    local catcher, zone = options.slotCatcher, options.dropZone
    assertTrue(math.abs(catcher:GetLeft() * catcher:GetEffectiveScale() - zone:GetLeft() * zone:GetEffectiveScale()) < 1)
    assertTrue(math.abs(catcher:GetTop() * catcher:GetEffectiveScale() - zone:GetTop() * zone:GetEffectiveScale()) < 1)
    assertTrue(catcher:GetFrameLevel() > zone:GetFrameLevel())
    assertFalse((options.window:IsProtected()))
    ClearCursor()
    assertFalse(offered())
end)

-- The simulator does not fill an empty slot from PickupAction, so this checks which slot is asked for
test('the drop goes through the secure handler and adds the entry', function()
    open()
    Mecha.Drag(ActionButton5, options.window)
    ClearCursor()
    Mecha.Drag(ActionButton4, options.window)
    ClearCursor()
    local before = count()
    local slots = {}
    hooksecurefunc('PickupAction', function(slot) table.insert(slots, slot) end)
    -- Mecha.Drag needs a target that is visible from the start
    options.slotCatcher:Show()
    Mecha.Drag(ActionButton3, options.slotCatcher)
    assertEquals('3,3', table.concat(slots, ','))
    assertNil(GetCursorInfo())
    assertEquals(before + 1, count())
    assertEquals('Added to your search', toast.title:GetText())
    assertFalse(offered())
    assertFalse(options.dropZone:IsShown())
end)

test('only drags that empty a slot are offered it back', function()
    open()
    C_Spell.PickupSpell(116)
    assertTrue(options.dropZone:IsShown())
    assertFalse(offered())
    ClearCursor()

    PickupAction(1, true)
    assertFalse(offered())
    ClearCursor()

    PickupAction(1)
    assertTrue(offered())
    PlaceAction(2)
    assertNotNil(GetCursorInfo())
    assertFalse(offered())
    ClearCursor()

    PickupAction(6)
    assertTrue(offered())
    C_Spell.PickupSpell(116)
    assertFalse(offered())
    ClearCursor()
end)

test('any change of the cursor takes the offer back', function()
    open()
    Mecha.Drag(ActionButton10, options.window)
    assertTrue(offered())
    C_Item.PickupItem(6948)
    assertFalse(offered())
    assertTrue(options.dropZone:IsShown())
    ClearCursor()

    -- also when the cursor is not empty at the time of the event
    Mecha.Drag(ActionButton11, options.window)
    assertTrue(offered())
    QF.handler.callbacks.CURSOR_CHANGED.options()
    assertNotNil(GetCursorInfo())
    assertFalse(offered())
    ClearCursor()
end)

test('nothing is offered while the window is closed', function()
    open()
    PickupAction(7)
    assertTrue(offered())
    options.window:Hide()
    assertFalse(offered())
    ClearCursor()
    PickupAction(8)
    assertFalse(offered())
    options:ShowFrame()
    assertFalse(offered())
    ClearCursor()
end)
