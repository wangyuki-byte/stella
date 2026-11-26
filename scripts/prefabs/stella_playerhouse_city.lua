local assets =
{
    Asset("ANIM", "anim/pig_house_sale.zip"),
    Asset("ANIM", "anim/player_small_house1.zip"),
    Asset("ANIM", "anim/player_large_house1.zip"),
}

local function onhammered(inst, worker)
    if inst:HasTag("fire") and inst.components.burnable then
        inst.components.burnable:Extinguish()
    end

    local pos = inst:GetPosition()
    SpawnPrefab("collapse_big").Transform:SetPosition(pos:Get())
    TheWorld.components.stella_InteriorSpawner:OnHouseDestroy(inst, worker)
    inst.components.stella_HamletDoor:SetCenterPos(nil)
    inst:Remove()
end

local function onhit(inst, worker)
    if not inst:HasTag("burnt") then
        inst.AnimState:PlayAnimation("hit")
        inst.AnimState:PushAnimation("idle")
    end
end

local function onbuilt(inst)
    inst.AnimState:PlayAnimation("place")
    -- inst.SoundEmitter:PlaySound("dontstarve_DLC003/common/crafted/pighouse/wood_1")
    inst.AnimState:PushAnimation("idle")
end

local addprops = {
    {
        name = "stella_playerhouse_city_exit_door",
        x_offset = 4.7,
        animdata = { bank = "pig_shop_doormats", build = "pig_shop_doormats", anim = "idle_old", background = true },
        init = function(inst, home)
            inst.components.teleporter:Target(home)
            home.components.teleporter:Target(inst)
        end
    },
    { name = "stella_wallinteriorplayerhouse", x_offset = -2.8, },
    { name = "stella_hamlet_interior_floor",   x_offset = -2.4 }
}

local function CreatInterior(inst)
    if inst.components.stella_HamletDoor.centerPos then return end

    local pos = TheWorld.components.stella_InteriorSpawner:GetPos(inst)
    inst.components.stella_HamletDoor:SetCenterPos(pos)
    TheWorld.components.stella_InteriorSpawner:SpawnHouseDoorInteriorPrefabs(pos.x, pos.z, addprops, inst)
end

local function OnActivate(inst, doer)
    if doer:HasTag("player") then
        -- doer.mynetvarCameraMode:set(1) --提前设置摄像机，缓动

        --Sounds are triggered in player's stategraph
    elseif inst.SoundEmitter ~= nil then
        inst.SoundEmitter:PlaySound("dontstarve/common/pighouse_door")
    end
end

local function OnActivateByOther(inst, source, doer)
    if doer ~= nil and doer.Physics ~= nil then
        doer.Physics:CollidesWith(COLLISION.WORLD)
    end
end

-- 如果屋里有玩家则房子不可燃，可以通过递归查询来检查是否有玩家在里面
local function OnIgniteFn(inst)
    if TheWorld.components.stella_InteriorSpawner:InterioHasPlayer(inst) then
        inst:DoTaskInTime(0, function()
            if inst.components.burnable then
                inst.components.burnable:Extinguish()
            end
        end)
    end
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddLight()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    -- local minimap = inst.entity:AddMiniMapEntity()
    -- minimap:SetIcon("pig_house_sale.png")

    inst.Light:SetFalloff(1)
    inst.Light:SetIntensity(.5)
    inst.Light:SetRadius(5)
    inst.Light:Enable(true)
    inst.Light:SetColour(180 / 255, 195 / 255, 50 / 255)

    inst.AnimState:SetBuild("pig_house_sale")
    inst.AnimState:SetBank("pig_house_sale")
    inst.AnimState:SetScale(0.75, 0.75, 0.75)
    inst.AnimState:PlayAnimation("idle", true)

    MakeObstaclePhysics(inst, 1)

    inst:AddTag("structure")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(4)
    inst.components.workable:SetOnFinishCallback(onhammered)
    inst.components.workable:SetOnWorkCallback(onhit)

    MakeMediumBurnable(inst, nil, nil, true)
    inst.components.burnable:SetOnIgniteFn(OnIgniteFn)

    -- 移除后可以修复，就是用锤子锤后可以再用锤子修回来
    -- inst:AddComponent("fixable")

    MakeSnowCovered(inst, .01)
    MakeLargePropagator(inst)

    -- 控制玩家是否可以进房，只有买了之后才能进
    -- inst:AddComponent("door")

    inst:AddComponent("stella_HamletDoor")

    inst:AddComponent("teleporter")
    inst.components.teleporter.onActivate = OnActivate
    inst.components.teleporter.onActivateByOther = OnActivateByOther
    inst.components.teleporter.offset = 0
    inst.components.teleporter.travelcameratime = 0
    inst.components.teleporter.travelarrivetime = 0

    inst:DoTaskInTime(0, CreatInterior)

    inst:ListenForEvent("onbuilt", onbuilt)

    return inst
end

local function HideLayers(inst)
    inst.AnimState:Hide("snow")
    inst.AnimState:Hide("boards")
end

return Prefab("common/objects/stella_playerhouse_city", fn, assets),
    MakePlacer("common/stella_playerhouse_city_placer", "pig_house_sale", "pig_house_sale", "idle", nil, nil, nil, 0.75,
        nil,
        nil, nil, nil, nil, nil, nil, HideLayers)
