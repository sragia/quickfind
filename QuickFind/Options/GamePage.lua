---@class QF
local QF = select(2, ...)

---@class OptionsGamePage
local gamePage = QF:GetModule('options-game-page')

gamePage.init = function (self)
    -- Category IDs are saved with Interface Panels entries: registering late leaves the other addons' IDs as they are
    QF.handler:registerCallback('PLAYER_ENTERING_WORLD', 'options-game-page', function ()
        QF.handler:unregisterCallback('PLAYER_ENTERING_WORLD', 'options-game-page')
        self:Create()
    end)
end

gamePage.Create = function (self)
    local frame = CreateFrame('Frame')
    frame:Hide()
    self.frame = frame

    local title = frame:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightHuge')
    title:SetPoint('TOPLEFT', 7, -22)
    title:SetPoint('TOPRIGHT', -7, -22)
    title:SetJustifyH('LEFT')
    title:SetText('QuickFind')

    local text = frame:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
    text:SetPoint('TOPLEFT', title, 'BOTTOMLEFT', 0, -16)
    text:SetPoint('TOPRIGHT', title, 'BOTTOMRIGHT', 0, -16)
    text:SetJustifyH('LEFT')
    text:SetText('Entries, presets and settings are in their own window.')

    self.open = CreateFrame('Button', nil, frame, 'UIPanelButtonTemplate')
    self.open:SetPoint('TOPLEFT', text, 'BOTTOMLEFT', 0, -16)
    self.open:SetText('Open QuickFind Settings')
    self.open:SetSize(self.open:GetTextWidth() + 40, 24)
    self.open:SetScript('OnClick', function ()
        -- Hiding the panel skips its prompt for unapplied changes and leaves them stuck, so it stays open with those
        if not SettingsPanel:HasUnappliedSettings() then
            -- HideUIPanel is blocked in combat
            if InCombatLockdown() then
                SettingsPanel:Hide()
            else
                HideUIPanel(SettingsPanel)
            end
        end
        QF:GetModule('options-core'):ShowFrame()
    end)

    local category = Settings.RegisterCanvasLayoutCategory(frame, 'QuickFind')
    Settings.RegisterAddOnCategory(category)
    self.categoryID = category:GetID()
end
