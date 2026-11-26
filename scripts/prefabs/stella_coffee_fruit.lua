--抄的你缘嘻嘻嘻嘻
local assets = {
    Asset("ANIM", "anim/stella_coffee_fruit.zip"),
    Asset("ANIM", "anim/stella_coffee.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_coffee_fruit.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_coffee_ground.xml"),
}

local prefabs = {}

local function fn()
    -- 创建基础实体
    local inst = CreateEntity()
    inst.entity:AddTransform() -- 变换组件
    inst.entity:AddAnimState() -- 动画状态
    inst.entity:AddNetwork()   -- 网络组件

    -- 物理属性
    MakeInventoryPhysics(inst)

    -- 动画设置
    inst.AnimState:SetBank("stella_coffee_fruit")  
    inst.AnimState:SetBuild("stella_coffee_fruit") 
    inst.AnimState:PlayAnimation("idle")                


    -- 漂浮效果
    MakeInventoryFloatable(inst)

    -- 如果是客户端则直接返回
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    -- 可食用组件
    local edible = inst:AddComponent("edible")
    edible.healthvalue = 15
    edible.hungervalue = 5
    edible.sanityvalue = 30
    edible.foodtype = FOODTYPE.VEGGIE
    -- inst.components.edible.degrades_with_spoilage = false
    -- inst.components.edible.temperaturedelta = -40
    -- inst.components.edible.temperatureduration = 60
    -- 燃料组件
    inst:AddComponent("fuel")
    inst.components.fuel.fuelvalue = TUNING.TINY_FUEL

    -- 可检查组件
    inst:AddComponent("inspectable")

    -- 物品组件
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_coffee_fruit.xml"
    inst.components.inventoryitem.imagename = "stella_coffee_fruit"

    -- 可腐烂组件
    -- local perishable = inst:AddComponent("perishable")
    -- perishable:SetPerishTime(TUNING.PERISH_FAST)    -- 腐烂时间
    -- perishable:StartPerishing()                     -- 开始腐烂
    -- perishable.onperishreplacement = "spoiled_food" -- 腐烂后变成的食物

    -- 可堆叠组件
    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_TINYITEM -- 60

    -- 可交易组件 让猪人可以吃
    inst:AddComponent("tradable")
    inst.components.tradable.goldvalue = 2

    MakeSmallBurnable(inst, TUNING.TINY_BURNTIME) --小型可燃物制作函数
    MakeSmallPropagator(inst)                     --小心火源传播

    inst:AddComponent("snowmandecor")

    -- 鬼魂骚扰相关
    MakeHauntableLaunchAndPerish(inst)
    return inst
end


-- 可挖掘的咖啡灌木 (用于移植)
local function stella_coffee_ground()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("stella_coffee")
    inst.AnimState:SetBuild("stella_coffee")
    inst.AnimState:PlayAnimation("ground", true)

    -- 物理属性
    MakeInventoryPhysics(inst)

    -- 标签
    inst:AddTag("deployedplant")

    -- 图鉴信息
    -- inst.scrapbook_specialinfo = "PLANTABLE"
    -- inst.scrapbook_anim = "dug"
    -- inst.scrapbook_adddeps = { "wanyuan_strawberry_bush" }

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_coffee_ground.xml"
    inst.components.inventoryitem.imagename = "stella_coffee_ground"

    inst:AddComponent("inspectable")

    inst:AddComponent("deployable")
    inst.components.deployable:SetDeployMode(DEPLOYMODE.PLANT)
    inst.components.deployable.ondeploy = function(inst, position)
        local bush = SpawnPrefab("stella_coffee")
        bush.Transform:SetPosition(position:Get())
        bush.SoundEmitter:PlaySound("dontstarve/wilson/plant_tree")

        -- 移植后的灌木从空状态开始，使用pickable组件管理
        if bush.components.pickable then
            bush.components.pickable:MakeEmpty()
        end

        inst:Remove()
    end

    -- 燃烧属性
    MakeSmallBurnable(inst, TUNING.SMALL_BURNTIME)
    MakeSmallPropagator(inst)

    -- 闹鬼效果
    -- MakeHauntableLaunchAndIgnite(inst)

    return inst
end


return
    Prefab("stella_coffee_fruit", fn, assets, prefabs),
    Prefab("stella_coffee_ground", stella_coffee_ground, assets),
    MakePlacer("stella_coffee_ground_placer", "stella_coffee", "stella_coffee", "idle")