---@class QF
local QF = select(2, ...)

---@class ExalityFrames
local EXFrames = QF.EXFrames

---@class OptionsWidgets
local widgets = QF:GetModule('options-widgets')

local WHITE = 'Interface\\Buttons\\WHITE8X8'
local theme = QF.theme

local function clear(color)
    return { color[1], color[2], color[3], 0 }
end

widgets.SetFont = function (self, region, size, color)
    region:SetFont(QF.optionsFont, size, '')
    if color then
        region:SetTextColor(unpack(color))
    end
end

widgets.Text = function (self, parent, size, color)
    local text = parent:CreateFontString(nil, 'OVERLAY')
    self:SetFont(text, size, color or theme.text)
    text:SetJustifyH('LEFT')
    return text
end

widgets.Solid = function (self, parent, color, layer)
    local texture = parent:CreateTexture(nil, layer or 'ARTWORK')
    texture:SetTexture(WHITE)
    texture:SetVertexColor(unpack(color))
    return texture
end

widgets.Fill = function (self, frame, color)
    local texture = frame:CreateTexture(nil, 'BACKGROUND', nil, -6)
    texture:SetTexture(EXFrames.assets.textures.ui.panelBg)
    texture:SetTextureSliceMargins(24, 24, 24, 24)
    texture:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
    texture:SetVertexColor(unpack(color))
    texture:SetAllPoints()
    return texture
end

local function sliced(frame, layer, file, color)
    local texture = frame:CreateTexture(nil, layer)
    texture:SetTexture(file)
    texture:SetTextureSliceMargins(6, 6, 6, 6)
    texture:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
    texture:SetVertexColor(unpack(color))
    texture:SetAllPoints()
    return texture
end

---Rounded fill and border. Sliced art shrinks on frames that are smaller than its file, so the file is only 16x16.
widgets.Box = function (self, frame, fillColor, borderColor)
    frame.DialogFill = sliced(frame, 'BACKGROUND', QF.textures.box.fill, fillColor)
    frame.DialogBorder = sliced(frame, 'BORDER', QF.textures.box.border, borderColor)
end

---Fill with round corners on the right only
widgets.RightFill = function (self, frame, color)
    local texture = self:Fill(frame, color)
    local strip = self:Solid(frame, color, 'BACKGROUND')
    strip:SetPoint('TOPLEFT')
    strip:SetPoint('BOTTOMLEFT')
    strip:SetWidth(24)
    return texture
end

local GRADIENT = {
    { 58 / 255, 40 / 255, 1 },
    { 132 / 255, 24 / 255, 236 / 255 },
    { 226 / 255, 20 / 255, 120 / 255 },
    { 1, 44 / 255, 52 / 255 }
}

---The brand gradient. Vertical has blue on top.
widgets.Gradient = function (self, parent, orientation)
    local frame = CreateFrame('Frame', nil, parent)
    local vertical = orientation == 'VERTICAL'
    local parts = {}
    for i = 1, 3 do
        local texture = frame:CreateTexture(nil, 'ARTWORK')
        texture:SetColorTexture(1, 1, 1, 1)
        local from, to = GRADIENT[i], GRADIENT[i + 1]
        if vertical then
            from, to = to, from
        end
        texture:SetGradient(orientation, CreateColor(from[1], from[2], from[3], 1), CreateColor(to[1], to[2], to[3], 1))
        parts[i] = texture
    end
    frame.parts = parts

    local function layout()
        local width, height = frame:GetSize()
        local size = (vertical and height or width) / 3
        if size <= 0 then return end
        for i, texture in ipairs(parts) do
            texture:ClearAllPoints()
            if vertical then
                texture:SetPoint('TOPLEFT', 0, -(i - 1) * size)
                texture:SetPoint('TOPRIGHT', 0, -(i - 1) * size)
                texture:SetHeight(size)
            else
                texture:SetPoint('TOPLEFT', (i - 1) * size, 0)
                texture:SetPoint('BOTTOMLEFT', (i - 1) * size, 0)
                texture:SetWidth(size)
            end
        end
    end
    frame:SetScript('OnSizeChanged', layout)
    frame:SetScript('OnShow', layout)
    frame.Layout = layout

    return frame
end

---The gradient mark of a selected row
widgets.Mark = function (self, row, height)
    local mark = self:Gradient(row, 'VERTICAL')
    mark:SetSize(3, height)
    mark:SetPoint('LEFT')
    mark:Layout()
    return mark
end

---The library's scroll thumb has ExalityUI's orange painted into it
widgets.ScrollFrame = function (self, parent)
    local scroll = EXFrames:GetFrame('smooth-scroll-frame'):Create(parent)
    local thumb = scroll.scrollBar.thumb.thumbTex
    thumb:SetDesaturated(true)
    thumb:SetVertexColor(unpack(theme.textMuted))
    return scroll
end

local BUTTON_STYLES = {
    secondary = {
        color = theme.backgroundLight,
        borderColor = theme.border,
        hoverColor = theme.backgroundLight,
        hoverBorderColor = theme.violet,
        textColor = theme.text
    },
    primary = {
        color = theme.violet,
        borderColor = theme.violet,
        hoverColor = theme.violetLight,
        hoverBorderColor = theme.violetLight,
        textColor = theme.white
    },
    quiet = {
        color = clear(theme.backgroundLight),
        borderColor = clear(theme.border),
        hoverColor = clear(theme.backgroundLight),
        hoverBorderColor = clear(theme.border),
        textColor = theme.textMuted,
        hoverTextColor = theme.text
    },
    danger = {
        color = theme.danger,
        borderColor = theme.danger,
        hoverColor = theme.dangerHover,
        hoverBorderColor = theme.white,
        textColor = theme.white
    }
}

---@param opts { text: string, icon?: string, style?: string, width?: number, height?: number, onClick: function }
widgets.Button = function (self, parent, opts)
    local style = BUTTON_STYLES[opts.style or 'secondary']
    local f = EXFrames:GetFrame('simple-button'):Create(parent)
    f:SetSize(opts.width or 80, opts.height or 27)
    f:SetOptionData({
        text = opts.text,
        color = style.color,
        borderColor = style.borderColor,
        hoverColor = style.hoverColor,
        hoverBorderColor = style.hoverBorderColor,
        icon = opts.icon and { file = opts.icon, width = 13, height = 13 } or nil,
        onClick = opts.onClick
    })
    f.shadow:Hide()

    local function setColor(color)
        f.text:SetTextColor(unpack(color))
        f.icon:SetVertexColor(unpack(color))
    end
    self:SetFont(f.text, 11)
    setColor(style.textColor)
    f:HookScript('OnEnter', function () setColor(style.hoverTextColor or style.textColor) end)
    f:HookScript('OnLeave', function () setColor(style.textColor) end)

    f.SetAvailable = function (button, available)
        button:SetEnabled(available)
        button:SetAlpha(available and 1 or 0.5)
    end
    f.SetLabel = function (button, text)
        button:SetText(text)
        if not opts.width then
            local icon = opts.icon and 19 or 0
            button:SetWidth(math.ceil(button.text:GetStringWidth()) + icon + 22)
        end
    end
    f:SetLabel(opts.text)

    return f
end

widgets.IconButton = function (self, parent, icon, tooltipText, onClick, bordered)
    local f = CreateFrame('Button', nil, parent)
    f:SetSize(24, 24)

    local fill = bordered and theme.background or clear(theme.background)
    local border = bordered and theme.border or clear(theme.border)
    self:Box(f, fill, border)

    local texture = f:CreateTexture(nil, 'ARTWORK')
    texture:SetTexture(icon)
    texture:SetSize(13, 13)
    texture:SetPoint('CENTER')
    local normal = bordered and theme.text or theme.textMuted
    texture:SetVertexColor(unpack(normal))
    f.icon = texture

    local tooltip = EXFrames:GetFrame('tooltip'):Get({ text = tooltipText }, f)
    f.tooltip = tooltip
    f:SetScript('OnEnter', function ()
        f.DialogBorder:SetVertexColor(unpack(theme.violet))
        texture:SetVertexColor(unpack(theme.text))
        tooltip:ShowTooltip()
    end)
    f:SetScript('OnLeave', function ()
        f.DialogBorder:SetVertexColor(unpack(border))
        texture:SetVertexColor(unpack(normal))
        tooltip:HideTooltip()
    end)
    f:SetScript('OnClick', onClick)
    f:SetScript('OnHide', function () tooltip:Hide() end)

    return f
end

widgets.Toggle = function (self, parent, value, onChange)
    local toggle = EXFrames:GetFrame('toggle'):Create(parent, { value = value == true })
    toggle:SetWidth(44)
    toggle:SetScale(0.7)
    toggle:SetHitRectInsets(-6, -6, -6, -6)

    local apply = toggle.ApplyVisualState
    toggle.ApplyVisualState = function (f, on)
        apply(f, on)
        if on then
            f.trackBg:SetVertexColor(unpack(f.hovering and theme.violetLight or theme.violet))
            f.orbFill:SetVertexColor(unpack(theme.white))
        end
    end
    toggle:ApplyVisualState(toggle.value)
    toggle:SetOnChange(onChange)

    toggle.SetQuietly = function (f, state)
        f.suppressOnChange = true
        f:SetValue('value', state == true)
        f.suppressOnChange = false
    end

    return toggle
end

widgets.Field = function (self, parent, label, hint)
    local field = EXFrames:GetFrame('edit-box-input'):Create(parent, { label = label })
    field:SetHeight(42)
    self:SetFont(field.editBox, 12, theme.text)
    self:SetFont(field.label, 10, theme.textMuted)

    if hint then
        local text = self:Text(field, 10, theme.gray)
        text:SetPoint('TOPLEFT', field, 'BOTTOMLEFT', 0, -4)
        text:SetPoint('TOPRIGHT', field, 'BOTTOMRIGHT', 0, -4)
        text:SetText(hint)
        field.hint = text
    end

    return field
end
