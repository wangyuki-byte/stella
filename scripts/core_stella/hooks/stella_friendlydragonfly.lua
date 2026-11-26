AddPrefabPostInit("dragonfly", function(inst)
    if not TheWorld.ismastersim then return end

    -- 持久化友好标记
    local _OnSave = inst.OnSave
    inst.OnSave = function(inst, data)
        if _OnSave then _OnSave(inst, data) end
        if inst:HasTag("stella_friendly_dragonfly") then
            data.stella_friendly_dragonfly = true
        end
    end

    local _OnLoad = inst.OnLoad
    inst.OnLoad = function(inst, data)
        if _OnLoad then _OnLoad(inst, data) end
        if data and data.stella_friendly_dragonfly then
            inst:AddTag("stella_friendly_dragonfly")
        end
    end

    -- 友好龙蝇逻辑
    local function MakeFriendly()
        if not inst:HasTag("stella_friendly_dragonfly") then return end

        -- 保证有follower组件和leader
        if not inst.components.follower then
            inst:AddComponent("follower")
        end
        -- leader丢失时自动寻找最近的stella
        if not inst.components.follower.leader or not inst.components.follower.leader:IsValid() then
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

        -- 设置友好brain
        inst:SetBrain(require("brains/friendlydragonflybrain"))

        -- 不攻击玩家，只攻击玩家的敌人
        inst.components.combat:SetRetargetFunction(1, function(self)
            local owner = inst.stella_owner or (inst.components.follower and inst.components.follower.leader)
            if owner and owner:IsValid() then
                if owner.components.combat and owner.components.combat.target and
                    owner.components.combat.target:IsValid()
                    and not owner.components.combat.target:HasTag("player")
                    and owner.components.combat.target.prefab ~= "stella" then
                    return owner.components.combat.target
                end
            end
            return nil
        end)
        inst.components.combat:SetKeepTargetFunction(function(self, target)
            return target ~= nil and target:IsValid() and not target:HasTag("player") and target.prefab ~= "stella" and
                not target:HasTag("stella_friendly_dragonfly")
        end)

        -- 禁用召唤熔岩虫
        if inst.components.childspawner then
            inst.components.childspawner:SetMaxChildren(0)
        end

        -- 保证暴怒形态持续
        if not inst._stella_rage_periodic then
            inst._stella_rage_periodic = inst:DoPeriodicTask(0.5, function()
                if inst.components.health then
                    local hp_percent = inst.components.health:GetPercent()
                    if hp_percent <= 0.5 then
                        -- 血量低于50%，强制暴怒
                        if not inst.enraged then
                            inst.enraged = true
                        end
                        if inst.sg and not inst.sg:HasStateTag("transforming") and not inst:HasTag("fire") then
                            inst:PushEvent("transformfire")
                        end
                    else
                        -- 血量高于50%，允许恢复正常
                        if inst.enraged then
                            inst.enraged = false
                        end
                        if inst.sg and not inst.sg:HasStateTag("transforming") and inst:HasTag("fire") then
                            inst:PushEvent("transformnormal")
                        end
                    end
                end
            end)
        end

        -- 保险：禁止任何情况下以stella为目标
        if not inst._oldSetTarget then
            inst._oldSetTarget = inst.components.combat.SetTarget
            inst.components.combat.SetTarget = function(self, target)
                if target and target.prefab == "stella" then
                    return
                end
                return inst._oldSetTarget(self, target)
            end
        end

        -- 每次加载都修正出生点
        if inst.components.knownlocations then
            local x, y, z = inst.Transform:GetWorldPosition()
            inst.components.knownlocations:RememberLocation("spawnpoint", Vector3(x, y, z))
        end

    end

    -- 初始化和每次唤醒、暴怒、恢复普通都修正
    inst:DoTaskInTime(0, function()
        if inst:HasTag("stella_friendly_dragonfly") then
            MakeFriendly()
        end
    end)
    inst:ListenForEvent("onload", function()
        if inst:HasTag("stella_friendly_dragonfly") then
            MakeFriendly()
        end
    end)
    inst:ListenForEvent("onwakeup", function()
        if inst:HasTag("stella_friendly_dragonfly") then
            MakeFriendly()
        end
    end)
    inst:ListenForEvent("transformnormal", function()
        if inst:HasTag("stella_friendly_dragonfly") then
            MakeFriendly()
        end
    end)
    inst:ListenForEvent("transformfire", function()
        if inst:HasTag("stella_friendly_dragonfly") then
            MakeFriendly()
        end
    end)
    inst:ListenForEvent("attacked", function()
        if inst:HasTag("stella_friendly_dragonfly") then
            MakeFriendly()
        end
    end)
    -- 定时检测leader防止丢失
    inst:DoPeriodicTask(5, function()
        if inst:HasTag("stella_friendly_dragonfly") then
            MakeFriendly()
        end
    end)
end)


