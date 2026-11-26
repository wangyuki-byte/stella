local floorAssets =
{
    Asset("ANIM", "anim/pisohamlet.zip"), --地板
}

local function OnPlayerNear(inst, doer)
    doer.mynetvarCameraMode:set(4)
    doer.ptribe_inHouse = true
end

local function OnPlayerFar(inst, doer)
    doer.mynetvarCameraMode:set(3)
    doer.ptribe_inHouse = false
end

local function OnSave(inst, data)
    data.initData = inst.initData
end


local function OnLoad(inst, data)
    if data == nil then return end

    if data.initData then
        inst.initData = data.initData
        TheWorld.components.stella_InteriorSpawner:InitHouseInteriorPrefab(inst, inst.initData)
    end
end

local function floorFn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("pisohamlet")
    inst.AnimState:SetBuild("pisohamlet")
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetLayer(LAYER_BACKGROUND)
    inst.AnimState:SetSortOrder(5)
    inst.AnimState:SetScale(4.5, 4.5, 4.5)
    inst.AnimState:PlayAnimation("noise_woodfloor")

    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")
    inst:AddTag("hamlet_housefloor")
    inst:AddTag("shadecanopy") --附近不会有月亮雨石头掉下来

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("sanityaura")
    inst.components.sanityaura.aura = TUNING.SANITYAURA_SMALL
    local dis = TheWorld.components.stella_InteriorSpawner:GetDis()
    inst.components.sanityaura.max_distsq = dis * dis

    -- 玩家可能通过其他手段进入和离开房间，我不能通过开关门来判断，只能用这个组件
    inst:AddComponent("playerprox")
    inst.components.playerprox:SetTargetMode(inst.components.playerprox.TargetModes.AllPlayers)
    inst.components.playerprox:SetDist(dis, dis)
    inst.components.playerprox:SetOnPlayerNear(OnPlayerNear)
    inst.components.playerprox:SetOnPlayerFar(OnPlayerFar)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    return inst
end

----------------------------------------------------------------------------------------------------
local wallAssets = {
    Asset("ANIM", "anim/wallhamletcity1.zip")
}

local function wall_common()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddNetwork()
    inst.entity:AddAnimState()

    inst.AnimState:SetBank("wallhamletcity")
    inst.AnimState:SetBuild("wallhamletcity1")
    inst.AnimState:PlayAnimation("shop_wall_woodwall", true)
    inst.AnimState:SetLayer(LAYER_WORLD_BACKGROUND)
    inst.AnimState:SetScale(2.8, 2.8, 2.8)

    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")
    inst:AddTag("hamlet_housewall")


    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    return inst
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.Light:SetFalloff(1)
    inst.Light:SetIntensity(0.4)
    inst.Light:SetRadius(10)
    inst.Light:Enable(true)
    inst.Light:SetColour(1, 1, 1)

    inst.entity:SetPristine()
    return inst
end

return
-- 地板
    Prefab("stella_hamlet_interior_floor", floorFn, floorAssets, prefabs),
    -- 墙壁
    Prefab("stella_wallinteriorplayerhouse", wall_common, wallAssets, prefabs),
    Prefab("stella_interior_light", fn)
