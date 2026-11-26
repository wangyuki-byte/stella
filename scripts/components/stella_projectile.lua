local StellaProjectile = Class(function(self, inst)
    self.inst = inst
    self.maxdist = 20 -- 最大射程
    self.damage = 34 -- 伤害
    self.startpos = nil
    self.totaldist = 0

    inst:ListenForEvent("onthrown", function(inst, data)
        self.startpos = inst:GetPosition()
        self.totaldist = 0
        inst:StartUpdatingComponent(self)
    end)
end)

function StellaProjectile:OnUpdate(dt)
    local pos = self.inst:GetPosition()
    if self.startpos then
        local step = (pos - self.startpos):Length()
        self.totaldist = step
        if self.totaldist > self.maxdist then
            self.inst:Remove()
            return
        end
    end

    -- 命中检测
    local ents = TheSim:FindEntities(pos.x, 0, pos.z, 1, { "_combat" }, { "player", "INLIMBO", "FX" })
    for _, v in ipairs(ents) do
        if v and v:IsValid() and v.components.health and not v.components.health:IsDead() then
            v.components.health:DoDelta(-self.damage, false, self.inst)
            self.inst:Remove()
            return
        end
    end
end

return StellaProjectile
