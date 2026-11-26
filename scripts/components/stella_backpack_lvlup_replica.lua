local db = TUNING.MOD_STELLA.backpack.lvlup

local stella_backpack_lvlup = Class(function(self, inst)
    self.inst = inst
    for k, _ in pairs(db) do
        self[k] = net_smallbyte(inst.GUID, "stella_backpack_lvlup." .. k, "stella_backpack_lvlupdirty")
    end
end)

function stella_backpack_lvlup:Get(prefab)
    return self[prefab] and self[prefab]:value() or 0
end

function stella_backpack_lvlup:IsMax(prefab)
    if self[prefab] then
        return self[prefab]:value() >= db[prefab].max
    end
    return false
end

return stella_backpack_lvlup
