---@class QF
local QF = select(2, ...)

---@class ExalityFrames
local EXFrames = QF.EXFrames

---@class OptionsToast
local toast = QF:GetModule('options-toast')

---@class OptionsWidgets
local widgets = QF:GetModule('options-widgets')

local theme = QF.theme

local STYLES = {
    success = { icon = QF.textures.ui.check, color = theme.success },
    info = { icon = EXFrames.assets.textures.icon.info, color = theme.violetLight }
}

local SLIDE = 16
local FADE_TIME = 0.15
local HOLD_TIME = 4

local function createAnimation(frame)
    local group = frame:CreateAnimationGroup()
    local down = group:CreateAnimation('Translation')
    down:SetOffset(0, -SLIDE)
    down:SetDuration(0)
    down:SetOrder(1)
    local up = group:CreateAnimation('Translation')
    up:SetOffset(0, SLIDE)
    up:SetDuration(FADE_TIME)
    up:SetOrder(2)
    local fadeIn = group:CreateAnimation('Alpha')
    fadeIn:SetFromAlpha(0)
    fadeIn:SetToAlpha(1)
    fadeIn:SetDuration(FADE_TIME)
    fadeIn:SetOrder(2)
    local fadeOut = group:CreateAnimation('Alpha')
    fadeOut:SetFromAlpha(1)
    fadeOut:SetToAlpha(0)
    fadeOut:SetStartDelay(HOLD_TIME)
    fadeOut:SetDuration(FADE_TIME)
    fadeOut:SetOrder(3)
    group:SetScript('OnFinished', function () frame:Hide() end)
    return group
end

toast.Create = function (self, parent)
    local frame = CreateFrame('Frame', nil, parent)
    self.frame = frame
    frame:SetSize(340, 52)
    frame:SetPoint('BOTTOM', 0, 58)
    frame:Hide()
    widgets:Box(frame, theme.backgroundLight, theme.border)

    self.icon = frame:CreateTexture(nil, 'ARTWORK')
    self.icon:SetSize(16, 16)
    self.icon:SetPoint('LEFT', 16, 0)

    self.title = widgets:Text(frame, 12)
    self.title:SetPoint('TOPLEFT', 44, -13)
    self.title:SetPoint('RIGHT', -16, 0)
    self.title:SetWordWrap(false)

    self.detail = widgets:Text(frame, 11, theme.textMuted)
    self.detail:SetPoint('TOPLEFT', self.title, 'BOTTOMLEFT', 0, -4)
    self.detail:SetPoint('RIGHT', -16, 0)
    self.detail:SetWordWrap(false)

    self.animation = createAnimation(frame)
    return frame
end

---@param style 'success'|'info'
---@param title string
---@param detail string
toast.Show = function (self, style, title, detail)
    local look = STYLES[style]
    self.icon:SetTexture(look.icon)
    self.icon:SetVertexColor(unpack(look.color))
    self.frame.DialogBorder:SetVertexColor(unpack(look.color))
    self.title:SetText(title)
    self.detail:SetText(detail)

    self.animation:Stop()
    self.frame:Show()
    self.animation:Play()
end

toast.Hide = function (self)
    self.animation:Stop()
    self.frame:Hide()
end
