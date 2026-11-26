---@class replica_components
---@field stella_corelia replica_stella_corelia

---@class replica_stella_corelia
---@field inst ent
local stella_corelia = Class(
    function(self, inst)
        self.inst = inst
        self.val = net_ushortint(inst.GUID, "stella_corelia.val", 'stella_corelia_val_change')
        self.max = net_ushortint(inst.GUID, "stella_corelia.max", "stella_corelia_max_chance")
        self.per = net_smallbyte(inst.GUID, "stella_corelia.per", "stella_corelia_per_chance")
    end)
function stella_corelia:SetVal(num)
    self.val:set(num)
end

function stella_corelia:GetVal()
    return self.val:value()
end

function stella_corelia:SetMax(num)
    self.max:set(num)
end

function stella_corelia:GetMax()
    return self.max:value() or 150
end

function stella_corelia:SetPer(num)
    self.per:set(num)
end

function stella_corelia:GetPer()
    return self.per:value() or 0
end

return stella_corelia
