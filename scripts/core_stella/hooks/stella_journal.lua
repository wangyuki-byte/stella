-- 手记是独立系统，不注册或修改旧技能树。
local JOURNAL_DATA = require("core_stella/data/journal")
local BookRPC = require("core_stella/book_rpc")
local function Register(name, fn)
    AddModRPCHandler("stella_journal", name, BookRPC.Register("stella_journal", name, fn))
end
AddReplicableComponent("stella_journal")

AddClientModRPCHandler("stella_journal", "snapshot_chunk", function(version, index, count, payload)
    local replica = ThePlayer and ThePlayer.replica.stella_journal
    if replica then replica:ReceiveChunk(version, index, count, payload) end
end)
Register("snapshot_ready", function(player, received)
    local replica = player and player:IsValid() and player.replica.stella_journal
    if replica then replica:SetReady(received) end
end)
Register("snapshot_ack", function(player, version)
    local replica = player and player:IsValid() and player.replica.stella_journal
    if replica then replica:AckSnapshot(version) end
end)

AddPrefabPostInit("stella", function(inst)
    if TheWorld.ismastersim then inst:AddComponent("stella_journal") end
end)

AddComponentPostInit("stella_corelia", function(self)
    local olddelta = self.DoDelta
    self.DoDelta = function(component, delta, ...)
        local before = component:GetVal()
        local result = olddelta(component, delta, ...)
        if delta < 0 then
            local spent = math.max(0, before - component:GetVal())
            if spent > 0 then component.inst:PushEvent("stella_journal_corelia_spent", { amount = spent }) end
        end
        return result
    end
    local oldsave = self.OnSave
    self.OnSave = function(component, ...)
        local data = oldsave(component, ...)
        if data and data.max then data.max = data.max - (component._journal_max_bonus or 0) end
        return data
    end
end)

Register("action", function(player, action, id)
    if not player or not player:IsValid() or not player:HasTag("stella") then return end
    if type(action) ~= "string" or type(id) ~= "string" or #id > 40 then return end
    local journal = player.components.stella_journal
    if not journal or not journal:IsAlive() then return end
    if (action == "unlock_all" or action == "reset_tasks" or action == "refresh_daily")
        and not JOURNAL_DATA.CanDebug(player) then return end
    local handlers = { claim = journal.Claim, skip = journal.SkipQuest, unlock_all = journal.UnlockAll,
        reset_tasks=journal.ResetTasks, refresh_daily=journal.RefreshDailies,
        lock = journal.LockAffix, reroll = journal.Reroll, keep_affixes = journal.KeepAffixes, replace_affixes = journal.ReplaceAffixes }
    local handler = handlers[action]
    if not handler then return end
    local now = GetStaticTime()
    if journal._lastrequest and now - journal._lastrequest < .15 then return end
    journal._lastrequest = now
    handler(journal, id)
end)

-- 统一覆盖经 combat 结算的普通攻击与法术伤害，独立位面伤害沿用原值。
-- 新版 combat 把 GetAttacked 拆出了 GetAttacked_Internal: 普攻/范围/反伤/重定向都直接调 Internal,
-- 所以这里包 Internal 才能全路径生效; 旧版没有 Internal 时回退包 GetAttacked。
AddComponentPostInit("combat",function(component)
    local old=component.GetAttacked_Internal
    local wrap_internal=old~=nil
    if not wrap_internal then
        old=component.GetAttacked
    end

    local function OnGetAttacked(self,attacker,damage,weapon,stimuli,spdamage,from_doattack,...)
        local journal=attacker and attacker.components and attacker.components.stella_journal
        local apply=journal and not journal._affix_attack_inflight
        if apply then
            damage=journal:ModifyDamage(damage)
            journal._affix_attack_inflight=true
        end
        -- 转移给坐骑/护卫的同一次攻击只计算一次增伤和幸运一击。
        local result=old(self,attacker,damage,weapon,stimuli,spdamage,from_doattack,...)
        if apply then journal._affix_attack_inflight=nil end
        return result
    end

    if wrap_internal then
        component.GetAttacked_Internal=OnGetAttacked
    else
        component.GetAttacked=function(self,attacker,damage,weapon,stimuli,spdamage,...)
            return OnGetAttacked(self,attacker,damage,weapon,stimuli,spdamage,nil,...)
        end
    end
end)

AddComponentPostInit("health",function(component)
    local old=component.OnSave
    component.OnSave=function(self,...)
        local data=old(self,...)
        if data and data.maxhealth then data.maxhealth=data.maxhealth-(self._journal_max_bonus or 0) end
        return data
    end
end)

-- 通知独立确认，不与玩家领奖操作争抢限流窗口。
Register("notice_ack", function(player, sequence)
    local journal = player and player.components and player.components.stella_journal
    if journal then journal.questmanager:AckNotices(sequence) end
end)
