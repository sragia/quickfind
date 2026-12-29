---@class QF
local QF = select(2, ...)

---@class ExalityFrames
local EXFrames = QF.EXFrames

---@class OptionsCore
local options = QF:GetModule('options-core')

---@class OptionsWidgets
local widgets = QF:GetModule('options-widgets')
---@class OptionsToast
local toast = QF:GetModule('options-toast')
---@class OptionsModel
local model = QF:GetModule('options-model')
---@class OptionsSidebar
local sidebar = QF:GetModule('options-sidebar')
---@class OptionsList
local list = QF:GetModule('options-list')
---@class OptionsEditPanel
local editPanel = QF:GetModule('options-edit')
---@class OptionsScriptEditor
local scriptEditor = QF:GetModule('options-script')
---@class OptionsSettings
local settings = QF:GetModule('options-settings')
---@class Presets
local presets = QF:GetModule('presets')

local theme = QF.theme
local ui = QF.textures.ui

options.view = 'everything'
options.query = ''

local EVENTS = { 'CURSOR_CHANGED', 'BAG_UPDATE_DELAYED', 'SPELLS_CHANGED', 'PLAYER_REGEN_DISABLED' }

local function entryName(data)
    return (data.name and data.name ~= '') and data.name or 'No name'
end

local function placeholderText(view)
    local preset = view:match('^preset:(.+)$')
    if preset then
        return 'Search ' .. preset
    elseif view == 'mine' then
        return 'Search your entries'
    elseif view == 'hidden' then
        return 'Search hidden entries'
    end
    return 'Find an entry, or add anything by name'
end

local function createSearch(self, main)
    local frame = CreateFrame('Frame', nil, main)
    frame:SetPoint('TOPLEFT', 16, -13)
    frame:SetSize(554, 37)
    widgets:Box(frame, theme.backgroundDeep, theme.border)
    self.searchFrame = frame

    local icon = frame:CreateTexture(nil, 'ARTWORK')
    icon:SetTexture(ui.search)
    icon:SetSize(13, 13)
    icon:SetPoint('LEFT', 11, 0)
    icon:SetVertexColor(unpack(theme.textMuted))

    local input = CreateFrame('EditBox', nil, frame)
    input:SetAutoFocus(false)
    widgets:SetFont(input, 14, theme.text)
    input:SetPoint('TOPLEFT', 32, -1)
    input:SetPoint('BOTTOMRIGHT', -8, 1)
    input:SetAltArrowKeyMode(false)
    self.search = input

    self.placeholder = widgets:Text(frame, 14, theme.gray)
    self.placeholder:SetPoint('LEFT', input, 'LEFT')

    input:SetScript('OnTextChanged', function (editbox)
        self:SetQuery(editbox:GetText())
    end)
    input:SetScript('OnArrowPressed', function (_, key)
        if key == 'UP' then
            list:Move(-1)
        elseif key == 'DOWN' then
            list:Move(1)
        end
    end)
    input:SetScript('OnTabPressed', function ()
        list:Move(IsShiftKeyDown() and -1 or 1)
    end)
    input:SetScript('OnEnterPressed', function ()
        list:Activate()
    end)
    input:SetScript('OnEscapePressed', function (editbox)
        if editbox:GetText() ~= '' then
            editbox:SetText('')
            self:SetQuery('')
        else
            self:HideFrame()
        end
    end)
    input:SetScript('OnEditFocusGained', function ()
        frame.DialogBorder:SetVertexColor(unpack(theme.accent))
    end)
    input:SetScript('OnEditFocusLost', function ()
        frame.DialogBorder:SetVertexColor(unpack(theme.border))
    end)

    local line = widgets:Gradient(main, 'HORIZONTAL')
    line:SetHeight(2)
    line:SetPoint('TOPLEFT', 16, -58)
    line:SetPoint('TOPRIGHT', -16, -58)
    self.searchLine = line
end

local function createFooter(self, main)
    local footer = CreateFrame('Frame', nil, main)
    footer:SetPoint('BOTTOMLEFT', 16, 0)
    footer:SetPoint('BOTTOMRIGHT', -16, 0)
    footer:SetHeight(46)
    self.footer = footer

    local line = widgets:Solid(footer, theme.border)
    line:SetPoint('TOPLEFT')
    line:SetPoint('TOPRIGHT')
    line:SetHeight(1)

    self.footerText = widgets:Text(footer, 10, theme.textMuted)
    self.footerText:SetPoint('LEFT')
    self.footerText:SetWidth(440)
    self.footerText:SetWordWrap(false)
    self.footerText:SetText('Drop a spell, item or mount here to add it')

    self.writeScript = widgets:Button(footer, {
        text = 'Write a Script',
        icon = ui.code,
        onClick = function () self:WriteScript() end
    })
    self.writeScript:SetPoint('RIGHT')

    self.showAll = widgets:Button(footer, {
        text = 'Show All Again',
        onClick = function ()
            presets:resetDisabled()
            self:Refresh()
        end
    })
    self.showAll:SetPoint('RIGHT')
end

local function drop(self)
    local data = model:FromCursor()
    if not data then return end
    ClearCursor()
    self.dropZone:Hide()
    self:AddEntry(data)
end

local function createDropZone(self, main)
    local zone = CreateFrame('Frame', nil, main)
    zone:SetAllPoints()
    zone:SetFrameLevel(main:GetFrameLevel() + 120)
    zone:EnableMouse(true)
    zone:Hide()
    self.dropZone = zone

    local dim = widgets:Fill(zone, { 0, 0, 0, 0.75 })
    dim:ClearAllPoints()
    dim:SetPoint('TOPLEFT', 8, -8)
    dim:SetPoint('BOTTOMRIGHT', -8, 8)

    local border = CreateFrame('Frame', nil, zone)
    border:SetAllPoints(dim)
    local violet = theme.violet
    widgets:Box(border, { violet[1], violet[2], violet[3], 0.08 }, violet)

    zone.text = widgets:Text(border, 15)
    zone.text:SetPoint('CENTER')
    zone.text:SetWidth(460)
    zone.text:SetJustifyH('CENTER')

    zone:SetScript('OnReceiveDrag', function () drop(self) end)
    zone:SetScript('OnMouseUp', function () drop(self) end)
end

---Lies over the drop zone while an action from a bar can go back to its slot.
---Blizzard's secure handler places it: PlaceAction from here would taint the action button.
---Has no tie to the window, which would make the window protected.
local function createSlotCatcher(self)
    local catcher = CreateFrame('Frame', nil, UIParent, 'SecureHandlerDragTemplate')
    catcher:EnableMouse(true)
    catcher:SetAttribute('_onreceivedrag', [[ return 'action', self:GetAttribute('slot') ]])
    catcher:HookScript('OnReceiveDrag', function ()
        ClearCursor()
        self:AddEntry(catcher.data)
    end)
    catcher:SetScript('OnMouseUp', function () drop(self) end)
    return catcher
end

local function hideSlotCatcher(self)
    if self.slotCatcher and self.slotCatcher:IsShown() then
        self.slotCatcher:Hide()
    end
end

local function showSlotCatcher(self, slot, data)
    self.slotCatcher = self.slotCatcher or createSlotCatcher(self)
    local catcher, zone = self.slotCatcher, self.dropZone
    local scale = zone:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local left, bottom, width, height = zone:GetRect()
    catcher:ClearAllPoints()
    catcher:SetPoint('BOTTOMLEFT', UIParent, 'BOTTOMLEFT', left * scale, bottom * scale)
    catcher:SetSize(width * scale, height * scale)
    catcher:SetFrameStrata(zone:GetFrameStrata())
    catcher:SetFrameLevel(zone:GetFrameLevel() + 10)
    catcher:SetAttribute('slot', slot)
    catcher.data = data
    catcher:Show()
end

local function hookActionBars(self)
    hooksecurefunc('PickupAction', function (slot)
        hideSlotCatcher(self)
        if InCombatLockdown() or not self.window:IsShown() or C_ActionBar.HasAction(slot) then return end
        local data = model:FromCursor()
        if data then
            showSlotCatcher(self, slot, data)
        end
    end)
    hooksecurefunc('PlaceAction', function () hideSlotCatcher(self) end)
end

local function updateDropZone(self)
    local data = model:FromCursor()
    self.dropZone:SetShown(data ~= nil)
    if data then
        self.dropZone.text:SetText('Drop to add ' .. entryName(data))
    end
end

local function registerEvents(self)
    if self.registered then return end
    self.registered = true
    local handlers = {
        CURSOR_CHANGED = function ()
            hideSlotCatcher(self)
            updateDropZone(self)
        end,
        BAG_UPDATE_DELAYED = function () self:Refresh() end,
        SPELLS_CHANGED = function () self:Refresh() end,
        PLAYER_REGEN_DISABLED = function ()
            hideSlotCatcher(self)
            settings:StopListening()
            editPanel:CloseIconPicker()
        end
    }
    for _, event in ipairs(EVENTS) do
        QF.handler:registerCallback(event, 'options', handlers[event])
    end
end

local function unregisterEvents(self)
    if not self.registered then return end
    self.registered = false
    for _, event in ipairs(EVENTS) do
        QF.handler:unregisterCallback(event, 'options')
    end
end

options.SetupWindow = function (self)
    local window = EXFrames:GetFrame('window-frame'):Create({
        name = 'QuickFindOptions',
        size = { 832, 560 },
        showHeader = false,
        headerInset = 0,
        disableResize = true
    })
    self.window = window
    window:SetBackgroundTexture(EXFrames.assets.textures.ui.panelBg)
    window.Texture:SetVertexColor(unpack(theme.backgroundDeep))
    tinsert(UISpecialFrames, 'QuickFindOptions')

    local container = window.container

    local border = CreateFrame('Frame', nil, window)
    border:SetAllPoints()
    border:SetFrameLevel(window:GetFrameLevel() + 200)
    local borderTexture = border:CreateTexture(nil, 'OVERLAY')
    borderTexture:SetTexture(EXFrames.assets.textures.ui.panelBorder)
    borderTexture:SetTextureSliceMargins(24, 24, 24, 24)
    borderTexture:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
    borderTexture:SetVertexColor(unpack(theme.border))
    borderTexture:SetAllPoints()

    local side = sidebar:Create(container)
    side:SetPoint('TOPLEFT')
    side:SetPoint('BOTTOMLEFT')

    local main = CreateFrame('Frame', nil, container)
    main:SetPoint('TOPLEFT', side, 'TOPRIGHT')
    main:SetPoint('BOTTOMRIGHT')
    self.main = main
    widgets:RightFill(main, theme.background)
    local edge = widgets:Solid(main, theme.border)
    edge:SetPoint('TOPLEFT')
    edge:SetPoint('BOTTOMLEFT')
    edge:SetWidth(1)

    createSearch(self, main)

    local close = widgets:IconButton(main, ui.close, 'Close', function () self:HideFrame() end)
    close:SetPoint('TOPRIGHT', -16, -19)
    self.close = close

    local listFrame = list:Create(main)
    listFrame:SetPoint('TOPLEFT', 0, -68)
    listFrame:SetPoint('BOTTOMRIGHT', 0, 46)

    createFooter(self, main)

    local settingsFrame = settings:Create(main)
    settingsFrame:SetFrameLevel(main:GetFrameLevel() + 1)
    close:SetFrameLevel(main:GetFrameLevel() + 10)

    local panel = editPanel:Create(main)
    panel:SetFrameLevel(main:GetFrameLevel() + 50)

    local script = scriptEditor:Create(main)
    script:SetFrameLevel(main:GetFrameLevel() + 90)

    createDropZone(self, main)
    hookActionBars(self)

    local toastFrame = toast:Create(main)
    toastFrame:SetFrameLevel(main:GetFrameLevel() + 110)

    window:HookScript('OnShow', function ()
        registerEvents(self)
        updateDropZone(self)
        self:Refresh()
        if self.view == 'settings' then
            settings:Show()
        end
    end)
    window:HookScript('OnHide', function ()
        unregisterEvents(self)
        hideSlotCatcher(self)
        settings:StopListening()
        editPanel:CloseIconPicker()
        editPanel:Close()
        toast:Hide()
        self.search:ClearFocus()
    end)

    presets:Observe('built', function ()
        if window:IsShown() then
            self:Refresh()
        end
    end)

    self:SetView(self.view)
end

local function updateFooter(self)
    local hidden = self.view == 'hidden'
    self.showAll:SetShown(hidden)
    self.writeScript:SetShown(not hidden)
    if hidden then
        self.showAll:SetAvailable(#presets:getHidden() > 0)
    end
end

options.SetView = function (self, view)
    if scriptEditor:HasChanges() then
        scriptEditor:ShowUnsaved()
        return
    end
    scriptEditor:Close()
    editPanel:Close()

    self.view = view
    local isSettings = view == 'settings'
    self.searchFrame:SetShown(not isSettings)
    self.searchLine:SetShown(not isSettings)
    list.frame:SetShown(not isSettings)
    self.footer:SetShown(not isSettings)
    self.placeholder:SetText(placeholderText(view))

    model:Invalidate()
    sidebar:Refresh()
    if isSettings then
        self.search:ClearFocus()
        settings:Show()
    else
        settings:Hide()
        list:Refresh(false)
        updateFooter(self)
    end
end

options.SetQuery = function (self, query)
    self.placeholder:SetShown(query == '')
    if query == self.query then return end
    self.query = query
    if self.view ~= 'settings' then
        list:Refresh(false)
    end
end

---Call after every change of data
options.Refresh = function (self)
    model:Invalidate()
    if not self.window then return end
    editPanel:Validate()
    sidebar:Refresh()
    if self.view ~= 'settings' then
        list:Refresh(true)
        updateFooter(self)
    end
end

local function existingText(key)
    local data = QF:getAllSuggestions(nil, nil, true)[key]
    return data.isPreset and entryName(data) .. ', from ' .. data.presetName or entryName(data)
end

options.AddEntry = function (self, data)
    local key, existed = model:Add(data)
    self:Refresh()
    if existed then
        toast:Show('info', 'Already in your search', existingText(key))
    else
        toast:Show('success', 'Added to your search', entryName(data))
    end
end

options.Edit = function (self, item)
    list:Select(item.key)
    editPanel:Open(item.key, item.data)
end

options.HideEntry = function (self, item)
    presets:setDisabledPreset(item.data.presetName, item.data.presetID)
    self:Refresh()
end

options.ShowEntry = function (self, item)
    presets:showEntry(item.data.presetName, item.data.presetID)
    self:Refresh()
end

options.WriteScript = function (self)
    local key = model:Add({ type = QF.LOOKUP_TYPE.LUA, name = 'New Script', icon = 134400, lua = '' })
    self:Refresh()
    list:Select(key)
    editPanel:Open(key, QF.data[key])
    editPanel.name.editBox:SetFocus()
    editPanel.name.editBox:HighlightText()
end

options.ShowFrame = function (self)
    if not self.window then
        self:SetupWindow()
    end
    local welcomeWindow = QF:GetModule('welcome-frame').window
    if welcomeWindow and welcomeWindow:IsShown() then
        welcomeWindow:HideWindow()
    end

    local window = self.window
    if window.fadeOut:IsPlaying() then
        window.fadeOut:Stop()
        window:ShowWindow()
    elseif not window:IsShown() then
        window:ShowWindow()
    end

    if not InCombatLockdown() and self.view ~= 'settings' and not scriptEditor:IsOpen() then
        self.search:SetFocus()
    end
end

options.HideFrame = function (self)
    self.window:HideWindow()
end


SLASH_QF1, SLASH_QF2 = '/QF', '/QUICKFIND'
function SlashCmdList.QF(msg)
    options:ShowFrame()
end
