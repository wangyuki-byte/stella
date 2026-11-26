local SimpleAttackBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

function SimpleAttackBrain:OnStart()
    local root = PriorityNode({
        ChaseAndAttack(self.inst, 20),
        Wander(self.inst),
    }, .25)
    self.bt = BT(self.inst, root)
end

return SimpleAttackBrain
