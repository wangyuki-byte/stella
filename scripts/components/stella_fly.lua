---@class components
---@field stella_fly component_stella_fly

---@class component_stella_fly: component_base
---@field inst ent
---@field height number 飞行高度
local STELLA_FLY = Class(function(self, inst)
    self.inst = inst
    self.height = 0
    self.owner = nil
end)

-- 生成云特效，并设置成跟随人物移动
local function spawncloud(self, inst)
    if inst._pycloud == nil then
        inst:DoTaskInTime(0.1, function(inst)
            inst._pycloud = SpawnPrefab("pycloud")
            inst._pycloud.entity:AddFollower()
            inst._pycloud.entity:SetParent(self.owner.entity)
        end)
    end
end

-- 移除云特效
local function removecloud(self, inst)
    if inst._pycloud ~= nil then
        inst:DoTaskInTime(1.7, function(inst)
            inst._pycloud:Remove()
            inst._pycloud = nil
        end)
    end
end

-- 获取飞行的设定高度
function STELLA_FLY:GetHeight()
    return self.height
end

---起飞
---@param self component_stella_fly
---@param doer ent
---@param target ent
---@return boolean
function STELLA_FLY:Fly(doer, target)
    if doer == target then
        self.owner = doer
        if self.inst.Physics then
            RemovePhysicsColliders(self.inst)
        end
        if self.inst.components.drownable then
            self.inst.components.drownable.enabled = false
        end
        return true
    else
        return false
    end
end

---着陆
---@param self component_stella_fly
---@param doer ent
---@param target ent
---@return boolean
function STELLA_FLY:Land(doer, target)
    if doer == target then
        self.owner = nil
        if self.inst.Physics then
            ChangeToCharacterPhysics(self.inst)
        end
        if self.inst.components.drownable then
            self.inst.components.drownable.enabled = true
        end
        return true
    else
        return false
    end
end

return STELLA_FLY
