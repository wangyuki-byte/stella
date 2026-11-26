-- 独立编译的手绘星系特效；伤害仍由服务器结算。
local assets={}
for _,name in ipairs({"stella_starblade","stella_starblade_trail","stella_starfall_circle",
    "stella_starburst","stella_star_meteor","stella_crown_shard","stella_eternal_core"}) do
    assets[#assets+1]=Asset("ANIM","anim/"..name..".zip")
end
local function Base(bank,anim)
    local inst=CreateEntity()
    inst.entity:AddTransform();inst.entity:AddAnimState();inst.entity:AddNetwork()
    inst:AddTag("FX");inst:AddTag("NOCLICK");inst:AddTag("NOBLOCK")
    inst.persists=false;inst.entity:SetCanSleep(false)
    inst.AnimState:SetBank(bank);inst.AnimState:SetBuild(bank);inst.AnimState:PlayAnimation(anim,true)
    inst.AnimState:SetLightOverride(.65)
    inst.AnimState:SetMultColour(1,1,1,1)
    return inst
end
local function Ring()
    local inst=Base("stella_starfall_circle","idle")
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetLayer(LAYER_BACKGROUND);inst.AnimState:SetSortOrder(3)
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst.SetScale=function(fx,scale,life)
        fx.Transform:SetScale(scale,scale,scale)
        local t=0
        fx:DoPeriodicTask(.05,function()
            t=t+.05
            local s=scale*(.6+.4*math.min(1,t/life))
            fx.Transform:SetScale(s,s,s);fx.Transform:SetRotation(t*60)
            fx.AnimState:SetMultColour(1,1,1,math.max(0,1-t/life))
        end)
        fx:DoTaskInTime(life,fx.Remove)
    end
    inst:DoTaskInTime(8,inst.Remove)
    return inst
end
local function Trail(x,y,z,rotation)
    local fx=CreateEntity()
    fx.entity:AddTransform();fx.entity:AddAnimState()
    fx:AddTag("FX");fx:AddTag("NOCLICK");fx.persists=false
    fx.Transform:SetPosition(x,y,z);fx.Transform:SetRotation(rotation)
    fx.AnimState:SetBank("stella_starblade_trail");fx.AnimState:SetBuild("stella_starblade_trail")
    fx.AnimState:PlayAnimation("idle1");fx.AnimState:SetLightOverride(.65)
    fx.AnimState:SetMultColour(1,1,1,.75)
    fx:ListenForEvent("animover",fx.Remove);fx:DoTaskInTime(.6,fx.Remove)
end
local function Blade()
    local inst=Base("stella_starblade","idle")
    inst.Transform:SetScale(1.5,1.5,1.5)
    inst.entity:SetPristine()
    if not TheNet:IsDedicated() then
        inst:DoPeriodicTask(.08,function()
            local x,y,z=inst.Transform:GetWorldPosition();Trail(x,y,z,inst.Transform:GetRotation())
        end)
    end
    if not TheWorld.ismastersim then return inst end
    inst.Launch=function(fx,owner,target,index,hit)
        local p=owner:GetPosition();local angle=index*math.pi/3
        fx.Transform:SetPosition(p.x+math.cos(angle)*1.5,2,p.z+math.sin(angle)*1.5)
        local elapsed=0
        fx:DoPeriodicTask(.04,function()
            if not owner:IsValid() or owner:HasTag("playerghost") or not target:IsValid() then fx:Remove();return end
            local x,y,z=fx.Transform:GetWorldPosition();local q=target:GetPosition()
            local dx,dz=q.x-x,q.z-z;local distance=math.sqrt(dx*dx+dz*dz)
            elapsed=elapsed+.04
            if distance<1.4 or elapsed>1.5 then
                hit(target)
                local ring=SpawnPrefab("stella_talent_ring")
                if ring then ring.Transform:SetPosition(q:Get());ring:SetScale(.5,.4) end
                local burst=SpawnPrefab("stella_talent_burst")
                if burst then burst.Transform:SetPosition(q.x,.7,q.z);burst.Transform:SetScale(.55,.55,.55) end
                fx:Remove();return
            end
            local step=math.min(distance,1.5)
            fx.Transform:SetPosition(x+dx/distance*step,math.max(.6,y-.08),z+dz/distance*step)
            fx:FacePoint(q.x,.6,q.z)
        end)
    end
    inst:DoTaskInTime(3,inst.Remove)
    return inst
end
local function Meteor()
    local inst=Base("stella_star_meteor","crash")
    inst.AnimState:PlayAnimation("crash")
    inst.entity:AddSoundEmitter()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst.Fall=function(fx,pos,scale,impact)
        fx.Transform:SetPosition(pos:Get());fx.Transform:SetScale(scale,scale,scale)
        fx:DoTaskInTime(.65,function()
            impact()
            local burst=SpawnPrefab("stella_talent_burst")
            if burst then burst.Transform:SetPosition(pos:Get());burst.Transform:SetScale(scale,scale,scale) end
            fx.SoundEmitter:PlaySound("dontstarve/common/meteor_impact")
        end)
    end
    inst:DoTaskInTime(2,inst.Remove)
    return inst
end
local function Core()
    local inst=Base("stella_eternal_core","idle")
    inst.entity:AddLight();inst.Light:SetRadius(2);inst.Light:SetIntensity(.5)
    inst.Light:SetFalloff(.6);inst.Light:SetColour(.6,.5,.8);inst.Light:Enable(true)
    inst.entity:SetPristine()
    return inst
end
local function Crown()
    local inst=Base("stella_eternal_core","idle")
    inst.Transform:SetScale(.65,.65,.65)
    inst.entity:SetPristine()
    -- 冠冕碎晶在各客户端本地运动，服务器只同步载体与八秒保护时长。
    if not TheNet:IsDedicated() then
        local shards={}
        for i=1,5 do
            local shard=CreateEntity()
            shard.entity:AddTransform();shard.entity:AddAnimState();shard.entity:SetParent(inst.entity)
            shard:AddTag("FX");shard:AddTag("NOCLICK");shard.persists=false
            shard.AnimState:SetBank("stella_crown_shard");shard.AnimState:SetBuild("stella_crown_shard")
            shard.AnimState:PlayAnimation("idle",true);shard.AnimState:SetLightOverride(.65)
            shard.AnimState:SetMultColour(1,1,1,.9)
            shard.Transform:SetScale(.45,.45,.45)
            shards[i]=shard
        end
        local elapsed=0
        inst:DoPeriodicTask(.05,function()
            elapsed=elapsed+.05
            for i,shard in ipairs(shards) do
                local angle=elapsed*1.5+i*2*math.pi/5
                shard.Transform:SetPosition(math.cos(angle)*1.5,.5+math.sin(elapsed*3+i)*.15,math.sin(angle)*1.5)
            end
        end)
        inst:ListenForEvent("onremove",function()
            for _,shard in ipairs(shards) do if shard:IsValid() then shard:Remove() end end
        end)
    end
    return inst
end
local function Burst()
    local inst=Base("stella_starburst","burst")
    inst.AnimState:PlayAnimation("burst")
    inst.entity:SetPristine()
    if TheWorld.ismastersim then inst:DoTaskInTime(.4,inst.Remove) end
    return inst
end
return Prefab("stella_talent_ring",Ring,assets),Prefab("stella_talent_blade",Blade,assets,{"stella_talent_ring","stella_talent_burst"}),
    Prefab("stella_talent_meteor",Meteor,assets,{"stella_talent_burst"}),Prefab("stella_talent_corefx",Core,assets),
    Prefab("stella_talent_crownfx",Crown,assets),Prefab("stella_talent_burst",Burst,assets)
