---@class QF
local QF = select(2, ...)

---@class ExalityFrames
local EXFrames = QF.EXFrames

---@class OptionsEditPanel
local editPanel = QF:GetModule('options-edit')

---@class OptionsWidgets
local widgets = QF:GetModule('options-widgets')

local theme = QF.theme
local ui = QF.textures.ui

local COMBAT_TEXT = 'Can\'t be changed in combat'

local function getOptions()
    ---@class OptionsCore
    return QF:GetModule('options-core')
end

local function getModel()
    ---@class OptionsModel
    return QF:GetModule('options-model')
end

local function presetOriginal(data)
    local bucket = data.presetName and QF.builtPresets[data.presetName]
    return bucket and bucket[data.presetName .. data.presetID]
end

---Saves a change. A preset entry becomes an own copy with its first change.
---@return string key
---@return table data
editPanel.Store = function (self, key, data, field, value)
    if (data[field] or '') == value then
        return key, data
    end
    if data.isPreset then
        key = QF:GetModule('presets'):addToData(data)
        data = QF.data[key]
    end
    QF:SaveDataByKey(key, field, value)
    return key, data
end

local function change(self, field, value)
    if not self.key then return end
    local key = self.key
    self.key, self.data = self:Store(key, self.data, field, value)
    local list = QF:GetModule('options-list')
    if list.selected == key then
        list.selected = self.key
    end
    self:UpdateHeader()
    self:UpdateFooter()
    getOptions():Refresh()
end

local function createFooter(self, frame)
    local footer = CreateFrame('Frame', nil, frame)
    footer:SetPoint('BOTTOMLEFT', 16, 13)
    footer:SetPoint('BOTTOMRIGHT', -16, 13)
    footer:SetHeight(27)

    self.delete = widgets:Button(footer, {
        text = 'Delete',
        style = 'quiet',
        onClick = function () self:SetConfirming(true) end
    })
    self.delete:SetPoint('LEFT', -8, 0)

    self.done = widgets:Button(footer, {
        text = 'Done',
        style = 'primary',
        width = 52,
        onClick = function () self:Close() end
    })
    self.done:SetPoint('RIGHT')

    self.question = widgets:Text(footer, 11)
    self.question:SetPoint('LEFT')

    self.confirm = widgets:Button(footer, {
        text = 'Delete',
        style = 'danger',
        width = 56,
        onClick = function () self:Delete() end
    })
    self.confirm:SetPoint('RIGHT')

    self.keep = widgets:Button(footer, {
        text = 'Keep',
        width = 52,
        onClick = function () self:SetConfirming(false) end
    })
    self.keep:SetPoint('RIGHT', self.confirm, 'LEFT', -6, 0)
end

local function createIconInput(self, frame)
    local input = EXFrames:GetFrame('icon-input'):Create(frame, { label = 'Icon' })
    input.inputArea:Hide()
    input:SetWidth(input.iconButton:GetWidth())
    widgets:SetFont(input.label, 10, theme.textMuted)
    input:SetOnChange(function (icon)
        change(self, 'icon', icon)
    end)

    -- The icon picker makes calls that are restricted in combat
    local openPicker = input.iconButton:GetScript('OnClick')
    input.iconButton:SetScript('OnClick', function (...)
        if InCombatLockdown() then
            self.combatText:Show()
            return
        end
        self.combatText:Hide()
        openPicker(...)
    end)

    return input
end

editPanel.Create = function (self, parent)
    local frame = CreateFrame('Frame', nil, parent)
    self.frame = frame
    frame:SetWidth(304)
    frame:SetPoint('TOPRIGHT')
    frame:SetPoint('BOTTOMRIGHT')
    frame:EnableMouse(true)
    frame:Hide()

    widgets:RightFill(frame, theme.background)

    local shadow = frame:CreateTexture(nil, 'BACKGROUND')
    shadow:SetColorTexture(1, 1, 1, 1)
    shadow:SetGradient('HORIZONTAL', CreateColor(0, 0, 0, 0), CreateColor(0, 0, 0, 0.55))
    shadow:SetPoint('TOPRIGHT', frame, 'TOPLEFT')
    shadow:SetPoint('BOTTOMRIGHT', frame, 'BOTTOMLEFT')
    shadow:SetWidth(24)

    local line = widgets:Solid(frame, theme.border)
    line:SetPoint('TOPLEFT')
    line:SetPoint('BOTTOMLEFT')
    line:SetWidth(1)

    local open = frame:CreateAnimationGroup()
    local out = open:CreateAnimation('Translation')
    out:SetOffset(40, 0)
    out:SetDuration(0)
    out:SetOrder(1)
    local slide = open:CreateAnimation('Translation')
    slide:SetOffset(-40, 0)
    slide:SetDuration(0.12)
    slide:SetOrder(2)
    local fade = open:CreateAnimation('Alpha')
    fade:SetFromAlpha(0)
    fade:SetToAlpha(1)
    fade:SetDuration(0.12)
    fade:SetOrder(2)
    self.openAnimation = open

    self.preview = frame:CreateTexture(nil, 'ARTWORK')
    self.preview:SetSize(37, 37)
    self.preview:SetPoint('TOPLEFT', 16, -16)
    self.preview:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    self.title = widgets:Text(frame, 13)
    self.title:SetPoint('TOPLEFT', self.preview, 'TOPRIGHT', 11, -3)
    self.title:SetPoint('RIGHT', frame, 'RIGHT', -44, 0)
    self.title:SetWordWrap(false)

    self.subtitle = widgets:Text(frame, 10, theme.textMuted)
    self.subtitle:SetPoint('TOPLEFT', self.title, 'BOTTOMLEFT', 0, -3)
    self.subtitle:SetPoint('RIGHT', frame, 'RIGHT', -44, 0)
    self.subtitle:SetWordWrap(false)

    local close = widgets:IconButton(frame, ui.close, 'Close', function () self:Close() end)
    close:SetPoint('TOPRIGHT', -14, -22)

    self.name = widgets:Field(frame, 'Name')
    self.name:SetPoint('TOPLEFT', 16, -68)
    self.name:SetPoint('TOPRIGHT', -16, -68)
    self.name:SetOnChange(function (value) change(self, 'name', value) end)

    self.tags = widgets:Field(frame, 'Search words', 'Other words that should find this entry')
    self.tags:SetPoint('TOPLEFT', self.name, 'BOTTOMLEFT', 0, -12)
    self.tags:SetPoint('TOPRIGHT', self.name, 'BOTTOMRIGHT', 0, -12)
    self.tags:SetOnChange(function (value) change(self, 'tags', value) end)

    self.icon = createIconInput(self, frame)
    self.icon:SetPoint('TOPLEFT', self.tags, 'BOTTOMLEFT', 0, -30)

    self.chooseIcon = widgets:Button(frame, {
        text = 'Choose Icon',
        onClick = function () self.icon.iconButton:Click() end
    })
    self.chooseIcon:SetPoint('LEFT', self.icon.iconButton, 'RIGHT', 8, 0)

    self.combatText = widgets:Text(frame, 10, theme.danger)
    self.combatText:SetPoint('TOPLEFT', self.icon.iconButton, 'BOTTOMLEFT', 0, -6)
    self.combatText:SetText(COMBAT_TEXT)
    self.combatText:Hide()

    self.script = widgets:Button(frame, {
        text = 'Edit Script',
        icon = ui.code,
        onClick = function ()
            QF:GetModule('options-script'):Open(self.key, self.data)
        end
    })
    self.script:SetPoint('TOPLEFT', self.icon.iconButton, 'BOTTOMLEFT', 0, -26)

    self.note = widgets:Text(frame, 10, theme.gray)
    self.note:SetPoint('BOTTOMLEFT', 16, 50)
    self.note:SetPoint('BOTTOMRIGHT', -16, 50)

    createFooter(self, frame)

    return frame
end

editPanel.UpdateHeader = function (self)
    local data = self.data
    local typeName = getModel():TypeName(data)
    local origin = 'added by you'
    if data.isPreset then
        origin = 'from ' .. data.presetName
    elseif data.presetName then
        origin = 'changed from ' .. data.presetName
    end

    self.preview:SetTexture(tonumber(data.icon) or data.icon or QF.default.unknownIcon)
    self.title:SetText((data.name and data.name ~= '') and data.name or 'No name')
    self.subtitle:SetText(typeName .. ', ' .. origin)
end

editPanel.UpdateFooter = function (self)
    local data = self.data
    local confirming = self.confirming
    local own = not data.isPreset
    self.canReset = own and presetOriginal(data) ~= nil

    self.delete:SetLabel(self.canReset and 'Reset to Preset' or 'Delete')
    self.delete:SetShown(own and not confirming)
    self.done:SetShown(not confirming)
    self.question:SetShown(confirming)
    self.question:SetText(self.canReset and 'Go back to the preset?' or 'Delete this entry?')
    self.confirm:SetShown(confirming)
    self.confirm:SetLabel(self.canReset and 'Reset' or 'Delete')
    self.keep:SetShown(confirming)

    if getModel():IsHalfMade(data) then
        self.note:SetTextColor(unpack(theme.danger))
        self.note:SetText('This entry does nothing yet. Delete it, and add it again by name or ID.')
    else
        self.note:SetTextColor(unpack(theme.gray))
        self.note:SetText(data.isPreset and 'Changes are kept as your own version.' or '')
    end
end

editPanel.SetConfirming = function (self, confirming)
    self.confirming = confirming
    self:UpdateFooter()
end

editPanel.Open = function (self, key, data)
    local wasShown = self.frame:IsShown()
    self.key, self.data = key, data
    self.confirming = false
    self.combatText:Hide()

    self.name.editBox:ClearFocus()
    self.tags.editBox:ClearFocus()
    self.name:SetEditorValue(data.name)
    self.tags:SetEditorValue(data.tags)
    self.icon:SetEditorValue(data.icon)
    -- The icon input shows a question mark for the texture paths of preset icons
    if data.icon then
        self.icon.preview:SetTexture(tonumber(data.icon) or data.icon)
    end
    self.script:SetShown(data.type == QF.LOOKUP_TYPE.LUA)
    self:UpdateHeader()
    self:UpdateFooter()

    self.frame:Show()
    if not wasShown then
        self.openAnimation:Stop()
        self.openAnimation:Play()
    end
end

editPanel.IsOpen = function (self)
    return self.frame ~= nil and self.frame:IsShown()
end

editPanel.CloseIconPicker = function (self)
    local popup = _G.QuickFindIconSelectorPopup
    if popup and popup:IsShown() then
        popup:Hide()
    end
end

editPanel.Close = function (self)
    if not self.frame then return end
    self:CloseIconPicker()
    self.openAnimation:Stop()
    self.frame:Hide()
    self.key, self.data = nil, nil
end

---Closes the panel when its entry is no longer in search
editPanel.Validate = function (self)
    if not self:IsOpen() then return end
    -- A toy that search lists from Portals is still editable in the Toys preset
    local data = self.data
    local presets = QF:GetModule('presets')
    if data.isPreset and presets:isShownByPortals(data)
        and not presets:isDisabledPreset(data.presetName, data.presetID) then
        return
    end
    for _, entry in ipairs(getModel():GetEntries()) do
        if entry.key == self.key then
            return
        end
    end
    self:Close()
end

editPanel.Delete = function (self)
    QF:DeleteByKey(self.key)
    self:Close()
    getOptions():Refresh()
end
