local prefab_id = "stella_woodcan"
local assets_id = "stella_woodcan"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
}

local prefabs =
{
    prefab_id,
}


local function TryConvertSpoiledFood(inst)
    local container = inst.components.container
    if not container then return end

    -- 获取前3格物品
    local slots = { 1, 2, 3 }
    local targets = {}
    for _, slot in ipairs(slots) do
        local item = container:GetItemInSlot(slot)
        table.insert(targets, item)
    end

    -- 第一格：2:1 转 soil_amender_fermented
    local item1 = targets[1]
    if item1 and item1.prefab == "spoiled_food" then
        local stack = item1.components.stackable and item1.components.stackable:StackSize() or 1
        local count = math.floor(stack / 2)
        if count > 0 then
            container:ConsumeByName("spoiled_food", count * 2, 1)
            for i = 1, count do
                local new = SpawnPrefab("soil_amender_fermented")
                container:GiveItem(new)
            end
        end
    end

    -- 第二格：3:1 转 compostwrap
    local item2 = targets[2]
    if item2 and item2.prefab == "spoiled_food" then
        local stack = item2.components.stackable and item2.components.stackable:StackSize() or 1
        local count = math.floor(stack / 3)
        if count > 0 then
            container:ConsumeByName("spoiled_food", count * 3, 2)
            for i = 1, count do
                local new = SpawnPrefab("compostwrap")
                container:GiveItem(new)
            end
        end
    end

    -- 第三格：3:1 转 fertilizer
    local item3 = targets[3]
    if item3 and item3.prefab == "spoiled_food" then
        local stack = item3.components.stackable and item3.components.stackable:StackSize() or 1
        local count = math.floor(stack / 3)
        if count > 0 then
            container:ConsumeByName("spoiled_food", count * 3, 3)
            for i = 1, count do
                local new = SpawnPrefab("fertilizer")
                container:GiveItem(new)
            end
        end
    end
end


local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    -- inst.entity:AddLight()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle", true)

    inst.entity:SetPristine()

    inst:AddTag("nosteal")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(3)
    inst.components.workable:SetOnFinishCallback(function(inst, worker)
        inst.components.lootdropper:DropLoot()
        inst.components.container:DropEverything()
        inst:Remove()
    end)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("stella_woodcan")
    inst.components.container.onopenfn = function(inst)
        inst.AnimState:PushAnimation("open", true)
    end
    inst.components.container.onclosefn = function(inst)
        inst.AnimState:PushAnimation("idle", true)
    end

    inst:AddComponent("preserver")
    inst.components.preserver:SetPerishRateMultiplier(5)

    inst:DoPeriodicTask(60, TryConvertSpoiledFood)

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs),
    MakePlacer("common/inventory/" .. prefab_id .. "_placer", "stella_woodcan", "stella_woodcan", "idle")
