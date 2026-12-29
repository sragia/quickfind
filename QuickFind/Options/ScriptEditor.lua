---@class QF
local QF = select(2, ...)

---@class OptionsScriptEditor
local editor = QF:GetModule('options-script')

---@class OptionsWidgets
local widgets = QF:GetModule('options-widgets')

local theme = QF.theme

local function keepCaretVisible(self)
    if not self.caretTop then return end
    local offset = self.scroll:GetVerticalScroll()
    local height = self.scroll:GetHeight()
    if self.caretTop < offset then
        self.scroll:SetVerticalScroll(self.caretTop)
    elseif self.caretBottom > offset + height then
        self.scroll:SetVerticalScroll(self.caretBottom - height)
    end
end

-- IndentationLib marks the caret with a zero byte
local function getScript(input)
    return (input:GetText():gsub('%z', ''))
end

-- IndentationLib indents the text and pads its end without the player typing
local function normalize(text)
    return (IndentationLib.indentCode(text):gsub('%s+$', ''))
end

local function createInput(self, scroll)
    local input = CreateFrame('EditBox', nil, scroll.child)
    input:SetMultiLine(true)
    input:SetAutoFocus(false)
    widgets:SetFont(input, 11, theme.text)
    input:SetPoint('TOPLEFT')
    input:SetPoint('TOPRIGHT')
    input:SetTextInsets(10, 10, 10, 10)

    input:SetScript('OnTextChanged', function (editbox)
        scroll:UpdateScrollChild(scroll:GetWidth(), editbox:GetHeight())
        keepCaretVisible(self)
    end)
    input:SetScript('OnCursorChanged', function (_, _, y, _, h)
        self.caretTop = -y
        self.caretBottom = -y + h
        keepCaretVisible(self)
    end)
    input:SetScript('OnEscapePressed', function (editbox) editbox:ClearFocus() end)
    IndentationLib.enable(input)

    return input
end

editor.Create = function (self, parent)
    local frame = CreateFrame('Frame', nil, parent)
    self.frame = frame
    frame:SetAllPoints()
    frame:EnableMouse(true)
    frame:Hide()
    widgets:RightFill(frame, theme.background)

    self.title = widgets:Text(frame, 15)
    self.title:SetPoint('TOPLEFT', 16, -24)
    self.title:SetPoint('RIGHT', frame, 'RIGHT', -52, 0)
    self.title:SetWordWrap(false)

    local line = widgets:Gradient(frame, 'HORIZONTAL')
    line:SetHeight(2)
    line:SetPoint('TOPLEFT', 16, -58)
    line:SetPoint('TOPRIGHT', -16, -58)

    local area = CreateFrame('Frame', nil, frame)
    area:SetPoint('TOPLEFT', 16, -68)
    area:SetPoint('BOTTOMRIGHT', -16, 62)
    area:EnableMouse(true)
    widgets:Box(area, theme.backgroundDeep, theme.border)

    local scroll = widgets:ScrollFrame(area)
    scroll:SetPoint('TOPLEFT', 2, -2)
    scroll:SetPoint('BOTTOMRIGHT', -2, 2)
    self.scroll = scroll

    self.input = createInput(self, scroll)
    area:SetScript('OnMouseDown', function () self.input:SetFocus() end)

    self.error = widgets:Text(frame, 10, theme.danger)
    self.error:SetPoint('BOTTOMLEFT', 16, 48)
    self.error:SetPoint('BOTTOMRIGHT', -16, 48)
    self.error:SetWordWrap(false)

    local save = widgets:Button(frame, {
        text = 'Save',
        style = 'primary',
        width = 56,
        onClick = function () self:Save() end
    })
    save:SetPoint('BOTTOMRIGHT', -16, 10)

    local cancel = widgets:Button(frame, {
        text = 'Cancel',
        style = 'quiet',
        onClick = function () self:Close(true) end
    })
    cancel:SetPoint('RIGHT', save, 'LEFT', -6, 0)

    return frame
end

editor.Open = function (self, key, data)
    self.key, self.data = key, data
    self.original = type(data.lua) == 'string' and data.lua or ''
    self.caretTop = nil
    self.title:SetText('Script of ' .. ((data.name and data.name ~= '') and data.name or 'No name'))
    self.error:SetText('')
    self.frame:Show()
    self.input:SetText(self.original)
    self.scroll:SetVerticalScroll(0)
end

editor.IsOpen = function (self)
    return self.frame ~= nil and self.frame:IsShown()
end

editor.HasChanges = function (self)
    return self:IsOpen() and normalize(getScript(self.input)) ~= normalize(self.original)
end

editor.ShowUnsaved = function (self)
    self.error:SetText('Save or cancel your script first')
end

---@param backToPanel? boolean
editor.Close = function (self, backToPanel)
    if not self:IsOpen() then return end
    self.input:ClearFocus()
    self.frame:Hide()

    local key, data = self.key, self.data
    self.key, self.data = nil, nil
    if backToPanel and QF.data[key] ~= nil then
        data = QF.data[key]
    end
    if backToPanel then
        QF:GetModule('options-edit'):Open(key, data)
    end
end

editor.Save = function (self)
    if not self:HasChanges() then
        self:Close(true)
        return
    end

    local text = getScript(self.input)
    local chunk, message = loadstring(text, '=Script')
    if not chunk then
        local line, reason = message:match('^Script:(%d+): (.*)$')
        self.error:SetText(line and ('Line ' .. line .. ': ' .. reason) or message)
        return
    end

    self.key, self.data = QF:GetModule('options-edit'):Store(self.key, self.data, 'lua', text)
    QF:GetModule('options-list').selected = self.key
    self:Close(true)
    QF:GetModule('options-core'):Refresh()
end
