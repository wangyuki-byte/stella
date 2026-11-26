-- Shared journal art, with every ImageButton state explicitly supplied.
local Image = require("widgets/image")
local ImageButton = require("widgets/imagebutton")
local ASSETS = require("widget/stella_journal_assets")
local Skin = { atlas = "images/journal/ui.xml", ink = { .192, .161, .122, 1 } }

function Skin.Image(parent, name, w, h, x, y)
    local a = assert(ASSETS[name], name)
    local image = parent:AddChild(Image(a.atlas, name .. ".tex"))
    image:ScaleToSize(w or a.w, h or a.h)
    image:SetPosition(x or 0, y or 0)
    image:SetClickable(false)
    return image
end

function Skin.StyleButton(button, name, w, h)
    local a = assert(ASSETS[name], name)
    button:SetTextures(a.atlas, name .. ".tex", name .. "_focus.tex",
        name .. "_disabled.tex", name .. "_down.tex", name .. "_selected.tex")
    button.scale_on_focus = false
    button:ForceImageSize(w or a.w, h or a.h)
    button:UseFocusOverlay(name .. "_outline.tex")
    button.hover_overlay:SetClickable(false)
    button.clickoffset = Vector3(0, -1, 0)
    return button
end

function Skin.Button(name, fn, text, w, h)
    local a = assert(ASSETS[name], name)
    local b = ImageButton(a.atlas, name .. ".tex", name .. "_focus.tex",
        name .. "_disabled.tex", name .. "_down.tex", name .. "_selected.tex")
    Skin.StyleButton(b, name, w, h)
    b:SetFont(HEADERFONT)
    b:SetText(text or "")
    b:SetTextColour(Skin.ink)
    b:SetTextFocusColour(Skin.ink)
    b:SetTextSelectedColour(Skin.ink)
    b:SetTextDisabledColour(.36, .33, .28, 1)
    if fn then b:SetOnClick(fn) end
    return b
end

function Skin.StandardButton(fn, text, size)
    local w, h = size[1], size[2]
    local name = w == 77 and "button_filter" or w == 90 and "button_page"
        or w == 116 and "button_small" or w == 185 and "button_action"
        or w == 225 and "button_decision" or "button_primary"
    return Skin.Button(name, fn, text, w, h)
end

function Skin.Scrollbar(grid)
    Skin.StyleButton(grid.up_button, "arrow_up", 25, 25)
    Skin.StyleButton(grid.down_button, "arrow_down", 25, 25)
    grid.up_button:SetScale(1)
    grid.down_button:SetScale(1)
    grid.scroll_bar_line:SetTexture(Skin.atlas, "scroll_track.tex")
    grid.scroll_bar_line:ScaleToSize(10, 330)
    Skin.StyleButton(grid.position_marker, "scroll_handle", 28, 14)
    grid.position_marker:SetScale(1)
end

return Skin
