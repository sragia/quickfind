---@class QF
local QF = select(2, ...)

---@class ExalityFrames
local EXFrames = QF.EXFrames

---@class OptionsSidebar
local sidebar = QF:GetModule('options-sidebar')

---@class OptionsWidgets
local widgets = QF:GetModule('options-widgets')

local theme = QF.theme
local ui = QF.textures.ui

local PRESET_ICONS = {
    ['Instance Portals'] = ui.portal,
    ['Interface Panels'] = ui.panel,
    ['Mounts'] = ui.mount,
    ['Toys'] = ui.toy,
    ['Bosses'] = ui.boss
}

local function paint(row)
    local color = row.selected and theme.navSelected or theme.backgroundLight
    row.DialogFill:SetVertexColor(color[1], color[2], color[3], (row.selected or row.hovering) and 1 or 0)
    row.mark:SetShown(row.selected)
    local textColor = row.muted and theme.textMuted or theme.text
    row.text:SetTextColor(unpack(textColor))
    row.icon:SetVertexColor(unpack(textColor))
end

local function createRow(parent, view, icon, label)
    local row = CreateFrame('Button', nil, parent)
    row:SetSize(190, 32)
    row.view = view
    widgets:Box(row, theme.navSelected, theme.border)
    row.DialogBorder:Hide()

    row.mark = widgets:Mark(row, 19)

    row.icon = row:CreateTexture(nil, 'ARTWORK')
    row.icon:SetTexture(icon)
    row.icon:SetSize(13, 13)
    row.icon:SetPoint('LEFT', 9, 0)

    row.text = widgets:Text(row, 11)
    row.text:SetPoint('LEFT', 29, 0)
    row.text:SetWordWrap(false)
    row.text:SetText(label)

    row.count = widgets:Text(row, 10, theme.gray)
    row.count:SetJustifyH('RIGHT')

    row:SetScript('OnEnter', function (self)
        self.hovering = true
        paint(self)
    end)
    row:SetScript('OnLeave', function (self)
        self.hovering = false
        paint(self)
    end)
    row:SetScript('OnClick', function (self)
        QF:GetModule('options-core'):SetView(self.view)
    end)

    return row
end

local function createPresetRow(parent, name)
    ---@class Presets
    local presets = QF:GetModule('presets')
    local row = createRow(parent, 'preset:' .. name, PRESET_ICONS[name] or ui.panel, name)
    row.preset = name
    row.toggle = widgets:Toggle(row, presets:isEnabled(name), function (value)
        if value then
            presets:enable(name)
        else
            presets:disable(name)
        end
        QF:GetModule('options-core'):Refresh()
    end)
    -- Offsets are in the toggle's own scale
    row.toggle:SetPoint('RIGHT', row, 'RIGHT', -7 / 0.7, 0)
    row.count:SetPoint('RIGHT', -41, 0)
    row.text:SetPoint('LEFT', 27, 0)
    row.text:SetPoint('RIGHT', row.count, 'LEFT', -3, 0)

    return row
end

sidebar.Create = function (self, parent)
    ---@class Presets
    local presets = QF:GetModule('presets')
    local frame = CreateFrame('Frame', nil, parent)
    frame:SetWidth(210)
    self.frame = frame
    self.rows = {}
    self.presetRows = {}

    local logo = frame:CreateTexture(nil, 'ARTWORK')
    logo:SetTexture(EXFrames.config.logoPath)
    logo:SetSize(27, 27)
    logo:SetPoint('TOPLEFT', 18, -14)

    local title = widgets:Text(frame, 15)
    title:SetPoint('LEFT', logo, 'RIGHT', 8, 0)
    title:SetText('QuickFind')

    local function add(row, ...)
        row:SetPoint(...)
        self.rows[row.view] = row
    end

    local everything = createRow(frame, 'everything', ui.search, 'Everything')
    add(everything, 'TOPLEFT', 10, -54)
    local mine = createRow(frame, 'mine', ui.user, 'My entries')
    add(mine, 'TOPLEFT', everything, 'BOTTOMLEFT', 0, -2)

    local label = widgets:Text(frame, 10, theme.textMuted)
    label:SetPoint('TOPLEFT', mine, 'BOTTOMLEFT', 9, -14)
    label:SetText('Presets')

    local y = -159
    for _, preset in ipairs(presets:getAvailable()) do
        local row = createPresetRow(frame, preset.name)
        add(row, 'TOPLEFT', 10, y)
        self.presetRows[preset.name] = row
        y = y - 34
    end

    local settings = createRow(frame, 'settings', ui.gear, 'Settings')
    add(settings, 'BOTTOMLEFT', 10, 13)
    local hidden = createRow(frame, 'hidden', ui.eyeOff, 'Hidden')
    add(hidden, 'BOTTOMLEFT', settings, 'TOPLEFT', 0, 2)

    for view, row in pairs(self.rows) do
        if not row.preset and view ~= 'settings' then
            row.count:SetPoint('RIGHT', -10, 0)
        end
    end

    return frame
end

sidebar.Refresh = function (self)
    ---@class Presets
    local presets = QF:GetModule('presets')
    local counts = QF:GetModule('options-model'):Counts()
    local view = QF:GetModule('options-core').view

    self.rows.everything.count:SetText(counts.everything)
    self.rows.mine.count:SetText(counts.mine)
    self.rows.hidden.count:SetText(counts.hidden)

    for name, row in pairs(self.presetRows) do
        local enabled = presets:isEnabled(name) == true
        row.count:SetText(counts.presets[name])
        row.toggle:SetQuietly(enabled)
        row.muted = not enabled
    end
    self.rows.hidden.muted = true

    for rowView, row in pairs(self.rows) do
        row.selected = rowView == view
        paint(row)
    end
end
