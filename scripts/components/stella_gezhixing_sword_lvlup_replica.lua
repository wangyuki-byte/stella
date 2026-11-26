local db = TUNING.MOD_STELLA.stella_gezhixing_sword.lvlup

---@class replica_components
---@field stella_gezhixing_sword_lvlup replica_stella_gezhixing_sword_lvlup

---@class replica_stella_gezhixing_sword_lvlup
---@field inst ent
---@field val netvar
local stella_gezhixing_sword_lvlup = Class(

---@param self replica_stella_gezhixing_sword_lvlup
---@param inst ent
    function(self, inst)
        self.inst = inst
        for k, _ in pairs(db) do
            self[k] = net_smallbyte(inst.GUID, "stella_gezhixing_sword_lvlup." .. k)
        end
    end)

function stella_gezhixing_sword_lvlup:Get(prefab)
    if self[prefab] then
        return self[prefab]:value()
    end
end

function stella_gezhixing_sword_lvlup:IsMax(prefab)
    if self[prefab] then
        return self[prefab]:value() >= db[prefab].max
    end
    return false
end

return stella_gezhixing_sword_lvlup
