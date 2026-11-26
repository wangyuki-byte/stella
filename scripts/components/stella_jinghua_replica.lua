---@class replica_components
---@field stella_jinghua replica_stella_jinghua

---@class replica_stella_jinghua
---@field inst ent
---@field val netvar
local stella_jinghua_replica = Class(
    function(self, inst)
        self.inst = inst
        self.val = net_tinybyte(inst.GUID, "stella_jinghua.val", "stella_jinghua_val_change")
    end
)

function stella_jinghua_replica:GetVal()
    return self.val:value()
end

function stella_jinghua_replica:SetVal(num)
    self.val:set(num)
end

return stella_jinghua_replica
