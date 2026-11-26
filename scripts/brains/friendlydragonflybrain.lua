require "behaviours/chaseandattack"
require "behaviours/follow"
require "behaviours/wander"

local FriendlyDragonflyBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)
function FriendlyDragonflyBrain:OnStart()
    local root = PriorityNode({
        Follow(self.inst, function() return self.inst.components.follower.leader end, 0, 8, 16),
        ChaseAndAttack(self.inst, 10),
        Wander(self.inst, function() return self.inst:GetPosition() end, 10),
    }, .25)
    self.bt = BT(self.inst, root)
end

return FriendlyDragonflyBrain


