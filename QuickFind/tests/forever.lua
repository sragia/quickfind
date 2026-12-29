local _, QF = ...

-- The simulator runs Retail, so these only check QuickFind's own choices
QF.IsForever = function() return true end

local model = QF:GetModule('options-model')

test('presets for things Forever lacks are not registered', function()
    assertTrue(QF.presets.Bosses.retailOnly)
    assertNil(QF.presets.Portals.retailOnly)
    assertNil(QF.presets.Mounts.retailOnly)
    assertNil(QF.presets.Toys.retailOnly)
    assertNil(QF.presets['Interface Panels'].retailOnly)

    local preset = { name = 'Retail Test', retailOnly = true, getData = function() return {} end }
    QF.createPreset(preset)
    assertNil(QF.presets['Retail Test'])
    local stub = QF.IsForever
    QF.IsForever = function() return false end
    QF.createPreset(preset)
    assertNotNil(QF.presets['Retail Test'])
    QF.presets['Retail Test'] = nil
    QF.IsForever = stub
end)

test('Forever gets the portals that exist there', function()
    local entries = QF.presets.Portals.getData()
    assertCount(46, entries)
    local runed
    for _, entry in ipairs(entries) do
        assertNil(entry.always)
        if entry.itemId == 18984 then runed = entry end
    end
    assertEquals(QF.LOOKUP_TYPE.ITEM, runed.type)
end)

test('Forever gets its own panels', function()
    Mecha.AdvanceTime(8)
    local bucket = QF.builtPresets['Interface Panels']
    for _, id in ipairs({ 'achievements', 'groupfinder', 'pvp', 'professions', 'talents', 'spellbook',
        'character', 'reputations', 'currencies', 'addons', 'guildchat', 'mounts', 'pets', 'toys', 'wardrobe' }) do
        assertNotNil(bucket['Interface Panels' .. id])
    end
    for _, id in ipairs({ 'specializations', 'LFD', 'LFG', 'LFR', 'quickmatch', 'ratedpvp', 'lfgpvp',
        'mythicplusdungeons', 'heirlooms', 'encounterjournal' }) do
        assertNil(bucket['Interface Panels' .. id])
    end
    assertEquals('Open Legacy Challenges', bucket['Interface Panelsachievements'].name)
    for _, entry in pairs(bucket) do
        assertNotNil(loadstring(entry.lua))
        for _, missing in ipairs({ 'PVEFrame', 'PVPQueueFrame', 'EncounterJournal', 'ProfessionsBookFrame',
            'AchievementsFrame' }) do
            assertNil(entry.lua:find(missing, 1, true))
        end
    end
end)

test('lower spell ranks follow the show all ranks option', function()
    Mecha.AdvanceTime(8)
    C_ActionBar.IsHighestSpellRank = function(spellID) return spellID ~= 642 end

    local function offered()
        model:Invalidate()
        for _, candidate in ipairs(model:GetCandidates()) do
            if candidate.data.spellId == 642 then return true end
        end
        return false
    end

    SetCVar('ShowAllSpellRanks', '0')
    assertFalse(offered())
    SetCVar('ShowAllSpellRanks', '1')
    assertTrue(offered())
end)
