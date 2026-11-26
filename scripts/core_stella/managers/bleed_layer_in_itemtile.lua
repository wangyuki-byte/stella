local Text = require 'widgets/text'

local function GetBleedLayer(item)
    if item._stella_bleed_layer_net then
        return item._stella_bleed_layer_net:value()
    end
    return 0
end

AddClassPostConstruct("widgets/itemtile", function(self, invitem)
    function self:SetStellaBleedLayer(val)
        local prefab = self.item.prefab .. '_bleedlayer'
        if not self[prefab] then
            self[prefab] = self:AddChild(Text(NUMBERFONT, 60))
            self[prefab]:SetPosition(5, -10, 0)
            self[prefab]:SetColour(1, 0, 0, 1) -- 红色
        end
        local val_to_show = (val and val > 0) and tostring(val) or ' '
        self[prefab]:SetString(val_to_show)
    end

    if self.item:HasTag("show_bleed_layer_ui") then
        self:SetStellaBleedLayer(GetBleedLayer(self.item))
    end

    if self.item._stella_bleed_layer_net then
        self.item:ListenForEvent("stella_bleed_layer_dirty", function()
            if self.item:HasTag("show_bleed_layer_ui") then
                self:SetStellaBleedLayer(GetBleedLayer(self.item))
            end
        end)
    end
end)
