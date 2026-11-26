local db = TUNING.MOD_STELLA.backpack.lvlup

---@class stella_backpack_lvlup_data
---@field apply nil|fun(inst:ent,owner:ent) # 背包升级物品时的回调函数

---@type table<PrefabID,stella_backpack_lvlup_data>
local apply_data = {
    bluegem = {
        apply = function(inst, owner)
            local val = inst.components.preserver:GetPerishRateMultiplier(inst)
            inst.components.preserver:SetPerishRateMultiplier(val - 0.1)
        end
    },
    ruinshat = {
        apply = function(inst, owner)
            local val = inst.components.armor:GetAbsorption()
            inst.components.armor:SetAbsorption(val + 0.15)
        end
    },
    moonrocknugget = {
        apply = function(inst, owner)
            local val = inst.components.planardefense.basedefense
            inst.components.planardefense.basedefense = val + 1
        end
    },
}

local props = {}

for k, _ in pairs(apply_data) do
    props[k] = function(self, value)
        self.inst.replica.stella_backpack_lvlup[k]:set(value)
    end
end

---@class component_stella_backpack_lvlup
---@field inst ent
local stella_backpack_lvlup = Class(
    function(self, inst)
        self.inst = inst
        for k, _ in pairs(apply_data) do
            self[k] = 0
        end
    end,
    nil,
    props
)

function stella_backpack_lvlup:OnSave()
    local data = {}
    for k, _ in pairs(apply_data) do
        data[k] = self[k] or 0
    end
    return data
end

function stella_backpack_lvlup:OnLoad(data)
    for k, v in pairs(data or {}) do
        self[k] = v or 0
    end
end

function stella_backpack_lvlup:IsMax(prefab)
    return self[prefab] >= db[prefab].max
end

function stella_backpack_lvlup:AddItem(prefab)
    if self[prefab] and not self:IsMax(prefab) then
        self[prefab] = self[prefab] + 1
        self:Apply(prefab)
    end
end

function stella_backpack_lvlup:Apply(prefab)
    if apply_data[prefab] and apply_data[prefab].apply then
        local owner = self.inst.components.inventoryitem and self.inst.components.inventoryitem.owner
        if owner then
            apply_data[prefab].apply(self.inst, owner)
        end
    end
end

function stella_backpack_lvlup:Get(prefab)
    return self[prefab] or 0
end

return stella_backpack_lvlup
