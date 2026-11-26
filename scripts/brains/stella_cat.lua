require "behaviours/chaseandattack"
require "behaviours/follow"
require "behaviours/wander"
require("brains/braincommon")

local stella_cat = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)
function stella_cat:OnStart()
    local root = PriorityNode({
        Follow(self.inst, function() return self.inst.components.follower.leader end, 0, 5, 12),
        -- ChaseAndAttack(self.inst, 10),
        -- Wander(self.inst, function() return self.inst:GetPosition() end, 5),
    }, .25)
    self.bt = BT(self.inst, root)
end

return stella_cat
