---@diagnostic disable: undefined-global, lowercase-global, inject-field
-- 虎鲨（成年体）状态机
--
-- 参考 workshop 1505270912 的 SGtigershark_ground，把虎鲨的这一整套能力搬过来：
--   * 跳跃扑击 jump / jump_air / fall_warn / fall / land —— 跃到目标头顶砸下来，落地震荡
--   * 嘲讽 taunt —— 闲着的时候卖个萌
--   * 进食 eat —— 自己吃东西，顺便回点血
-- 区别是：所有伤害都只对怪物生效，落地震荡不破坏建筑、不推船、不掀翻物品。

local actionhandlers = {
    ActionHandler(ACTIONS.CHOP, "use_tool"),
    ActionHandler(ACTIONS.MINE, "use_tool"),
    ActionHandler(ACTIONS.EAT, "eat"),
}

local events = {
    CommonHandlers.OnLocomote(true, true),
    CommonHandlers.OnAttack(),
    CommonHandlers.OnAttacked(),
    CommonHandlers.OnDeath(),
}

--------------------------------------------------------------------------
-- 跳跃扑击参数
--------------------------------------------------------------------------
local LEAP_CD_MIN = 8       -- 两段跳之间的最短间隔
local LEAP_CD_MAX = 12      -- 最长间隔
local JUMP_SPEED = 75       -- 起跳/下坠速度
local JUMP_HEIGHT = 35      -- 起跳高度
local LEAP_MIN_RANGE = 6    -- 比这个近就直接咬，不跳
local LEAP_MAX_RANGE = 20   -- 比这个远就继续追
local EAT_HEAL = 400        -- 吃完回血

--- 起跳前检查：冷却好了、有目标、距离合适
local function ShouldLeap(inst)
    if not inst.leap_ready or inst.sg:HasStateTag("specialattack") then
        return false
    end
    local combat = inst.components.combat
    local target = combat ~= nil and combat.target or nil
    if target == nil or not target:IsValid() then
        return false
    end
    local d = inst:GetDistanceSqToInst(target)
    return d >= LEAP_MIN_RANGE * LEAP_MIN_RANGE and d <= LEAP_MAX_RANGE * LEAP_MAX_RANGE
end

--- 追击途中触发跳跃扑击
local function TryLeap(inst)
    if ShouldLeap(inst) then
        inst.sg:GoToState("jump")
    end
end

--- 一次跳跃结束：恢复碰撞、开始冷却
local function EndLeap(inst)
    inst.Physics:ClearMotorVelOverride() -- ★ 必须清掉，否则上升的 overdrive 会一直生效
    inst.Physics:SetCollides(true)
    inst.Physics:Stop()
    if inst.leap_cd_task ~= nil then
        inst.leap_cd_task:Cancel()
        inst.leap_cd_task = nil
    end
    inst.leap_cd_task = inst:DoTaskInTime(math.random(LEAP_CD_MIN, LEAP_CD_MAX), function(shark)
        shark.leap_ready = true
        shark.leap_cd_task = nil
    end)
end

--- 落地
local function DoLand(inst)
    if inst.sg.statemem.landed then
        return
    end
    inst.sg.statemem.landed = true
    inst.Physics:ClearMotorVelOverride()
    inst.Physics:Stop()
    local x, _, z = inst.Transform:GetWorldPosition()
    inst.Physics:Teleport(x, 0, z)
    inst.Physics:SetCollides(true)
    inst.sg:GoToState("land")
end

--- 动画播完兜底：万一某个动画不存在、animover 永远不来，也不至于卡死在这个状态
local function ArmAnimFallback(inst, seconds)
    inst.sg:SetTimeout(seconds)
end

local states = {

    State {
        name = "idle",
        tags = { "idle", "canrotate" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.Physics:ClearMotorVelOverride() -- 万能兜底：任何残留的升降速度都在这里清干净

            -- 回到 idle 就说明这一轮结束/被打断了，把跳跃流程收拾干净：
            -- 若被强制换状态打断在半空，先落地并恢复碰撞，免得虎鲨悬在空中、穿模、或者再也跳不起来
            local x, y, z = inst.Transform:GetWorldPosition()
            if y > 0.5 then
                inst.Physics:Teleport(x, 0, z)
                inst.Physics:SetCollides(true)
            end
            if not inst.leap_ready and inst.leap_cd_task == nil then
                EndLeap(inst)
            end

            inst.AnimState:PlayAnimation("idle", true)
            -- 闲着没事偶尔嘲讽一下（纯表演，对谁都没影响）
            local combat = inst.components.combat
            if combat ~= nil and combat.target == nil and math.random() < 0.15 then
                inst.sg:SetTimeout(3 + math.random() * 5)
            end
        end,
        ontimeout = function(inst)
            inst.sg:GoToState("taunt")
        end,
    },

    State {
        name = "taunt",
        tags = { "busy" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("taunt")
            ArmAnimFallback(inst, 4)
        end,
        ontimeout = function(inst)
            inst.sg:GoToState("idle")
        end,
        events = {
            EventHandler("animover", function(inst) inst.sg:GoToState("idle") end),
        },
    },

    State {
        name = "eat",
        tags = { "busy" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("eat_pre")
            inst.AnimState:PushAnimation("eat_loop")
            inst.AnimState:PushAnimation("eat_pst", false)
            ArmAnimFallback(inst, 8)
        end,
        timeline = {
            TimeEvent(11 * FRAMES, function(inst)
                inst:PerformBufferedAction()
                if inst.components.health ~= nil and not inst.components.health:IsDead() then
                    inst.components.health:DoDelta(EAT_HEAL)
                end
            end),
        },
        ontimeout = function(inst)
            inst.sg:GoToState("idle")
        end,
        events = {
            EventHandler("animqueueover", function(inst) inst.sg:GoToState("idle") end),
        },
    },

    ----------------------------------------------------------------------
    -- 跳跃扑击：jump -> jump_air -> fall_warn -> fall -> land
    ----------------------------------------------------------------------

    State {
        name = "jump",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.components.combat:StartAttack()
            inst.leap_ready = false
            inst.sg.statemem.landed = nil
            inst.sg.statemem.landing_pos = nil
            inst.AnimState:PlayAnimation("ground_launch_up_pre")
            inst.AnimState:PushAnimation("ground_launch_up_loop", true)
        end,
        timeline = {
            TimeEvent(21 * FRAMES, function(inst) inst.sg:GoToState("jump_air") end),
        },
    },

    State {
        name = "jump_air",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.Physics:SetMotorVelOverride(0, JUMP_SPEED, 0)
        end,
        onupdate = function(inst)
            inst.Physics:SetMotorVelOverride(0, JUMP_SPEED, 0)
            local x, y, z = inst.Transform:GetWorldPosition()
            if y > JUMP_HEIGHT then
                inst.sg:GoToState("fall_warn")
            end
        end,
    },

    State {
        name = "fall_warn",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.Physics:ClearMotorVelOverride() -- 悬停：不再继续上升
            inst.sg:SetTimeout(30 * FRAMES)

            -- 直接挪到目标头顶
            local combat = inst.components.combat
            local target = combat ~= nil and combat.target or nil
            if target ~= nil and target:IsValid() then
                local x, _, z = target.Transform:GetWorldPosition()
                inst.Transform:SetPosition(x, JUMP_HEIGHT + 10, z)
            else
                local x, _, z = inst.Transform:GetWorldPosition()
                inst.Transform:SetPosition(x, JUMP_HEIGHT + 10, z)
            end

            -- 地上的落点影子（必须用冒号调用，方法签名是 GroundFall(inst)）
            local shadow = SpawnPrefab("stella_tigershark_shadow")
            if shadow ~= nil then
                shadow:GroundFall()
                shadow.Transform:SetRotation(inst.Transform:GetRotation())
                local x, _, z = inst.Transform:GetWorldPosition()
                shadow.Transform:SetPosition(x, 0, z)
            end
        end,
        ontimeout = function(inst)
            inst.sg:GoToState("fall")
        end,
    },

    State {
        name = "fall",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:ClearMotorVelOverride() -- ★ 不清掉的话 SetMotorVel 会被上升的 override 盖掉，虎鲨就下不来了
            inst.Physics:SetCollides(false)
            inst.Physics:SetMotorVel(0, -JUMP_SPEED, 0)
            inst.AnimState:PlayAnimation("ground_launch_down_loop", true)
            inst.sg:SetTimeout(3) -- 兜底：万一没落到地面，3 秒后强制落地
        end,
        onupdate = function(inst)
            inst.Physics:SetMotorVel(0, -JUMP_SPEED, 0)
            local _, y = inst.Transform:GetWorldPosition()
            if y <= 0.1 then
                DoLand(inst)
            end
        end,
        ontimeout = function(inst)
            DoLand(inst)
        end,
    },

    State {
        name = "land",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("ground_launch_down_pst")
            -- ★ 落地震荡：只打怪物，不碰建筑
            if inst.components.groundpounder ~= nil then
                inst.components.groundpounder:GroundPound()
            end
            ArmAnimFallback(inst, 4)
        end,
        onexit = function(inst)
            EndLeap(inst)
        end,
        ontimeout = function(inst)
            inst.sg:GoToState("idle")
        end,
        events = {
            EventHandler("animover", function(inst) inst.sg:GoToState("idle") end),
        },
    },

    ----------------------------------------------------------------------

    State {
        name = "attack",
        tags = { "attack", "busy" },
        onenter = function(inst)
            inst.components.locomotor:StopMoving()
            inst.components.combat:StartAttack()
            inst.AnimState:PlayAnimation("atk")
        end,
        timeline = {
            TimeEvent(4 * FRAMES, function(inst) end),
            TimeEvent(23 * FRAMES, function(inst)
                inst.components.combat:DoAttack()
            end),
        },
        events = {
            EventHandler("animover", function(inst) inst.sg:GoToState("idle") end),
        },
    },

    State {
        name = "use_tool",
        tags = { "busy" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("atk")
        end,
        timeline = {
            TimeEvent(14 * FRAMES, function(inst)
                local act = inst:GetBufferedAction()
                local target = act and act.target
                if target and target:IsValid() and target.components.workable then
                    target.components.workable:WorkedBy_Internal(inst, 1)
                end
                inst:PerformBufferedAction()
            end),
        },
        events = {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("idle")
            end),
        },
    },

    State {
        name = "hit",
        tags = { "busy", "hit" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("hit")
        end,
        timeline = {
            TimeEvent(1 * FRAMES, function(inst) end),
        },
        events = {
            EventHandler("animover", function(inst) inst.sg:GoToState("idle") end),
        },
    },

    State {
        name = "death",
        tags = { "busy" },
        onenter = function(inst)
            inst.AnimState:PlayAnimation("death")
            inst.Physics:Stop()
            RemovePhysicsColliders(inst)
        end,
        timeline = {
            TimeEvent(1 * FRAMES, function(inst) end),
            TimeEvent(33 * FRAMES, function(inst) end),
        },
    },
}

CommonStates.AddWalkStates(states, {
    walktimeline = {
        TimeEvent(0 * FRAMES, TryLeap),
        TimeEvent(20 * FRAMES, function(inst) end),
    },
})

CommonStates.AddRunStates(states, {
    starttimeline = {
        TimeEvent(0 * FRAMES, TryLeap),
    },
    runtimeline = {
        TimeEvent(0 * FRAMES, TryLeap),
        TimeEvent(4 * FRAMES, function(inst) end),
        TimeEvent(12 * FRAMES, function(inst) end),
    },
    endtimeline = {
        TimeEvent(0 * FRAMES, TryLeap),
    },
}, { run = "run" })

return StateGraph("stella_tigershark_ground", states, events, "idle", actionhandlers)
