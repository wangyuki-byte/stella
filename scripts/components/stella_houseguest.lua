local Guest=Class(function(self,inst)
    self.inst=inst
    self.origin=nil
    self.pending_room=nil
    self.pending_exit=nil
end)
function Guest:SetEntrance(house)
    local x,_,z=house.Transform:GetWorldPosition()
    self.origin={id=house._stella_houseid,shard=tostring(TheShard:GetShardId()),x=x,z=z}
end
function Guest:FinishArrival()
    local manager=TheWorld.components.stella_housemanager
    if not manager or manager._initializing then return false end
    if self.pending_exit and self.origin and tostring(TheShard:GetShardId())==self.origin.shard then
        local ok=manager:Exit(self.inst)
        if ok then self.pending_exit=nil;self.pending_room=nil end
        return ok
    elseif self.pending_room and manager:IsSuiteWorld() then
        local ok=manager:GoToRoom(self.inst,self.pending_room)
        if ok then self.pending_room=nil;self.pending_exit=nil end
        return ok
    end
    return true
end
function Guest:OnSave()
    return {origin=self.origin,pending_room=self.pending_room,pending_exit=self.pending_exit}
end
function Guest:OnLoad(data)
    if not data then return end
    local origin=data.origin
    if type(origin)=="table" and type(origin.id)=="number" and type(origin.shard)=="string"
        and type(origin.x)=="number" and type(origin.z)=="number" then self.origin=origin end
    if type(data.pending_room)=="number" and data.pending_room>=1 and data.pending_room<=7 then
        self.pending_room=math.floor(data.pending_room)
    end
    self.pending_exit=data.pending_exit==true or nil
    if self.pending_room or self.pending_exit then
        local retries=0
        self._arrivaltask=self.inst:DoPeriodicTask(.5,function()
            retries=retries+1
            if self:FinishArrival() or retries>=30 then
                self._arrivaltask:Cancel();self._arrivaltask=nil
            end
        end, .5)
    end
end
function Guest:OnRemoveFromEntity()
    if self._arrivaltask then self._arrivaltask:Cancel();self._arrivaltask=nil end
end
return Guest
