local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup

---@class stella_sword_lvlup_data
---@field apply nil|fun(inst:ent,owner:ent) # 武器再获取物品时的回调函数

---@type table<PrefabID,stella_sword_lvlup_data>
local apply_data = {
    ruins_bat = {
        apply = function(inst, owner)
            if inst and inst.components.weapon then
                local damage = inst.components.weapon.damage
                local res = damage + db.ruins_bat.dmg
                if res > 0 then
                    inst.components.weapon:SetDamage(res)
                end
            end
        end
    },
    dragon_scales = {
        apply = function(inst, owner)
            if inst and inst.components.weapon then
                local damage = inst.components.weapon.damage
                local res = damage + db.dragon_scales.dmg
                if res > 0 then
                    inst.components.weapon:SetDamage(res)
                end
            end
        end
    },
    shroom_skin = {
        apply = function(inst, owner)
            if inst and inst.components.weapon then
                local damage = inst.components.weapon.damage
                local res = damage + db.shroom_skin.dmg
                if res > 0 then
                    inst.components.weapon:SetDamage(res)
                end
            end
        end
    },

    walrus_tusk = {
        apply = function(inst, owner)
            if inst and inst.components.weapon then
                local delta = inst.components.stella_sword_lvlup and
                    inst.components.stella_sword_lvlup:Get('walrus_tusk') or 0
                local res = 1.25 + db.walrus_tusk.speed * delta
                if res > 0 then
                    inst.components.equippable.walkspeedmult = res
                end
            end
        end
    },

    alterguardianhatshard = {
        apply = function(inst, owner)
            if inst and inst.components.weapon then
                local damage = inst.components.planardamage:GetBaseDamage()
                local res = damage + db.alterguardianhatshard.dmg
                if res > 0 then
                    inst.components.planardamage:SetBaseDamage(res)
                end
            end
        end
    },
    purebrilliance = {
        apply = function(inst, owner)
        end
    },

    horrorfuel = {
        apply = function(inst, owner)
        end
    }
}


local props = {}

for k, _ in pairs(apply_data) do
    props[k] = function(self, value)
        self.inst.replica.stella_sword_lvlup[k]:set(value)
    end
end

---@class components
---@field stella_sword_lvlup component_stella_sword_lvlup

-- local function on_val(self, value)
-- self.inst.replica.stella_sword_lvlup:SetVal(value)
-- end

---@class component_stella_sword_lvlup
---@field inst ent
local stella_sword_lvlup = Class(

---@param self component_stella_sword_lvlup
---@param inst ent
    function(self, inst)
        self.inst = inst
        -- self.val = 0
        for k, _ in pairs(apply_data) do
            self[k] = 0
        end
    end,
    nil,
    props)

function stella_sword_lvlup:OnSave()
    local data = {}
    for k, _ in pairs(apply_data) do
        data[k] = self[k] or 0
    end
    return data
end

function stella_sword_lvlup:OnLoad(data)
    -- self.val = data.val or 0
    for k, v in pairs(data or {}) do
        self[k] = v or 0
    end
end

function stella_sword_lvlup:IsMax(prefab)
    return self[prefab] >= db[prefab].max
end

function stella_sword_lvlup:AddItem(prefab)
    if self[prefab] and not self:IsMax(prefab) then
        self[prefab] = self[prefab] + 1
        self:Apply(prefab)
    end
end

function stella_sword_lvlup:Apply(prefab)
    if apply_data[prefab] and apply_data[prefab].apply then
        local owner = self.inst.components.inventoryitem and self.inst.components.inventoryitem.owner
        if owner then
            apply_data[prefab].apply(self.inst, owner)
        end
    end
end

function stella_sword_lvlup:Get(prefab)
    return self[prefab] or 0
end

return stella_sword_lvlup
