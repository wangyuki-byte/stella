---@class components
---@field stella_health component_stella_health



---@class component_stella_health
---@field inst ent
---@field val number #提升的最大血量
---@field max number #最大可提升血量
---@field save_health number #保存的玩家当前血量
local stella_health = Class(

---@param self component_stella_health
---@param inst ent
    function(self, inst)
        self.inst = inst
        self.val = 0
        self.max = 800
    end,
    nil,
    {
    })

---提升最大血量
---@param val number 提升值
function stella_health:up(val)
    if self.inst and self.inst.components.health then
        if self.inst and self.inst.components.health then
            self.inst.components.health.maxhealth = self.inst.components.health.maxhealth + val
            self.inst.components.health:DoDelta(10)
        end
    end
end

---减少可提升血量，增加当前提升血量
---@param val number 提升值
function stella_health:DoDelta(val)
    if self.max > 0 then
        self.max = self.max - val
        self.val = self.val + val
        self:up(val)
    end
end

---升级时调用，提升10点最大血量
function stella_health:lvlup()
    self:DoDelta(10)
end

---获取当前提升的最大血量
---@return number #提升的最大血量
---@nodiscard
function stella_health:Get()
    return self.val
end

function stella_health:OnSave()
    return {
        val = self.val,
        max = self.max,
    }
end

function stella_health:OnLoad(data)
    self.val = data.val or 0
    self.max = data.max or 800
    if self.inst.components.health then
        self.inst.components.health.maxhealth = self.inst.components.health.maxhealth + self.val
    end
end

return stella_health
