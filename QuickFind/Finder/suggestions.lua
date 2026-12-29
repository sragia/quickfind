---@class QF
local QF = select(2, ...)

local moduleName = 'suggestions'

local finder = QF:GetModule('finder')
local suggestions = QF:GetModule(moduleName)

---@class FinderLooks
local looks = QF:GetModule('finder-looks')

local GROW_TIME = 0.15

-- Always in the search, also with every preset off
local SETTINGS_ENTRY = {
    type = QF.LOOKUP_TYPE.LUA,
    name = 'QuickFind Settings',
    tags = 'options, configuration, preferences, qf',
    icon = QF.textures.icon.interfaceSettings,
    lua = function () QF:GetModule('options-core'):ShowFrame() end
}

suggestions.suggestions = nil

suggestions.style = {
    [QF.styles.DEFAULT] = {
        leftPoint = -25,
        bottomPoint = -15,
        topMargin = 15,
        itemHeight = 32,

        width = 320,
        height = 26,

        bgTexture = QF.default.barBg,
        bgColor = { 0, 0, 0, 0.6 },
        bgSliceMargins = { 0, 0, 0, 0 },
        bgSliceMode = Enum.UITextureSliceMode.Stretched,
        bgPoint = { 'CENTER', -80 },
        bgHeight = 75,
        bgWidth = 350,

        iconSize = 18,
        iconPoint = { 'LEFT', 5, 0 },

        tagFontSize = 6,
        tagPoint = { 'LEFT' },
        tagContainerPoint = { 'LEFT', 'RIGHT', 10, 0 },

        fontSize = 8,
        fontPoint = { 'LEFT', 'RIGHT', 10, 0 },

        hoverTexture = QF.default.barBorderGlow,
        hoverPoint = { 'CENTER', -30 },
        hoverHeight = 75,
        hoverWidth = 350,
        hoverSliceMargins = { 0, 0, 0, 0 },
        hoverSliceMode = Enum.UITextureSliceMode.Stretched,

        cdPoint = { 'RIGHT', 'RIGHT', -10, 0 },

        sourceIconSize = 14,
        sourceIconPoint = { 'RIGHT', -10, 0 },

        notAvailablePoint = { 'RIGHT', 'RIGHT', -10, 0 },

    },
    [QF.styles.COMPACT] = {

        leftPoint = -20,
        bottomPoint = -20,
        topMargin = 5,
        itemHeight = 22,


        width = 270,
        height = 20,

        bgTexture = QF.textures.styles.compact.background,
        bgColor = { 0, 0, 0, 0.6 },
        bgSliceMargins = { 5, 5, 5, 5 },
        bgSliceMode = Enum.UITextureSliceMode.Stretched,
        bgPoint = { 'CENTER' },
        bgHeight = 20,
        bgWidth = 270,

        borderShow = false,

        iconSize = 14,
        iconPoint = { 'LEFT', 5, 0 },

        tagFontSize = 6,
        tagPoint = { 'LEFT' },
        tagContainerPoint = { 'LEFT', 'RIGHT', 10, 0 },

        fontSize = 8,
        fontPoint = { 'LEFT', 'RIGHT', 10, 0 },

        hoverTexture = QF.textures.styles.compact.border,
        hoverPoint = { 'CENTER' },
        hoverHeight = 20,
        hoverWidth = 270,
        hoverSliceMargins = { 5, 5, 5, 5 },
        hoverSliceMode = Enum.UITextureSliceMode.Stretched,
        cdPoint = { 'RIGHT', 'RIGHT', -10, 0 },

        sourceIconSize = 14,
        sourceIconPoint = { 'RIGHT', -10, 0 },

        notAvailablePoint = { 'RIGHT', 'RIGHT', -10, 0 },
    }
}

suggestions.init = function (self)
    self.suggestionContainer = CreateFrame('Frame', 'QFSuggestionsContainer',
        UIParent)
    self.suggestionContainer:SetSize(1, 1)
    self.suggestionContainer:SetFrameStrata('DIALOG')

    -- Suggestion Pool
    self.buttonPool = CreateFramePool('BUTTON', self.suggestionContainer,
        'SecureActionButtonTemplate')

    self.secureButton = CreateFrame('Button', 'QuickFindSuggestion', UIParent,
        'SecureActionButtonTemplate')

    self.suggestionContainer:RegisterEvent('PLAYER_REGEN_DISABLED')
    self.suggestionContainer:SetScript('OnEvent', function (self, event)
        if (event == 'PLAYER_REGEN_DISABLED') then self:Hide() end
    end)

    -- Hide/Show Animations
    self.suggestionContainer.fadeIn = QF.utils.animation.fade(
        self.suggestionContainer, 0.2, 0, 1)
    self.suggestionContainer.fadeOut = QF.utils.animation.fade(
        self.suggestionContainer, 0.2, 1, 0.3)
    self.suggestionContainer.fadeOut:SetScript('OnFinished', function ()
        if (not InCombatLockdown()) then
            self.suggestionContainer:Hide()
            self.buttonPool:ReleaseAll()
        end
    end)
    self:CreatePanelParts()
    QF.utils.animation.diveIn(self.suggestionContainer, 0.2, 0, 20, 'IN',
        self.suggestionContainer.fadeIn)
    QF.utils.animation.diveIn(self.suggestionContainer, 0.2, 0, -20, 'OUT',
        self.suggestionContainer.fadeOut)

    self:AttachToEditBox()
end

suggestions.Hide = function (self)
    if (self.suggestionContainer) then
        self:ClearBindings()
        self.suggestionContainer.fadeOut:Play()
    end
    self:ClearSuggestions()
end

suggestions.Show = function (self)
    if (self.suggestionContainer and not InCombatLockdown()) then
        self:ReleaseRows()
        local left, bottom = finder.editBox:GetRect()
        local scale = finder.container:GetScale()
        self.suggestionContainer:SetScale(scale)
        local style = self.style[QF.settings.style]
        self.suggestionContainer:SetPoint('TOPLEFT', UIParent, 'BOTTOMLEFT',
            left + style.leftPoint, bottom + style.bottomPoint)
        self.suggestionContainer:Show()
        self.suggestionContainer.fadeIn:Play()
    end
end

suggestions.GetSuggestions = function (self)
    if (self.suggestions) then
        return self.suggestions
    end
    self.suggestions = QF:getAllSuggestions()
    self.suggestions.quickFindSettings = SETTINGS_ENTRY
    return self.suggestions
end

suggestions.ClearSuggestions = function (self)
    self.suggestions = nil
end

suggestions.Style = function (self, frame)
    local style = suggestions.style[QF.settings.style]

    if (style) then
        frame:SetSize(style.width, style.height)

        frame.bg:SetTexture(style.bgTexture)
        frame.bg:SetVertexColor(unpack(style.bgColor))
        frame.bg:SetTextureSliceMargins(unpack(style.bgSliceMargins))
        frame.bg:SetTextureSliceMode(style.bgSliceMode)
        frame.bg:SetPoint(unpack(style.bgPoint))
        frame.bg:SetHeight(style.bgHeight)
        frame.bg:SetWidth(style.bgWidth)

        frame.icon:SetSize(style.iconSize, style.iconSize)
        frame.icon:SetPoint(unpack(style.iconPoint))

        frame.tag:SetFont(QF.default.font, style.tagFontSize, 'OUTLINE')
        frame.tag:SetPoint(unpack(style.tagPoint))
        frame.tagContainer:SetPoint(style.tagContainerPoint[1], frame.icon, style.tagContainerPoint[2],
            style.tagContainerPoint[3], style.tagContainerPoint[4])

        frame.text:SetFont(QF.default.font, style.fontSize, 'OUTLINE')
        frame.text:SetPoint(style.fontPoint[1], frame.tag, style.fontPoint[2], style.fontPoint[3], style.fontPoint[4])

        frame.hoverContainer.border:SetPoint(unpack(style.hoverPoint))
        frame.hoverContainer.border:SetHeight(style.hoverHeight)
        frame.hoverContainer.border:SetWidth(style.hoverWidth)
        frame.hoverContainer.border:SetTexture(style.hoverTexture)
        frame.hoverContainer.border:SetTextureSliceMargins(unpack(style.hoverSliceMargins))
        frame.hoverContainer.border:SetTextureSliceMode(style.hoverSliceMode)

        frame.cdText:SetFont(QF.default.font, style.fontSize, 'OUTLINE')
        frame.cdText:SetPoint(style.cdPoint[1], frame, style.cdPoint[2], style.cdPoint[3], style.cdPoint[4])

        frame.sourceIcon:SetSize(style.sourceIconSize, style.sourceIconSize)
        frame.sourceIcon:SetPoint(style.sourceIconPoint[1], frame, style.sourceIconPoint[2], style.sourceIconPoint[3],
            style.sourceIconPoint[4])

        frame.notAvailable:SetPoint(style.notAvailablePoint[1], frame, style.notAvailablePoint[2],
            style.notAvailablePoint[3], style.notAvailablePoint[4])
        frame.notAvailable:SetFont(QF.default.font, style.fontSize, 'OUTLINE')
    end
end

---Seconds until it can be used again, nil when there is no cooldown or it is secret
suggestions.GetCooldown = function (self, data)
    local start, duration = 0, 0
    if data.type == QF.LOOKUP_TYPE.SPELL then
        local spellInfo = C_Spell.GetSpellCooldown(data.spellId)
        if (spellInfo) then
            start, duration = spellInfo.startTime, spellInfo.duration
        end
    elseif data.type == QF.LOOKUP_TYPE.ITEM or data.type == QF.LOOKUP_TYPE.TOY then
        start, duration = C_Item.GetItemCooldown(data.itemId)
    elseif data.type == QF.LOOKUP_TYPE.HOUSE then
        local info = C_Housing.GetVisitCooldownInfo()
        if info and info.isEnabled then
            start, duration = info.startTime, info.duration
        end
    end

    if (not (issecretvalue(start) or issecretvalue(duration)) and start + duration > GetTime()) then
        return start + duration - GetTime()
    end
end

---Why it can't be used at all, nil when it can
suggestions.GetMissingReason = function (self, data)
    local presets = QF:GetModule('presets')
    if (data.type == QF.LOOKUP_TYPE.SPELL and not C_SpellBook.IsSpellInSpellBook(data.spellId)) then
        return 'Not learned'
    elseif (data.type == QF.LOOKUP_TYPE.ITEM and not presets:hasItem(data.itemId)) then
        return 'Not in bags'
    elseif (data.type == QF.LOOKUP_TYPE.HOUSE and not presets.houses[data.houseGUID]) then
        return 'No house found'
    end
end

---What to know before using it, nil when there is nothing
suggestions.GetHint = function (self, data)
    local id = data.itemId
    -- The first click on a worn item that isn't worn only puts it on
    if data.type == QF.LOOKUP_TYPE.ITEM and C_Item.GetItemSpell(id) and C_Item.IsEquippableItem(id)
        and not C_Item.IsEquippedItem(id) then
        return 'Equips first'
    end
end

suggestions.Refresh = function (self, value)
    if (finder.panel) then
        self:RefreshPanel(value)
        return
    end
    local suggestions = QF.utils.suggestMatch(value, self:GetSuggestions())
    self.buttonPool:ReleaseAll()
    self.activeButtons = {}
    local style = self.style[QF.settings.style]
    for index, suggestion in ipairs(suggestions) do
        if (index > QF.settings.maxSuggestions) then break end
        local f = self.buttonPool:Acquire()
        f:SetPropagateKeyboardInput(true)
        if (not f.isConfigured) then
            self:ConfigureFrame(f)
        end
        self:Style(f)
        f.index = index
        f.suggestion = suggestion
        f.selected = index == 1
        f:SetSelected(index == 1, true)
        f:init()
        f:Show()

        f:SetPoint('TOPLEFT', self.suggestionContainer, 'BOTTOMLEFT', 0,
            ((index - 1) * -style.itemHeight) - style.topMargin)
        table.insert(self.activeButtons, f)
    end
end

suggestions.GetSelected = function (self)
    for _, frame in ipairs(self.activeButtons) do
        if (frame.selected) then return frame end
    end
end

suggestions.ConfigureFrame = function (self, frame)
    frame:SetSize(320, 26)
    frame:SetFrameStrata('DIALOG')
    frame.hoverColor = { 1, 0.84, 0, 1 }
    frame.isDisabledColor = { 0.30, 0.30, 0.30, 1 }
    frame.attributes = {}

    -- BG
    local tex = frame:CreateTexture()
    frame.bg = tex
    tex:SetTexture(QF.default.barBg)
    tex:SetVertexColor(0, 0, 0, 0.6)
    tex:SetPoint('CENTER', -80)
    tex:SetHeight(75)
    tex:SetWidth(350)

    local iconContainer = CreateFrame('Frame')
    iconContainer:SetParent(frame)
    iconContainer:SetSize(18, 18)
    iconContainer:SetPoint('LEFT', 5, 0)
    local icon = iconContainer:CreateTexture()
    icon:SetAllPoints()
    icon:SetSize(18, 18)
    icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)

    local mask = iconContainer:CreateMaskTexture()
    mask:SetTexture([[Interface/Addons/QuickFind/Media/Texture/icon-mask]])
    mask:SetAllPoints();

    icon:AddMaskTexture(mask)

    frame.icon = iconContainer;
    frame.SetIcon = function (_, iconId) icon:SetTexture(iconId) end
    frame.SetDesatured = function (self, value)
        icon:SetDesaturated(value)
    end

    local tagContainer = CreateFrame('Frame')
    tagContainer:SetParent(frame)
    tagContainer:SetPoint('LEFT', frame.icon, 'RIGHT', 10, 0)
    tagContainer:SetSize(1, 1)
    frame.tagContainer = tagContainer

    local tag = tagContainer:CreateFontString(nil, 'OVERLAY')
    tag:SetFont(QF.default.font, 6, 'OUTLINE')
    tag:SetPoint('LEFT')
    tag:SetWidth(0)

    local tagTexture = tagContainer:CreateTexture()
    tagTexture:SetTexture(QF.default.barBg)
    tagTexture:SetPoint('CENTER')
    tagTexture:SetHeight(23)
    tagTexture:SetPoint('LEFT', tag, -5, 0)
    tagTexture:SetPoint('RIGHT', tag, 5, 0)
    tagTexture:SetVertexColor(0.44, 0, 0.94)
    frame.tag = tag

    frame.SetTag = function (_, tagInfo)
        tag:SetText(tagInfo.text)
        if (tagInfo.color) then
            tagTexture:SetVertexColor(unpack(tagInfo.color))
        else
            tagTexture:SetVertexColor(0.4, 0.4, 0.4)
        end
    end

    local textFrame = frame:CreateFontString(nil, 'OVERLAY')
    textFrame:SetFont(QF.default.font, 8, 'OUTLINE')
    textFrame:SetPoint('LEFT', frame.tag, 'RIGHT', 10, 0)
    textFrame:SetWidth(0)
    frame.text = textFrame
    frame.SetText = function (_, value) textFrame:SetText(value) end
    frame.SetTextColor = function (_, r, g, b, a)
        textFrame:SetVertexColor(r, g, b, a)
    end

    local hoverContainer = CreateFrame('Frame', nil, frame)
    hoverContainer:SetAllPoints()
    local hoverBorder = hoverContainer:CreateTexture()
    hoverContainer.border = hoverBorder
    frame.hoverContainer = hoverContainer
    hoverBorder:SetTexture(QF.default.barBorderGlow)
    hoverBorder:SetPoint('CENTER', -30)
    hoverBorder:SetHeight(75)
    hoverBorder:SetWidth(350)
    frame.animDur = 0.15
    frame.onHover = QF.utils.animation.fade(hoverContainer, frame.animDur,
        0, 1)
    frame.onHoverLeave = QF.utils.animation.fade(hoverContainer,
        frame.animDur, 1, 0)
    frame.SetHoverColor = function (self)
        hoverBorder:SetVertexColor(unpack(self.hoverColor))
    end
    frame:SetHoverColor()
    frame.hoverContainer:SetAlpha(0)

    local cdText = frame:CreateFontString(nil, 'OVERLAY')
    cdText:SetFont(QF.default.font, 8, 'OUTLINE')
    cdText:SetPoint('RIGHT', frame, 'RIGHT', -10, 0)
    cdText:SetWidth(0)
    frame.cdText = cdText

    local sourceIcon = frame:CreateTexture(nil, 'OVERLAY')
    sourceIcon:SetSize(14, 14)
    sourceIcon:SetPoint('RIGHT', -10, 0)
    sourceIcon:Hide()

    frame.SetSourceIcon = function (self, iconPath)
        self.sourceIcon:SetTexture(iconPath)
        self.sourceIcon:Show()
        self.cdText:ClearAllPoints()
        self.cdText:SetPoint('RIGHT', sourceIcon, 'LEFT', -10, 0)
    end

    frame.HideSourceIcon = function (self)
        self.sourceIcon:Hide()
        self.cdText:ClearAllPoints()
        self.cdText:SetPoint('RIGHT', frame, 'RIGHT', -10, 0)
    end
    frame.sourceIcon = sourceIcon

    local notAvailable = frame:CreateFontString(nil, 'OVERLAY')
    notAvailable:SetFont(QF.default.font, 8, 'OUTLINE')
    notAvailable:SetPoint('RIGHT', frame, 'RIGHT', -10, 0)
    notAvailable:SetWidth(0)
    notAvailable:SetVertexColor(0.54, 0.54, 0.54, 1)
    notAvailable:SetText('Not Available')
    frame.notAvailable = notAvailable

    frame.HandleCD = function (self, suggestionData)
        local setCDText = function ()
            local cooldown = suggestions:GetCooldown(suggestionData)
            if (cooldown) then
                self.cdText:SetText('On CD: ' .. WrapTextInColorCode(QF.utils.formatTime(cooldown), 'ffc1c1c1'))
                return true
            end
            return false
        end
        local onCD = setCDText()
        if (onCD) then
            frame.elapsed = 0
            frame:SetDisabled(true)
            frame:SetTextColor(unpack(frame.isDisabledColor))
            frame:SetScript('OnUpdate', function (self, elapsed)
                self.elapsed = self.elapsed + elapsed
                if (self.elapsed >= 1) then
                    local onCD = setCDText()
                    if (not onCD) then
                        self.cdText:SetText('')
                        self:SetScript('OnUpdate', nil)
                    end
                    self.elapsed = 0
                end
            end)
        end

        return onCD
    end

    frame.SetSelected = function (self, value, noAnim)
        if (value) then
            suggestions:SetOnClick(self, self.suggestion)
            if (noAnim) then
                self.hoverContainer:SetAlpha(1)
                self:SetTextColor(unpack(self.hoverColor))
            else
                self.onHover:Play()
                C_Timer.After(self.animDur / 2, function ()
                    frame:SetTextColor(unpack(self.hoverColor))
                end)
            end
        else
            if (noAnim) then
                self.hoverContainer:SetAlpha(0)
                if (self.isDisabled) then
                    frame:SetTextColor(unpack(frame.isDisabledColor))
                else
                    frame:SetTextColor(1, 1, 1, 1)
                end
            else
                self.onHoverLeave:Play()
                C_Timer.After(self.animDur / 2, function ()
                    if (self.isDisabled) then
                        frame:SetTextColor(unpack(frame.isDisabledColor))
                    else
                        frame:SetTextColor(1, 1, 1, 1)
                    end
                end)
            end
        end
        self.selected = value
    end

    frame.SetDisabled = function (self, noText)
        self.isDisabled = true
        if (not noText) then self.notAvailable:Show() end
        self.hoverColor = { 0.54, 0.54, 0.54, 1 }
        self:SetTextColor(unpack(self.isDisabledColor))
        self:SetHoverColor()
        self:SetDesatured(true)
    end

    frame:SetScript('OnEnter', function (self) self:SetSelected(true) end)
    frame:SetScript('OnLeave', function (self) self:SetSelected(false) end)
    frame:SetScript('OnAttributeChanged',
        function (self, key, value) self.attributes[key] = true end)

    frame.ClearSecure = function (self)
        for key, _ in pairs(self.attributes) do
            self:SetAttribute(key, nil)
        end
    end

    frame.init = function (self)
        self.notAvailable:Hide()
        self.isDisabled = false
        self:SetDesatured(false)
        self:SetScript('OnUpdate', nil)
        self.cdText:SetText('')
        self.attributes = {}
        self.hoverColor = { 1, 0.84, 0, 1 }
        self.isDisabledColor = { 0.30, 0.30, 0.30, 1 }


        local data = self.suggestion.data
        self:SetText(data.name)
        self:SetIcon(data.icon)
        if (data.label) then
            self:SetTag(data.label)
        else
            self:SetTag({
                text = data.type,
                color = QF.default.tagColors[data.type]
            })
        end
        self:SetHoverColor()
        self:SetTextColor(1, 1, 1, 1)
        local onCD = self:HandleCD(data)

        if (data.sourceIconPath) then
            self:SetSourceIcon(data.sourceIconPath)
        else
            self:HideSourceIcon()
        end

        if (not onCD) then
            if (suggestions:GetMissingReason(data)) then
                self:SetDisabled()
            else
                local hint = suggestions:GetHint(data)
                if (hint) then
                    self.cdText:SetText(WrapTextInColorCode(hint, 'ffc1c1c1'))
                end
            end
        end
    end

    frame.isConfigured = true
end

suggestions.ClearBindings = function (self)
    -- A click that started combat ends after the lockdown. Search was closed and unbound before it.
    if (not InCombatLockdown()) then
        ClearOverrideBindings(self.suggestionContainer)
    end
end

suggestions.SelectNext = function (self, reverse)
    if (finder.panel) then
        self:SelectNextRow(reverse)
        return
    end
    local foundSelected = false
    self.activeButtons = self.activeButtons or {}
    for i = (reverse and #self.activeButtons or 1), (reverse and 1 or
        #self.activeButtons), reverse and -1 or 1 do
        local frame = self.activeButtons[i]
        if (frame.selected) then
            foundSelected = true
            frame:SetSelected(false)
        elseif (not frame.selected and foundSelected) then
            foundSelected = false
            frame:SetSelected(true)
        end
    end

    if (foundSelected) then
        -- selected is last one, select first
        self.activeButtons[reverse and #self.activeButtons or 1]:SetSelected(
            true)
    end
end

suggestions.SetOnClick = function (self, frame, suggestion)
    for _, frame in ipairs({ frame, self.secureButton }) do
        if (frame.ClearSecure) then frame:ClearSecure() end
        if (suggestion.data.type == QF.LOOKUP_TYPE.TOY or suggestion.data.type ==
                QF.LOOKUP_TYPE.ITEM) then
            -- By ID, as different items share names
            local itemID = tonumber(suggestion.data.itemId)
            if (itemID and PlayerHasToy(itemID)) then
                frame:SetAttribute('type', 'toy')
                frame:SetAttribute('toy', itemID)
            else
                frame:SetAttribute('type', 'item')
                -- A bare number would be read as an equipment slot. Old entries may hold a name.
                frame:SetAttribute('item', itemID and 'item:' .. itemID or suggestion.data.itemId)
            end
        elseif (suggestion.data.type == QF.LOOKUP_TYPE.SPELL) then
            frame:SetAttribute('type', 'spell')
            frame:SetAttribute('spell', suggestion.data.spellId)
        elseif (suggestion.data.type == QF.LOOKUP_TYPE.HOUSE) then
            local house = QF:GetModule('presets').houses[suggestion.data.houseGUID]
            if (house) then
                frame:SetAttribute('type', 'teleporthome')
                frame:SetAttribute('house-neighborhood-guid', house.neighborhoodGUID)
                frame:SetAttribute('house-guid', house.houseGUID)
                frame:SetAttribute('house-plot-id', house.plotID)
            else
                frame:SetAttribute('type', '')
            end
        elseif (suggestion.data.type == QF.LOOKUP_TYPE.MOUNT) then
            frame:SetAttribute('type', 'spell')
            frame:SetAttribute('spell', suggestion.data.mountName)
        elseif (suggestion.data.type == QF.LOOKUP_TYPE.LUA) then
            frame:SetScript('OnMouseDown',
                function ()
                    if (type(suggestion.data.lua) == 'function') then
                        suggestion.data.lua(suggestion.data.sourceId or suggestion.data.id)
                    else
                        loadstring(suggestion.data.lua)()
                    end
                end)
            frame:SetAttribute('type', '')
        end
        if (suggestion.data.type ~= QF.LOOKUP_TYPE.LUA) then
            frame:SetScript('OnMouseDown', nil)
        end
        frame:EnableMouse(true)
        frame:RegisterForClicks('LeftButtonDown', 'LeftButtonUp')
        frame:SetScript('PostClick', function (self, button, down)
            if (not down) then
                finder:HideFinder()
            end
        end)
    end
    SetOverrideBindingClick(self.suggestionContainer, true, 'ENTER',
        self.secureButton:GetName(), 'LeftButton')
end

suggestions.AttachToEditBox = function (self)
    finder.editBox:SetScript('OnTextChanged', function (editbox, changed)
        if (changed) then suggestions:Refresh(editbox:GetText()) end
    end)
end

-- Results of the looks with a panel

suggestions.CreatePanelParts = function (self)
    local container = self.suggestionContainer
    self.rowPools = {}
    self.rows = {}

    container.panelIn = QF.utils.animation.fade(container, 0.15, 0, 1)
    container.panelOut = QF.utils.animation.fade(container, 0.15, 1, 0)
    container.panelOut:SetScript('OnFinished', function ()
        if (not InCombatLockdown()) then
            container:Hide()
            self:ReleaseRows()
        end
    end)

    -- A child of the container, so it stops when combat hides that
    self.driver = CreateFrame('Frame', nil, container)
    self.driver:Hide()
    self.driver:SetScript('OnUpdate', function (_, elapsed)
        self:FollowMouse()
        self:AnimateRows(elapsed)
        self:UpdateCooldowns(elapsed)
    end)
end

suggestions.ReleaseRows = function (self)
    for _, pool in pairs(self.rowPools) do
        pool:ReleaseAll()
    end
    self.rows = {}
    self.selectedRow = nil
    self.growth = nil
end

suggestions.ShowPanel = function (self, panel)
    local container = self.suggestionContainer
    container.panelOut:Stop()
    self.buttonPool:ReleaseAll()
    container:SetScale(finder.container:GetScale())
    -- Before reading the panel's position, as it has no height until it is laid out
    self:RefreshPanel('')
    -- Anchored to UIParent, the panel would be protected in combat if the secure rows depended on it
    container:SetPoint('TOPLEFT', UIParent, 'BOTTOMLEFT', panel:GetLeft() + panel.look.rowX,
        panel:GetTop() - panel.look.top)
    container:Show()
    container.panelIn:Play()
    self.driver:Show()
end

suggestions.HidePanel = function (self)
    local container = self.suggestionContainer
    self.driver:Hide()
    self:ClearBindings()
    self:ClearSuggestions()
    if (container:IsShown() and not container.panelOut:IsPlaying()) then
        container.panelIn:Stop()
        container.panelOut:Play()
    end
end

suggestions.UpdateRow = function (self, row)
    local data = row.suggestion.data
    local cooldown = self:GetCooldown(data)
    local reason = cooldown and 'On CD: ' .. QF.utils.formatTime(cooldown) or self:GetMissingReason(data)
    row.onCooldown = cooldown ~= nil
    looks:SetRow(row, {
        name = data.name,
        icon = data.icon,
        note = reason or self:GetHint(data) or looks:GetTypeName(data),
        off = reason ~= nil,
        query = self.query,
        sourceIcon = data.sourceIconPath
    })
end

suggestions.RefreshPanel = function (self, value)
    local panel = finder.panel
    local look = panel.look
    local pool = self.rowPools[look]
    if (not pool) then
        pool = CreateFramePool('BUTTON', self.suggestionContainer, 'SecureActionButtonTemplate')
        self.rowPools[look] = pool
    end

    self:ReleaseRows()
    self.query = strtrim(value)
    local matches = self.query ~= '' and QF.utils.suggestMatch(value, self:GetSuggestions()) or {}
    -- The search box is 200 below the top of the screen
    local fitting = looks:GetMaxRows(look, (UIParent:GetHeight() - 216) / finder.container:GetScale())
    for i = 1, math.min(#matches, QF.settings.maxSuggestions, fitting) do
        local row = pool:Acquire()
        if (not row.look) then
            looks:CreateRow(row, look)
        end
        row.weight = 0
        row.suggestion = matches[i]
        self:UpdateRow(row)
        -- Every row can be clicked, also without moving the mouse first
        self:SetOnClick(row, row.suggestion)
        row:Show()
        self.rows[i] = row
    end

    if (self.rows[1]) then
        self:SelectRow(self.rows[1], true)
    else
        self:ClearBindings()
    end

    if (self.query == '') then
        looks:SetResults(panel, #self.rows, 'What are you looking for?', 'Spells, toys, items, mounts and scripts')
    else
        looks:SetResults(panel, #self.rows, 'No results for "' .. self.query:gsub('|', '||') .. '"',
            'Add your own with /qf')
    end
end

suggestions.SelectRow = function (self, row, instant)
    if (row == self.selectedRow) then return end
    self.selectedRow = row
    self:SetOnClick(row, row.suggestion)
    self.cursorX, self.cursorY = GetCursorPosition()

    local look = row.look
    if (look.grow and not instant) then
        self.growth = 0
        for _, other in ipairs(self.rows) do
            other.startWeight = other.weight
        end
        return
    end
    self.growth = nil
    for _, other in ipairs(self.rows) do
        looks:SetWeight(other, other == row and 1 or 0)
    end
    looks:PlaceRows(look, self.rows, self.suggestionContainer)
end

suggestions.SelectNextRow = function (self, reverse)
    local count = #self.rows
    if (count == 0) then return end
    local index = tIndexOf(self.rows, self.selectedRow)
    self:SelectRow(self.rows[(index - 1 + (reverse and -1 or 1)) % count + 1])
end

---Only a mouse that moves selects. Rows that grow or appear under it don't.
suggestions.FollowMouse = function (self)
    local x, y = GetCursorPosition()
    if (x == self.cursorX and y == self.cursorY) then return end
    self.cursorX, self.cursorY = x, y
    for _, row in ipairs(self.rows) do
        if (row:IsMouseOver()) then
            self:SelectRow(row)
            return
        end
    end
end

---All rows move with the same progress, so their heights always add up to the same and the panel keeps its size
suggestions.AnimateRows = function (self, elapsed)
    if (not self.growth) then return end
    self.growth = math.min(1, self.growth + elapsed / GROW_TIME)
    local progress = 1 - (1 - self.growth) ^ 2
    for _, row in ipairs(self.rows) do
        local target = row == self.selectedRow and 1 or 0
        looks:SetWeight(row, row.startWeight + (target - row.startWeight) * progress)
    end
    looks:PlaceRows(self.selectedRow.look, self.rows, self.suggestionContainer)
    if (self.growth == 1) then
        self.growth = nil
    end
end

suggestions.UpdateCooldowns = function (self, elapsed)
    self.elapsed = (self.elapsed or 0) + elapsed
    if (self.elapsed < 1) then return end
    self.elapsed = 0
    for _, row in ipairs(self.rows) do
        if (row.onCooldown) then
            self:UpdateRow(row)
        end
    end
end
