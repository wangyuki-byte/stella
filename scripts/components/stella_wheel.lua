---@class components
---@field stella_wheel component_stella_wheel

local function on_magic_1(self, value)
    self.inst.replica.stella_wheel:SetMagic_1(value)
end

local function on_magic_2(self, value)
    self.inst.replica.stella_wheel:SetMagic_2(value)
end

local function on_magic_3(self, value)
    self.inst.replica.stella_wheel:SetMagic_3(value)
end

---@class component_stella_wheel: component_base
---@field inst ent
---@field magic_1 boolean #飞剑
---@field magic_2 boolean #飞行
---@field magic_3 boolean #虎鲨
---@field follower ent #虎鲨
local stella_wheel = Class(

---@param self component_stella_wheel
---@param inst ent
    function(self, inst)
        self.inst = inst
        self.magic_1 = false
        self.magic_2 = false
        self.magic_3 = false
        self.follower = nil
        self.inst:DoPeriodicTask(1, function() self:consumecorelia() end)
    end,
    nil,
    {
        magic_1 = on_magic_1,
        magic_2 = on_magic_2,
        magic_3 = on_magic_3,

    })

function stella_wheel:OnSave()
    return {
        magic_1 = self.magic_1,
        magic_2 = self.magic_2,
        magic_3 = self.magic_3,
        follower = self.follower,
    }
end

function stella_wheel:OnLoad(data)
    self.magic_1 = data.magic_1 or false
    self.magic_2 = data.magic_2 or false
    self.magic_3 = data.magic_3 or false
    self.follower = data and data.follower
end

function stella_wheel:StartMagic_1()
    -- 检查星野值
    if self.inst.components.stella_corelia and self.inst.components.stella_corelia:GetVal() < 5 then
        if self.inst.components.talker then
            self.inst.components.talker:Say("星源值不足，无法释放飞剑魔法！")
        end
        return
    end
    self.inst.components.stella_wheel.magic_1 = true
    -- if self.inst.components.talker then
    --     self.inst.components.talker:Say("飞剑魔法启动！")
    -- end
    if self.inst.stella_feijians then
        for _, v in ipairs(self.inst.stella_feijians) do
            if v and v:IsValid() then v:Remove() end
        end
    end
    self.inst.stella_feijians = {}
    for i = 1, 3 do
        local feizhen = SpawnPrefab("stella_feizhen")
        feizhen.components.stella_controller:Init(self.inst, self.inst, i)
        self.inst.stella_feijians[i] = feizhen
        self.inst.terraprisma_auto = true
    end
end

function stella_wheel:StartMagic_2()
    -- 检查星野值
    if self.inst.components.stella_corelia and self.inst.components.stella_corelia:GetVal() < 5 then
        if self.inst.components.talker then
            self.inst.components.talker:Say("星源值不足，无法释放飞行魔法！")
        end
        return
    end
    self.inst.components.stella_wheel.magic_2 = true
    -- if self.inst.components.talker then
    --     self.inst.components.talker:Say("飞行魔法启动！")
    -- end
    if self.inst.components.stella_fly then
        self.inst.components.stella_fly:Fly(self.inst, self.inst)
    end
end

function stella_wheel:StartMagic_3(owner)
    self.magic_3 = true
    if not self.follower then
        local shark = SpawnPrefab("stella_sharkitten")
        if owner and owner.components.leader then
            shark.Transform:SetPosition(owner.Transform:GetWorldPosition())
            owner.components.leader:AddFollower(shark)
            self.follower = nil
        end
        if shark and owner.components.talker then
            owner.components.talker:Say("虎鲨出来啦！")
        end
        SpawnPrefab("statue_transition").Transform:SetPosition(shark.Transform:GetWorldPosition())
    else
        local shark = SpawnSaveRecord(self.follower)
        if owner and owner.components.leader then
            shark.Transform:SetPosition(owner.Transform:GetWorldPosition())
            owner.components.leader:AddFollower(shark)
            self.follower = nil
        end
        if shark and owner.components.talker then
            owner.components.talker:Say("虎鲨出来啦！")
        end
        SpawnPrefab("statue_transition").Transform:SetPosition(shark.Transform:GetWorldPosition())
    end
end

function stella_wheel:RemoveMagic_1()
    self.inst.components.stella_wheel.magic_1 = false
    if self.inst.stella_feijians then
        for _, v in ipairs(self.inst.stella_feijians) do
            if v and v:IsValid() then
                v:Remove()
            end
        end
        self.inst.stella_feijians = nil
    end
end

function stella_wheel:RemoveMagic_2()
    self.inst.components.stella_wheel.magic_2 = false
    if self.inst.components.stella_fly then
        self.inst.components.stella_fly:Land(self.inst, self.inst)
    end
end

function stella_wheel:RemoveMagic_3(owner)
    self.magic_3 = false
    if owner and owner.components.leader then
        for k, v in pairs(owner.components.leader.followers) do
            if k and (k.prefab == "stella_tigershark" or k.prefab == "stella_sharkitten") then
                self.follower = k:GetSaveRecord()
                if owner.components.talker then
                    owner.components.talker:Say("虎鲨已收回")
                end
                SpawnPrefab("statue_transition").Transform:SetPosition(k.Transform:GetWorldPosition())
                k:Remove()
            end
        end
    end
end

function stella_wheel:consumecorelia()
    if self.inst.components.stella_corelia then
        if self.magic_1 and self.inst.components.stella_corelia:GetVal() >= 0.5 then
            self.inst.components.stella_corelia:DoDelta(-0.5)
        else
            self:RemoveMagic_1()
            self.magic_1 = false
        end
        if self.magic_2 and self.inst.components.stella_corelia:GetVal() >= 0.33 then
            self.inst.components.stella_corelia:DoDelta(-0.33)
            self:StartMagic_2()
        elseif self.magic_2 then
            self:RemoveMagic_2()
        end
    end
    -- --找找还有没有虎鲨在跟随
    -- if self.inst and self.inst.components.leader then
    --     local has_shark = false
    --     for k, v in pairs(self.inst.components.leader.followers) do
    --         if k and k.prefab == "stella_tigershark" or k.prefab == "stella_sharkitten" then
    --             has_shark = true
    --             break
    --         end
    --     end
    --     if not has_shark then
    --         self.magic_3 = false
    --     end
    -- end
end

return stella_wheel
