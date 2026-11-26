local Layout=require("stella_house/layout")
local assets={
    Asset("ANIM","anim/stella_house_interior.zip"),
    Asset("ANIM","anim/stella_house_floor_parlour.zip"),
    Asset("ANIM","anim/stella_house_floor_bedroom.zip"),
    Asset("ANIM","anim/stella_house_floor_kitchen.zip"),
    Asset("ANIM","anim/stella_house_floor_garden.zip"),
    Asset("ANIM","anim/stella_house_floor_storage.zip"),
    Asset("ANIM","anim/stella_house_floor_laboratory.zip"),
    Asset("ANIM","anim/stella_house_floor_library.zip"),
    Asset("ANIM","anim/stella_house_shell_parlour.zip"),
    Asset("ANIM","anim/stella_house_shell_bedroom.zip"),
    Asset("ANIM","anim/stella_house_shell_kitchen.zip"),
    Asset("ANIM","anim/stella_house_shell_garden.zip"),
    Asset("ANIM","anim/stella_house_shell_storage.zip"),
    Asset("ANIM","anim/stella_house_shell_laboratory.zip"),
    Asset("ANIM","anim/stella_house_shell_library.zip"),
}
local prefabs={"stella_house_barrier","stella_house_door","stella_house_panel","stella_house_decor",
    "dragonflychest","researchlab","researchlab2","researchlab4","cookpot","stella_cookpot","icebox","pottedfern"}
local function Visual(inst,bank,animation,x,z,layer)
    local ent=CreateEntity()
    ent.entity:AddTransform();ent.entity:AddAnimState();ent.entity:SetParent(inst.entity)
    ent:AddTag("FX");ent:AddTag("NOCLICK");ent:AddTag("NOBLOCK");ent:AddTag("stella_house_wall")
    ent.persists=false
    ent.AnimState:SetBank(bank);ent.AnimState:SetBuild(bank);ent.AnimState:PlayAnimation(animation,true)
    ent.AnimState:SetLayer(layer or LAYER_WORLD_BACKGROUND)
    ent.AnimState:SetMultColour(Layout.ART_BRIGHTNESS,Layout.ART_BRIGHTNESS,Layout.ART_BRIGHTNESS,1)
    ent.Transform:SetPosition(x,0,z)
    inst._visuals[#inst._visuals+1]=ent
    return ent
end
local function Appearance(inst)
    if not inst._stella_initialized then return end
    local i=inst._stella_roomkind:value()
    local spec=Layout.ROOMS[i]
    if not spec then return end
    TheWorld._stella_house_rooms=TheWorld._stella_house_rooms or {}
    TheWorld._stella_house_rooms[inst]=true
    inst._stella_roomindex=i
    inst.AnimState:SetMultColour(Layout.ART_BRIGHTNESS,Layout.ART_BRIGHTNESS,Layout.ART_BRIGHTNESS,1)
    inst.AnimState:SetBank("stella_house_floor_"..spec.key)
    inst.AnimState:SetBuild("stella_house_floor_"..spec.key)
    inst.AnimState:PlayAnimation("floor_"..spec.key,true)
    if inst._appearance==i then return end
    inst._appearance=i
    for _,v in ipairs(inst._visuals) do if v:IsValid() then v:Remove() end end
    inst._visuals={}
    inst.wall=Visual(inst,"stella_house_shell_"..spec.key,"shell",0,0)
    inst.wall.AnimState:SetFinalOffset(1)
    Visual(inst,"stella_house_interior",spec.chandelier.style,spec.chandelier.x,spec.chandelier.z,LAYER_WORLD)
    -- Corner columns are baked into the projection-correct shell with the walls.
end
local function Initialize(inst)
    if not inst:IsValid() then return end
    local world=TheWorld
    inst._stella_initialized=true
    Appearance(inst)
    if not world.ismastersim then return end
    if world.components.stella_housemanager then world.components.stella_housemanager:RegisterRoom(inst) end
    if inst._barriers then return end
    inst._barriers={}
    local x,_,z=inst.Transform:GetWorldPosition()
    local hx,hz=Layout.Size(inst._stella_roomindex)
    local function Barrier(dx,dz)
        local ent=SpawnPrefab("stella_house_barrier")
        if ent then ent:Configure(1,inst._stella_roomindex);ent.Transform:SetPosition(x+dx,0,z+dz);inst._barriers[#inst._barriers+1]=ent end
    end
    local nx,nz=math.ceil(hx*2/1.1),math.ceil(hz*2/1.1)
    for j=0,nx do local dx=-hx+2*hx*j/nx;Barrier(dx,-hz);Barrier(dx,hz) end
    for j=1,nz-1 do local dz=-hz+2*hz*j/nz;Barrier(-hx,dz);Barrier(hx,dz) end
end
local function Configure(inst,id,i)
    if type(i)~="number" or not Layout.ROOMS[i] then return false end
    inst._stella_houseid=id;inst._stella_roomindex=i;inst._stella_roomkind:set(i)
    Appearance(inst);return true
end
local function OnRemove(inst)
    if TheWorld and TheWorld._stella_house_rooms then TheWorld._stella_house_rooms[inst]=nil end
    for _,ent in ipairs(inst._visuals) do if ent:IsValid() then ent:Remove() end end
    for _,ent in ipairs(inst._barriers or {}) do if ent:IsValid() then ent:Remove() end end
end
local function fn()
    local inst=CreateEntity()
    inst.entity:AddTransform();inst.entity:AddAnimState();inst.entity:AddLight();inst.entity:AddNetwork()
    inst:AddTag("NOCLICK");inst:AddTag("NOBLOCK");inst:AddTag("stella_house_room");inst:AddTag("shadecanopy");inst:AddTag("lightningblocker")
    inst.AnimState:SetBank("stella_house_floor_parlour");inst.AnimState:SetBuild("stella_house_floor_parlour")
    inst.AnimState:PlayAnimation("floor_parlour",true)
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround);inst.AnimState:SetLayer(LAYER_WORLD_BACKGROUND)
    inst.AnimState:SetFinalOffset(-2)
    inst.AnimState:SetMultColour(Layout.ART_BRIGHTNESS,Layout.ART_BRIGHTNESS,Layout.ART_BRIGHTNESS,0)
    inst.Light:SetRadius(Layout.RADIUS+7);inst.Light:SetFalloff(.75);inst.Light:SetIntensity(.35)
    inst.Light:SetColour(1,.95,.92);inst.Light:Enable(true)
    inst._visuals={}
    inst._stella_roomkind=net_tinybyte(inst.GUID,"stella_house_room.kind","stella_houseroomkinddirty")
    -- Room 1 may emit no dirty event, so both ends need the same pristine default.
    inst._stella_roomkind:set(1)
    inst:ListenForEvent("stella_houseroomkinddirty",Appearance)
    inst:ListenForEvent("onremove",OnRemove)
    inst.entity:SetPristine()
    inst:DoTaskInTime(0,Initialize)
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent("lightningblocker");inst.components.lightningblocker:SetBlockRange(Layout.RADIUS+10)
    inst._stella_layoutversion=Layout.VERSION;inst._stella_seeded_basics={}
    inst.Configure=Configure
    inst.OnSave=function(ent,data)
        data.house_id=ent._stella_houseid;data.room_index=ent._stella_roomindex
        data.layout_version=ent._stella_layoutversion;data.seed_version=ent._stella_seedversion
        data.seeded_basics=ent._stella_seeded_basics
    end
    inst.OnLoad=function(ent,data)
        if data then
            ent._stella_layoutversion=data.layout_version or 1
            ent._stella_seedversion=data.seed_version
            ent._stella_seeded_basics=data.seeded_basics or {}
            Configure(ent,data.house_id,data.room_index)
        end
    end
    return inst
end
return Prefab("stella_house_room",fn,assets,prefabs)
