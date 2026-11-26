local db = TUNING.MOD_STELLA.hat.lvlup

local stella_hat_lvlup = Class(function(self, inst)
    self.inst = inst
    for k, _ in pairs(db) do
        self[k] = net_smallbyte(inst.GUID, "stella_hat_lvlup." .. k, "stella_hat_lvlupdirty")
    end
end)

function stella_hat_lvlup:Get(prefab)
    return self[prefab] and self[prefab]:value() or 0
end

function stella_hat_lvlup:IsMax(prefab)
    if self[prefab] then
        return self[prefab]:value() >= db[prefab].max
    end
    return false
end

return stella_hat_lvlup
