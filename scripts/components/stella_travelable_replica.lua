local stella_travelable = Class(function(self, inst)
    self.inst = inst

    self._infos = net_string(inst.GUID, "stella_travelable._infos")

    self.screen = nil
    self.opentask = nil

    if TheWorld.ismastersim then
        self.classified = SpawnPrefab("stella_travelable_classified")
        self.classified.entity:SetParent(inst.entity)
    else
        if self.classified == nil and inst.stella_travelable_classified ~= nil then
            self.classified = inst.stella_travelable_classified
            inst.stella_travelable_classified.OnRemoveEntity = nil
            inst.stella_travelable_classified = nil
            self:AttachClassified(self.classified)
        end
    end
end)

--------------------------------------------------------------------------

function stella_travelable:OnRemoveFromEntity()
    if self.classified ~= nil then
        if TheWorld.ismastersim then
            self.classified:Remove()
            self.classified = nil
        else
            self.classified._parent = nil
            self.inst:RemoveEventCallback("onremove", self.ondetachclassified,
                self.classified)
            self:DetachClassified()
        end
    end
end

stella_travelable.OnRemoveEntity = stella_travelable.OnRemoveFromEntity

--------------------------------------------------------------------------
-- Client triggers writing based on receiving access to classified data
--------------------------------------------------------------------------

local function BeginSkinTravel(inst, self)
    self.opentask = nil
    self:BeginSkinTravel(ThePlayer)
end

function stella_travelable:AttachClassified(classified)
    self.classified = classified

    self.ondetachclassified = function() self:DetachClassified() end
    self.inst:ListenForEvent("onremove", self.ondetachclassified, classified)

    self.opentask = self.inst:DoTaskInTime(0, BeginSkinTravel, self)
end

function stella_travelable:DetachClassified()
    self.classified = nil
    self.ondetachclassified = nil
    self:EndSkinTravel()
end

--------------------------------------------------------------------------
-- Common interface
--------------------------------------------------------------------------

function stella_travelable:BeginSkinTravel(skintraveller)
    if self.inst.components.stella_travelable ~= nil then
        if self.opentask ~= nil then
            self.opentask:Cancel()
            self.opentask = nil
        end
        self.inst.components.stella_travelable:BeginSkinTravel(skintraveller)
    elseif self.classified ~= nil and self.opentask == nil and skintraveller ~= nil and
        skintraveller == ThePlayer then
        if skintraveller.HUD == nil then
            -- abort
        else -- if not busy...
            self.screen = skintraveller.HUD:Showstella_travelable_screen(self.inst)
        end
    end
end

function stella_travelable:SkinTravel(skintraveller, index)
    if self.inst.components.stella_travelable ~= nil then
        self.inst.components.stella_travelable:SkinTravel(skintraveller, index)
    elseif self.classified ~= nil and skintraveller == ThePlayer then
        SendModRPCToServer(MOD_RPC.STELLATravel.stellaTravel, self.inst, index)
    end
end

function stella_travelable:EndSkinTravel()
    if self.opentask ~= nil then
        self.opentask:Cancel()
        self.opentask = nil
    end
    if self.inst.components.stella_travelable ~= nil then
        self.inst.components.stella_travelable:EndSkinTravel()
    elseif self.screen ~= nil then
        if ThePlayer ~= nil and ThePlayer.HUD ~= nil then
            ThePlayer.HUD:Closestella_travelable_screen()
        elseif self.screen.inst:IsValid() then
            -- Should not have screen and no skintraveller, but just in case...
            self.screen:Kill()
        end
        self.screen = nil
    end
end

function stella_travelable:SetSkinTraveller(skintraveller)
    self.classified.Network:SetClassifiedTarget(skintraveller or self.inst)
    if self.inst.components.stella_travelable == nil then
        -- Should only reach here during stella_travelable construction
        assert(skintraveller == nil)
    end
end

function stella_travelable:SetDestInfos(infos)
    -- net_string 超过约 64KB 会在原生序列化层溢出崩溃；传送点过多时跳过同步而非崩溃
    if infos ~= nil and #infos > 60000 then
        print("[stella] travelable infos 过大 (" .. #infos .. " bytes)，跳过本次同步以避免 netvar 溢出")
        return
    end
    self._infos:set(infos)
end

function stella_travelable:GetDestInfos()
    return self._infos:value()
end

return stella_travelable
