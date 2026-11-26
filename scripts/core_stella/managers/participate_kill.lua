-- 功能(无需修改): 联合击杀(参与击杀), 判断生物死亡时, 某个玩家有没有贡献伤害(参与战斗)

-- 参与击杀的人会推 `killed_stella_participate` 事件, 亲手击杀的还是监听 `killed`

---@class ent
---@field _stella_participate_kill_tbl table<ent, boolean> # 联合击杀贡献表

---@class event_data_killed_stella_participate
---@field victim ent
---@field attacker ent

AddComponentPostInit('combat',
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

        local function OnGetAttacked(self, attacker, damage, weapon, stimuli, spdamage, from_doattack, ...)
            local victim = self.inst
            if victim and attacker and attacker:IsValid() then
                if victim._stella_participate_kill_tbl == nil then
                    -- 弱键表：攻击者实体被移除后可被 GC 回收，避免长局内存无限增长
                    victim._stella_participate_kill_tbl = setmetatable({}, { __mode = "k" })
                end
                victim._stella_participate_kill_tbl[attacker] = true
            end
            return old_GetAttacked ~= nil and old_GetAttacked(self, attacker, damage, weapon, stimuli, spdamage, from_doattack, ...) or
            nil
        end

        if wrap_internal then
            self.GetAttacked_Internal = OnGetAttacked
        else
            self.GetAttacked = function(self, attacker, damage, weapon, stimuli, spdamage, ...)
                return OnGetAttacked(self, attacker, damage, weapon, stimuli, spdamage, nil, ...)
            end
        end
    end)

AddComponentPostInit("health",
    ---comment
    ---@param self component_health
    function(self)
        local old_SetVal = self.SetVal
        function self:SetVal(val, cause, afflicter, ...)
            local res = old_SetVal ~= nil and { old_SetVal(self, val, cause, afflicter, ...) } or {}
            local victim = self.inst
            if self:IsDead() then
                if victim and victim._stella_participate_kill_tbl then
                    for attacker, _ in pairs(victim._stella_participate_kill_tbl) do
                        if attacker and attacker:IsValid() then
                            if afflicter and afflicter ~= attacker then
                                attacker:PushEvent('killed_stella_participate',
                                    { victim = self.inst, attacker = attacker })
                            end
                        end
                    end
                    -- 死亡后清空贡献表，及时释放引用
                    victim._stella_participate_kill_tbl = nil
                end
            end
            return unpack(res)
        end
    end)
