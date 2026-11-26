local DATA=require("core_stella/data/personal_settings")
local json=require("json")
local TAGS={chef={"masterchef","professionalchef","expertchef"},bookmaker={"bookbuilder"},science={"handyperson"}}
local Settings=Class(function(self,inst)
    self.inst=inst
    self.values=DATA.Defaults("character")
    self.start_pending=false;self.start_granted=false;self.owned_tags={}
    self.requesttask=inst:DoPeriodicTask(2,function() self:RequestProfile() end)
    inst:DoTaskInTime(0,function() self:Apply();self:RequestProfile() end)
end)
function Settings:RequestProfile()
    if self.inst.userid and not self.profile_received then
        SendModRPCToClient(GetClientModRPC("stella_personalsettings","request"),self.inst.userid)
    end
end
function Settings:Apply()
    local inst=self.inst
    if inst.components.workmultiplier then
        for _,action in ipairs({ACTIONS.CHOP,ACTIONS.MINE}) do
            inst.components.workmultiplier:RemoveMultiplier(action,"stella_tools")
            inst.components.workmultiplier:AddMultiplier(action,self.values.fastwork,"stella_tools")
        end
    end
    for id,tags in pairs(TAGS) do
        for _,tag in ipairs(tags) do
            if self.values[id] then
                if not inst:HasTag(tag) then inst:AddTag(tag);self.owned_tags[tag]=true end
            elseif self.owned_tags[tag] then
                inst:RemoveTag(tag);self.owned_tags[tag]=nil
            end
        end
    end
    if inst._stella_apply_personal_settings then inst:_stella_apply_personal_settings() end
    inst:PushEvent("stella_personalsettings_dirty")
    inst:PushEvent("refreshcrafting")
end
function Settings:SendState(message)
    if self.inst.userid then
        SendModRPCToClient(GetClientModRPC("stella_personalsettings","state"),self.inst.userid,json.encode(self.values),message or "个人配置已生效。")
    end
end
function Settings:ReceiveProfile(profile)
    if type(profile)~="table" then return false end
    local character=DATA.Validate("character",profile.character)
    local starting=DATA.Validate("starting",profile.starting)
    if not character or not starting then return false end
    if not DATA.CanConfigureSteal(self.inst) then character.steal=DATA.character_by_id.steal.default end
    self.values=character;self.loadout=starting;self.profile_received=true
    if self.requesttask then self.requesttask:Cancel();self.requesttask=nil end
    self:Apply();self:GiveStartingItems();self:SendState()
    return true
end
function Settings:NewSpawn()
    if self.start_granted then return end
    self.start_pending=true
    self:GiveStartingItems();self:RequestProfile()
end
function Settings:LoadedExisting()
    if not self._loaded_data then self.start_granted=true;self.start_pending=false end
end
function Settings:GiveStartingItems()
    if not self.start_pending or self.start_granted or not self.profile_received then return false end
    local inventory=self.inst.components.inventory
    if not inventory then return false end
    local prepared={}
    for _,prefab in ipairs(DATA.StartingItems(self.loadout)) do
        local item=SpawnPrefab(prefab)
        if not item then
            for _,spawned in ipairs(prepared) do spawned:Remove() end
            self:SendState("初始物品生成失败；方案已保留，重连后重试。")
            return false
        end
        prepared[#prepared+1]=item
    end
    self.start_granted=true;self.start_pending=false
    local pos=self.inst:GetPosition()
    for _,item in ipairs(prepared) do inventory:GiveItem(item,nil,pos) end
    return true
end
function Settings:OnSave()
    return {values=self.values,start_pending=self.start_pending,start_granted=self.start_granted}
end
function Settings:OnLoad(data)
    if type(data)~="table" then return end
    self._loaded_data=true
    self.values=DATA.Validate("character",data.values) or DATA.Defaults("character")
    if not DATA.CanConfigureSteal(self.inst) then self.values.steal=DATA.character_by_id.steal.default end
    self.start_granted=data.start_granted==true
    self.start_pending=data.start_pending==true and not self.start_granted
end
function Settings:OnRemoveFromEntity()
    if self.requesttask then self.requesttask:Cancel();self.requesttask=nil end
end
return Settings
