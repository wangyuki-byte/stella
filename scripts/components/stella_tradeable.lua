---@class components
---@field stella_tradeable component_stella_tradeable # 不用管我(这个组件是为 通用交易 功能服务的 )

---@class component_stella_tradeable
---@field inst ent
local stella_tradeable = Class(
---@param self component_stella_tradeable
---@param inst ent
function(self, inst)
    self.inst = inst
end,
nil,
{
})

return stella_tradeable