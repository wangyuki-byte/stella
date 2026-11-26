AddPrefabPostInit("pigman", function(inst)
    if not TheWorld.ismastersim then return end

    local _OnSave = inst.OnSave
    inst.OnSave = function(inst, data)
        if _OnSave then _OnSave(inst, data) end
        if inst:HasTag("stella_friendly_pig") then
            data.stella_friendly_pig = true
        end
    end

    local _OnLoad = inst.OnLoad
    inst.OnLoad = function(inst, data)
        if _OnLoad then _OnLoad(inst, data) end
        if data and data.stella_friendly_pig then
            inst:AddTag("stella_friendly_pig")
        end
    end

    local function MakeFriendly()
        if not inst:HasTag("stella_friendly_pig") then
            return
        end

        if not inst:HasTag("notarget_stella") then
            inst:AddTag("notarget_stella")
        end

        -- 自动寻找最近的stella作为leader
        if not inst.components.follower then
            inst:AddComponent("follower")
        end
        local leader = inst.components.follower.leader
        if not leader or not leader:IsValid() or leader.prefab ~= "stella" then
            local x, y, z = inst.Transform:GetWorldPosition()
            local players = FindPlayersInRange(x, y, z, 30, true)
            for _, player in ipairs(players) do
                if player.prefab == "stella" then
                    inst.components.follower:SetLeader(player)
                    inst.stella_owner = player
                    break
                end
            end
        end

        -- loyalty时间不断刷新
        inst.components.follower:AddLoyaltyTime(10)
        inst.components.follower.maxfollowtime = 99999

        -- 禁止攻击stella
        if inst.components.combat and not inst._oldSetTarget then
            inst._oldSetTarget = inst.components.combat.SetTarget
            inst.components.combat.SetTarget = function(self, target)
                if target and target.prefab == "stella" then
                    return
                end
                return inst._oldSetTarget(self, target)
            end
        end

        -- -- 防止被stella锁定为攻击目标
        -- if inst.components.combat and not inst._oldCanBeAttacked then
        --     inst._oldCanBeAttacked = inst.components.combat.CanBeAttacked
        --     inst.components.combat.CanBeAttacked = function(self, attacker, ...)
        --         if attacker and attacker.prefab == "stella" then
        --             return false
        --         end
        --         if inst._oldCanBeAttacked then
        --             return inst._oldCanBeAttacked(self, attacker, ...)
        --         end
        --         return true
        --     end
        -- end

        -- 禁止一切panic
        if not inst._stella_no_panic then
            inst._stella_no_panic = true
            local oldPushEvent = inst.PushEvent
            inst.PushEvent = function(self, event, ...)
                if event == "gopanic" or event == "enterpanic" or event == "panic" then
                    return
                end
                return oldPushEvent(self, event, ...)
            end
            if inst.sg and inst.sg:HasStateTag("panic") then
                inst.sg:GoToState("idle")
            end
        end
        if inst.brain and inst.brain.bt and inst:HasTag("stella_friendly_pig") then
            local children = inst.brain.bt.root and inst.brain.bt.root.children
            if children then
                local i = 1
                while i <= #children do
                    local node = children[i]
                    if node and node.name and (node.name:find("GoHome") or node.name:find("Panic") or node.name:find("RunAway") or node.name:find("WanderFromHome")) then
                        table.remove(children, i)
                    else
                        i = i + 1
                    end
                end
            end
        end

        -- 彻底移除homeseeker组件，防止回家
        if inst.components.homeseeker then
            inst:RemoveComponent("homeseeker")
        end

        -- 永远不睡觉
        if inst.components.sleeper then
            inst.components.sleeper:SetResistance(1)
            inst.components.sleeper.testperiod = 99999
        end

        -- 防止变身
        if inst.components.werebeast then
            inst.components.werebeast:SetTriggerLimit(0)
        end

    end

    inst:DoTaskInTime(0, MakeFriendly)
    inst:ListenForEvent("onwakeup", MakeFriendly)
    inst:ListenForEvent("onload", MakeFriendly)
    inst:DoPeriodicTask(10, MakeFriendly)
end)


