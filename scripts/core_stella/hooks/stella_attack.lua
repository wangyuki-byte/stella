local function STELLA_Master(sg)
    local old_handler = sg.actionhandlers[ACTIONS.ATTACK].deststate
    sg.actionhandlers[ACTIONS.ATTACK].deststate = function(inst, action)
        inst.sg.mem.localchainattack = not action.forced or nil
        local weapon = inst.components.combat ~= nil and inst.components.combat:GetWeapon() or nil
        if weapon and weapon:HasTag("stella_gezhixing_bow")
        then
            return "STELLA"
        else
            return old_handler(inst, action)
        end
    end
end

local function STELLA_Client(sg)
    local old_handler = sg.actionhandlers[ACTIONS.ATTACK].deststate
    sg.actionhandlers[ACTIONS.ATTACK].deststate = function(inst, action)
        local weapon = inst.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if weapon and weapon:HasTag("stella_gezhixing_bow") then
            return "STELLA"
        else
            return old_handler(inst, action)
        end
    end
end

AddStategraphPostInit("wilson", STELLA_Master)
AddStategraphPostInit("wilson_client", STELLA_Client)



--拉弓的动作
local STELLA_M = GLOBAL.State {
    name = "STELLA",
    tags = { "attack", "busy", "quickaction" },

    onenter = function(inst)
        local buffaction = inst:GetBufferedAction()
        local target = buffaction ~= nil and buffaction.target or nil
        local equip = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        inst.components.combat:SetTarget(target)
        inst.components.combat:StartAttack()
        inst.components.locomotor:Stop()

        -- 播放shoot动画
        inst.AnimState:PlayAnimation("shoot")

        -- 朝向目标
        if target ~= nil and target:IsValid() then
            inst:FacePoint(target:GetPosition())
            inst.sg.statemem.attacktarget = target
        end

        if equip and equip.Launch then
            equip:Launch(inst, nil, nil, nil)
        end

        if equip and equip.Launch then
            equip:Launch(inst, nil, nil, nil)
        end

        inst.sg:SetTimeout(inst.AnimState:GetCurrentAnimationLength())
    end,

    timeline = {
        TimeEvent(8 * FRAMES, function(inst)
            inst:PerformBufferedAction()
        end),
    },

    ontimeout = function(inst)
        inst.sg:GoToState("idle")
    end,

    events = {
        EventHandler("animover", function(inst)
            if inst.AnimState:AnimDone() then
                inst.sg:GoToState("idle")
            end
        end),
    },

    onexit = function(inst)
        inst.components.combat:SetTarget(nil)
        if inst.sg:HasStateTag("abouttoattack") then
            inst.components.combat:CancelAttack()
        end
        if inst.bufferedaction == inst.sg.statemem.action then
            inst:ClearBufferedAction()
        end
        inst.sg.statemem.action = nil
    end,
}

local STELLA_C = GLOBAL.State {
    name = "STELLA",
    tags = { "attack", "quickaction", "busy" },

    onenter = function(inst)
        if inst.replica.combat ~= nil then
            inst.replica.combat:StartAttack()
        end
        inst.components.locomotor:Stop()
        inst.AnimState:PlayAnimation("shoot")

        -- 客户端预演
        inst:PerformPreviewBufferedAction()
        local buffaction = inst:GetBufferedAction()
        if buffaction ~= nil and buffaction.target ~= nil and buffaction.target:IsValid() then
            inst:FacePoint(buffaction.target:GetPosition())
            inst.sg.statemem.attacktarget = buffaction.target
        end

        inst.sg:SetTimeout(inst.AnimState:GetCurrentAnimationLength())
    end,

    timeline = {
        TimeEvent(8 * FRAMES, function(inst)
            inst:ClearBufferedAction()
        end),
    },

    ontimeout = function(inst)
        inst.sg:GoToState("idle")
    end,

    events = {
        EventHandler("animover", function(inst)
            if inst.AnimState:AnimDone() then
                inst.sg:GoToState("idle")
            end
        end),
    },

    onexit = function(inst)
        if inst.sg:HasStateTag("abouttoattack") and inst.replica.combat ~= nil then
            inst.replica.combat:CancelAttack()
        end
        if inst.bufferedaction == inst.sg.statemem.action then
            inst:ClearBufferedAction()
        end
        inst.sg.statemem.action = nil
    end,
}

AddStategraphState("wilson", STELLA_M)
AddStategraphState("wilson_client", STELLA_C)


local STELLA_M1 = GLOBAL.State {
    name = "STELLAA",
    tags = { "attack", "busy", "quickaction" },

    onenter = function(inst)
        local buffaction = inst:GetBufferedAction()
        local target = buffaction ~= nil and buffaction.target or nil
        local equip = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        inst.components.combat:SetTarget(target)
        inst.components.combat:StartAttack()
        inst.components.locomotor:Stop()

        -- 播放shoot动画
        inst.AnimState:PlayAnimation("shoot")

        -- 朝向目标
        if target ~= nil and target:IsValid() then
            inst:FacePoint(target:GetPosition())
            inst.sg.statemem.attacktarget = target
        end
        inst.sg:SetTimeout(inst.AnimState:GetCurrentAnimationLength())
    end,

    timeline = {
        TimeEvent(8 * FRAMES, function(inst)
            inst:PerformBufferedAction()
        end),
    },

    ontimeout = function(inst)
        inst.sg:GoToState("idle")
    end,

    events = {
        EventHandler("animover", function(inst)
            if inst.AnimState:AnimDone() then
                inst.sg:GoToState("idle")
            end
        end),
    },

    onexit = function(inst)
        inst.components.combat:SetTarget(nil)
        if inst.sg:HasStateTag("abouttoattack") then
            inst.components.combat:CancelAttack()
        end
        if inst.bufferedaction == inst.sg.statemem.action then
            inst:ClearBufferedAction()
        end
        inst.sg.statemem.action = nil
    end,
}

local STELLA_C1 = GLOBAL.State {
    name = "STELLAA",
    tags = { "attack", "quickaction", "busy" },

    onenter = function(inst)
        if inst.replica.combat ~= nil then
            inst.replica.combat:StartAttack()
        end
        inst.components.locomotor:Stop()
        inst.AnimState:PlayAnimation("shoot")

        -- 客户端预演
        inst:PerformPreviewBufferedAction()
        local buffaction = inst:GetBufferedAction()
        if buffaction ~= nil and buffaction.target ~= nil and buffaction.target:IsValid() then
            inst:FacePoint(buffaction.target:GetPosition())
            inst.sg.statemem.attacktarget = buffaction.target
        end

        inst.sg:SetTimeout(inst.AnimState:GetCurrentAnimationLength())
    end,

    timeline = {
        TimeEvent(8 * FRAMES, function(inst)
            inst:ClearBufferedAction()
        end),
    },

    ontimeout = function(inst)
        inst.sg:GoToState("idle")
    end,

    events = {
        EventHandler("animover", function(inst)
            if inst.AnimState:AnimDone() then
                inst.sg:GoToState("idle")
            end
        end),
    },

    onexit = function(inst)
        if inst.sg:HasStateTag("abouttoattack") and inst.replica.combat ~= nil then
            inst.replica.combat:CancelAttack()
        end
        if inst.bufferedaction == inst.sg.statemem.action then
            inst:ClearBufferedAction()
        end
        inst.sg.statemem.action = nil
    end,
}

AddStategraphState("wilson", STELLA_M1)
AddStategraphState("wilson_client", STELLA_C1)




--三连击
AddStategraphState("wilson", State {
    name = "stella_triple_atk",
    tags = { "attack", "notalking", "abouttoattack", "autopredict", "stella_triple_atk" },

    onenter = function(inst)
        inst.AnimState:SetDeltaTimeMultiplier(2)

        if inst.components.combat:InCooldown() then
            inst.sg:RemoveStateTag("abouttoattack")
            inst:ClearBufferedAction()
            inst.sg:GoToState("idle", true)
            return
        end

        inst:AddTag("stella_nocahrge")

        if inst.sg.laststate == inst.sg.currentstate then
            inst.sg.statemem.chained = true
        end
        local buffaction = inst:GetBufferedAction()
        local target = buffaction ~= nil and buffaction.target or nil
        inst.components.combat:SetTarget(target)
        inst.components.combat:StartAttack()
        inst.components.locomotor:Stop()
        local cooldown = inst.components.combat.min_attack_period + .5 * FRAMES

        inst.AnimState:PlayAnimation("multithrust")

        cooldown = math.max(cooldown, 15 * FRAMES)

        inst.sg:SetTimeout(cooldown)

        if target ~= nil then
            inst.components.combat:BattleCry()
            if target:IsValid() then
                inst:FacePoint(target:GetPosition())
                inst.sg.statemem.attacktarget = target
                inst.sg.statemem.retarget = target
            end
        end
    end,

    timeline =
    {
        TimeEvent(3 * FRAMES, function(inst)
            inst.components.combat:DoAttack()
        end),
        TimeEvent(6 * FRAMES, function(inst)
            inst.components.combat:DoAttack()
        end),
        TimeEvent(9 * FRAMES, function(inst)
            inst:PerformBufferedAction()
        end),
        TimeEvent(13 * FRAMES, function(inst)
            inst.sg:RemoveStateTag("abouttoattack")
        end),
    },

    ontimeout = function(inst)
        inst.sg:RemoveStateTag("attack")
        inst.sg:AddStateTag("idle")
    end,

    events =
    {
        EventHandler("equip", function(inst) inst.sg:GoToState("idle") end),
        EventHandler("unequip", function(inst) inst.sg:GoToState("idle") end),
        EventHandler("animqueueover", function(inst)
            if inst.AnimState:AnimDone() then
                inst.sg:GoToState("idle")
            end
        end),
    },

    onexit = function(inst)
        inst.components.combat:SetTarget(nil)
        if inst.sg:HasStateTag("abouttoattack") then
            inst.components.combat:CancelAttack()
        end
        inst.AnimState:SetDeltaTimeMultiplier(1)

        local equip = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if equip then
            equip:RemoveTag("stella_triple_atk")
        end
        inst:RemoveTag("stella_nocahrge")
    end,
})

AddStategraphState("wilson_client", State {
    name = "stella_triple_atk",
    tags = { "attack", "notalking", "abouttoattack" },

    onenter = function(inst)
        inst.AnimState:SetDeltaTimeMultiplier(2)

        local buffaction = inst:GetBufferedAction()
        local cooldown = 0

        if inst.replica.combat ~= nil then
            local equip = inst.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
            if inst.replica.combat:InCooldown() then
                inst.sg:RemoveStateTag("abouttoattack")
                inst:ClearBufferedAction()
                inst.sg:GoToState("idle", true)
                return
            end
            inst.replica.combat:StartAttack()
            cooldown = inst.replica.combat:MinAttackPeriod() + .5 * FRAMES
        end
        if inst.sg.laststate == inst.sg.currentstate then
            inst.sg.statemem.chained = true
        end
        inst.components.locomotor:Stop()

        inst.AnimState:PlayAnimation("multithrust")

        if cooldown > 0 then
            cooldown = math.max(cooldown, 15 * FRAMES)
        end

        if buffaction ~= nil then
            inst:PerformPreviewBufferedAction()

            if buffaction.target ~= nil and buffaction.target:IsValid() then
                inst:FacePoint(buffaction.target:GetPosition())
                inst.sg.statemem.attacktarget = buffaction.target
                inst.sg.statemem.retarget = buffaction.target
            end
        end

        if cooldown > 0 then
            inst.sg:SetTimeout(cooldown)
        end
    end,

    timeline =
    {
        TimeEvent(9 * FRAMES, function(inst)
            inst:ClearBufferedAction()
        end),
        TimeEvent(13 * FRAMES, function(inst)
            inst.sg:RemoveStateTag("abouttoattack")
        end),
    },

    ontimeout = function(inst)
        inst.sg:RemoveStateTag("attack")
        inst.sg:AddStateTag("idle")
    end,

    events =
    {
        EventHandler("animqueueover", function(inst)
            if inst.AnimState:AnimDone() then
                inst.sg:GoToState("idle")
            end
        end),
    },

    onexit = function(inst)
        if inst.sg:HasStateTag("abouttoattack") and inst.replica.combat ~= nil then
            inst.replica.combat:CancelAttack()
        end
        inst.AnimState:SetDeltaTimeMultiplier(1)
    end,
})

----------------------------------------------------------------
--[[状态机修改]]
----------------------------------------------------------------
local function Gallop_Action(sg)
    local old_attack = sg.states["attack"]
    if old_attack ~= nil then
        local old_onenter = old_attack.onenter
        old_attack.onenter = function(inst)
            local equip, isriding = nil, nil
            if TheWorld.ismastersim then
                equip = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
                isriding = inst.components.rider:IsRiding()
            else
                equip = inst.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
                isriding = inst.replica.rider ~= nil and inst.replica.rider:IsRiding()
            end
            if equip ~= nil and equip:HasTag("stella_triple_atk") and not inst:HasTag("stella_nocahrge") then
                if not isriding then
                    inst.sg:GoToState("stella_triple_atk")
                    return
                end
            end
            if old_onenter then
                return old_onenter(inst)
            end
        end
    end

    for k, v in pairs({ "doswipeaction", "attack_pillow", "helmsplitter_pre" }) do
        local old_action = sg.states[v]
        if old_action ~= nil then
            local old_onenter = old_action.onenter
            old_action.onenter = function(inst)
                if old_onenter then
                    old_onenter(inst)
                end
                local weapon = inst.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
                if weapon and (weapon:HasTag("stella_slash") and weapon.stella_slash_cd and weapon.stella_slash_cd > 0) then
                    if inst.components.playercontroller then
                        inst.components.playercontroller:ClearActionHold()
                    end
                end
            end
        end
    end
end

AddStategraphPostInit("wilson", Gallop_Action)
AddStategraphPostInit("wilson_client", Gallop_Action)



----------------------------------------------------------------
--[[振刀]]
----------------------------------------------------------------
-- 振刀 参考棱镜盾反
-- 增加人物状态机
AddStategraphState("wilson",
    State { name = "stella_block",
        tags = { "atk_shield", "busy", "notalking", "autopredict" },
        onenter = function(inst)
            local equip = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
            if equip == nil or equip.components.stella_weaponblock == nil or
                not equip.components.stella_weaponblock:CanAttack(inst)
            then
                inst:ClearBufferedAction()
                inst.sg:GoToState("idle", true)
                return
            end
            inst.sg.statemem.shield = equip

            inst.components.locomotor:Stop()
            if inst.components.rider:IsRiding() then
                inst.AnimState:PlayAnimation("player_atk_pre")
                inst.AnimState:PushAnimation("player_atk", false)
            else
                inst.AnimState:PlayAnimation("toolpunch")
            end
            inst.SoundEmitter:PlaySound("dontstarve/wilson/attack_whoosh", nil, inst.sg.statemem.attackvol, true)
            inst.sg:SetTimeout(13 * FRAMES)

            local buffaction = inst:GetBufferedAction()
            if buffaction ~= nil then
                if buffaction.target ~= nil then
                    inst:ForceFacePoint(buffaction.target.Transform:GetWorldPosition())
                elseif buffaction.pos ~= nil then
                    inst:ForceFacePoint(buffaction:GetActionPoint():Get())
                end
            end

            equip.components.stella_weaponblock:StartAttack(inst)
            inst.components.combat:ResetCooldown() --(服务器)重置攻击冷却
        end,
        timeline = {
            TimeEvent(8 * FRAMES, function(inst)
                inst:PerformBufferedAction()
            end)
        },
        ontimeout = function(inst)
            inst.sg:RemoveStateTag("busy")
            inst.sg:AddStateTag("idle")
        end,
        events = {
            EventHandler("equip", function(inst) inst.sg:GoToState("idle") end),
            EventHandler("unequip", function(inst) inst.sg:GoToState("idle") end),
            EventHandler("animqueueover", function(inst)
                if inst.AnimState:AnimDone() then
                    inst.sg:GoToState("idle")
                end
            end)
        },
        onexit = function(inst)
            if inst.sg.statemem.shield then
                inst.sg.statemem.shield.components.stella_weaponblock:FinishAttack(inst, true)
            end
        end
    })
AddStategraphState("wilson_client",
    State { name = "stella_block",
        tags = { "atk_shield", "notalking", "abouttoattack" },
        onenter = function(inst)
            local equip = inst.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
            if equip == nil or not equip:HasTag("can_weaponblock") then
                inst.sg:RemoveStateTag("abouttoattack")
                inst:ClearBufferedAction()
                inst.sg:GoToState("idle", true)
                return
            end

            inst.components.locomotor:Stop()
            local rider = inst.replica.rider
            if rider ~= nil and rider:IsRiding() then
                inst.AnimState:PlayAnimation("player_atk_pre")
                inst.AnimState:PushAnimation("player_atk", false)
            else
                inst.AnimState:PlayAnimation("toolpunch")
            end
            inst.SoundEmitter:PlaySound("dontstarve/wilson/attack_weapon", nil, nil, true)
            inst.sg:SetTimeout(13 * FRAMES)

            local buffaction = inst:GetBufferedAction()
            if buffaction ~= nil then
                inst:PerformPreviewBufferedAction()

                if buffaction.target ~= nil then
                    inst:ForceFacePoint(buffaction.target.Transform:GetWorldPosition())
                elseif buffaction.pos ~= nil then
                    inst:ForceFacePoint(buffaction:GetActionPoint():Get())
                end
            end
            inst.replica.combat:CancelAttack() --(客户端)重置攻击冷却
        end,
        timeline = {
            TimeEvent(8 * FRAMES, function(inst)
                inst:ClearBufferedAction()
                inst.sg:RemoveStateTag("abouttoattack")
            end)
        },
        ontimeout = function(inst)
            -- inst.sg:RemoveStateTag("atk_shield")
            inst.sg:AddStateTag("idle")
        end,
        events = {
            EventHandler("animqueueover", function(inst)
                if inst.AnimState:AnimDone() then
                    inst.sg:GoToState("idle")
                end
            end)
        },
        -- onexit = nil
    })


local function STELLA_GUN_Master(sg)
    local old_handler = sg.actionhandlers[ACTIONS.ATTACK].deststate
    sg.actionhandlers[ACTIONS.ATTACK].deststate = function(inst, action)
        inst.sg.mem.localchainattack = not action.forced or nil
        local weapon = inst.components.combat ~= nil and inst.components.combat:GetWeapon() or nil
        if weapon and weapon:HasTag("stella_gun")
        then
            return "STELLA_GUN"
        else
            return old_handler(inst, action)
        end
    end
end

local function STELLA_GUN_Client(sg)
    local old_handler = sg.actionhandlers[ACTIONS.ATTACK].deststate
    sg.actionhandlers[ACTIONS.ATTACK].deststate = function(inst, action)
        local weapon = inst.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if weapon and weapon:HasTag("stella_gun") then
            return "STELLA_GUN"
        else
            return old_handler(inst, action)
        end
    end
end

AddStategraphPostInit("wilson", STELLA_GUN_Master)
AddStategraphPostInit("wilson_client", STELLA_GUN_Client)

local STELLA_GUN_M = GLOBAL.State(
    {
        name = "STELLA_GUN",
        tags = { "attack" },

        onenter = function(inst)
            local buffaction = inst:GetBufferedAction()
            local target = buffaction ~= nil and buffaction.target or nil
            local equip = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
            inst.components.combat:SetTarget(target)
            inst.components.combat:StartAttack()
            inst.components.locomotor:Stop()
            if equip ~= nil and equip.components.weapon ~= nil then
                if inst.components.rider ~= nil and inst.components.rider:IsRiding() then
                    inst.AnimState:PlayAnimation("player_atk_pre")
                    inst.AnimState:PushAnimation("player_atk", false)
                else
                    inst.AnimState:PlayAnimation("hand_shoot")
                end
            end

            if target ~= nil then
                inst.components.combat:BattleCry()
                if target:IsValid() then
                    inst:FacePoint(target:GetPosition())
                    inst.sg.statemem.attacktarget = target
                    -- local pos = Vector3(target.Transform:GetWorldPosition())
                    -- local pt = Vector3(inst.Transform:GetWorldPosition())
                    -- local diffuse = 0
                    -- local fx = SpawnPrefab("roaminggun_projectile")
                    -- fx.Transform:SetPosition(pt.x, pt.y + 1 ,pt.z)
                    -- fx:SetOwner(inst, pos, diffuse)
                end
            end

            inst.sg:SetTimeout(3 * FRAMES)
        end,

        timeline =
        {
            TimeEvent(3 * FRAMES, function(inst)
                inst:PerformBufferedAction()
                inst.sg:RemoveStateTag("abouttoattack")
            end),
        },

        ontimeout = function(inst)
            inst.sg:RemoveStateTag("attack")
            inst.sg:AddStateTag("idle")
            if inst.bufferedaction == inst.sg.statemem.action then
                inst:ClearBufferedAction()
            end
            inst.sg.statemem.action = nil
        end,

        events =
        {
            EventHandler("animover", function(inst)
                if inst.AnimState:AnimDone() then
                    inst.sg:GoToState("idle", true)
                end
            end),
        },

        onexit = function(inst)
            inst.components.combat:SetTarget(nil)
            if inst.sg:HasStateTag("abouttoattack") then
                inst.components.combat:CancelAttack()
            end
            if inst.bufferedaction == inst.sg.statemem.action then
                inst:ClearBufferedAction()
            end
            inst.sg.statemem.action = nil
        end,
    }
)

local STELLA_GUN_C = GLOBAL.State(

    {
        name = "STELLA_GUN",
        tags = { "attack" },

        onenter = function(inst)
            if inst.replica.combat ~= nil then
                inst.replica.combat:StartAttack()
            end
            inst.components.locomotor:Stop()
            local equip = inst.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
            local rider = inst.replica.rider
            if equip ~= nil then
                if inst.replica.rider ~= nil and inst.replica.rider:IsRiding() then
                    inst.AnimState:PlayAnimation("player_atk_pre")
                    inst.AnimState:PushAnimation("player_atk", false)
                else
                    inst.AnimState:PlayAnimation("hand_shoot")
                end
                if inst.components.playercontroller then
                    inst.components.playercontroller:Enable(false)
                end
            end

            inst:PerformPreviewBufferedAction()
            local buffaction = inst:GetBufferedAction()
            if buffaction ~= nil then
                inst:PerformPreviewBufferedAction()
                if buffaction.target ~= nil and buffaction.target:IsValid() then
                    inst:FacePoint(buffaction.target:GetPosition())
                    inst.sg.statemem.attacktarget = buffaction.target
                end
            end

            inst.sg:SetTimeout(3 * FRAMES)
        end,

        timeline =
        {
            TimeEvent(3 * FRAMES, function(inst)
                inst:ClearBufferedAction()
                inst.sg:RemoveStateTag("abouttoattack")
            end),

        },

        ontimeout = function(inst)
            inst:ClearBufferedAction()
            inst.sg:RemoveStateTag("attack")
            inst.sg:AddStateTag("idle")
            if inst.bufferedaction == inst.sg.statemem.action then
                inst:ClearBufferedAction()
            end
            inst.sg.statemem.action = nil
        end,

        events =
        {
            EventHandler("animover", function(inst)
                if inst.AnimState:AnimDone() then
                    inst.sg:GoToState("idle", true)
                end
            end),
        },

        onexit = function(inst)
            if inst.sg:HasStateTag("abouttoattack") and inst.replica.combat ~= nil then
                inst.replica.combat:CancelAttack()
            end
            if inst.bufferedaction == inst.sg.statemem.action then
                inst:ClearBufferedAction()
            end
            inst.sg.statemem.action = nil
        end,
    }
)

AddStategraphState("wilson", STELLA_GUN_M)
AddStategraphState("wilson_client", STELLA_GUN_C)
