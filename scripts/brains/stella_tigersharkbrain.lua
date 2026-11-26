require "behaviours/wander"
require "behaviours/chaseandattack"
require "behaviours/follow"
require "behaviours/doaction"

local CHOP_MUST_TAGS = { "CHOP_workable" }
local MINE_MUST_TAGS = { "MINE_workable" }

local function StartChoppingCondition(inst)
    return inst.tree_target ~= nil
        or (inst.components.follower.leader ~= nil and
            inst.components.follower.leader.sg ~= nil and
            inst.components.follower.leader.sg:HasStateTag("chopping"))
end

local function KeepChoppingAction(inst)
    return inst.tree_target ~= nil
        or (inst.components.follower.leader ~= nil and
            inst:IsNear(inst.components.follower.leader, 7))
end

local function StartMiningCondition(inst)
    return inst.rock_target ~= nil
        or (inst.components.follower.leader ~= nil and
            inst.components.follower.leader.sg ~= nil and
            inst.components.follower.leader.sg:HasStateTag("mining"))
end

local function KeepMiningAction(inst)
    return inst.rock_target ~= nil
        or (inst.components.follower.leader ~= nil and
            inst:IsNear(inst.components.follower.leader, 7))
end

local function FindTreeToChopAction(inst)
    local target = FindEntity(inst, 25, nil, CHOP_MUST_TAGS)
    if target ~= nil then
        return BufferedAction(inst, target, ACTIONS.CHOP)
    end
end

local function FindRockToMineAction(inst)
    local target = FindEntity(inst, 25, nil, MINE_MUST_TAGS)
    if target ~= nil then
        return BufferedAction(inst, target, ACTIONS.MINE)
    end
end

-- 进食回血：只有受伤了才去捡地上的食物吃。
-- 刻意只找"地上"的东西，绝不去翻自己的背包 —— 那是玩家的随身仓库，
-- 吃掉里面的东西才是对玩家真正的负面效果。
local function FindFoodAction(inst)
    if inst.sg:HasStateTag("busy") then
        return
    end

    local eater = inst.components.eater
    local health = inst.components.health
    if eater == nil or health == nil or health:IsDead() or health:GetPercent() >= 0.9 then
        return
    end

    local target = FindEntity(inst, 10, function(item)
        return item.components.edible ~= nil and eater:CanEat(item)
    end)
    if target ~= nil then
        return BufferedAction(inst, target, ACTIONS.EAT)
    end
end

local TigersharkBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

function TigersharkBrain:OnStart()
    local root = PriorityNode({
        Follow(self.inst, function() return self.inst.components.follower.leader end, 0, 10, 32),

        -- 砍树
        IfThenDoWhileNode(
            function() return StartChoppingCondition(self.inst) end,
            function() return KeepChoppingAction(self.inst) end,
            "chop",
            LoopNode {
                ChattyNode(self.inst, "TIGERSHARK_TALK_HELP_CHOP_WOOD",
                    DoAction(self.inst, FindTreeToChopAction))
            }
        ),

        -- 挖矿
        IfThenDoWhileNode(
            function() return StartMiningCondition(self.inst) end,
            function() return KeepMiningAction(self.inst) end,
            "mine",
            LoopNode {
                ChattyNode(self.inst, "TIGERSHARK_TALK_HELP_MINE",
                    DoAction(self.inst, FindRockToMineAction))
            }
        ),

        ChaseAndAttack(self.inst, 10, 20),

        -- 进食回血（没架打、又受了伤的时候才吃地上的东西）
        DoAction(self.inst, FindFoodAction, "eat", true),
        -- Wander(self.inst, function() return self.inst:GetPosition() end, 1),
    }, .25)
    self.bt = BT(self.inst, root)
end

return TigersharkBrain
