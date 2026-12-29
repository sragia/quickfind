---@class QF
local QF = select(2, ...)

---@class ExalityFrames
local EXFrames = QF.EXFrames

---@class OptionsSettings
local settings = QF:GetModule('options-settings')

---@class OptionsWidgets
local widgets = QF:GetModule('options-widgets')

---@class FinderLooks
local looks = QF:GetModule('finder-looks')

local theme = QF.theme

local ACTION = 'Open Suggestions'
local HOTKEY_HINT = 'Opens search from anywhere'
local COMBAT_TEXT = 'Can\'t be changed in combat'
local PREVIEW_SCALE = 0.7
-- The looks with a panel are wider
local PANEL_PREVIEW_SCALE = 0.6
local MAX_ROWS = 25

local LOOKS = {
    { style = QF.styles.DEFAULT, label = 'Default', bars = { 6, 6, 6 } },
    { style = QF.styles.COMPACT, label = 'Compact', bars = { 4, 4, 4 } },
    { style = QF.styles.MODERN, label = 'Modern', bars = { 6, 6, 6 }, color = theme.violet },
    { style = QF.styles.TOP_PICK, label = 'Top Pick', bars = { 12, 4, 4 }, color = theme.violet },
    { style = QF.styles.SPELLBOOK, label = 'Spellbook', bars = { 6, 6, 6 }, color = { 0.78, 0.61, 0.37, 1 } },
    { style = QF.styles.DELVE_CARD, label = 'Delve Card', bars = { 6, 6, 6 }, color = { 0.55, 0.3, 0.12, 1 } }
}

local SAMPLES = {
    { name = 'Path of the Arcane Tower', type = QF.LOOKUP_TYPE.SPELL, icon = [[Interface/Icons/Spell_Arcane_PortalDalaran]] },
    { name = 'Path of the Corrupted Foundry', type = QF.LOOKUP_TYPE.SPELL, icon = [[Interface/Icons/Spell_Arcane_PortalOrgrimmar]] },
    { name = 'Path of the Dawnbreaker', type = QF.LOOKUP_TYPE.SPELL, icon = [[Interface/Icons/Spell_Arcane_PortalStormWind]] },
    { name = 'Pathfinder\'s Compass', type = QF.LOOKUP_TYPE.TOY, icon = [[Interface/Icons/INV_Misc_Spyglass_03]] },
    { name = 'Pathfinder\'s Yak', type = QF.LOOKUP_TYPE.MOUNT, icon = [[Interface/Icons/Ability_Mount_RidingHorse]] }
}

-- Hotkey

local function clearBinding()
    local key1, key2 = GetBindingKey(ACTION)
    if key1 then
        SetBinding(key1)
    end
    if key2 then
        SetBinding(key2)
    end
    SaveBindings(GetCurrentBindingSet())
end

settings.ShowHotkeyMessage = function (self, message)
    self.hotkeyHint:SetText(message or HOTKEY_HINT)
    self.hotkeyHint:SetTextColor(unpack(message and theme.danger or theme.textMuted))
end

local function setBinding(self, key)
    if InCombatLockdown() then
        self:ShowHotkeyMessage(COMBAT_TEXT)
        return false
    end

    key = strupper(key)
    local action = GetBindingAction(key)
    if action and action ~= '' and action ~= ACTION then
        self:ShowHotkeyMessage('Already used for ' .. GetBindingName(action))
        return false
    end

    local previous = GetBindingKey(ACTION)
    clearBinding()
    if not SetBinding(key, ACTION) then
        if previous then
            SetBinding(previous, ACTION)
            SaveBindings(GetCurrentBindingSet())
        end
        self:ShowHotkeyMessage('That key can\'t be used')
        return false
    end
    SaveBindings(GetCurrentBindingSet())
    self:ShowHotkeyMessage()
    return true
end

settings.StopListening = function (self)
    local button = self.keybind
    if button and button.isListening then
        button.newKey = nil
        button:StopListening()
    end
end

local function createKeybind(self, parent)
    local button = EXFrames:GetFrame('keybind-frame'):Create({
        name = '',
        onChange = function (key, keybindButton)
            if setBinding(self, key) then
                return true
            end
            if keybindButton.isActive then
                keybindButton:SetIsActive()
            else
                keybindButton:SetInactive()
            end
        end,
        onClear = function ()
            if InCombatLockdown() then
                self:ShowHotkeyMessage(COMBAT_TEXT)
                return
            end
            clearBinding()
            self:ShowHotkeyMessage()
        end,
        keybind = GetBindingKey(ACTION)
    }, parent)
    button:SetSize(96, 27)
    widgets:SetFont(button.keybind, 11)

    local setActive = button.SetIsActive
    button.SetIsActive = function (frame)
        setActive(frame)
        frame.bg:SetVertexColor(unpack(theme.backgroundLight))
    end
    if button.isActive then
        button:SetIsActive()
    end

    -- StartListening makes a call that is restricted in combat
    button:SetScript('OnClick', function (frame)
        if InCombatLockdown() then
            self:ShowHotkeyMessage(COMBAT_TEXT)
            return
        end
        frame:StartListening()
    end)

    return button
end

local function createHotkey(self, frame)
    local label = widgets:Text(frame, 11)
    label:SetPoint('TOPLEFT', 16, -72)
    label:SetText('Hotkey')

    self.hotkeyHint = widgets:Text(frame, 10, theme.textMuted)
    self.hotkeyHint:SetPoint('TOPLEFT', 16, -103)
    self.hotkeyHint:SetWidth(250)
    self.hotkeyHint:SetText(HOTKEY_HINT)

    self.clear = widgets:Button(frame, {
        text = 'Clear',
        style = 'quiet',
        width = 48,
        onClick = function ()
            if InCombatLockdown() then
                self:ShowHotkeyMessage(COMBAT_TEXT)
                return
            end
            self:StopListening()
            clearBinding()
            self.keybind:SetInactive()
            self:ShowHotkeyMessage()
        end
    })
    self.clear:SetPoint('TOPRIGHT', frame, 'TOPLEFT', 266, -70)

    self.keybind = createKeybind(self, frame)
    self.keybind:SetPoint('RIGHT', self.clear, 'LEFT', -6, 0)
end

-- Look

local function createCard(self, parent, look)
    local card = CreateFrame('Button', nil, parent)
    card:SetSize(121, 60)
    card.style = look.style
    widgets:Box(card, theme.backgroundDeep, theme.border)

    local y = -9
    for i, width in ipairs({ 70, 90, 60 }) do
        local bar = widgets:Solid(card, i == 1 and (look.color or theme.gray) or theme.previewBackdrop)
        bar:SetPoint('TOPLEFT', 10, y)
        bar:SetSize(width, look.bars[i])
        y = y - look.bars[i] - 2
    end

    local label = widgets:Text(card, 11)
    label:SetPoint('BOTTOMLEFT', 10, 8)
    label:SetText(look.label)

    card.check = card:CreateTexture(nil, 'ARTWORK')
    card.check:SetTexture(QF.textures.ui.check)
    card.check:SetVertexColor(unpack(theme.match))
    card.check:SetSize(13, 13)
    card.check:SetPoint('BOTTOMRIGHT', -9, 8)

    card:SetScript('OnClick', function ()
        QF.settings:SetValue('style', card.style)
    end)

    return card
end

local function updateCards(self)
    for _, card in ipairs(self.cards) do
        local current = card.style == QF.settings.style
        card.DialogFill:SetVertexColor(unpack(current and theme.backgroundLight or theme.backgroundDeep))
        card.DialogBorder:SetVertexColor(unpack(current and theme.accent or theme.border))
        card.check:SetShown(current)
    end
end

local function createLooks(self, frame)
    local label = widgets:Text(frame, 11)
    label:SetPoint('TOPLEFT', 16, -128)
    label:SetText('Look')

    self.cards = {}
    for i, look in ipairs(LOOKS) do
        local card = createCard(self, frame, look)
        card:SetPoint('TOPLEFT', 16 + (i - 1) % 2 * 129, -147 - math.floor((i - 1) / 2) * 68)
        self.cards[i] = card
    end
end

-- Sliders

local function createRange(frame, key, label, min, max, step)
    local range = EXFrames:GetFrame('range-input'):Create(frame)
    range:Configure({
        label = label,
        min = min,
        max = max,
        step = step,
        currentValue = function () return QF.settings[key] end
    })
    range:SetSize(250, 42)
    widgets:SetFont(range.label, 12, theme.text)

    local function apply(value)
        value = tonumber(value)
        if not value then return end
        value = math.floor(value * 100 + 0.5) / 100
        if value ~= QF.settings[key] then
            QF.settings:SetValue(key, value)
        end
    end
    range:SetOnChange(apply)
    -- The slider only reports when the mouse is released
    range.bar:HookScript('OnUpdate', function ()
        if range.isDragging then
            apply(range.value)
        end
    end)

    return range
end

local function syncRange(range, value)
    range.suppressOnChange = true
    range:SetValue('value', value)
    range.suppressOnChange = false
end

-- Preview

local function createPreview(self, frame)
    local panel = CreateFrame('Frame', nil, frame)
    panel:SetPoint('TOPLEFT', 282, -68)
    panel:SetPoint('BOTTOMRIGHT', -12, 50)
    widgets:Fill(panel, theme.backgroundDeep)

    local title = widgets:Text(panel, 11)
    title:SetPoint('TOPLEFT', 12, -10)
    title:SetText('Preview')

    local note = widgets:Text(panel, 10, theme.gray)
    note:SetPoint('TOPRIGHT', -12, -11)
    self.previewNote = note

    local area = CreateFrame('Frame', nil, panel)
    area:SetPoint('TOPLEFT', 8, -32)
    area:SetPoint('BOTTOMRIGHT', -8, 8)
    area:SetClipsChildren(true)
    local backdrop = widgets:Solid(area, theme.previewBackdrop, 'BACKGROUND')
    backdrop:SetAllPoints()
    self.area = area

    local host = CreateFrame('Frame', nil, area)
    host:SetSize(1, 1)
    host:SetPoint('TOPLEFT')
    self.host = host

    local box = CreateFrame('Frame', nil, host)
    for _, key in ipairs({ 'Background', 'Border', 'SearchIcon' }) do
        box[key] = box:CreateTexture(nil, 'BACKGROUND', nil, -5)
    end
    -- Same anchors as the search box, the compact look depends on them
    box:SetPoint('TOP', 30)
    self.box = box

    local path = box:CreateFontString(nil, 'OVERLAY')
    path:SetFont(QF.default.font, 9, 'OUTLINE')
    path:SetPoint('LEFT')
    path:SetText('path')

    local rows = CreateFrame('Frame', nil, host)
    rows:SetSize(1, 1)
    self.rowsAnchor = rows
    self.previewRows = {}
    self.previewPanels = {}
end

local function previewRow(self, index)
    local row = self.previewRows[index]
    if row then return row end

    ---@class Suggestions
    local suggestions = QF:GetModule('suggestions')
    row = CreateFrame('Frame', nil, self.rowsAnchor)
    suggestions:ConfigureFrame(row)
    -- Selecting a row binds ENTER, so the preview rows never react to the mouse
    row:SetScript('OnEnter', nil)
    row:SetScript('OnLeave', nil)
    row:EnableMouse(false)
    self.previewRows[index] = row
    return row
end

local function previewPanel(self, look)
    local panel = self.previewPanels[look]
    if panel then return panel end

    panel = looks:CreatePanel(self.host, look)
    panel:SetPoint('TOPLEFT')
    local input = panel:CreateFontString(nil, 'OVERLAY')
    input:SetJustifyH('LEFT')
    looks:PlaceInput(input, panel)
    input:SetText('path')

    panel.anchor = CreateFrame('Frame', nil, panel)
    panel.anchor:SetSize(1, 1)
    panel.anchor:SetPoint('TOPLEFT', look.rowX, -look.top)
    panel.rows = {}
    self.previewPanels[look] = panel
    return panel
end

local function updatePanelPreview(self, look, scale)
    local panel = previewPanel(self, look)
    local count = math.min(MAX_ROWS, QF.settings.maxSuggestions)
    local shown = {}
    for i = 1, count do
        local row = panel.rows[i]
        if not row then
            row = CreateFrame('Frame', nil, panel)
            looks:CreateRow(row, look)
            local sample = SAMPLES[(i - 1) % #SAMPLES + 1]
            row.weight = i == 1 and 1 or 0
            looks:SetRow(row, {
                name = sample.name,
                icon = sample.icon,
                note = looks:GetTypeName(sample),
                query = 'path'
            })
            panel.rows[i] = row
        end
        row:Show()
        shown[i] = row
    end
    for i = count + 1, #panel.rows do
        panel.rows[i]:Hide()
    end
    looks:PlaceRows(look, shown, panel.anchor)

    self.host:SetScale(scale)
    self.host:ClearAllPoints()
    self.host:SetPoint('TOPLEFT', self.area, 'TOPLEFT', 12 / scale, -14 / scale)
    looks:SetResults(panel, count)
end

settings.UpdatePreview = function (self)
    local look = looks:Get()
    self.box:SetShown(not look)
    self.rowsAnchor:SetShown(not look)
    for key, panel in pairs(self.previewPanels) do
        panel:SetShown(key == look)
    end
    local previewScale = look and PANEL_PREVIEW_SCALE or PREVIEW_SCALE
    self.previewNote:SetFormattedText('Shown at %d%% of its size', previewScale * 100 + 0.5)
    if look then
        updatePanelPreview(self, look, QF.settings.scale * previewScale)
        return
    end

    local finder = QF:GetModule('finder')
    local suggestions = QF:GetModule('suggestions')
    local scale = QF.settings.scale * PREVIEW_SCALE
    local style = suggestions.style[QF.settings.style]

    self.host:SetScale(scale)
    finder.Style({ editBox = self.box, style = finder.style })
    self.rowsAnchor:ClearAllPoints()
    self.rowsAnchor:SetPoint('TOPLEFT', self.box, 'BOTTOMLEFT', style.leftPoint, style.bottomPoint + finder.diveDistance)

    local count = math.min(MAX_ROWS, QF.settings.maxSuggestions)
    for i = 1, count do
        local row = previewRow(self, i)
        local sample = SAMPLES[(i - 1) % #SAMPLES + 1]
        suggestions:Style(row)
        row:SetPoint('TOPLEFT', self.rowsAnchor, 'BOTTOMLEFT', 0, ((i - 1) * -style.itemHeight) - style.topMargin)
        row:SetText(sample.name)
        row:SetIcon(sample.icon)
        row:SetTag({ text = sample.type, color = QF.default.tagColors[sample.type] })
        row.notAvailable:Hide()
        row:HideSourceIcon()
        row.hoverContainer:SetAlpha(i == 1 and 1 or 0)
        if i == 1 then
            row:SetTextColor(unpack(row.hoverColor))
        else
            row:SetTextColor(1, 1, 1, 1)
        end
        row:Show()
    end
    for i = count + 1, #self.previewRows do
        self.previewRows[i]:Hide()
    end

    -- Rows start 12 from the left of the preview, the search box 14 from its top
    local boxLeft, boxTop = self.box:GetLeft(), self.box:GetTop()
    local hostLeft, hostTop = self.host:GetLeft(), self.host:GetTop()
    if boxLeft and hostLeft then
        local x = 12 / scale - (boxLeft - hostLeft + style.leftPoint)
        local y = -14 / scale - (boxTop - hostTop)
        self.host:ClearAllPoints()
        self.host:SetPoint('TOPLEFT', self.area, 'TOPLEFT', x, y)
    end
end

-- Page

settings.Update = function (self)
    if not self.frame or not self.frame:IsVisible() then return end
    updateCards(self)
    syncRange(self.scale, QF.settings.scale)
    syncRange(self.maxSuggestions, QF.settings.maxSuggestions)
    self:UpdatePreview()
end

settings.Reset = function (self)
    QF.settings:SetValue('scale', QF.default.scale)
    QF.settings:SetValue('maxSuggestions', QF.default.maxSuggestions)
    QF.settings:SetValue('style', QF.styles.DEFAULT)
end

settings.Create = function (self, parent)
    local frame = CreateFrame('Frame', nil, parent)
    self.frame = frame
    frame:SetAllPoints()
    frame:Hide()

    local title = widgets:Text(frame, 15)
    title:SetPoint('TOPLEFT', 16, -24)
    title:SetText('Settings')

    local line = widgets:Gradient(frame, 'HORIZONTAL')
    line:SetHeight(2)
    line:SetPoint('TOPLEFT', 16, -58)
    line:SetPoint('TOPRIGHT', -16, -58)

    createHotkey(self, frame)
    createLooks(self, frame)

    self.scale = createRange(frame, 'scale', 'Size', 0.5, 3, 0.05)
    self.scale:SetPoint('TOPLEFT', 16, -360)
    self.maxSuggestions = createRange(frame, 'maxSuggestions', 'Results shown at once', 1, MAX_ROWS, 1)
    self.maxSuggestions:SetPoint('TOPLEFT', 16, -418)

    local resultsHint = widgets:Text(frame, 10, theme.gray)
    resultsHint:SetPoint('TOPLEFT', self.maxSuggestions, 'BOTTOMLEFT', 0, -4)
    resultsHint:SetText('More results make the list longer')

    createPreview(self, frame)

    local footerLine = widgets:Solid(frame, theme.border)
    footerLine:SetPoint('BOTTOMLEFT', 16, 46)
    footerLine:SetPoint('BOTTOMRIGHT', -16, 46)
    footerLine:SetHeight(1)

    local saved = widgets:Text(frame, 10, theme.textMuted)
    saved:SetPoint('BOTTOMLEFT', 16, 18)
    saved:SetText('Changes are saved right away')

    self.reset = widgets:Button(frame, {
        text = 'Reset to Defaults',
        style = 'quiet',
        onClick = function () self:Reset() end
    })
    self.reset:SetPoint('BOTTOMRIGHT', -8, 10)

    QF.settings:Observe({ 'scale', 'style', 'maxSuggestions' }, function () self:Update() end)

    return frame
end

settings.Show = function (self)
    self.frame:Show()
    self:ShowHotkeyMessage()
    local key = GetBindingKey(ACTION)
    if key then
        self.keybind:SetKeybind(key)
        self.keybind:SetIsActive()
    else
        self.keybind:SetInactive()
    end
    self:Update()
end

settings.Hide = function (self)
    if not self.frame then return end
    self:StopListening()
    self.frame:Hide()
end
