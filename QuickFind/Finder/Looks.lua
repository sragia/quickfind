---@class QF
local QF = select(2, ...)

---@class FinderLooks
local looks = QF:GetModule('finder-looks')

---@class OptionsWidgets
local widgets = QF:GetModule('options-widgets')

local theme = QF.theme
local WHITE = { 1, 1, 1, 1 }
local CLEAR = { 0, 0, 0, 0 }
local MESSAGE_HEIGHT = 44
local TYPE_NAMES = QF.utils.shallowCloneMerge(QF.typeOptions, { [QF.LOOKUP_TYPE.LUA] = 'Script' })

-- Art

local EDGES = { 'LEFT', 'LEFT', 'RIGHT', 'RIGHT' }
local SIDES = { 'TOP', 'TOP', 'BOTTOM', 'BOTTOM' }

---Art that only stretches in its middle. The game's own slicing shrinks art on frames that are smaller than the file.
---@param opts { x: number, y: number, scale: number, outset?: number, layer?: string, subLevel?: number } x and y are the size of a corner in pixels of the art
local function stretched(parent, art, opts)
    local outset = opts.outset or 0
    local width, height = opts.x * opts.scale, opts.y * opts.scale
    local xs = { -outset, width - outset, outset - width, outset }
    local ys = { outset, outset - height, height - outset, -outset }
    local us = { 0, opts.x / art.width, 1 - opts.x / art.width, 1 }
    local vs = { 0, opts.y / art.height, 1 - opts.y / art.height, 1 }
    local uSize, vSize = art.right - art.left, art.bottom - art.top

    local parts = {}
    for column = opts.x > 0 and 1 or 2, opts.x > 0 and 3 or 2 do
        for row = opts.y > 0 and 1 or 2, opts.y > 0 and 3 or 2 do
            local part = parent:CreateTexture(nil, opts.layer or 'BACKGROUND', nil, opts.subLevel or 0)
            part:SetTexture(art.file)
            part:SetTexCoord(art.left + us[column] * uSize, art.left + us[column + 1] * uSize,
                art.top + vs[row] * vSize, art.top + vs[row + 1] * vSize)
            part:SetPoint('TOPLEFT', parent, SIDES[row] .. EDGES[column], xs[column], ys[row])
            part:SetPoint('BOTTOMRIGHT', parent, SIDES[row + 1] .. EDGES[column + 1], xs[column + 1], ys[row + 1])
            parts[#parts + 1] = part
        end
    end
    return parts
end

local function atlasArt(name)
    local info = C_Texture.GetAtlasInfo(name)
    return {
        file = info.file or info.filename,
        width = info.width,
        height = info.height,
        left = info.leftTexCoord,
        right = info.rightTexCoord,
        top = info.topTexCoord,
        bottom = info.bottomTexCoord
    }
end

local function atlas(parent, name, layer, subLevel)
    local texture = parent:CreateTexture(nil, layer, nil, subLevel or 0)
    texture:SetAtlas(name)
    return texture
end

---Lines are sized with PixelUtil whenever the panel is laid out, so a small scale can't make them vanish
local function addLine(panel, line, height, inset, y)
    line:SetPoint('TOPLEFT', inset, y)
    line:SetPoint('TOPRIGHT', -inset, y)
    panel.lines[#panel.lines + 1] = { region = line, height = height }
end

local function keyCap(parent, label, color, borderColor)
    local cap = CreateFrame('Frame', nil, parent)
    widgets:Box(cap, CLEAR, borderColor)
    cap.text = widgets:Text(cap, 9, color)
    cap.text:SetText(label)
    cap:SetPoint('TOPLEFT', cap.text, -6, 4)
    cap:SetPoint('BOTTOMRIGHT', cap.text, 6, -4)
    return cap
end

local function createHints(panel)
    local previous
    for _, hint in ipairs({ { 'Enter', 'Use' }, { 'Tab', 'Next' }, { 'Esc', 'Close' } }) do
        local cap = keyCap(panel, hint[1], theme.textMuted, theme.border)
        if previous then
            cap.text:SetPoint('LEFT', previous, 'RIGHT', 20, 0)
        else
            cap.text:SetPoint('BOTTOMLEFT', panel, 'BOTTOMLEFT', 17, 14)
        end
        previous = widgets:Text(panel, 9, theme.gray)
        previous:SetPoint('LEFT', cap.text, 'RIGHT', 11, 0)
        previous:SetText(hint[2])
    end
end

-- Looks

local PARCHMENT = {
    edge = { 0.09, 0.05, 0.02, 1 },
    ink = { 0.12, 0.05, 0.01, 1 },
    name = { 0.18, 0.08, 0.02, 1 },
    selected = { 0.08, 0.02, 0, 1 },
    note = { 0.24, 0.12, 0.04, 1 },
    off = { 0.27, 0.15, 0.07, 1 }
}

local LEATHER = {
    gold = { 1, 0.82, 0.4, 1 },
    input = { 1, 0.93, 0.8, 1 },
    name = { 0.95, 0.85, 0.7, 1 },
    note = { 0.68, 0.56, 0.42, 1 },
    off = { 0.6, 0.53, 0.46, 1 }
}

-- top and bottom are the heights above and below the results, the y of input is its middle
looks.list = {
    [QF.styles.MODERN] = {
        width = 330, top = 45, bottom = 42, rowX = 6, rowHeight = 29, gap = 0,
        font = QF.optionsFont, nameSize = 11, noteSize = 9,
        input = { x = 36, y = -19, size = 13, color = theme.text },
        search = { x = 13, size = 14, color = theme.textMuted },
        icon = { x = 8, size = 18, round = true }, nameX = 8, noteX = 8,
        colors = {
            name = theme.text, selected = theme.white, note = theme.gray, selectedNote = theme.textMuted,
            off = theme.gray, match = theme.match
        },
        decoratePanel = function (panel)
            widgets:Box(panel, theme.background, theme.border)
            addLine(panel, widgets:Gradient(panel, 'HORIZONTAL'), 1.5, 1, -38)
            createHints(panel)
        end,
        createSelection = function (row)
            widgets:Box(row, theme.backgroundLight, theme.backgroundLight)
            return { row.DialogFill, row.DialogBorder, widgets:Mark(row, 16) }
        end
    },
    [QF.styles.TOP_PICK] = {
        width = 330, top = 40, bottom = 9, rowX = 6, rowHeight = 29, gap = 3, grow = 47,
        font = QF.optionsFont, nameSize = 11, noteSize = 9,
        input = { x = 37, y = -20, size = 13, color = theme.text },
        search = { x = 14, size = 14, color = theme.textMuted },
        icon = { x = 10, size = 18, round = true, grownX = 12, grownSize = 52 }, nameX = 8, noteX = 8,
        colors = {
            name = theme.text, selected = theme.text, note = theme.gray, selectedNote = theme.gray,
            off = theme.gray, match = theme.match
        },
        decoratePanel = function (panel)
            widgets:Box(panel, theme.background, theme.border)
        end,
        createSelection = function (row)
            return stretched(row, {
                file = QF.textures.styles.topPick, width = 512, height = 128, left = 0, right = 1, top = 0, bottom = 1
            }, { x = 16, y = 16, scale = 0.6 })
        end
    },
    [QF.styles.SPELLBOOK] = {
        width = 340, top = 50, bottom = 18, rowX = 18, rowHeight = 38, gap = 1,
        font = STANDARD_TEXT_FONT, nameSize = 12, noteSize = 10,
        input = { x = 44, y = -26, size = 16, color = PARCHMENT.ink },
        search = { x = 22, size = 14, color = { 0.2, 0.09, 0.02, 1 }, atlas = 'common-search-magnifyingglass' },
        icon = { x = 11, size = 25 }, nameX = 12, noteX = 14,
        colors = {
            name = PARCHMENT.name, selected = PARCHMENT.selected, note = PARCHMENT.note,
            selectedNote = PARCHMENT.note, off = PARCHMENT.off
        },
        decoratePanel = function (panel)
            local edge = widgets:Solid(panel, PARCHMENT.edge, 'BACKGROUND')
            edge:SetDrawLayer('BACKGROUND', -8)
            edge:SetPoint('TOPLEFT', -2, 2)
            edge:SetPoint('BOTTOMRIGHT', 2, -2)
            stretched(panel, atlasArt('spellbook-background-evergreen-left'), { x = 0, y = 190, scale = 0.27, subLevel = -7 })
            addLine(panel, atlas(panel, 'spellbook-divider', 'ARTWORK'), 5, 20, -42)
        end,
        decorateRow = function (row)
            local frame = atlas(row, 'spellbook-item-iconframe', 'OVERLAY')
            frame:SetSize(45, 42.7)
            frame:SetPoint('CENTER', row.icon, -3, -1)
        end,
        createSelection = function (row)
            local plate = atlas(row, 'spellbook-item-backplate', 'BACKGROUND')
            plate:SetPoint('TOPLEFT', -2, 4)
            plate:SetPoint('BOTTOMRIGHT', 0, -4)
            local glow = row:CreateTexture(nil, 'BACKGROUND', nil, 1)
            glow:SetColorTexture(1, 1, 1, 1)
            glow:SetGradient('HORIZONTAL', CreateColor(0.6, 0.24, 0.02, 0.5), CreateColor(0.55, 0.25, 0.02, 0))
            glow:SetAllPoints()
            return { plate, glow }
        end
    },
    [QF.styles.DELVE_CARD] = {
        width = 330, top = 54, bottom = 13, rowX = 14, rowHeight = 35, gap = 2,
        font = STANDARD_TEXT_FONT, shadow = true, nameSize = 12, noteSize = 10,
        input = { x = 46, y = -29, size = 15, color = LEATHER.input },
        search = { x = 24, size = 14, color = LEATHER.gold, atlas = 'common-search-magnifyingglass' },
        icon = { x = 10, size = 24 }, nameX = 10, noteX = 14,
        colors = {
            name = LEATHER.name, selected = WHITE, note = LEATHER.note, selectedNote = LEATHER.name, off = LEATHER.off
        },
        decoratePanel = function (panel)
            stretched(panel, atlasArt('ui-journeys-renown-highlight-bar'), { x = 28, y = 28, scale = 1.35, outset = 8 })
            addLine(panel, atlas(panel, 'house-upgrade-header-divider-horz', 'ARTWORK'), 2, 15, -48)
        end,
        createSelection = function (row)
            -- As high as the row and 3 more on each side, so the notches in the middle keep their shape
            return stretched(row, atlasArt('ui-journeys-delve-card'), { x = 24, y = 0, scale = 41 / 106, outset = 3 })
        end
    }
}

---The look of the current style, nil for Default and Compact
looks.Get = function (self)
    return self.list[QF.settings.style]
end

-- Rows

local function createText(parent, look, size)
    local text = parent:CreateFontString(nil, 'OVERLAY')
    text:SetFont(look.font, size, '')
    text:SetWordWrap(false)
    text:SetJustifyH('LEFT')
    if look.shadow then
        text:SetShadowOffset(1, -1)
        text:SetShadowColor(0, 0, 0, 0.8)
    end
    return text
end

---The content of a selected row that has grown
local function createGrown(row, look)
    local grown = CreateFrame('Frame', nil, row)
    grown:SetAllPoints()
    local cap = keyCap(grown, 'Enter', theme.white, { 1, 1, 1, 0.55 })
    cap.text:SetPoint('RIGHT', grown, 'RIGHT', -20, 0)
    grown.name = createText(grown, look, 17)
    grown.name:SetPoint('BOTTOMLEFT', row.icon, 'RIGHT', 14, -1)
    grown.name:SetPoint('RIGHT', cap, 'LEFT', -10, 0)
    grown.note = createText(grown, look, 10)
    grown.note:SetPoint('TOPLEFT', row.icon, 'RIGHT', 14, -6)
    return grown
end

---@param row Frame a secure button in search, a plain frame in the preview
looks.CreateRow = function (self, row, look)
    row.look = look
    row.selection = look.createSelection(row)

    row.icon = row:CreateTexture(nil, 'ARTWORK')
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    if look.icon.round then
        local mask = row:CreateMaskTexture()
        mask:SetTexture([[Interface/Addons/QuickFind/Media/Texture/icon-mask]])
        mask:SetAllPoints(row.icon)
        row.icon:AddMaskTexture(mask)
    end
    if look.decorateRow then
        look.decorateRow(row)
    end

    local content = CreateFrame('Frame', nil, row)
    content:SetAllPoints()
    row.content = content
    row.note = createText(content, look, look.noteSize)
    row.note:SetPoint('RIGHT', -look.noteX, 0)
    row.name = createText(content, look, look.nameSize)
    row.name:SetPoint('LEFT', row.icon, 'RIGHT', look.nameX, 0)
    row.name:SetPoint('RIGHT', row.note, 'LEFT', -8, 0)

    if look.grow then
        row.grown = createGrown(row, look)
    end
end

local function highlight(name, query, color)
    -- A name with its own codes can't be split safely
    if not color or not query or query == '' or name:find('|', 1, true) then return name end
    local first, last = name:lower():find(query:lower(), 1, true)
    if not first then return name end
    return name:sub(1, first - 1) .. CreateColor(unpack(color)):WrapTextInColorCode(name:sub(first, last)) .. name:sub(last + 1)
end

looks.GetTypeName = function (self, data)
    return data.label and data.label.text or TYPE_NAMES[data.type] or data.type
end

---@param entry { name: string, icon: any, note: string, off?: boolean, query?: string, sourceIcon?: any }
looks.SetRow = function (self, row, entry)
    local colors = row.look.colors
    local name = entry.name or ''
    local note = entry.sourceIcon and ('|T%s:12:12|t %s'):format(entry.sourceIcon, entry.note) or entry.note

    row.off = entry.off
    row.icon:SetTexture(entry.icon or QF.default.unknownIcon)
    row.icon:SetDesaturated(entry.off == true)
    row.name:SetText(entry.off and name or highlight(name, entry.query, colors.match))
    row.note:SetText(note)
    if row.grown then
        row.grown.name:SetText(name)
        row.grown.note:SetText(note)
    end
    self:SetWeight(row, row.weight or 0)
end

---How much a row is selected, from 0 to 1. Between them only while a row grows or shrinks.
looks.SetWeight = function (self, row, weight)
    local look, colors = row.look, row.look.colors
    local selected = weight > 0
    row.weight = weight

    for _, region in ipairs(row.selection) do
        region:SetShown(selected)
        if look.grow then
            region:SetAlpha(weight)
        end
    end
    row.name:SetTextColor(unpack(row.off and colors.off or selected and colors.selected or colors.name))
    row.note:SetTextColor(unpack(row.off and colors.off or selected and colors.selectedNote or colors.note))

    local icon = look.icon
    local size, x = icon.size, icon.x
    if row.grown then
        size = size + (icon.grownSize - size) * weight
        x = x + (icon.grownX - x) * weight
        row.content:SetAlpha(math.max(0, 1 - 2 * weight))
        row.grown:SetAlpha(math.max(0, 2 * weight - 1))
        row.grown.name:SetTextColor(unpack(row.off and theme.textMuted or theme.white))
        row.grown.note:SetTextColor(unpack(theme.text))
    end
    row.icon:SetSize(size, size)
    row.icon:SetPoint('LEFT', x, 0)
end

looks.PlaceRows = function (self, look, rows, anchor)
    local y = 0
    for _, row in ipairs(rows) do
        local height = look.rowHeight + (look.grow or 0) * row.weight
        row:SetSize(look.width - 2 * look.rowX, height)
        row:SetPoint('TOPLEFT', anchor, 'TOPLEFT', 0, -y)
        y = y + height + look.gap
    end
end

---How many rows fit into a height
looks.GetMaxRows = function (self, look, height)
    local rows = height - look.top - look.bottom - (look.grow or 0) + look.gap
    return math.max(1, math.floor(rows / (look.rowHeight + look.gap)))
end

-- Panel

looks.CreatePanel = function (self, parent, look)
    local panel = CreateFrame('Frame', nil, parent)
    panel:SetWidth(look.width)
    panel.look = look
    panel.lines = {}
    look.decoratePanel(panel)

    local search = panel:CreateTexture(nil, 'ARTWORK')
    if look.search.atlas then
        search:SetAtlas(look.search.atlas)
    else
        search:SetTexture(QF.textures.ui.search)
    end
    search:SetVertexColor(unpack(look.search.color))
    search:SetSize(look.search.size, look.search.size)
    search:SetPoint('LEFT', panel, 'TOPLEFT', look.search.x, look.input.y)

    panel.title = createText(panel, look, look.nameSize)
    panel.title:SetPoint('TOPLEFT', look.rowX + 8, -look.top - 6)
    panel.title:SetPoint('RIGHT', -look.rowX - 8, 0)
    panel.title:SetTextColor(unpack(look.colors.name))
    panel.hint = createText(panel, look, look.noteSize)
    panel.hint:SetPoint('TOPLEFT', panel.title, 'BOTTOMLEFT', 0, -5)
    panel.hint:SetPoint('RIGHT', -look.rowX - 8, 0)
    panel.hint:SetTextColor(unpack(look.colors.note))

    return panel
end

---@param input EditBox|FontString the search box, or a text in its place in the preview
looks.PlaceInput = function (self, input, panel)
    local look = panel.look
    input:ClearAllPoints()
    input:SetPoint('LEFT', panel, 'TOPLEFT', look.input.x, look.input.y)
    input:SetSize(look.width - look.input.x - 14, 24)
    input:SetFont(look.font, look.input.size, '')
    input:SetTextColor(unpack(look.input.color))
    input:SetShadowOffset(look.shadow and 1 or 0, look.shadow and -1 or 0)
    input:SetShadowColor(0, 0, 0, 0.8)
end

---Fits the panel around the results. Without results it shows a message.
looks.SetResults = function (self, panel, count, title, hint)
    local look = panel.look
    local height = MESSAGE_HEIGHT
    if count > 0 then
        height = count * (look.rowHeight + look.gap) - look.gap + (look.grow or 0)
    end
    panel:SetHeight(look.top + height + look.bottom)
    panel.title:SetText(count == 0 and title or '')
    panel.hint:SetText(count == 0 and hint or '')
    for _, line in ipairs(panel.lines) do
        PixelUtil.SetHeight(line.region, line.height, 1)
    end
end
