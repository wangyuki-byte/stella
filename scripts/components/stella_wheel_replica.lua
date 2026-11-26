---@class replica_components
---@field stella_wheel replica_stella_wheel

---@class replica_stella_wheel
---@field inst ent
---@field val netvar
---@field magic_1 net_bool #飞剑
---@field magic_2 net_bool #飞行
---@field magic_3 net_bool #虎鲨
local stella_wheel = Class(

---@param self replica_stella_wheel
---@param inst ent
    function(self, inst)
        self.inst = inst
        self.magic_1 = net_bool(inst.GUID, "stella_wheel.magic_1", 'stella_wheel_magic_1_change')
        self.magic_2 = net_bool(inst.GUID, "stella_wheel.magic_2", 'stella_wheel_magic_2_change')
        self.magic_3 = net_bool(inst.GUID, "stella_wheel.magic_3", 'stella_wheel_magic_3_change')
    end)

function stella_wheel:SetMagic_1(num)
    self.magic_1:set(num)
end

function stella_wheel:SetMagic_2(num)
    self.magic_2:set(num)
end

function stella_wheel:GetMagic_1()
    return self.magic_1:value()
end

function stella_wheel:GetMagic_2()
    return self.magic_2:value()
end

function stella_wheel:GetMagic_3()
    return self.magic_3:value()
end

function stella_wheel:SetMagic_3(num)
    self.magic_3:set(num)
end

return stella_wheel
