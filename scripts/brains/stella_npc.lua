---@diagnostic disable: undefined-field, inject-field
---@diagnostic disable: lowercase-global, undefined-global, trailing-space
require "behaviours/chaseandattack"
require "behaviours/follow"
require "behaviours/wander"
require "behaviours/doaction"
local function FindChopAction(inst)
    local target = FindEntity(inst, 10, function(g)
        return g:HasTag("tree") and g.components.workable and g.components.workable:CanBeWorked() and
            g.components.workable.action == ACTIONS.CHOP
    end)
    if target then
        return BufferedAction(inst, target, ACTIONS.CHOP)
    end
end

local function FindMineAction(inst)
    local target = FindEntity(inst, 10, function(g)
        return g:HasTag("boulder") and g.components.workable and g.components.workable:CanBeWorked() and
            g.components.workable.action == ACTIONS.MINE
    end)
    if target then
        return BufferedAction(inst, target, ACTIONS.MINE)
    end
end

local HaRuBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

function HaRuBrain:OnStart()
    local root = PriorityNode({
        Follow(self.inst, function() return self.inst.components.follower.leader end, 0, 10, 16),
        DoAction(self.inst, FindChopAction, "chop", true),
        DoAction(self.inst, FindMineAction, "mine", true),
        ChaseAndAttack(self.inst, 10),
        Wander(self.inst, function() return self.inst:GetPosition() end, 10),
    }, .25)
    self.bt = BT(self.inst, root)
end

return HaRuBrain
