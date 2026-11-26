-- Imported on every peer after the furniture hooks. Container definitions and
-- assets are common; only the widget presentation is guarded for headless servers.
local Defs = require("core_stella/data/decor_containers")
local ui_ready = true
local function RegisterArt(path)
    if not softresolvefilepath(path .. ".xml", true) or not softresolvefilepath(path .. ".tex", true) then
        ui_ready = false
        return
    end
    Assets[#Assets + 1] = Asset("ATLAS", path .. ".xml")
    Assets[#Assets + 1] = Asset("IMAGE", path .. ".tex")
end
for _, prefab in ipairs(Defs.order) do
    for _, suffix in ipairs({ "_panel", "_slot" }) do RegisterArt(Defs.atlas_root .. prefab .. suffix) end
end
if not ui_ready then print("[stella_decor_ui] Production art is incomplete; no placeholder UI will be shown.") end
if TheNet:IsDedicated() then return end
local Text = require("widgets/text")
AddClassPostConstruct("widgets/containerwidget", function(self)
    local oldopen, oldclose = self.Open, self.Close
    self.Open = function(widget, container, doer, ...)
        local replica = container and container.replica.container
        local data = replica and replica:GetWidget()
        if data and data.stella_decor_ui and not ui_ready then return end
        oldopen(widget, container, doer, ...)
        if not data or not data.stella_decor_ui then return end
        widget.bganim:Hide()
        widget.bgimage:SetSize(data.stella_width, data.stella_height)
        widget.bgimage:Show()
        if not widget._decor_title then
            widget._decor_title = widget:AddChild(Text(BODYTEXTFONT, 27, "", { .28, .15, .13, 1 }))
            widget._decor_title:SetClickable(false)
            widget._decor_hint = widget:AddChild(Text(BODYTEXTFONT, 20, "", { .48, .31, .26, 1 }))
            widget._decor_hint:SetClickable(false)
        end
        widget._decor_title:SetSize(data.stella_title_size)
        widget._decor_title:ResetRegionSize()
        widget._decor_title:SetTruncatedString(data.stella_title or "", data.stella_title_width, nil, true)
        widget._decor_title:SetPosition(0, data.stella_height / 2 - data.stella_title_y); widget._decor_title:Show()
        widget._decor_hint:SetSize(data.stella_footer_size)
        widget._decor_hint:ResetRegionSize()
        local hint = data.stella_tabletop and (#data.slotpos .. " 个桌面位") or (#data.slotpos .. " 格 · 分类收纳")
        widget._decor_hint:SetTruncatedString(hint, data.stella_footer_width, nil, true)
        widget._decor_hint:SetPosition(data.stella_footer_x, data.stella_height / 2 - data.stella_footer_y); widget._decor_hint:Show()
    end
    self.Close = function(widget, ...)
        if widget._decor_title then widget._decor_title:Hide(); widget._decor_hint:Hide() end
        return oldclose(widget, ...)
    end
end)
