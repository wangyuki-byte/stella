-- 功能(无需修改): 获取攻击者上次使用的武器

-- 我记得有时候勾 health.SetVal 会用, 判断是不是某个武器击杀的, 用IsDead判断死没死, 再用 afflicter.last_atk_weapon 来获取击杀的武器

---@class ent
---@field last_atk_weapon ent|nil # 上次攻击使用的武器

AddComponentPostInit("combat",
---comment
---@param self component_combat
function(self)
    -- 新版 combat 的普攻/范围/反伤/重定向都直接调 GetAttacked_Internal, 只包 GetAttacked 会漏记;
    -- 旧版没有 Internal 时回退包 GetAttacked。
    local old_GetAttacked = self.GetAttacked_Internal
    local wrap_internal = old_GetAttacked ~= nil
    if not wrap_internal then
        old_GetAttacked = self.GetAttacked
    end

    local function OnGetAttacked(self,attacker,damage,weapon,stimuli,spdamage,from_doattack,...)
        if attacker then
            attacker.last_atk_weapon = weapon
        end
        return old_GetAttacked ~= nil and old_GetAttacked(self,attacker,damage,weapon,stimuli,spdamage,from_doattack,...) or nil
    end

    if wrap_internal then
        self.GetAttacked_Internal = OnGetAttacked
    else
        self.GetAttacked = function(self,attacker,damage,weapon,stimuli,spdamage,...)
            return OnGetAttacked(self,attacker,damage,weapon,stimuli,spdamage,nil,...)
        end
    end
end)