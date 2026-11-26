--代码来自：饥荒云玩家交流群：萌新小钟
local Widget = require "widgets/widget"

if GLOBAL.EQUIPSLOTS then
    GLOBAL.EQUIPSLOTS["STELLA"] = "stella"
else
    GLOBAL.EQUIPSLOTS =
    {
        HANDS = "hands",
        HEAD = "head",
        BODY = "body",
        BEARD = "beard",
        STELLA = "stella",
    }
end

--插入槽位
local W = 68
local SEP = 12
local INTERSEP = 28
AddClassPostConstruct("widgets/inventorybar", function(self, owner)
    -- 只对特定角色显示
    if owner and owner.prefab ~= "stella" then
        return
    end

    self:AddEquipSlot(GLOBAL.EQUIPSLOTS.STELLA, 'images/hud2.xml', "hud2.tex", 99)
    self.stella_inv = self.root:AddChild(Widget("stella_inv"))
    self.stella_inv:SetScale(1.5, 1.5)
    if self.inspectcontrol then
        local total_w, x = self:getTotalW_stella()
        self.inspectcontrol.icon:SetPosition(-4, 6)
        self.inspectcontrol:SetPosition((total_w - W) * .5 + 3, -6, 0)
    end
    self.getTotalW_stella = function(self)
        local inventory = self.owner.replica.inventory
        local num_slots = inventory:GetNumSlots()
        local num_equip = #self.equipslotinfo
        local num_buttons = self.controller_build and 0 or 1
        local num_slotintersep = math.ceil(num_slots / 5)
        local num_equipintersep = num_buttons > 0 and 1 or 0
        local total_w = (num_slots + num_equip + num_buttons) * W +
            (num_slots + num_equip + num_buttons - num_slotintersep - num_equipintersep - 1) * SEP +
            (num_slotintersep + num_equipintersep) * INTERSEP
        local x = (W - total_w) * .5 + num_slots * W + (num_slots - num_slotintersep) * SEP + num_slotintersep * INTERSEP
        return total_w, x
    end
    self.RefreshStellaInvPos = function(self)
        local total_w, x = self:getTotalW_stella()
        local overflow = self.owner.replica.inventory and self.owner.replica.inventory:GetOverflowContainer()
        local stella_inv_y = overflow and overflow:IsOpenedBy(self.owner) and self.integrated_backpack and 80 or 40
        for k, v in ipairs(self.equipslotinfo) do
            if v.slot == EQUIPSLOTS.STELLA then
                self.stella_inv:SetPosition(x, stella_inv_y, 0)
            end
            x = x + W + SEP
        end
    end
    self.RefreshBgSize_Stella = function(self)
        if self.bg and self.bg.GetSize then
            local total_w, _ = self:getTotalW_stella()
            local w, _ = self.bg:GetSize()
            self.bg:SetScale((total_w + W + SEP) / w, 1, 1)
            self.bgcover:SetScale((total_w + W + SEP) / w, 1, 1)
        end
    end
    local oldRefresh = self.Refresh
    local oldRebuild = self.Rebuild
    self.Refresh = function(self, ...)
        if oldRefresh then
            oldRefresh(self, ...)
        end
        self:RefreshBgSize_Stella()
    end
    self.Rebuild = function(self, ...)
        if oldRebuild then
            oldRebuild(self, ...)
        end
        self:RefreshBgSize_Stella()
        self:RefreshStellaInvPos()
    end
end)


--可以放入特殊槽位的装备
local list = {
}

--添加tag
for _, prefab in ipairs(list) do
    AddPrefabPostInit(prefab, function(inst)
        if GLOBAL.TheWorld.ismastersim then
            if inst.components and inst.components.equippable ~= nil and not inst:HasTag("stella") then
                inst:AddTag("stella")
            end
        end
    end)
end
-- 对所有可装备且带有 stella 标签的物品，强制使用 STELLA 槽
AddPrefabPostInitAny(function(inst)
    if GLOBAL.TheWorld.ismastersim and inst.components and inst.components.equippable ~= nil then
        if inst:HasTag("stella") then
            inst.components.equippable.equipslot = EQUIPSLOTS.STELLA or EQUIPSLOTS.HEAD
        end
    end
end)
