---@diagnostic disable: undefined-global, lowercase-global, inject-field
-- 虎鲨（成年体）水中形态状态机
--
-- 参考 workshop 1505270912 的 SGtigershark_water。搬到宠物身上时做了这些删改：
--   * 删掉了 SpawnWavesSW / rogue_wave —— 那是能把玩家的船掀翻、把玩家拍下水的浪，
--     属于明确禁止的"对玩家的负面效果"
--   * 删掉了 rowboatwakespawner / timer 相关调用 —— 宠物身上没有这些组件，调用会直接报错
--   * TheCamera 只有客机有，改用 inst.Transform:GetRotation()
--   * 换形态统一交给 SharkUtil.UpdateWaterForm（0.5 秒轮询），不在状态机中途换 SG
--
-- 动画名和状态名跟参考 mod 完全一致：两边用的是同一个 tigershark_water.zip 动画库
-- （字节数都是 195006，同一份文件），所以它认得的动画名这里全都认得。

local JUMP_SPEED = 50
local SPLASH_RADIUS = 5

local SharkUtil = require "core_stella/utils/sharkutil"

local actionhandlers = {
    ActionHandler(ACTIONS.EAT, "eat"),
}

local events = {
    CommonHandlers.OnLocomote(true, true),
    CommonHandlers.OnAttack(),
    CommonHandlers.OnAttacked(),
    CommonHandlers.OnDeath(),
}

--- 起跳落地的水花（纯表现，对谁都没有影响）
local function SpawnSplash(inst)
    local splash = SpawnPrefab("splash_water")
    if splash ~= nil then
        local x, y, z = inst.Transform:GetWorldPosition()
        splash.Transform:SetPosition(x, y, z)
    end
end

--- 落点附近只对怪物生效的震荡伤害。
--- combat:DoAttack 已经被 SharkUtil.ApplyMonsterOnlyCombat 包过，玩家/建筑/随从都会被挡掉
local function SplashDamage(inst)
    if inst.components.combat ~= nil then
        inst.components.combat:DoAreaAttack(inst, SPLASH_RADIUS)
    end
end

--- 落水：落到海面就收尾
local function DoLand(inst)
    inst.Physics:Stop()
    inst.Physics:ClearMotorVelOverride()
    inst.Physics:SetCollides(true)
    local x, _, z = inst.Transform:GetWorldPosition()
    inst.Physics:Teleport(x, 0, z)
    inst.CanFly = false
    inst.sg:GoToState("fallpost")
end

local states = {

    State {
        name = "idle",
        tags = { "idle", "canrotate" },
        onenter = function(inst)
            inst.components.locomotor:StopMoving()
            -- 兜底：任何异常路径都不该让虎鲨一直处于无敌状态
            if inst.components.health ~= nil then
                inst.components.health:SetInvincible(false)
            end
            inst.Physics:ClearMotorVelOverride()
            inst.AnimState:PlayAnimation("water_idle")
        end,
        events = {
            EventHandler("animover", function(inst) inst.sg:GoToState("idle") end),
        },
    },

    State {
        name = "taunt",
        tags = { "busy" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("water_taunt")
            inst.sg:SetTimeout(4) -- 动画播完兜底
        end,
        ontimeout = function(inst) inst.sg:GoToState("idle") end,
        events = {
            EventHandler("animover", function(inst) inst.sg:GoToState("idle") end),
        },
    },

    State {
        name = "eat",
        tags = { "busy" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("water_eat_pre")
            inst.AnimState:PushAnimation("water_eat_pst", false)
            inst.sg:SetTimeout(8)
        end,
        timeline = {
            TimeEvent(14 * FRAMES, function(inst) inst:PerformBufferedAction() end),
        },
        ontimeout = function(inst) inst.sg:GoToState("idle") end,
        events = {
            EventHandler("animqueueover", function(inst) inst.sg:GoToState("idle") end),
        },
    },

    ----------------------------------------------------------------------
    -- 水面扑击：dive -> jumpwarn -> jump -> jump2 -> fallwarn -> fall -> fallpost
    ----------------------------------------------------------------------

    State {
        name = "dive",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("submerge")
            if inst.components.health ~= nil then
                inst.components.health:SetInvincible(true)
            end
            inst.sg:SetTimeout(2)
        end,
        timeline = {
            TimeEvent(30 * FRAMES, function(inst) inst.sg:GoToState("jumpwarn") end),
        },
        events = {
            EventHandler("animover", function(inst)
                inst:Hide()
                inst.sg:GoToState("jumpwarn")
            end),
        },
        ontimeout = function(inst) inst.sg:GoToState("jumpwarn") end,
    },

    State {
        name = "jumpwarn",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.Physics:ClearMotorVelOverride()
            -- 破水而出的圈：从脚下扩出去（纯表现）
            local x, _, z = inst.Transform:GetWorldPosition()
            local shadow = SpawnPrefab("stella_tigershark_shadow")
            if shadow ~= nil then
                shadow:WaterJump()
                shadow.Transform:SetPosition(x, 0, z)
            end
            inst.sg:SetTimeout(90 * FRAMES)
        end,
        onexit = function(inst)
            inst:Show()
        end,
        ontimeout = function(inst) inst.sg:GoToState("jump") end,
    },

    State {
        name = "jump",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst:Show()
            SpawnSplash(inst)
            SplashDamage(inst)
            inst.AnimState:PlayAnimation("launch_up_pre")
        end,
        events = {
            EventHandler("animqueueover", function(inst) inst.sg:GoToState("jump2") end),
        },
    },

    State {
        name = "jump2",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.AnimState:PushAnimation("launch_up_loop", true)
            inst.Physics:Stop()
            inst.Physics:ClearMotorVelOverride()
            inst.Physics:SetMotorVelOverride(0, JUMP_SPEED, 0)
        end,
        onupdate = function(inst)
            inst.Physics:SetMotorVelOverride(0, JUMP_SPEED, 0)
            local _, y = inst.Transform:GetWorldPosition()
            if y > 35 then
                inst.sg:GoToState("fallwarn")
            end
        end,
    },

    State {
        name = "fallwarn",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.Physics:ClearMotorVelOverride()

            -- 挪到目标头顶
            local target = inst.components.combat ~= nil and inst.components.combat.target or nil
            local x, _, z
            if target ~= nil and target:IsValid() and target.Transform ~= nil then
                x, _, z = target.Transform:GetWorldPosition()
            else
                x, _, z = inst.Transform:GetWorldPosition()
            end
            inst.Transform:SetPosition(x, 45, z)

            -- 水面上的落点影子（必须用冒号调用，方法签名是 WaterFall(inst)）
            local shadow = SpawnPrefab("stella_tigershark_shadow")
            if shadow ~= nil then
                shadow:WaterFall()
                shadow.Transform:SetRotation(inst.Transform:GetRotation())
                shadow.Transform:SetPosition(x, 0, z)
            end

            inst.sg:SetTimeout(25 * FRAMES)
        end,
        ontimeout = function(inst)
            -- 落点不在海里，说明这一扑是冲着岸上砸过去的：
            -- 跟参考 mod 一样在半空换成陆地形态，接地面状态机的 fall —— 落地就是那套砸地震荡
            if not SharkUtil.IsOnOcean(inst) then
                SharkUtil.MakeGroundForm(inst)
                local x, _, z = inst.Transform:GetWorldPosition()
                inst.Transform:SetPosition(x, 45, z)
            end
            inst.sg:GoToState("fall")
        end,
    },

    State {
        name = "fall",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:ClearMotorVelOverride() -- ★ 不清掉 SetMotorVel 会被上升的 override 盖掉
            inst.Physics:SetMotorVel(0, -JUMP_SPEED, 0)
            inst.AnimState:PlayAnimation("launch_down_loop", true)
            inst.sg:SetTimeout(3)
        end,
        onupdate = function(inst)
            inst.Physics:SetMotorVel(0, -JUMP_SPEED, 0)
            local _, y = inst.Transform:GetWorldPosition()
            if y <= 1 then
                DoLand(inst)
            end
        end,
        ontimeout = function(inst)
            DoLand(inst)
        end,
    },

    State {
        name = "fallpost",
        tags = { "busy", "specialattack" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.Physics:ClearMotorVelOverride()
            inst.AnimState:PlayAnimation("launch_down_pst")
            SpawnSplash(inst)
            SplashDamage(inst)
            inst.sg:SetTimeout(2)
        end,
        onexit = function(inst)
            -- ★ 无论走哪条路出去，都要把"潜进水里的隐身"和"无敌"收回来
            inst:Show()
            if inst.components.health ~= nil then
                inst.components.health:SetInvincible(false)
            end
        end,
        timeline = {
            TimeEvent(60 * FRAMES, function(inst) inst.sg:GoToState("idle") end),
        },
        events = {
            EventHandler("animover", function(inst) inst:Hide() end),
        },
        ontimeout = function(inst) inst.sg:GoToState("idle") end,
    },

    ----------------------------------------------------------------------

    State {
        name = "attack",
        tags = { "attack", "busy" },
        onenter = function(inst)
            inst.components.locomotor:StopMoving()
            inst.components.combat:StartAttack()
            inst.AnimState:PlayAnimation("water_atk")
            inst.AnimState:PushAnimation("water_atk_pst", false)
            inst.sg:SetTimeout(4)
        end,
        timeline = {
            TimeEvent(15 * FRAMES, function(inst)
                inst.components.combat:DoAttack()
            end),
        },
        ontimeout = function(inst) inst.sg:GoToState("idle") end,
        events = {
            EventHandler("animqueueover", function(inst)
                -- 水里咬两下就攒够一次跃出水面的扑击，直接接 dive
                inst.AttackCounter = (inst.AttackCounter or 0) + 1
                if inst.AttackCounter >= 2 then
                    inst.AttackCounter = 0
                    inst.CanFly = true
                    inst.sg:GoToState("dive")
                else
                    inst.sg:GoToState("idle")
                end
            end),
        },
    },

    State {
        name = "hit",
        tags = { "busy", "hit" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("water_hit")
        end,
        events = {
            EventHandler("animover", function(inst) inst.sg:GoToState("idle") end),
        },
    },

    State {
        name = "death",
        tags = { "busy" },
        onenter = function(inst)
            inst:Show() -- 万一死在扑击途中（刚潜下去/正在隐身），别让尸体看不见
            if inst.components.health ~= nil then
                inst.components.health:SetInvincible(false)
            end
            inst.AnimState:PlayAnimation("water_death")
            inst.Physics:Stop()
            RemovePhysicsColliders(inst)
            if inst.components.lootdropper ~= nil then
                inst.components.lootdropper:DropLoot(Vector3(inst.Transform:GetWorldPosition()))
            end
        end,
    },
}

-- 水里的"跑"其实就是加速游动。startrun/run/stoprun 用参考 mod 的 water_charge* 动画名。
CommonStates.AddRunStates(states, {
    starttimeline = {
        TimeEvent(0, function(inst)
            if inst.CanFly and inst.components.combat ~= nil and inst.components.combat.target ~= nil then
                inst.sg:GoToState("dive")
            end
        end),
    },
    runtimeline = {
        TimeEvent(0, function(inst)
            if inst.CanFly and inst.components.combat ~= nil and inst.components.combat.target ~= nil then
                inst.sg:GoToState("dive")
            end
        end),
    },
}, {
    startrun = "water_charge_pre",
    run = "water_charge",
    stoprun = "water_charge_pst",
})

return StateGraph("stella_tigershark_water", states, events, "idle", actionhandlers)
