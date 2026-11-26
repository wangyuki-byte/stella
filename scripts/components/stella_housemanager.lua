local Layout = require("stella_house/layout")

local function Valid(ent) return ent ~= nil and ent:IsValid() and ent.Transform ~= nil end
local function XZ(ent) local x,_,z=ent.Transform:GetWorldPosition();return x,z end
local function Integer(n,lo,hi) return type(n)=="number" and n==math.floor(n) and n>=lo and n<=hi end
local function Held(ent)
    return ent:HasTag("INLIMBO") or (ent.components.inventoryitem ~= nil and ent.components.inventoryitem:IsHeld())
end
local function Position(ent,x,z)
    if ent.Physics ~= nil then ent.Physics:Stop(); ent.Physics:Teleport(x,0,z)
    else ent.Transform:SetPosition(x,0,z) end
end
local function Close(ent)
    local inv=ent.components.inventory
    if inv ~= nil then
        local opened={}
        for box in pairs(inv.opencontainers or {}) do opened[#opened+1]=box end
        for _,box in ipairs(opened) do if Valid(box) and box.components.container then box.components.container:Close(ent) end end
    end
    if ent.components.container then ent.components.container:Close() end
end
local function Followers(player)
    local result,seen,inspected={},{},{}
    local add,inspect
    inspect=function(ent)
        if not Valid(ent) or inspected[ent] then return end
        inspected[ent]=true
        if ent.components.leader then for pet in pairs(ent.components.leader.followers) do add(pet,false) end end
        local inv=ent.components.inventory
        if inv then
            for _,item in pairs(inv.itemslots or {}) do inspect(item) end
            for _,item in pairs(inv.equipslots or {}) do inspect(item) end
            inspect(inv.activeitem)
        end
        if ent.components.container then for _,item in pairs(ent.components.container.slots or {}) do inspect(item) end end
    end
    add=function(ent,primary)
        if not Valid(ent) or seen[ent] or Held(ent) then return end
        if not primary and (ent:HasTag("player") or (ent.components.follower and ent.components.follower.noleashing)) then return end
        seen[ent]=true;result[#result+1]=ent;inspect(ent)
    end
    add(player,true)
    return result,seen
end
local function RoomPart(ent)
    return ent.prefab=="stella_house_room" or ent.prefab=="stella_house_barrier"
        or ent.prefab=="stella_house_door" or ent.prefab=="stella_house_panel"
        or ent:HasTag("stella_house_wall")
end

local function DecorStyle(ent)
    local style=ent._stella_style
    return style=="bed" and "rose_bed" or style=="sofa" and "couch" or style
end
local function StoredSlots(ent)
    local count=0
    for _ in pairs(ent.components.container and ent.components.container.slots or {}) do count=count+1 end
    return count
end
local function EvacuateDecor(ent,kept,point)
    local source=ent.components.container
    if not source then return true end
    source:Close()
    local slots={}
    for slot in pairs(source.slots) do slots[#slots+1]=slot end
    table.sort(slots)
    for _,slot in ipairs(slots) do
        local item=source:RemoveItemBySlot(slot,true)
        if item then
            local stored=false
            for _,target in ipairs(kept) do
                local container=target.components.container
                if container and container:GiveItem(item,nil,point,false) then stored=true;break end
            end
            if not stored then source:GiveItem(item,slot,point,false) end
        end
    end
    if next(source.slots) then source:DropEverything(point) end
    return next(source.slots)==nil
end

local Manager=Class(function(self,inst)
    self.inst=inst
    self.entrances={};self.houses=self.entrances
    self.rooms={};self.next_id=1;self.base_z=nil;self.anchors={}
    self._initializing=true;self._travelling={};self._seeding=false
    inst:DoTaskInTime(0,function() self:Reconcile() end)
end)

function Manager:IsSuiteWorld()
    return not TheShard:IsSecondary()
end
function Manager:RegisterHouse(house)
    if not Valid(house) then return nil,"INVALID_HOUSE" end
    local id=house._stella_houseid
    if not Integer(id,1,2147483647) or (Valid(self.entrances[id]) and self.entrances[id]~=house) then
        id=self.next_id;self.next_id=id+1;house._stella_houseid=id
    end
    self.next_id=math.max(self.next_id,id+1);self.entrances[id]=house
    if house.components.stella_houseportal then house.components.stella_houseportal:Configure(id,0,1) end
    return id
end
function Manager:GetHouse(id)
    if Valid(self.entrances[id]) then return self.entrances[id] end
end
function Manager:FirstHouse()
    local ids={};for id,ent in pairs(self.entrances) do if Valid(ent) then ids[#ids+1]=id end end
    table.sort(ids);return self.entrances[ids[1]]
end
function Manager:RegisterRoom(room)
    if not Valid(room) or not self:IsSuiteWorld() then return false end
    local i=room._stella_roomindex
    if not Integer(i,1,#Layout.ROOMS) then return false end
    if not Valid(self.rooms[i]) then self.rooms[i]=room end
    return true
end
function Manager:RegisterDoor() end
function Manager:RegisterDecor() end
function Manager:GetRoom(_,index)
    index=index or _
    local room=self.rooms[index]
    return Valid(room) and room or nil
end
function Manager:GetRoomAtPoint(x,z)
    for i,room in pairs(self.rooms) do
        if Valid(room) then
            local cx,_,cz=room.Transform:GetWorldPosition()
            if Layout.Contains(cx,cz,x,z,0,i) then return room end
        end
    end
end
function Manager:Move(ent,x,z,index)
    if not Valid(ent) then return end
    Close(ent)
    if ent.components.sleepingbag then ent.components.sleepingbag:DoWakeUp() end
    if ent.components.locomotor then ent.components.locomotor:Stop();ent.components.locomotor:ResetPath() end
    local data={inside=index>0,room_index=index,house_id=1,x=x,z=z}
    ent:PushEvent("stella_house_beforeteleport",data)
    Position(ent,x,z)
    ent:PushEvent("stella_house_teleported",data)
end
function Manager:SafePoint(x,z,index,actor,ignore,reserved)
    local room=index>0 and self:GetRoom(index) or nil
    local radius=actor and actor:GetPhysicsRadius(.4) or .4
    local function clear(px,pz)
        if room then
            local cx,_,cz=room.Transform:GetWorldPosition()
            if not Layout.Contains(cx,cz,px,pz,radius+.3,index) then return false end
        elseif not self.inst.Map:IsPassableAtPoint(px,0,pz) or self.inst.Map:IsPointNearHole(Vector3(px,0,pz)) then
            return false
        end
        for _,p in ipairs(reserved or {}) do if (p.x-px)^2+(p.z-pz)^2<(radius+p.r+.2)^2 then return false end end
        for _,ent in ipairs(TheSim:FindEntities(px,0,pz,radius+3,nil,{"FX","NOCLICK","NOBLOCK","INLIMBO"})) do
            if ent~=actor and not (ignore and ignore[ent]) and ent.Physics then
                local ex,_,ez=ent.Transform:GetWorldPosition()
                if (ex-px)^2+(ez-pz)^2<(radius+ent:GetPhysicsRadius(0)+.15)^2 then return false end
            end
        end
        return true
    end
    if clear(x,z) then return x,z end
    for _,r in ipairs({1.5,3,4.5,6,8,10}) do
        for step=0,15 do
            local a=step*math.pi/8;local px,pz=x+math.cos(a)*r,z+math.sin(a)*r
            if clear(px,pz) then return px,pz end
        end
    end
end

function Manager:Reconcile()
    local floors={}
    for _,ent in pairs(Ents) do
        if Valid(ent) then
            if ent.prefab=="stella_house" then self:RegisterHouse(ent)
            elseif ent.prefab=="stella_house_room" then floors[#floors+1]=ent end
        end
    end
    table.sort(floors,function(a,b)
        if (a._stella_houseid or 1)==(b._stella_houseid or 1) then return a.GUID<b.GUID end
        return (a._stella_houseid or 1)<(b._stella_houseid or 1)
    end)
    -- Adopt one suite. Old duplicate floors are merged, not silently abandoned.
    self.rooms={}
    if self:IsSuiteWorld() then
        for _,floor in ipairs(floors) do
            local i=floor._stella_roomindex
            if Integer(i,1,#Layout.ROOMS) and not self.rooms[i] then self.rooms[i]=floor end
        end
    end
    for _,floor in ipairs(floors) do
        local i=floor._stella_roomindex
        local primary=self.rooms[i]
        if primary and primary~=floor then primary._stella_seedversion=nil end
        if primary~=floor or (floor._stella_layoutversion or 1)<3 then
            local ox,_,oz=floor.Transform:GetWorldPosition()
            local outside=self:GetHouse(floor._stella_houseid) or self:FirstHouse()
            local tx,tz=ox,oz
            local destination=primary and i or 0
            if primary then tx,tz=XZ(primary)
            elseif outside then tx,tz=XZ(outside);tx=tx+3 end
            local entities=TheSim:FindEntities(ox,0,oz,29,nil,{"FX","INLIMBO"})
            for _,ent in ipairs(entities) do
                if ent~=floor and not RoomPart(ent) and ent.prefab~="stella_house" and not Held(ent) then
                    local ex,_,ez=ent.Transform:GetWorldPosition()
                    if math.abs(ex-ox)<=14 and math.abs(ez-oz)<=21 then
                        if ent:HasTag("player") and outside and ent.components.stella_houseguest then
                            ent.components.stella_houseguest:SetEntrance(outside)
                        end
                        local hx,hz=Layout.Size(i)
                        local nx,nz=ex-ox,ez-oz
                        if (floor._stella_layoutversion or 1)<3 then
                            nx,nz=nx*math.min(1,(hx-2)/13),nz*math.min(1,(hz-2)/20)
                        end
                        nx=tx+math.max(-hx+1.5,math.min(hx-1.5,nx))
                        nz=tz+math.max(-hz+1.5,math.min(hz-1.5,nz))
                        self:Move(ent,nx,nz,destination)
                        if ent.prefab=="stella_house_decor" then
                            ent._stella_houseid=1;ent._stella_roomindex=i;ent._stella_decorindex=nil
                        end
                    end
                end
            end
            for _,ent in ipairs(entities) do
                if ent~=floor and (ent.prefab=="stella_house_door" or ent.prefab=="stella_house_panel") then ent:Remove() end
            end
            if primary~=floor then floor:Remove()
            else floor._stella_houseid=1;floor._stella_layoutversion=Layout.VERSION end
        end
    end
    for i,room in pairs(self.rooms) do
        room._stella_houseid=1;room._stella_layoutversion=Layout.VERSION
        local x,_,z=room.Transform:GetWorldPosition();self.anchors[i]={x=x,z=z}
    end
    self._initializing=false
    if next(self.rooms) then self:EnsureHouse() end
end

function Manager:ChooseAnchors()
    if self.base_z then return true end
    local _,height=self.inst.Map:GetSize()
    local start=math.max(Layout.MIN_BASE_Z,(height or 0)*2+256)
    for row=0,128 do
        local base=start+row*Layout.SPACING
        local available=true
        for i=1,#Layout.ROOMS do
            if not self.anchors[i] then
                local x,z=Layout.GetRoomPosition(1,i,base)
                if #TheSim:FindEntities(x,0,z,Layout.QUERY_RADIUS+4)>0 then available=false;break end
            end
        end
        if available then self.base_z=base;return true end
    end
    return false
end
function Manager:EnsureHouse(house)
    if house then self:RegisterHouse(house) end
    if self._initializing then return false,"LOADING" end
    if not self:IsSuiteWorld() then return false,"SUITE_ON_MASTER" end
    if self._seeding then return false,"BUSY" end
    if not self:ChooseAnchors() then return false,"SPACE_OCCUPIED" end
    self._seeding=true
    local ok,error=pcall(function()
        for i,spec in ipairs(Layout.ROOMS) do
            local room=self:GetRoom(i)
            if not room then
                local x,z=Layout.GetRoomPosition(1,i,self.base_z)
                if self.anchors[i] then x,z=self.anchors[i].x,self.anchors[i].z
                else
                    local attempts=0
                    while #TheSim:FindEntities(x,0,z,Layout.QUERY_RADIUS+4)>0 do
                        attempts=attempts+1;assert(attempts<128,"no vacant suite position")
                        z=z+Layout.SPACING
                    end
                end
                room=assert(SpawnPrefab("stella_house_room"),"room prefab unavailable")
                room.Transform:SetPosition(x,0,z);room:Configure(1,i)
                self.rooms[i]=room;self.anchors[i]={x=x,z=z}
            end
            self:SeedRoom(room,spec,i)
        end
    end)
    self._seeding=false
    if not ok then print("[Stella house] "..tostring(error));return false,"SPAWN_FAILED" end
    return true
end
function Manager:ArrangeDecor(room,spec,i,existing)
    local cx,cz=XZ(room)
    local owned,used,kept={},{},{}
    for _,ent in ipairs(existing) do
        if Valid(ent) and ent.prefab=="stella_house_decor" and ent._stella_houseid
            and ent._stella_roomindex==i then owned[#owned+1]=ent end
    end
    table.sort(owned,function(a,b) return a.GUID<b.GUID end)
    for slot,p in ipairs(spec.decor) do
        local ent,score
        for _,candidate in ipairs(owned) do
            if not used[candidate] and DecorStyle(candidate)==p.style then
                local rank=StoredSlots(candidate)*10+(candidate._stella_slot=="decor"..slot and 1 or 0)
                if score==nil or rank>score then ent,score=candidate,rank end
            end
        end
        if not ent then
            ent=assert(SpawnPrefab("stella_house_decor"));assert(ent:SetStyle(p.style))
        end
        ent:Configure(1,i,slot);ent._stella_slot="decor"..slot
        self:Move(ent,cx+p.x,cz+p.z,i)
        used[ent]=true;kept[#kept+1]=ent
    end
    local point=Vector3(cx+spec.spawn.x,0,cz+spec.spawn.z)
    for _,ent in ipairs(owned) do
        if not used[ent] and EvacuateDecor(ent,kept,point) then
            if ent.components.sleepingbag then ent.components.sleepingbag:DoWakeUp() end
            ent:Remove()
        end
    end
end
function Manager:SeedRoom(room,spec,i)
    local cx,_,cz=room.Transform:GetWorldPosition()
    local existing=TheSim:FindEntities(cx,0,cz,Layout.QUERY_RADIUS)
    local function find(prefab,slot)
        for _,ent in ipairs(existing) do
            if ent.prefab==prefab and ent._stella_roomindex==i and ent._stella_slot==slot then return ent end
        end
    end
    for slot,p in ipairs(spec.doors) do
        local target=Layout.GetDoorTarget(i,slot)
        local ent=find("stella_house_door","door"..slot)
        if not ent then
            for _,candidate in ipairs(existing) do
                if candidate.prefab=="stella_house_door" and candidate._stella_source_room==i and candidate._stella_target_room==target then ent=candidate;break end
            end
        end
        if not ent then ent=assert(SpawnPrefab("stella_house_door")) end
        ent._stella_slot="door"..slot;ent.Transform:SetPosition(cx+p.x,0,cz+p.z);ent:Configure(1,i,target)
    end
    local panel=find("stella_house_panel","panel")
    if not panel then panel=assert(SpawnPrefab("stella_house_panel")) end
    panel._stella_slot="panel";panel:Configure(i);panel.Transform:SetPosition(cx+spec.panel.x,0,cz+spec.panel.z)
    if room._stella_seedversion==Layout.VERSION then return end
    self:ArrangeDecor(room,spec,i,existing)
    for slot,p in ipairs(spec.basics or {}) do
        local key=p.key or slot
        local seeded=room._stella_seeded_basics[key]
            or (p.legacy_slot and room._stella_seeded_basics[p.legacy_slot])
        if not seeded then
            local ent=assert(SpawnPrefab(p.prefab),p.prefab)
            ent.Transform:SetPosition(cx+p.x,0,cz+p.z)
        end
        room._stella_seeded_basics[key]=true
    end
    room._stella_seedversion=Layout.VERSION
end

function Manager:CheckPlayer(player)
    if not Valid(player) or not player:HasTag("player") or Held(player) then return false,"INVALID_DOER" end
    if self._travelling[player] then return false,"BUSY" end
    if player.components.rider and player.components.rider:IsRiding() then return false,"RIDING" end
    return true
end
function Manager:CanTravel(portal,player)
    if self._initializing then return false,"LOADING" end
    local ok,reason=self:CheckPlayer(player);if not ok then return false,reason end
    if not Valid(portal) or not portal.components.stella_houseportal then return false,"INVALID_PORTAL" end
    local x,_,z=player.Transform:GetWorldPosition();local px,_,pz=portal.Transform:GetWorldPosition()
    if (x-px)^2+(z-pz)^2>16 then return false,"TOO_FAR" end
    if portal.prefab=="stella_house" then return self:GetRoomAtPoint(x,z)==nil end
    local room=self:GetRoomAtPoint(x,z)
    if not room or room._stella_roomindex~=portal._stella_source_room then return false,"WRONG_ROOM" end
    return true
end
function Manager:SendAcross(player,worldid)
    if not Shard_IsWorldAvailable(worldid) then return false,"SHARD_UNAVAILABLE" end
    Close(player)
    self.inst:PushEvent("ms_playerdespawnandmigrate",{player=player,worldid=worldid,portalid=1})
    return true
end
function Manager:Travel(portal,player)
    local ok,reason=self:CanTravel(portal,player);if not ok then return false,reason end
    if portal.prefab=="stella_house" then
        self:RegisterHouse(portal)
        local guest=player.components.stella_houseguest
        if not guest then return false,"INVALID_DOER" end
        guest:SetEntrance(portal)
        if not self:IsSuiteWorld() then
            guest.pending_room=1
            local sent,why=self:SendAcross(player,SHARDID.MASTER)
            if not sent then guest.pending_room=nil end
            return sent,why
        end
        return self:GoToRoom(player,1)
    end
    return self:GoToRoom(player,portal._stella_target_room)
end
function Manager:GoToRoom(player,index)
    if not Integer(index,0,#Layout.ROOMS) then return false,"INVALID_ROOM" end
    local ok,reason=self:CheckPlayer(player);if not ok then return false,reason end
    if index==0 then return self:Exit(player) end
    ok,reason=self:EnsureHouse();if not ok then return false,reason end
    local room=self:GetRoom(index);local x,_,z=room.Transform:GetWorldPosition()
    local point=Layout.ROOMS[index].spawn
    return self:MoveGroup(player,x+point.x,z+point.z,index)
end
function Manager:MoveGroup(player,x,z,index)
    local group,ignore=Followers(player)
    local plan,reserved={},{}
    for _,ent in ipairs(group) do
        local px,pz=self:SafePoint(x,z,index,ent,ignore,reserved)
        if not px then return false,"NO_SAFE_ARRIVAL" end
        plan[#plan+1]={ent=ent,x=px,z=pz};reserved[#reserved+1]={x=px,z=pz,r=ent:GetPhysicsRadius(.4)}
    end
    self._travelling[player]=true
    local originals={}
    local ok,error=pcall(function()
        for _,p in ipairs(plan) do
            local ox,_,oz=p.ent.Transform:GetWorldPosition();local oldroom=self:GetRoomAtPoint(ox,oz)
            originals[#originals+1]={ent=p.ent,x=ox,z=oz,index=oldroom and oldroom._stella_roomindex or 0}
            self:Move(p.ent,p.x,p.z,index)
        end
    end)
    self._travelling[player]=nil
    if not ok then
        for _,p in ipairs(originals) do if Valid(p.ent) then pcall(self.Move,self,p.ent,p.x,p.z,p.index) end end
        print("[Stella house travel] "..tostring(error));return false,"TELEPORT_FAILED"
    end
    player._stella_house_menu=nil
    return true
end
function Manager:Exit(player)
    local guest=player.components.stella_houseguest
    local origin=guest and guest.origin or nil
    if origin and tostring(origin.shard)~=tostring(TheShard:GetShardId()) then
        guest.pending_exit=true
        local ok,why=self:SendAcross(player,origin.shard)
        if not ok then guest.pending_exit=nil end
        return ok,why
    end
    local house
    if origin then house=self:GetHouse(origin.id) else house=self:FirstHouse() end
    local x,z
    if house then x,z=XZ(house);x=x+3
    elseif origin then x,z=origin.x+3,origin.z
    else return false,"NO_ENTRANCE" end
    return self:MoveGroup(player,x,z,0)
end
function Manager:OpenPanel(panel,player)
    local ok,why=self:CheckPanel(panel,player);if not ok then return false,why end
    player._stella_house_menu={panel=panel,expires=GetTime()+90}
    SendModRPCToClient(GetClientModRPC("stella_house","open"),player.userid,panel)
    return true
end
function Manager:CheckPanel(panel,player)
    if not Valid(panel) or panel.prefab~="stella_house_panel" then return false,"INVALID_PANEL" end
    local ok,why=self:CheckPlayer(player);if not ok then return false,why end
    local x,_,z=player.Transform:GetWorldPosition();local px,_,pz=panel.Transform:GetWorldPosition()
    local room=self:GetRoomAtPoint(x,z)
    if not room or room._stella_roomindex~=panel._stella_roomindex
        or self:GetRoomAtPoint(px,pz)~=room then return false,"WRONG_ROOM" end
    return true
end
function Manager:SelectRoom(panel,player,index)
    local session=player._stella_house_menu
    if not session or session.panel~=panel or session.expires<GetTime() then return false,"MENU_CLOSED" end
    local ok,why=self:CheckPanel(panel,player);if not ok then return false,why end
    return self:GoToRoom(player,index)
end
function Manager:DestroyHouse(house)
    -- Entrances do not own the suite. Even the last entrance cannot erase storage
    -- or strand other players: their saved personal origin remains usable.
    if house and self.entrances[house._stella_houseid]==house then self.entrances[house._stella_houseid]=nil end
    return true
end
function Manager:OnSave()
    local data={version=3,next_id=self.next_id,base_z=self.base_z,anchors=self.anchors,entrances={},rooms={}}
    local refs={}
    for id,ent in pairs(self.entrances) do if Valid(ent) then data.entrances[id]=ent.GUID;refs[#refs+1]=ent.GUID end end
    for i,room in pairs(self.rooms) do if Valid(room) then data.rooms[i]=room.GUID;refs[#refs+1]=room.GUID end end
    return data,refs
end
function Manager:OnLoad(data)
    if data then
        self.next_id=data.next_id or 1;self.base_z=data.base_z
        if data.version==3 then self.anchors=data.anchors or {} end
    end
end
function Manager:LoadPostPass(newents,data)
    if not data or data.version~=3 then return end
    for id,guid in pairs(data.entrances or {}) do
        local record=newents[guid]
        if record and Valid(record.entity) then record.entity._stella_houseid=tonumber(id);self:RegisterHouse(record.entity) end
    end
    for i,guid in pairs(data.rooms or {}) do
        local record=newents[guid]
        if record and Valid(record.entity) then self.rooms[tonumber(i)]=record.entity end
    end
end
return Manager
