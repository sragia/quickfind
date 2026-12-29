---@class QF
local QF = select(2, ...)

---@class OptionsList
local list = QF:GetModule('options-list')

---@class OptionsWidgets
local widgets = QF:GetModule('options-widgets')

local theme = QF.theme
local ui = QF.textures.ui

local TITLE_HEIGHT = 28
local ROW_HEIGHT = 36

local function getOptions()
    ---@class OptionsCore
    return QF:GetModule('options-core')
end

local function highlight(name, query)
    if query == '' then return name end
    local first, last = string.find(name:lower(), query:lower(), 1, true)
    if not first then return name end
    local r, g, b = unpack(theme.match)
    return string.format('%s|cff%02x%02x%02x%s|r%s', name:sub(1, first - 1), r * 255, g * 255, b * 255,
        name:sub(first, last), name:sub(last + 1))
end

local function createRow(self)
    local row = CreateFrame('Button', nil, self.scroll.child)
    row:SetHeight(ROW_HEIGHT)
    widgets:Box(row, theme.backgroundLight, theme.border)
    row.DialogBorder:Hide()

    row.mark = widgets:Mark(row, 22)

    local icon = row:CreateTexture(nil, 'ARTWORK')
    icon:SetSize(22, 22)
    icon:SetPoint('LEFT', 10, 0)
    icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    local mask = row:CreateMaskTexture()
    mask:SetTexture([[Interface/Addons/QuickFind/Media/Texture/icon-mask]])
    mask:SetAllPoints(icon)
    icon:AddMaskTexture(mask)
    row.icon = icon

    row.name = widgets:Text(row, 12)
    row.name:SetWordWrap(false)
    row.source = widgets:Text(row, 10, theme.gray)
    row.source:SetJustifyH('RIGHT')
    row.source:SetWordWrap(false)

    row.edit = widgets:IconButton(row, ui.edit, 'Edit', function ()
        getOptions():Edit(row.item)
    end, true)
    row.hide = widgets:IconButton(row, ui.eyeOff, 'Hide from search', function ()
        getOptions():HideEntry(row.item)
    end, true)
    row.add = widgets:Button(row, {
        text = 'Add',
        icon = ui.plus,
        height = 24,
        onClick = function () getOptions():AddEntry(row.item.data) end
    })
    row.show = widgets:Button(row, {
        text = 'Show Again',
        height = 24,
        onClick = function () getOptions():ShowEntry(row.item) end
    })

    row:SetScript('OnEnter', function (frame)
        if frame.item then
            self:Select(frame.item.key)
        end
    end)
    row:SetScript('OnClick', function (frame)
        self:Select(frame.item.key)
        if frame.item.kind == 'entry' then
            getOptions():Edit(frame.item)
        end
    end)

    return row
end

local function fillRow(self, row, item)
    local data = item.data
    local selected = item.key == self.selected
    row.item = item
    row.DialogFill:SetShown(selected)
    row.mark:SetShown(selected)
    row.icon:SetTexture(tonumber(data.icon) or data.icon or QF.default.unknownIcon)

    local name = data.name
    if not name or name == '' then
        row.name:SetTextColor(unpack(theme.gray))
        row.name:SetText('No name')
    else
        row.name:SetTextColor(unpack(theme.text))
        row.name:SetText(highlight(name, getOptions().query))
    end
    row.source:SetText(QF:GetModule('options-model'):GetSourceText(item))

    local buttons = {}
    local isEntry = item.kind == 'entry'
    row.edit:SetShown(isEntry and selected)
    row.hide:SetShown(isEntry and selected and data.isPreset == true)
    row.add:SetShown(item.kind == 'candidate')
    row.show:SetShown(item.kind == 'hidden')
    for _, button in ipairs({ row.hide, row.edit, row.add, row.show }) do
        if button:IsShown() then
            table.insert(buttons, button)
        end
    end

    local anchor, offset = row, -10
    for _, button in ipairs(buttons) do
        button:ClearAllPoints()
        if anchor == row then
            button:SetPoint('RIGHT', row, 'RIGHT', -8, 0)
        else
            button:SetPoint('RIGHT', anchor, 'LEFT', -5, 0)
        end
        anchor = button
    end

    row.source:ClearAllPoints()
    if anchor == row then
        row.source:SetPoint('RIGHT', row, 'RIGHT', offset, 0)
    else
        row.source:SetPoint('RIGHT', anchor, 'LEFT', offset, 0)
    end
    row.name:ClearAllPoints()
    row.name:SetPoint('LEFT', row.icon, 'RIGHT', 9, 0)
    row.name:SetPoint('RIGHT', row.source, 'LEFT', -8, 0)
end

list.Create = function (self, parent)
    local frame = CreateFrame('Frame', nil, parent)
    self.frame = frame
    self.lines = {}
    self.items = {}
    self.rows = {}
    self.titles = {}

    local scroll = widgets:ScrollFrame(frame)
    scroll:SetPoint('TOPLEFT', 16, 0)
    scroll:SetPoint('BOTTOMRIGHT', -16, 0)
    scroll.scrollStep = ROW_HEIGHT * 2
    scroll.onScroll = function () self:RefreshVisible() end
    self.scroll = scroll

    -- The scroll child takes its height from what is shown in it
    local extent = CreateFrame('Frame', nil, scroll.child)
    extent:SetWidth(1)
    extent:SetPoint('TOPLEFT')
    self.extent = extent

    self.empty = widgets:Text(frame, 12, theme.textMuted)
    self.empty:SetJustifyH('CENTER')
    self.empty:SetPoint('CENTER', 0, 20)
    self.empty:SetWidth(360)

    self.searchAll = widgets:Button(frame, {
        text = 'Search Everything',
        onClick = function () getOptions():SetView('everything') end
    })
    self.searchAll:SetPoint('TOP', self.empty, 'BOTTOM', 0, -12)

    return frame
end

list.RefreshVisible = function (self)
    local offset = self.scroll:GetVerticalScroll()
    local height = self.scroll:GetHeight()
    local used, usedTitles = 0, 0

    for _, line in ipairs(self.lines) do
        if line.y + line.height > offset - ROW_HEIGHT and line.y < offset + height + ROW_HEIGHT then
            if line.item then
                used = used + 1
                local row = self.rows[used]
                if not row then
                    row = createRow(self)
                    self.rows[used] = row
                end
                row:ClearAllPoints()
                row:SetPoint('TOPLEFT', self.scroll.child, 'TOPLEFT', 0, -line.y)
                row:SetPoint('TOPRIGHT', self.scroll.child, 'TOPRIGHT', 0, -line.y)
                fillRow(self, row, line.item)
                row:Show()
            else
                usedTitles = usedTitles + 1
                local title = self.titles[usedTitles]
                if not title then
                    title = widgets:Text(self.scroll.child, 10, theme.textMuted)
                    self.titles[usedTitles] = title
                end
                title:ClearAllPoints()
                title:SetPoint('BOTTOMLEFT', self.scroll.child, 'TOPLEFT', 10, -(line.y + line.height - 6))
                title:SetText(line.title)
                title:Show()
            end
        end
    end

    for i = used + 1, #self.rows do
        self.rows[i]:Hide()
        self.rows[i].item = nil
    end
    for i = usedTitles + 1, #self.titles do
        self.titles[i]:Hide()
    end
end

local function emptyText(view, query)
    if query == '' then
        if view == 'hidden' then
            return 'Nothing is hidden.'
        elseif view == 'mine' or view == 'everything' then
            return 'Nothing here yet. Search for something under Everything, or drop a spell, item or mount here.'
        end
        return 'Nothing here yet.'
    end
    if view ~= 'everything' then
        return 'Nothing called "' .. query .. '" here.'
    end
    if query:match('^%d+$') then
        return 'No spell or item has the ID ' .. query .. '.'
    end
    return 'Nothing called "' .. query .. '". Try another name, or a spell or item ID.'
end

---@param keep boolean keep the scroll position and the selected row
list.Refresh = function (self, keep)
    local options = getOptions()
    local view, query = options.view, options.query
    local offset = keep and self.scroll:GetVerticalScroll() or 0

    self.lines = {}
    self.items = {}
    local y = 0
    local selectedFound = false
    for _, section in ipairs(QF:GetModule('options-model'):GetView(view, query)) do
        if section.title then
            table.insert(self.lines, { title = section.title, y = y, height = TITLE_HEIGHT })
            y = y + TITLE_HEIGHT
        end
        for _, item in ipairs(section.items) do
            local line = { item = item, y = y, height = ROW_HEIGHT }
            table.insert(self.lines, line)
            table.insert(self.items, line)
            selectedFound = selectedFound or item.key == self.selected
            y = y + ROW_HEIGHT
        end
    end

    if not keep or not selectedFound then
        self.selected = query ~= '' and self.items[1] and self.items[1].item.key or nil
    end

    local height = math.max(1, y)
    self.extent:SetHeight(height)
    self.scroll:UpdateScrollChild(self.scroll:GetWidth(), height)
    self.scroll:SetVerticalScroll(offset)
    self:RefreshVisible()

    local isEmpty = #self.items == 0
    self.empty:SetShown(isEmpty)
    self.empty:SetText(isEmpty and emptyText(view, query) or '')
    self.searchAll:SetShown(isEmpty and query ~= '' and view ~= 'everything')
end

list.Select = function (self, key)
    if self.selected == key then return end
    self.selected = key
    self:RefreshVisible()
end

local function selectedIndex(self)
    for index, line in ipairs(self.items) do
        if line.item.key == self.selected then
            return index
        end
    end
end

list.Move = function (self, delta)
    local count = #self.items
    if count == 0 then return end
    local index = selectedIndex(self)
    if index then
        index = (index - 1 + delta) % count + 1
    else
        index = delta > 0 and 1 or count
    end

    local line = self.items[index]
    self.selected = line.item.key

    local offset = self.scroll:GetVerticalScroll()
    local height = self.scroll:GetHeight()
    if index == 1 then
        self.scroll:SetVerticalScroll(0)
    elseif line.y < offset then
        self.scroll:SetVerticalScroll(line.y)
    elseif line.y + line.height > offset + height then
        self.scroll:SetVerticalScroll(line.y + line.height - height)
    end
    self:RefreshVisible()
end

list.Activate = function (self)
    local index = selectedIndex(self)
    if not index then return end
    local item = self.items[index].item
    if item.kind == 'entry' then
        getOptions():Edit(item)
    elseif item.kind == 'candidate' then
        getOptions():AddEntry(item.data)
    else
        getOptions():ShowEntry(item)
    end
end
