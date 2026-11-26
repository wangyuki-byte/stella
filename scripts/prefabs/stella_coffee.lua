--抄的你缘嘻嘻嘻嘻

local prefab_id = "stella_coffee"
local assets_id = "stella_coffee"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("MINIMAP_IMAGE", assets_id),
}


local prefabs =
{
    prefab_id,
    'stella_coffee_fruit',
    'stella_coffee_ground',
}


-- 常量定义
local TUNING_STRAWBERRY = {
    REGROW_TIME = 1200,    -- 20分钟再生时间
    REGROW_VARIANCE = 300, -- 5分钟随机变化
    FRUIT_COUNT = 3,       -- 每次采摘3个
    DEPLOY_SPACING = DEPLOYSPACING_RADIUS[DEPLOYSPACING.DEFAULT] / 2,
}

-- 采摘后变为空状态
local function makeemptyfn(inst)
    inst.AnimState:PlayAnimation("idle")
end

-- 重新长满草莓
local function makefullfn(inst)
    inst.AnimState:PushAnimation("full")
    -- 播放成熟音效
    if inst.SoundEmitter then
        inst.SoundEmitter:PlaySound("dontstarve/wilson/harvest_berries")
    end
end

-- 采摘回调
local function onpickedfn(inst, picker)
    inst.AnimState:PushAnimation("idle")
    if inst.SoundEmitter then
        inst.SoundEmitter:PlaySound("dontstarve/wilson/harvest_berries")
    end
    -- 5%概率掉落苗
    if math.random() < 0.05 then
        inst.components.lootdropper:SpawnLootPrefab("stella_coffee_ground")
    end
end

-- 获取再生时间 (永不贫瘠版本)
local function getregentimefn(inst)
    return TUNING_STRAWBERRY.REGROW_TIME + TUNING_STRAWBERRY.REGROW_VARIANCE * math.random()
end

-- 燃烧回调
local function on_bush_burnt(inst)
    -- 如果有草莓，燃烧时掉落
    if inst.components.pickable and inst.components.pickable:CanBePicked() then
        for i = 1, TUNING_STRAWBERRY.FRUIT_COUNT do
            inst.components.lootdropper:SpawnLootPrefab("stella_coffee_fruit")
        end
    end

    DefaultBurntFn(inst)
end

-- 挖掘回调
local function on_dug_up(inst, digger)
    -- 如果有草莓，挖掘时掉落
    if inst.components.pickable and inst.components.pickable:CanBePicked() then
        local pt = inst:GetPosition()
        pt.y = pt.y + 1
        for i = 1, TUNING_STRAWBERRY.FRUIT_COUNT do
            inst.components.lootdropper:SpawnLootPrefab("stella_coffee_fruit", pt)
        end
    end

    -- 掉落可种植的灌木
    inst.components.lootdropper:SpawnLootPrefab("stella_coffee_ground", nil, inst.linked_skinname, inst.skin_id)
    inst:Remove()
end


local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle", true)

    -- 部署间距
    inst:SetDeploySmartRadius(TUNING_STRAWBERRY.DEPLOY_SPACING)

    -- 物理碰撞
    MakeSmallObstaclePhysics(inst, 0.1)

    -- 标签
    inst:AddTag("plant")
    inst:AddTag("renewable")
    inst:AddTag("stella_coffee")

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    if not TheWorld.ismastersim then
        return inst
    end

    -- 随机动画帧
    inst.AnimState:SetFrame(math.random(inst.AnimState:GetCurrentAnimationNumFrames()) - 1)

    -- 采摘组件 - 关键！使用SetUp方法设置产物和再生时间
    inst:AddComponent("pickable")
    inst.components.pickable:SetUp("stella_coffee_fruit", TUNING_STRAWBERRY.REGROW_TIME,
        TUNING_STRAWBERRY.FRUIT_COUNT)
    inst.components.pickable.picksound = "dontstarve/wilson/harvest_berries"
    inst.components.pickable.onpickedfn = onpickedfn
    inst.components.pickable.makeemptyfn = makeemptyfn
    inst.components.pickable.makefullfn = makefullfn
    inst.components.pickable.getregentimefn = getregentimefn


    -- 燃烧组件
    MakeMediumBurnable(inst)
    inst.components.burnable:SetOnBurntFn(on_bush_burnt)
    MakeMediumPropagator(inst)

    -- 掉落物组件
    inst:AddComponent("lootdropper")

    -- 挖掘组件 (如果允许移植)
    -- if not GetGameModeProperty("disable_transplanting") then
    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.DIG)
    inst.components.workable:SetWorkLeft(1)
    inst.components.workable:SetOnFinishCallback(on_dug_up)
    -- end
    inst:DoTaskInTime(0, function()
        inst.AnimState:PlayAnimation(inst.components.pickable:CanBePicked() and "full" or "idle")
    end)
    -- 检查组件
    inst:AddComponent("inspectable")

    -- 雪覆盖和冰雹效果
    MakeSnowCovered(inst)
    SetLunarHailBuildupAmountSmall(inst)

    -- 冬季不生长
    MakeNoGrowInWinter(inst)

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
