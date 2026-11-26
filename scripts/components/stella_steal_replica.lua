local json = require("json")
---@class replica_components
---@field stella_steal replica_stella_steal

---@class replica_stella_steal
---@field inst ent
---@field cooldowns netvar
local stella_steal_replica = Class(
---@param self replica_stella_steal
---@param inst ent
    function(self, inst)
        self.inst      = inst
        self.cooldowns = net_string(inst.GUID, "stella_steal.cooldowns", "stella_steal_cooldowns_changed")
    end)

---获取冷却表
function stella_steal_replica:GetCooldown()
    local cooldowns = json.decode(self.cooldowns:value()) or {}
    return cooldowns
end

---检查冷却
---@param prefab string # 生物预制名
---@return boolean
---@nodiscard
function stella_steal_replica:IsOnCooldown(prefab)
    local val = self:GetCooldown()[prefab]
    return val
end

function stella_steal_replica:SetCooldown(cooldowns)
    self.cooldowns:set(cooldowns)
end

return stella_steal_replica
