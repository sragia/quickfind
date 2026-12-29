local _, QF = ...

test('Interface Panels is not switched on by default on Retail', function()
    assertNil(QF.enabledPresets['Interface Panels'])
end)

test('Retail keeps its panels', function()
    Mecha.AdvanceTime(8)
    local bucket = QF.builtPresets['Interface Panels']
    for _, id in ipairs({ 'specializations', 'LFD', 'LFG', 'LFR', 'quickmatch', 'ratedpvp', 'lfgpvp',
        'mythicplusdungeons', 'heirlooms', 'encounterjournal', 'professions' }) do
        assertNotNil(bucket['Interface Panels' .. id])
    end
    assertEquals('Open Achievements', bucket['Interface Panelsachievements'].name)
    assertNil(bucket['Interface Panelsgroupfinder'])
    assertNil(bucket['Interface Panelspvp'])
end)

test('achievements and professions open their windows', function()
    Mecha.AdvanceTime(8)
    local bucket = QF.builtPresets['Interface Panels']
    loadstring(bucket['Interface Panelsachievements'].lua)()
    assertTrue(AchievementFrame:IsShown())
    loadstring(bucket['Interface Panelsprofessions'].lua)()
    assertTrue(ProfessionsBookFrame:IsShown())
end)
