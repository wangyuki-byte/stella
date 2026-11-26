local HourglassHolder = Class(function(self, inst)
    self.inst = inst
    self.stored_shark_data = nil
    self.shark_prefab = nil
    self.has_shark = nil
    self.stored_container_items = nil
    self.stored_shark_health = nil
    self.shark_guid = nil -- 新增，用于保存虎鲨的GUID
end)


function HourglassHolder:InitDefault()
    if not self:HasShark() then
        self.stored_shark_data = { days = 0, is_grown = false }
        self.shark_prefab = "stella_sharkitten"
        self.has_shark = true
        self.inst:AddTag("hourglass_has_shark")
    end
end

function HourglassHolder:HasShark()
    return self.has_shark == true
end

function HourglassHolder:StoreShark(shark, doer)
    if self:HasShark() then return false end
    if shark and shark:IsValid() and (shark.prefab == "stella_sharkitten" or shark.prefab == "stella_tigershark") then
        if (shark.stella_owner and shark.stella_owner == doer) or
            (shark.components.follower and shark.components.follower.leader == doer) then
            -- 正常存储
            if shark.components.stella_sharkittengrowth then
                self.stored_shark_data = shark.components.stella_sharkittengrowth:OnSave()
            else
                self.stored_shark_data = nil
            end
            if shark.components.health then
                self.stored_shark_health = shark.components.health:GetPercent()
            else
                self.stored_shark_health = nil
            end
            self.shark_prefab = shark.prefab
            self.has_shark = true
            self.inst:AddTag("hourglass_has_shark")
            if shark:IsValid() then
                SpawnPrefab("statue_transition").Transform:SetPosition(shark.Transform:GetWorldPosition())
            end
            if shark.components.container then
                self.stored_container_items = shark.components.container:OnSave()
            else
                self.stored_container_items = nil
            end
            shark:Remove()
            if doer and doer.prefab == "stella" then
                doer.shark = nil
            end
            return true
        end
    end
    return false
end

local SECONDS_PER_DAY = TUNING.TOTAL_DAY_TIME or 480

function HourglassHolder:ReleaseShark(pos, doer)
    if not self:HasShark() then return nil end
    if self.shark_prefab then
        local shark = SpawnPrefab(self.shark_prefab)
        if doer and doer.prefab == "stella" then
            doer.shark = shark
        end
        if shark then
            shark.Transform:SetPosition(pos:Get())
            SpawnPrefab("statue_transition_2").Transform:SetPosition(pos:Get())
            if shark and shark:IsValid() and shark.components.follower and doer then
                shark.components.follower:SetLeader(doer)
                shark.components.follower:AddLoyaltyTime(63999)
            end
            shark.stella_owner = doer
            shark:AddTag("stella_owned_shark")
            if shark.components.stella_sharkittengrowth and self.stored_shark_data then
                shark.components.stella_sharkittengrowth:OnLoad(self.stored_shark_data)
            end
            if shark.components.health and self.stored_shark_health then
                shark.components.health:SetPercent(self.stored_shark_health)
                self.stored_shark_health = nil
            end
            if shark.components.container and self.stored_container_items then
                shark.components.container:OnLoad(self.stored_container_items)
                self.stored_container_items = nil
            end
            self.stored_shark_data = nil
            self.shark_prefab = nil
            self.has_shark = false
            self.inst:RemoveTag("hourglass_has_shark")
            return shark
        end
    end
    return nil
end

function HourglassHolder:TryStoreNearbyShark(doer, radius)
    radius = radius or 20
    local x, y, z = doer.Transform:GetWorldPosition()
    local sharks = TheSim:FindEntities(x, y, z, radius, { "_combat" }, { "INLIMBO" })
    for _, shark in ipairs(sharks) do
        if (shark.prefab == "stella_sharkitten" or shark.prefab == "stella_tigershark") then
            if self:StoreShark(shark, doer) then
                return true
            end
        end
    end
    return false
end

function HourglassHolder:OnSave()
    return {
        stored_shark_data = self.stored_shark_data,
        shark_prefab = self.shark_prefab,
        has_shark = self.has_shark,
        stored_container_items = self.stored_container_items,
        stored_shark_health = self.stored_shark_health,
    }
end

function HourglassHolder:OnLoad(data)
    if data then
        self.stored_shark_data = data.stored_shark_data
        self.shark_prefab = data.shark_prefab
        self.has_shark = data.has_shark
        self.stored_container_items = data.stored_container_items
        self.stored_shark_health = data.stored_shark_health
        if self.has_shark then
            self.inst:AddTag("hourglass_has_shark")
        else
            self.inst:RemoveTag("hourglass_has_shark")
        end
    end
end

return HourglassHolder
