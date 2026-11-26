-- Stella Orange 作物与果实 prefab定义
require "tuning"
local PLANT_DEFS = require("prefabs/farm_plant_defs").PLANT_DEFS

-- 常量定义
local OVERSIZED_PHYSICS_RADIUS = 0.1
local OVERSIZED_MAXWORK = 1
local OVERSIZED_PERISHTIME_MULT = 4

-- local fruit_def = {
--     fx_stella_orange = {
--         seed_weight = 1,                               -- 随机种子权重，影响被种出的概率
--         health = 20,                                   -- 生吃回复的生命值
--         hunger = 5,                                    -- 生吃回复的饥饿值
--         perishtime = TUNING.PERISH_MED * 3,            -- 生的保鲜时间
--         sanity = 15,                                   -- 生吃回复的理智值
--         cooked_health = 40,                            -- 烤熟后回复的生命值
--         cooked_hunger = 10,                            -- 烤熟后回复的饥饿值
--         cooked_perishtime = TUNING.PERISH_FAST,        -- 烤熟后的保鲜时间
--         cooked_sanity = 25,                            -- 烤熟后回复的理智值
--         float_settings = { "small", 0.1, 0.8 },        -- 漂浮参数（掉水里时的表现）
--         cooked_float_settings = { "small", 0.1, 0.8 }, -- 烤熟后的漂浮参数
--         dryable = nil,                                 -- 干制相关设置（如能否风干，通常为nil或表）
--         halloweenmoonmutable_settings = nil,           -- 万圣节变异相关设置
--         secondary_foodtype = nil,                      -- 次要食物类型（如怪物食物、浆果等）
--         lure_data = nil,                               -- 钓鱼诱饵参数
--         issnowmandecor = false,                        -- 是否能作为雪人装饰
--         eatfn = nil,                                   -- 额外吃下去的回调函数（可选）
--     }
-- }
-- 果实属性表
local fruit_def = {
    fx_stella_orange = {
        seed_weight = 5,
        health = 20,
        hunger = 5,
        perishtime = TUNING.PERISH_MED * 3,
        sanity = 15,
        float_settings = { "small", 0.1, 0.8 },
    }
}

-- 资源与预制体
local assets_seeds = {
    Asset("ANIM", "anim/seeds.zip"),
    Asset("ANIM", "anim/fx_stella_orange_seeds.zip"),
    Asset("ATLAS", "images/inventoryimages/fx_stella_orange_seeds.xml"),
}

RegisterInventoryItemAtlas("images/inventoryimages/fx_stella_orange_seeds.xml", "fx_stella_orange_seeds.tex")

local prefabs_seeds = {
    "plant_normal_ground",
    "seeds_placer",
}

-- 判断种子是否可种植
local function CanPlantSeed(inst, pt, mouseover, deployer)
    local x, z = pt.x, pt.z
    return TheWorld.Map:CanTillSoilAtPoint(x, 0, z, true)
end

-- 种子部署回调
local function OnDeploy(inst, pt, deployer)
    local plant = SpawnPrefab(inst.components.farmplantable.plant)
    plant.Transform:SetPosition(pt.x, 0, pt.z)
    plant:PushEvent("on_planted", { in_soil = false, doer = deployer, seed = inst })
    TheWorld.Map:CollapseSoilAtPoint(pt.x, 0, pt.z)
    inst:Remove()
end

-- 计算巨型作物权重系数
local function CalcOversizedWeightCoefficient(name)
    local def = PLANT_DEFS[name]
    if def.weight_data[3] ~= nil and math.random() < def.weight_data[3] then
        return (math.random() + math.random()) / 2
    else
        return math.random()
    end
end

-- 穿戴巨型果实时的动画
local function Oversized_OnEquip(inst, owner)
    local build = PLANT_DEFS[inst._base_name].build or ("farm_plant_" .. inst._base_name)
    owner.AnimState:OverrideSymbol("swap_body", build, "swap_body")
end

local function Oversized_OnUnequip(inst, owner)
    owner.AnimState:ClearOverrideSymbol("swap_body")
end

-- 巨型果实被敲碎/烧毁时掉落
local function Oversized_OnFinishWork(inst, chopper)
    inst.components.lootdropper:DropLoot()
    inst:Remove()
end

local function Oversized_OnBurnt(inst)
    inst.components.lootdropper:DropLoot()
    inst:Remove()
end

-- 生成巨型果实掉落物
local function MakeOversizedLoots(inst, name)
    local product, seeds = name, name .. "_seeds"
    return { product, product, seeds, seeds, math.random() < 0.75 and product or seeds }
end

-- 巨型果实腐烂回调
local function Oversized_OnPerish(inst)
    if inst.components.inventoryitem:GetGrandOwner() ~= nil then
        local loots = {}
        for _ = 1, #inst.components.lootdropper.loot do
            table.insert(loots, "spoiled_food")
        end
        inst.components.lootdropper:SetLoot(loots)
        inst.components.lootdropper:DropLoot()
    else
        SpawnPrefab(inst.prefab .. "_rotten").Transform:SetPosition(inst.Transform:GetWorldPosition())
    end
    inst:Remove()
end

-- 种子显示名
local function Seed_GetDisplayName(inst)
    local registry_key = inst.plant_def.product
    local plantregistryinfo = inst.plant_def.plantregistryinfo
    return (ThePlantRegistry:KnowsSeed(registry_key, plantregistryinfo) and ThePlantRegistry:KnowsPlantName(registry_key, plantregistryinfo))
        and STRINGS.NAMES["KNOWN_" .. string.upper(inst.prefab)] or nil
end

-- 存档与读档
local function OnSave(inst, data)
    data.from_plant = inst.from_plant
end

local function OnPreLoad(inst, data)
    if data ~= nil then
        inst.from_plant = data.from_plant
    end
end

local function Oversized_OnSave(inst, data)
    data.from_plant = inst.from_plant
    data.harvested_on_day = inst.harvested_on_day
end

local function Oversized_OnPreLoad(inst, data)
    if data ~= nil then
        inst.from_plant = data.from_plant
        inst.harvested_on_day = data.harvested_on_day
    end
end

-- 打蜡相关
local function DisplayAdjectiveFn(inst)
    return STRINGS.UI.HUD.WAXED
end

local function DoWaxFn(inst, doer, waxitem)
    local waxedveggie = SpawnPrefab(inst.prefab .. "_waxed")
    if doer.components.inventory and doer.components.inventory:IsHeavyLifting() and doer.components.inventory:GetEquippedItem(EQUIPSLOTS.BODY) == inst then
        doer.components.inventory:Unequip(EQUIPSLOTS.BODY)
        doer.components.inventory:Equip(waxedveggie)
    else
        waxedveggie.Transform:SetPosition(inst.Transform:GetWorldPosition())
        waxedveggie.AnimState:PlayAnimation("wax_oversized", false)
        waxedveggie.AnimState:PushAnimation("idle_oversized")
    end
    inst:Remove()
    return true
end

local function PlayWaxAnimation(inst)
    inst.AnimState:PlayAnimation("wax_oversized", false)
    inst.AnimState:PushAnimation("idle_oversized")
end

local function CancelWaxTask(inst)
    if inst._waxtask ~= nil then
        inst._waxtask:Cancel()
        inst._waxtask = nil
    end
end

local function StartWaxTask(inst)
    if not inst.inlimbo and inst._waxtask == nil then
        inst._waxtask = inst:DoTaskInTime(GetRandomMinMax(20, 40), PlayWaxAnimation)
    end
end

-- prefab 构造函数集成
local function MakeVeggie(name, has_seeds)
    -- 果实资源
    local assets = {
        Asset("ANIM", "anim/" .. name .. ".zip"),
        Asset("ATLAS", "images/inventoryimages/" .. name .. ".xml"),
    }

    RegisterInventoryItemAtlas("images/inventoryimages/" .. name .. ".xml", name .. ".tex")

    if has_seeds then
        table.insert(assets, Asset("ANIM", "anim/oceanfishing_lure_mis.zip"))
    end

    local prefabs = { "spoiled_food", name .. "_seeds" }
    local seeds_prefabs = { "farm_plant_" .. name }
    local assets_oversized = {
        Asset("ANIM", "anim/" .. PLANT_DEFS[name].build .. ".zip"),
        Asset("ATLAS", "images/inventoryimages/fx_stella_orange_oversized.xml"),
    }

    RegisterInventoryItemAtlas("images/inventoryimages/fx_stella_orange_oversized.xml", "fx_stella_orange_oversized.tex")

    -- 种子 prefab
    local function fn_seeds()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()
        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank("fx_stella_orange_seeds")
        inst.AnimState:SetBuild("fx_stella_orange_seeds")
        inst.AnimState:PlayAnimation("idle")
        inst.AnimState:SetRayTestOnBB(true)

        inst:AddTag("cookable")
        inst:AddTag("deployedplant")
        inst:AddTag("deployedfarmplant")
        inst:AddTag("oceanfishing_lure")
        inst.overridedeployplacername = "seeds_placer"
        inst.plant_def = PLANT_DEFS[name]
        inst.displaynamefn = Seed_GetDisplayName
        inst._custom_candeploy_fn = CanPlantSeed
        MakeInventoryFloatable(inst)
        inst.entity:SetPristine()

        if not TheWorld.ismastersim then return inst end

        inst:AddComponent("edible")
        inst.components.edible.foodtype = FOODTYPE.SEEDS
        inst.components.edible.healthvalue = TUNING.HEALING_TINY / 2
        inst.components.edible.hungervalue = TUNING.CALORIES_TINY

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

        inst:AddComponent("tradable")
        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.imagename = "fx_stella_orange_seeds"
        inst.components.inventoryitem.atlasname = "images/inventoryimages/fx_stella_orange_seeds.xml"

        inst:AddComponent("perishable")
        inst.components.perishable:SetPerishTime(TUNING.PERISH_SUPERSLOW)
        inst.components.perishable:StartPerishing()
        inst.components.perishable.onperishreplacement = "spoiled_food"

        inst:AddComponent("cookable")
        inst.components.cookable.product = "fx_stella_orange_seeds_cooked"

        inst:AddComponent("bait")
        inst:AddComponent("farmplantable")
        inst.components.farmplantable.plant = "farm_plant_" .. name

        inst:AddComponent("plantable")
        inst.components.plantable.growtime = TUNING.SEEDS_GROW_TIME
        inst.components.plantable.product = name

        inst:AddComponent("deployable")
        inst.components.deployable:SetDeployMode(DEPLOYMODE.CUSTOM)
        inst.components.deployable.restrictedtag = "plantkin"
        inst.components.deployable.ondeploy = OnDeploy

        inst:AddComponent("oceanfishingtackle")
        inst.components.oceanfishingtackle:SetupLure({
            build = "oceanfishing_lure_mis",
            symbol = "hook_seeds",
            single_use = true,
            lure_data = TUNING.OCEANFISHING_LURE.SEED
        })

        MakeSmallBurnable(inst)
        MakeSmallPropagator(inst)
        MakeHauntableLaunchAndPerish(inst)

        inst.OnSave = OnSave
        inst.OnPreLoad = OnPreLoad

        return inst
    end

    -- 烤种子 prefab
    local assets_seeds_cooked = {
        Asset("ANIM", "anim/fx_stella_orange_seeds_cooked.zip"),
        Asset("ATLAS", "images/inventoryimages/fx_stella_orange_seeds_cooked.xml"),
    }

    RegisterInventoryItemAtlas("images/inventoryimages/fx_stella_orange_seeds_cooked.xml",
        "fx_stella_orange_seeds_cooked.tex")

    local function fn_seeds_cooked()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()
        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank("seeds_cooked")
        inst.AnimState:SetBuild("seeds_cooked")
        inst.AnimState:PlayAnimation("idle")

        inst:AddTag("preparedfood")

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("edible")
        inst.components.edible.healthvalue = TUNING.HEALING_TINY / 2
        inst.components.edible.hungervalue = TUNING.CALORIES_TINY
        inst.components.edible.foodtype = FOODTYPE.SEEDS

        inst:AddComponent("perishable")
        inst.components.perishable:SetPerishTime(TUNING.PERISH_FAST)
        inst.components.perishable:StartPerishing()
        inst.components.perishable.onperishreplacement = "spoiled_food"

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.imagename = "fx_stella_orange_seeds_cooked"
        inst.components.inventoryitem.atlasname = "images/inventoryimages/fx_stella_orange_seeds_cooked.xml"

        MakeSmallBurnable(inst)
        MakeSmallPropagator(inst)
        MakeHauntableLaunchAndPerish(inst)

        return inst
    end

    -- 普通果实 prefab
    local function fn()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()
        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank(name)
        inst.AnimState:SetBuild(name)
        inst.AnimState:PlayAnimation("idle")
        inst:AddTag("weighable_OVERSIZEDVEGGIES")

        local float = fruit_def[name].float_settings
        if float ~= nil then
            MakeInventoryFloatable(inst, float[1], float[2], float[3])
        else
            MakeInventoryFloatable(inst)
        end

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end

        inst:AddComponent("edible")
        inst.components.edible.healthvalue = fruit_def[name].health
        inst.components.edible.hungervalue = fruit_def[name].hunger
        inst.components.edible.sanityvalue = fruit_def[name].sanity or 0
        inst.components.edible.foodtype = FOODTYPE.VEGGIE
        inst.components.edible:SetOnEatenFn(fruit_def[name].eatfn)

        inst:AddComponent("perishable")
        inst.components.perishable:SetPerishTime(fruit_def[name].perishtime)
        inst.components.perishable:StartPerishing()
        inst.components.perishable.onperishreplacement = "spoiled_food"

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.imagename = "fx_stella_orange"
        inst.components.inventoryitem.atlasname = "images/inventoryimages/fx_stella_orange.xml"

        inst:AddComponent("weighable")
        inst.components.weighable.type = TROPHYSCALE_TYPES.OVERSIZEDVEGGIES

        inst:AddComponent("cookable")
        inst.components.cookable.product = "fx_stella_orange_cooked"

        MakeSmallBurnable(inst)
        MakeSmallPropagator(inst)
        inst:AddComponent("bait")
        inst:AddComponent("tradable")
        MakeHauntableLaunchAndPerish(inst)

        if has_seeds then
            inst.OnSave = OnSave
            inst.OnPreLoad = OnPreLoad
        end

        return inst
    end

    local assets_cooked = {
        Asset("ANIM", "anim/fx_stella_orange_cooked.zip"),
        Asset("ATLAS", "images/inventoryimages/fx_stella_orange_cooked.xml"),
    }

    RegisterInventoryItemAtlas("images/inventoryimages/fx_stella_orange_cooked.xml", "fx_stella_orange_cooked.tex")

    --烤果实
    local function fn_cooked()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()
        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank("fx_stella_orange_cooked")
        inst.AnimState:SetBuild("fx_stella_orange_cooked")
        inst.AnimState:PlayAnimation("idle")

        inst:AddTag("preparedfood")

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("edible")
        inst.components.edible.healthvalue = 40
        inst.components.edible.hungervalue = 10
        inst.components.edible.sanityvalue = 25
        inst.components.edible.foodtype = FOODTYPE.VEGGIE

        inst:AddComponent("perishable")
        inst.components.perishable:SetPerishTime(TUNING.PERISH_FAST)
        inst.components.perishable:StartPerishing()
        inst.components.perishable.onperishreplacement = "spoiled_food"

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.imagename = "fx_stella_orange_cooked"
        inst.components.inventoryitem.atlasname = "images/inventoryimages/fx_stella_orange_cooked.xml"

        MakeSmallBurnable(inst)
        MakeSmallPropagator(inst)
        MakeHauntableLaunchAndPerish(inst)

        return inst
    end

    -- 巨型果实 prefab
    local function fn_oversized()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        local plant_def = PLANT_DEFS[name]
        inst.AnimState:SetBank(plant_def.bank)
        inst.AnimState:SetBuild(plant_def.build)
        inst.AnimState:PlayAnimation("idle_oversized")

        inst:AddTag("heavy")
        inst:AddTag("waxable")
        inst:AddTag("show_spoilage")
        MakeHeavyObstaclePhysics(inst, OVERSIZED_PHYSICS_RADIUS)
        inst:SetPhysicsRadiusOverride(OVERSIZED_PHYSICS_RADIUS)
        inst._base_name = name
        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end

        inst.harvested_on_day = inst.harvested_on_day or (TheWorld.state.cycles + 1)
        inst:AddComponent("heavyobstaclephysics")
        inst.components.heavyobstaclephysics:SetRadius(OVERSIZED_PHYSICS_RADIUS)
        inst.components.heavyobstaclephysics:MakeSmallObstacle()

        inst:AddComponent("perishable")
        inst.components.perishable:SetPerishTime(fruit_def[name].perishtime * OVERSIZED_PERISHTIME_MULT)
        inst.components.perishable:StartPerishing()
        inst.components.perishable.onperishreplacement = nil
        inst.components.perishable:SetOnPerishFn(Oversized_OnPerish)

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.cangoincontainer = false
        inst.components.inventoryitem:SetSinks(true)
        inst.components.inventoryitem.imagename = "fx_stella_orange_oversized"
        inst.components.inventoryitem.atlasname = "images/inventoryimages/fx_stella_orange_oversized.xml"

        inst:AddComponent("equippable")
        inst.components.equippable.equipslot = EQUIPSLOTS.BODY
        inst.components.equippable:SetOnEquip(Oversized_OnEquip)
        inst.components.equippable:SetOnUnequip(Oversized_OnUnequip)
        inst.components.equippable.walkspeedmult = TUNING.HEAVY_SPEED_MULT

        inst:AddComponent("workable")
        inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
        inst.components.workable:SetOnFinishCallback(Oversized_OnFinishWork)
        inst.components.workable:SetWorkLeft(OVERSIZED_MAXWORK)

        inst:AddComponent("waxable")
        inst.components.waxable:SetWaxfn(DoWaxFn)

        inst:AddComponent("submersible")
        inst:AddComponent("symbolswapdata")
        inst.components.symbolswapdata:SetData(plant_def.build, "swap_body")

        local weight_data = plant_def.weight_data
        inst:AddComponent("weighable")
        inst.components.weighable.type = TROPHYSCALE_TYPES.OVERSIZEDVEGGIES
        inst.components.weighable:Initialize(weight_data.min, weight_data.max)
        local coefficient = CalcOversizedWeightCoefficient(name)
        inst.components.weighable:SetWeight(Lerp(weight_data[1], weight_data[2], coefficient))

        inst:AddComponent("lootdropper")
        inst.components.lootdropper:SetLoot(MakeOversizedLoots(inst, name))
        MakeMediumBurnable(inst)
        inst.components.burnable:SetOnBurntFn(Oversized_OnBurnt)
        MakeMediumPropagator(inst)
        MakeHauntableWork(inst)

        inst.OnSave = Oversized_OnSave
        inst.OnPreLoad = Oversized_OnPreLoad

        return inst
    end

    -- 巨型打蜡果实 prefab
    local function fn_oversized_waxed()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        local plant_def = PLANT_DEFS[name]
        inst.AnimState:SetBank(plant_def.bank)
        inst.AnimState:SetBuild(plant_def.build)
        inst.AnimState:PlayAnimation("idle_oversized")

        inst:AddTag("heavy")
        inst.displayadjectivefn = DisplayAdjectiveFn
        inst:SetPrefabNameOverride(name .. "_oversized")

        MakeHeavyObstaclePhysics(inst, OVERSIZED_PHYSICS_RADIUS)
        inst:SetPhysicsRadiusOverride(OVERSIZED_PHYSICS_RADIUS)
        inst._base_name = name
        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end

        inst:AddComponent("heavyobstaclephysics")
        inst.components.heavyobstaclephysics:SetRadius(OVERSIZED_PHYSICS_RADIUS)
        inst.components.heavyobstaclephysics:MakeSmallObstacle()

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.cangoincontainer = false
        inst.components.inventoryitem:SetSinks(true)
        inst.components.inventoryitem.imagename = "fx_stella_orange_oversized"
        inst.components.inventoryitem.atlasname = "images/inventoryimages/fx_stella_orange_oversized.xml"

        inst:AddComponent("equippable")
        inst.components.equippable.equipslot = EQUIPSLOTS.BODY
        inst.components.equippable:SetOnEquip(Oversized_OnEquip)
        inst.components.equippable:SetOnUnequip(Oversized_OnUnequip)
        inst.components.equippable.walkspeedmult = TUNING.HEAVY_SPEED_MULT

        inst:AddComponent("workable")
        inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
        inst.components.workable:SetOnFinishCallback(Oversized_OnFinishWork)
        inst.components.workable:SetWorkLeft(OVERSIZED_MAXWORK)

        inst:AddComponent("submersible")
        inst:AddComponent("symbolswapdata")
        inst.components.symbolswapdata:SetData(plant_def.build, "swap_body")

        inst:AddComponent("lootdropper")
        inst.components.lootdropper:SetLoot({ "spoiled_food" })

        MakeMediumBurnable(inst)
        inst.components.burnable:SetOnBurntFn(Oversized_OnBurnt)
        MakeMediumPropagator(inst)
        MakeHauntableWork(inst)

        inst:ListenForEvent("onputininventory", CancelWaxTask)
        inst:ListenForEvent("ondropped", StartWaxTask)
        inst.OnEntitySleep = CancelWaxTask
        inst.OnEntityWake = StartWaxTask
        StartWaxTask(inst)

        return inst
    end

    -- 巨型腐烂果实 prefab
    local function fn_oversized_rotten()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()
        MakeObstaclePhysics(inst, OVERSIZED_PHYSICS_RADIUS)

        local plant_def = PLANT_DEFS[name]
        inst.AnimState:SetBank(plant_def.bank)
        inst.AnimState:SetBuild(plant_def.build)
        inst.AnimState:PlayAnimation("idle_rot_oversized")

        inst:AddTag("farm_plant_killjoy")
        inst:AddTag("pickable_harvest_str")
        inst:AddTag("pickable")
        inst._base_name = name
        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end

        inst:AddComponent("inspectable")
        inst.components.inspectable.nameoverride = "VEGGIE_OVERSIZED_ROTTEN"

        inst:AddComponent("workable")
        inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
        inst.components.workable:SetOnFinishCallback(Oversized_OnFinishWork)
        inst.components.workable:SetWorkLeft(OVERSIZED_MAXWORK)

        inst:AddComponent("pickable")
        inst.components.pickable.onpickedfn = function(inst, picker) inst:Remove() end
        inst.components.pickable:SetUp(nil)
        inst.components.pickable.use_lootdropper_for_product = true
        inst.components.pickable.picksound = "dontstarve/wilson/harvest_berries"

        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.cangoincontainer = false
        inst.components.inventoryitem.canbepickedup = false
        inst.components.inventoryitem:SetSinks(true)

        inst:AddComponent("lootdropper")
        inst.components.lootdropper:SetLoot(plant_def.loot_oversized_rot)

        MakeMediumBurnable(inst)
        inst.components.burnable:SetOnBurntFn(Oversized_OnBurnt)
        MakeMediumPropagator(inst)
        MakeHauntableWork(inst)

        return inst
    end
    --超级大果实
    local function fn_muchbig()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        local plant_def = PLANT_DEFS["fx_stella_orange"]
        inst.AnimState:SetBank(plant_def.bank)
        inst.AnimState:SetBuild(plant_def.build)
        inst.AnimState:PlayAnimation("idle_oversized")
        inst.AnimState:SetScale(3.5, 3.5, 3.5) -- 放大3.5倍

        inst:AddTag("heavy")
        inst:AddTag("show_spoilage")
        MakeHeavyObstaclePhysics(inst, OVERSIZED_PHYSICS_RADIUS * 3.5)
        inst:SetPhysicsRadiusOverride(OVERSIZED_PHYSICS_RADIUS * 3.5)
        inst._base_name = "fx_stella_orange"
        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end

        inst:AddComponent("heavyobstaclephysics")
        inst.components.heavyobstaclephysics:SetRadius(OVERSIZED_PHYSICS_RADIUS * 3.5)
        inst.components.heavyobstaclephysics:MakeSmallObstacle()

        inst:AddComponent("submersible")
        inst:AddComponent("symbolswapdata")
        inst.components.symbolswapdata:SetData(plant_def.build, "swap_body")

        inst:AddComponent("weighable")
        inst.components.weighable.type = TROPHYSCALE_TYPES.OVERSIZEDVEGGIES
        inst.components.weighable:Initialize(3000, 5000)
        local coefficient = CalcOversizedWeightCoefficient(name)
        inst.components.weighable:SetWeight(math.random(3000, 5000))

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.cangoincontainer = false
        inst.components.inventoryitem:SetSinks(true)
        inst.components.inventoryitem.imagename = "fx_stella_orange_oversized"
        inst.components.inventoryitem.atlasname = "images/inventoryimages/fx_stella_orange_oversized.xml"

        inst:AddComponent("workable")
        inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
        inst.components.workable:SetOnFinishCallback(function(inst, chopper)
            for i = 1, 100 do
                inst.components.lootdropper:SpawnLootPrefab("fx_stella_orange")
            end
            for i = 1, 25 do
                inst.components.lootdropper:SpawnLootPrefab("fx_stella_orange_seeds")
            end
            inst:Remove()
        end)
        inst.components.workable:SetWorkLeft(OVERSIZED_MAXWORK * 3.5)

        inst:AddComponent("lootdropper")

        MakeMediumBurnable(inst)
        MakeMediumPropagator(inst)
        MakeHauntableWork(inst)

        return inst
    end

    -- prefab注册
    local exported_prefabs = {
        Prefab(name .. "_seeds", fn_seeds, assets_seeds, seeds_prefabs),            --种子
        Prefab(name .. "_seeds_cooked", fn_seeds_cooked, assets_seeds_cooked),      --烤种子
        Prefab(name .. "_oversized", fn_oversized, assets_oversized),               --巨型果实
        Prefab(name .. "_oversized_waxed", fn_oversized_waxed, assets_oversized),   --巨型打蜡果实
        Prefab(name .. "_oversized_rotten", fn_oversized_rotten, assets_oversized), --巨型腐烂果实
        Prefab(name .. "_cooked", fn_cooked, assets_cooked),                        --烤果实
        Prefab(name, fn, assets, prefabs),                                          --普通果实
        Prefab("stella_orange_muchbig", fn_muchbig, assets_oversized),              --超大果实
    }
    return exported_prefabs
end

-- 批量注册所有果实相关 prefab
local prefs = {}
for veggiename, _ in pairs(fruit_def) do
    local veggies = MakeVeggie(veggiename, true)
    for _, v in ipairs(veggies) do
        table.insert(prefs, v)
    end
end

return unpack(prefs)
