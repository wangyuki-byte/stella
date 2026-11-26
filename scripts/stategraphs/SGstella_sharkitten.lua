-- author: 星璃

-- 引入通用状态机工具（包含常用的走路、奔跑、冻结等状态）
require("stategraphs/commonstates")

-- 定义动作处理器表
local actionhandlers =
{
    ActionHandler(ACTIONS.EAT, "eat"),
    ActionHandler(ACTIONS.CHOP, "use_tool"),
    ActionHandler(ACTIONS.MINE, "use_tool"),
    ActionHandler(ACTIONS.PICKUP, "eat"),
}

-- 定义事件表
local events =
{
    CommonHandlers.OnLocomote(false, true), -- 移动相关事件（走路/奔跑）
    CommonHandlers.OnAttack(),              -- 攻击事件
    CommonHandlers.OnAttacked(),            -- 被攻击事件
    CommonHandlers.OnDeath(),               -- 死亡事件
}

-- 定义状态表
local states =
{
    -- 待机状态
    State {
        name = "idle",                                 -- 状态名
        tags = { "idle", "canrotate" },                -- 状态标签，idle表示待机，canrotate表示可旋转
        onenter = function(inst)                       -- 进入状态时执行
            inst.Physics:Stop()                        -- 停止物理移动
            inst.AnimState:PlayAnimation("idle", true) -- 播放idle动画，循环
        end,
    },

    -- 攻击状态
    State {
        name = "attack",                               -- 状态名
        tags = { "attack", "busy" },                   -- attack表示攻击，busy表示忙碌不能被打断
        onenter = function(inst, target)               -- 进入状态时执行
            inst.sg.statemem.target = target           -- 记录攻击目标
            inst.Physics:Stop()                        -- 停止移动
            inst.components.combat:StartAttack()       -- 启动攻击（冷却等处理）
            inst.AnimState:PlayAnimation("atk_pre")    -- 播放攻击前摇动画
            inst.AnimState:PushAnimation("atk", false) -- 播放攻击动画
        end,
        timeline =
        {
            -- 在第16帧时执行攻击
            TimeEvent(16 * FRAMES, function(inst)
                inst.components.combat:DoAttack(inst.sg.statemem.target) -- 造成伤害
            end),
        },
        events =
        {
            -- 动画队列播放完毕后回到idle
            EventHandler("animqueueover", function(inst)
                inst.sg:GoToState("idle")
            end),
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
            TimeEvent(9 * FRAMES, function(inst)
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

    -- 吃东西状态
    State {
        name = "eat",                                      -- 状态名
        tags = { "busy" },                                 -- 忙碌状态
        onenter = function(inst)                           -- 进入状态时执行
            inst.Physics:Stop()                            -- 停止移动
            inst.AnimState:PlayAnimation("eat_pre")        -- 播放吃东西前摇动画
            inst.AnimState:PushAnimation("eat_loop")       -- 播放吃东西循环动画
            inst.AnimState:PushAnimation("eat_pst", false) -- 播放吃东西后摇动画
        end,
        timeline =
        {
            -- 在第11帧时执行吃东西动作
            TimeEvent(11 * FRAMES, function(inst)
                inst:PerformBufferedAction() -- 执行缓冲的EAT动作（真正吃掉食物）
            end),
        },
        events =
        {
            -- 动画队列播放完毕后回到idle
            EventHandler("animqueueover", function(inst)
                inst.sg:GoToState("idle")
            end),
        },
    },

    -- 受击状态
    State {
        name = "hit",                           -- 状态名
        tags = { "busy", "hit" },               -- 忙碌和受击标签
        onenter = function(inst)                -- 进入状态时执行
            inst.Physics:Stop()                 -- 停止移动
            inst.AnimState:PlayAnimation("hit") -- 播放受击动画
        end,
        events =
        {
            -- 动画播放完毕后回到idle
            EventHandler("animover", function(inst)
                inst.sg:GoToState("idle")
            end),
        },
    },

    -- 死亡状态
    State {
        name = "death",                                                                          -- 状态名
        tags = { "busy" },                                                                       -- 忙碌标签
        onenter = function(inst)                                                                 -- 进入状态时执行
            inst.AnimState:PlayAnimation("death")                                                -- 播放死亡动画
            inst.Physics:Stop()                                                                  -- 停止移动
            RemovePhysicsColliders(inst)                                                         -- 移除物理碰撞体
            if inst.components.lootdropper then                                                  -- 如果有掉落组件
                inst.components.lootdropper:DropLoot(Vector3(inst.Transform:GetWorldPosition())) -- 掉落物品
            end
        end,
    },

    State {
        name = "pickup",
        tags = { "busy" },
        onenter = function(inst)
            inst.Physics:Stop()
            inst.AnimState:PlayAnimation("eat")
        end,
        timeline = {
            TimeEvent(10 * FRAMES, function(inst)
                inst:PerformBufferedAction()
            end),
        },
        events = {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("idle")
            end),
        },
    }
}

-- 添加通用的走路、奔跑、冻结状态
CommonStates.AddWalkStates(states)   -- 走路
CommonStates.AddRunStates(states)    -- 奔跑
CommonStates.AddFrozenStates(states) -- 冻结

-- 返回状态机对象
return StateGraph("stella_sharkitten", states, events, "idle", actionhandlers)
