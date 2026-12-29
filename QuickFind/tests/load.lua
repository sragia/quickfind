local addonName, QF = ...

test('loads and initializes', function()
    assertTrue(C_AddOns.IsAddOnLoaded(addonName))
    assertEquals('function', type(SlashCmdList.QF))
    assertEquals('table', type(QF.data))
end)
