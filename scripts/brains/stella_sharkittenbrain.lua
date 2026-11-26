require "behaviours/wander"
require "behaviours/chaseandattack"
require "behaviours/follow"
local BrainCommon = require "brains/braincommon"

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

-- ★ 吃饭的时机必须早于"长不大"的红线。
-- stella_sharkittengrowth 每天判断一次 hunger >= maxhunger*0.3（也就是 GetPercent() >= 0.3）才肯长大；
-- 要是拖到 0.29 才想起来找吃的，当天就已经白过了。
-- 所以背包这条线定在 0.75：只要背包里有吃的就先翻背包，留足余量，绝不会卡在 0.3 以下长不大。
local CONTAINER_EAT_PERCENT = 0.75
-- 背包掏空了才去捡地上的，线低一些，不影响"优先翻背包"
local GROUND_EAT_PERCENT = 0.5

local function FindFoodAction(inst)
    if inst.sg:HasStateTag("busy") then
        return
    end

    local hunger = inst.components.hunger
    local eater = inst.components.eater

    if not hunger or not eater then
        return
    end

    if hunger:GetPercent() < CONTAINER_EAT_PERCENT then
        local container = inst.components.container
        if container then
            for k, v in pairs(container.slots) do
                if v and eater:CanEat(v) then
                    return BufferedAction(inst, v, ACTIONS.EAT)
                end
            end
        end
    end

    if hunger:GetPercent() < GROUND_EAT_PERCENT then
        local target = FindEntity(inst, 10, function(item)
            return item.components.edible ~= nil and eater:CanEat(item)
        end)
        if target ~= nil then
            return BufferedAction(inst, target, ACTIONS.EAT)
        end
    end
end

local TigersharkBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)


function TigersharkBrain:OnStart()
    local root = PriorityNode({
        Follow(self.inst, function() return self.inst.components.follower.leader end, 0, 10, 32),

        ChaseAndAttack(self.inst, 20, 30),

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

        DoAction(self.inst, FindFoodAction, "eat", true),
        -- Wander(self.inst, function() return self.inst:GetPosition() end, 1),
    }, .25)
    self.bt = BT(self.inst, root)
end

return TigersharkBrain
