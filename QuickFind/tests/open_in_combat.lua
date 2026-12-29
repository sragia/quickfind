local _, QF = ...

local options = QF:GetModule('options-core')

test('the window can be opened for the first time in combat', function()
    Mecha.AdvanceTime(8)
    Mecha.EnterCombat()
    assertNotBlocked(function() options:ShowFrame() end)
    Mecha.LeaveCombat()
end)
