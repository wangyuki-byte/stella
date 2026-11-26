local SharkittenGrowth = Class(function(self, inst)
    self.inst = inst
    self.days = 0
    self.max_days = 30
    self.growup_day = 30
    self.base_health = 2000
    self.max_health = 80000
    self.base_damage = 200
    self.max_damage = 1500
    self.base_scale = 1
    self.max_scale = 2
    self.is_grown = false
    self.boss_killed = false

    inst:ListenForEvent("ms_cyclecomplete", function() self:OnNewDay() end, TheWorld)
    self:ApplyGrowth()
    self:StartHungerMonitor()
    inst:ListenForEvent("killed", function(inst, data) self:OnKillOther(data) end)
end)

function SharkittenGrowth:OnNewDay()
    if self.is_grown then return end
    -- 先获取当前最大饥饿上限
    local maxhunger = 100 + (self.days / self.max_days) * (10000 - 500)
    -- 判定是否满足升级条件
    if self.days < self.max_days then
        local hunger = self.inst.components.hunger and self.inst.components.hunger.current or 0
        if hunger >= maxhunger * 0.3 then
            self.days = self.days + 1
            self:ApplyGrowth() -- 升级后再提升属性和最大饥饿
        else
            if self.inst.components.talker then
                self.inst.components.talker:Say("肚子太饿了，吃饱才能长大！")
            end
        end
    end
end

function SharkittenGrowth:StartHungerMonitor()
    if self.hunger_task then
        self.hunger_task:Cancel()
    end
    self.hunger_task = self.inst:DoPeriodicTask(1, function()
        if self.inst.components.hunger and self.inst.components.hunger.current <= 0 then
            if self.inst.components.health and not self.inst.components.health:IsDead() then
                local maxhp = self.inst.components.health.maxhealth
                self.inst.components.health:DoDelta(-maxhp * 0.01)
            end
        end
    end)
end

function SharkittenGrowth:ApplyGrowth()
    if self.is_grown then return end

    local percent = math.min(self.days / self.max_days, 1)
    local scale = self.base_scale + (self.max_scale - self.base_scale) * percent
    local health = math.floor(self.base_health + (self.max_health - self.base_health) * percent)
    local damage = math.floor(self.base_damage + (self.max_damage - self.base_damage) * percent)
    local maxhunger = 100 + percent * (10000 - 500)

    if self.inst.components.health then
        self.inst.components.health:SetMaxHealth(health)
        if self.inst.components.health.currenthealth > health then
            self.inst.components.health:SetCurrentHealth(health)
        end
    end
    if self.inst.components.combat then
        self.inst.components.combat:SetDefaultDamage(damage)
    end
    if self.inst.components.hunger then
        self.inst.components.hunger:SetMax(maxhunger)
    end
    self.inst.Transform:SetScale(scale, scale, scale)

    -- 满级后需要击杀BOSS
    if not self.is_grown and self.days >= self.growup_day and self.boss_killed then
        self.is_grown = true
        self:GrowUp()
    end
end

-- 监听击杀事件
function SharkittenGrowth:OnKillOther(data)
    if self.is_grown or self.days < self.growup_day then return end
    local victim = data and data.victim
    if victim and victim:HasTag("epic") then
        self.boss_killed = true
        self:ApplyGrowth()
    end
end

function SharkittenGrowth:GrowUp()
    local x, y, z = self.inst.Transform:GetWorldPosition()
    local new = SpawnPrefab("stella_tigershark")
    if new then
        new.Transform:SetPosition(x, y, z)
        if self.inst.components.follower and self.inst.components.follower.leader then
            new.components.follower:SetLeader(self.inst.components.follower.leader)
        end
        -- 转移容器物品
        if self.inst.components.container and new.components.container then
            for k, v in pairs(self.inst.components.container.slots) do
                if v then
                    self.inst.components.container:RemoveItemBySlot(k)
                    new.components.container:GiveItem(v, k)
                end
            end
        end
        self.inst:Remove()
    end
end

function SharkittenGrowth:OnSave()
    return {
        days = self.days,
        is_grown = self.is_grown,
        boss_killed = self.boss_killed,
    }
end

function SharkittenGrowth:OnLoad(data)
    if data then
        if data.days then
            self.days = data.days
        end
        if data.is_grown then
            self.is_grown = data.is_grown
        end
        if data.boss_killed then
            self.boss_killed = data.boss_killed
        end
        self:ApplyGrowth()
        self:StartHungerMonitor()
    end
end

function SharkittenGrowth:ResetGrowth()
    self.days = 0
    self.is_grown = false
    self.boss_killed = false
    self:ApplyGrowth()
end

return SharkittenGrowth
