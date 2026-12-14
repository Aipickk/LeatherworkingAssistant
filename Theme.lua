local addonName, ns = ...

----------------------------------------------------------------------
-- Look of the window: "Tannerie".
--
-- Colours, the window art (Media\Art: background; Media\Frame: border
-- and ornaments) and two bundled fonts (SIL Open Font License, see
-- Media\Fonts). If a font can't be loaded, the game's font is kept.
----------------------------------------------------------------------

local MEDIA = "Interface\\AddOns\\" .. addonName .. "\\Media\\"

ns.THEME = {
    name = "Tannerie",
    art = MEDIA .. "Art",
    frame = MEDIA .. "Frame",
    titleFont = MEDIA .. "Fonts\\Cinzel-Bold.ttf",
    bodyFont = MEDIA .. "Fonts\\Inter-Regular.ttf",
    titleScale = 1.0,
    bodyScale = 0.95,
    colors = {
        bg = { 0.165, 0.059, 0.047, 1.0 },
        border = { 0.788, 0.604, 0.294, 1.0 },
        header = { 0.29, 0.098, 0.078, 0 },
        card = { 0.0, 0.0, 0.0, 0.3 },
        cardBorder = { 0.427, 0.165, 0.125, 1.0 },
        banner = { 0.353, 0.114, 0.086, 0.95 },
        gold = { 0.945, 0.788, 0.478, 1.0 },
        sand = { 0.945, 0.788, 0.478, 1.0 },
        text = { 0.945, 0.863, 0.753, 1.0 },
        muted = { 0.788, 0.663, 0.541, 1.0 },
        green = { 0.624, 0.851, 0.541, 1.0 },
        red = { 0.941, 0.478, 0.384, 1.0 },
        barBg = { 0.102, 0.031, 0.027, 1.0 },
        skillBar = { 0.831, 0.647, 0.31, 1.0 },
        goalBar = { 0.831, 0.647, 0.31, 1.0 },
        goalDone = { 0.624, 0.851, 0.541, 1.0 },
        tabOn = { 0.353, 0.114, 0.086, 1.0 },
        tabOff = { 0.133, 0.043, 0.035, 1.0 },
        rowHover = { 0.945, 0.788, 0.478, 0.1 },
    },
}

-- Game font objects that become the title font; every other one
-- becomes the body font. Sizes follow the game's font objects.
local TITLE = {
    GameFontNormalHuge = true, GameFontNormalLarge = true, GameFontHighlightLarge = true,
    GameFontNormal = true, GameFontNormalSmall = true,
}

function ns.ThemeFont(fs, template)
    if not (fs and fs.GetFont and fs.SetFont) then
        return
    end
    local _, size, flags = fs:GetFont()
    if not size then
        return
    end
    local theme = ns.THEME
    local isTitle = TITLE[template]
    local path = isTitle and theme.titleFont or theme.bodyFont
    local scale = isTitle and theme.titleScale or theme.bodyScale
    local ok, done = pcall(fs.SetFont, fs, path, math.floor(size * scale + 0.5), flags or "")
    if not ok or done == false then
        if template then
            fs:SetFontObject(template)
        end
    end
end

local decorated = setmetatable({}, { __mode = "k" })

-- Puts the window art behind the content and the border over it.
function ns.ThemeDecorate(frame)
    if not frame or decorated[frame] then
        return
    end
    decorated[frame] = true
    if frame.SetBackdropColor then
        frame:SetBackdropColor(0, 0, 0, 0)
        frame:SetBackdropBorderColor(0, 0, 0, 0)
    end
    local art = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
    art:SetAllPoints()
    art:SetTexture(ns.THEME.art)
    local holder = CreateFrame("Frame", nil, frame)
    holder:SetAllPoints()
    holder:SetFrameLevel((frame:GetFrameLevel() or 1) + 40)
    if holder.EnableMouse then
        holder:EnableMouse(false)
    end
    local border = holder:CreateTexture(nil, "OVERLAY")
    border:SetAllPoints()
    border:SetTexture(ns.THEME.frame)
end

----------------------------------------------------------------------
-- The game loads an addon font file in the background the first time
-- it is used: a text written before the file is ready can stay empty
-- until /reload. Both fonts are loaded at once in a hidden text, and
-- every themed text is written again a moment after the window opens.
----------------------------------------------------------------------
do
    local themed = setmetatable({}, { __mode = "k" })
    local applyFont = ns.ThemeFont
    ns.ThemeFont = function(fs, template)
        applyFont(fs, template)
        if fs and fs.GetFont then
            themed[fs] = true
        end
    end

    -- Load the two font files now, off screen.
    local holder = CreateFrame("Frame", nil, UIParent)
    holder:SetSize(1, 1)
    holder:SetPoint("BOTTOMRIGHT", UIParent, "TOPLEFT", -200, 200)
    for _, path in ipairs({ ns.THEME.titleFont, ns.THEME.bodyFont }) do
        if path then
            local fs = holder:CreateFontString(nil, "ARTWORK")
            local ok, done = pcall(fs.SetFont, fs, path, 12, "")
            if ok and done ~= false then
                fs:SetText("Aa Éé 0123")
            end
        end
    end

    local redrawing = false

    -- Puts every themed text on the game's font for an instant, then back
    -- on the addon's font: setting the same font again changes nothing,
    -- but this switch makes the game draw the text (tested in game on
    -- 11 December 2026). Then the window lays itself out again.
    local function Redraw()
        redrawing = true
        for fs in pairs(themed) do
            local font, size, flags = fs:GetFont()
            if font and size then
                pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, size, "")
                pcall(fs.SetFont, fs, font, size, flags or "")
            end
        end
        local layout = ns.UpdateWindow or ns.Refresh
        if type(layout) == "function" then
            pcall(layout)
        end
        redrawing = false
    end
    ns.ThemeRedraw = Redraw

    -- Each time an addon window opens, redraw it 0.5, 2 and 5 seconds later
    -- (the font file may still be loading). The window is found from the
    -- first visible themed text, and its OnShow is hooked once. Counting
    -- refreshes was not enough: this addon refreshes every second while
    -- item names load, which used up the redraws before the window opened.
    local hooked = setmetatable({}, { __mode = "k" })
    local function Burst()
        if C_Timer and C_Timer.After then
            C_Timer.After(0.5, Redraw)
            C_Timer.After(2, Redraw)
            C_Timer.After(5, Redraw)
        end
    end
    local function WindowOf(fs)
        local f = fs:GetParent()
        while f and f.GetParent and f:GetParent() and f:GetParent() ~= UIParent do
            f = f:GetParent()
        end
        return f
    end
    local function Schedule()
        if redrawing then
            return
        end
        for fs in pairs(themed) do
            if fs:IsVisible() then
                local window = WindowOf(fs)
                if window and not hooked[window] and window.HookScript then
                    hooked[window] = true
                    window:HookScript("OnShow", Burst)
                    Burst()
                end
                return
            end
        end
    end

    local watcher = CreateFrame("Frame")
    watcher:RegisterEvent("PLAYER_LOGIN")
    watcher:SetScript("OnEvent", function(self)
        self:UnregisterAllEvents()
        if type(ns.Refresh) == "function" and hooksecurefunc then
            hooksecurefunc(ns, "Refresh", Schedule)
        end
        if C_Timer and C_Timer.After then
            C_Timer.After(2, Redraw)
        end
    end)
end
