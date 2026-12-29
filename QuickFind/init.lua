---@class QF
local QF = select(2, ...)

---@class ExalityFrames
local EXFrames = QF.EXFrames

QF.IsForever = function ()
    return WOW_PROJECT_ID == 18
end

-- Poppins has no Cyrillic, Chinese or Korean letters
local locale = GetLocale()
QF.optionsFont = (locale == 'ruRU' or locale == 'koKR' or locale == 'zhCN' or locale == 'zhTW') and STANDARD_TEXT_FONT
    or [[Interface/Addons/QuickFind/Media/Font/Poppins.ttf]]

EXFrames:Configure({
    logoPath = [[Interface/Addons/QuickFind/Media/Texture/logo_icon.png]],
    defaultFontPath = QF.optionsFont,
})

QF.theme = {
    white = { 242 / 255, 243 / 255, 248 / 255, 1 },
    text = { 242 / 255, 243 / 255, 248 / 255, 1 },
    textMuted = { 156 / 255, 162 / 255, 184 / 255, 1 },
    backgroundLight = { 33 / 255, 36 / 255, 49 / 255, 1 },
    background = { 20 / 255, 22 / 255, 30 / 255, 1 },
    backgroundDeep = { 13 / 255, 14 / 255, 19 / 255, 1 },
    backgroundPanel = { 33 / 255, 36 / 255, 49 / 255, 0.4 },
    faded = { 33 / 255, 36 / 255, 49 / 255, 1 },
    gray = { 127 / 255, 134 / 255, 159 / 255, 1 },
    border = { 47 / 255, 52 / 255, 70 / 255, 1 },
    borderActive = { 208 / 255, 28 / 255, 98 / 255, 1 },
    accent = { 208 / 255, 28 / 255, 98 / 255, 1 },
    accentLight = { 230 / 255, 58 / 255, 124 / 255, 1 },
    accentDark = { 163 / 255, 18 / 255, 75 / 255, 1 },
    inProgress = { 163 / 255, 18 / 255, 75 / 255, 1 },
    danger = { 229 / 255, 72 / 255, 77 / 255, 1 },
    dangerHover = { 229 / 255, 72 / 255, 77 / 255, 1 },
    success = { 76 / 255, 183 / 255, 130 / 255, 1 },
    violet = { 132 / 255, 24 / 255, 236 / 255, 1 },
    violetLight = { 155 / 255, 59 / 255, 245 / 255, 1 },
    violetDark = { 106 / 255, 18 / 255, 191 / 255, 1 },
    navSelected = { 43 / 255, 26 / 255, 72 / 255, 1 },
    match = { 255 / 255, 121 / 255, 171 / 255, 1 },
    previewBackdrop = { 69 / 255, 76 / 255, 99 / 255, 1 },
}
EXFrames:SetTheme(QF.theme)

QuickFind = {}
QuickFindData = {}

BINDING_TAG_QUICKFIND = 'QuickFind'

QF.LOOKUP_TYPE = {
    SPELL = 'SPELL',
    TOY = 'TOY',
    ITEM = 'ITEM',
    MOUNT = 'MOUNT',
    LUA = 'LUA',
    HOUSE = 'HOUSE'
}

QuickFind.LOOKUP_TYPE = QF.LOOKUP_TYPE

QF.typeOptions = {
    [QF.LOOKUP_TYPE.SPELL] = 'Spell',
    [QF.LOOKUP_TYPE.TOY] = 'Toy',
    [QF.LOOKUP_TYPE.ITEM] = 'Item',
    [QF.LOOKUP_TYPE.MOUNT] = 'Mount',
    [QF.LOOKUP_TYPE.LUA] = 'Lua Script',
    [QF.LOOKUP_TYPE.HOUSE] = 'House'
}

QF.presets = {}
QF.builtPresets = {}
QF.enabledPresets = {
    ['Portals'] = true -- Just so you have something initially
}
QF.disabledPresets = {
}
QF.cache = {
    spells = {},
    toys = {}
}

QF.textures = {
    icon = {
        interfaceSettings = [[Interface/Addons/QuickFind/Media/Texture/Frames/interfaceSettingsIcon]],
        boss = [[Interface/Addons/QuickFind/Media/Texture/Frames/bossIcon]]
    },
    box = {
        fill = [[Interface/Addons/QuickFind/Media/Texture/Frames/box-fill.png]],
        border = [[Interface/Addons/QuickFind/Media/Texture/Frames/box-border.png]],
    },
    ui = {
        boss = [[Interface/Addons/QuickFind/Media/Texture/Icons/boss.png]],
        check = [[Interface/Addons/QuickFind/Media/Texture/Icons/check.png]],
        close = [[Interface/Addons/QuickFind/Media/Texture/Icons/close.png]],
        code = [[Interface/Addons/QuickFind/Media/Texture/Icons/code.png]],
        edit = [[Interface/Addons/QuickFind/Media/Texture/Icons/edit.png]],
        eye = [[Interface/Addons/QuickFind/Media/Texture/Icons/eye.png]],
        eyeOff = [[Interface/Addons/QuickFind/Media/Texture/Icons/eye-off.png]],
        gear = [[Interface/Addons/QuickFind/Media/Texture/Icons/gear.png]],
        mount = [[Interface/Addons/QuickFind/Media/Texture/Icons/mount.png]],
        panel = [[Interface/Addons/QuickFind/Media/Texture/Icons/panel.png]],
        plus = [[Interface/Addons/QuickFind/Media/Texture/Icons/plus.png]],
        portal = [[Interface/Addons/QuickFind/Media/Texture/Icons/portal.png]],
        search = [[Interface/Addons/QuickFind/Media/Texture/Icons/search.png]],
        toy = [[Interface/Addons/QuickFind/Media/Texture/Icons/toy.png]],
        user = [[Interface/Addons/QuickFind/Media/Texture/Icons/user.png]],
    },
    styles = {
        topPick = [[Interface/Addons/QuickFind/Media/Texture/Frames/top-pick.png]],
        compact = {
            background = [[Interface/Addons/QuickFind/Media/Texture/Compact/background.png]],
            border = [[Interface/Addons/QuickFind/Media/Texture/Compact/border.png]],
        }
    }
}

QF.default = {
    font = [[Interface/Addons/QuickFind/Media/Font/Poppins.ttf]],
    unknownIcon = [[Interface/Addons/QuickFind/Media/Texture/unknownIcon]],
    barBg = [[Interface/Addons/QuickFind/Media/Texture/bar]],
    barBorderGlow = [[Interface/Addons/QuickFind/Media/Texture/bar-border-glow]],
    maxSuggestions = 5,
    scale = 1.35,
    tagColors = {
        [QF.LOOKUP_TYPE.SPELL] = { 0.44, 0, 0.94 },
        [QF.LOOKUP_TYPE.ITEM] = { 0.04, 0.62, 0 },
        [QF.LOOKUP_TYPE.TOY] = { 0, 0.25, 0.62 },
        [QF.LOOKUP_TYPE.MOUNT] = { 1, 0.7, 0 },
        [QF.LOOKUP_TYPE.LUA] = { 0.34, 0.34, 0.34 },
        [QF.LOOKUP_TYPE.HOUSE] = { 0.62, 0.33, 0 }
    }
}

QF.createPreset = function (data)
    if data.retailOnly and QF.IsForever() then return end
    QF.presets[data.name] = QF.utils.shallowCloneMerge(data, {
        data = data.getData()
    })
end

QFEXPOSE = QF
