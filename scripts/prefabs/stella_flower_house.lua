local prefab_id = "stella_flower_house"
local assets_id = "stella_flower_house"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
}

local prefabs =
{
    prefab_id,
}


local function RefreshWares(inst)
    if not inst.components.craftingstation then return end
    local recipes = inst.components.craftingstation:GetRecipes()
    for _, recipe in ipairs(recipes) do
        inst.components.craftingstation:ForgetRecipe(recipe)
    end
    -- 随机抽取20个
    local all_foods = {}
    for k, v in pairs(Stella_flower_house) do
        table.insert(all_foods, v)
    end
    -- 洗牌
    for i = #all_foods, 2, -1 do
        local j = math.random(i)
        all_foods[i], all_foods[j] = all_foods[j], all_foods[i]
    end
    -- 上架20个
    for i = 1, math.min(20, #all_foods) do
        local v = all_foods[i]
        inst.components.craftingstation:LearnItem(v.recipe, v.recipe)
        inst.components.craftingstation:SetRecipeCraftingLimit(v.recipe, v.limit or 1)
    end
end

local function OnDayComplete(inst)
    RefreshWares(inst)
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

    inst.Transform:SetScale(1.5, 1.5, 1.5)

    inst.entity:SetPristine()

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
        inst:Remove()
    end)

    inst:AddComponent("prototyper")
    inst.components.prototyper.trees = TUNING.PROTOTYPER_TREES["STELLA_FLOWER_HOUSE_1"]


    inst:AddComponent("craftingstation")
    inst:AddComponent("timer")
    inst:DoTaskInTime(0, function() RefreshWares(inst) end)
    inst:WatchWorldState("cycles", function() OnDayComplete(inst) end)


    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs),
    MakePlacer("common/inventory/" .. prefab_id .. "_placer", assets_id, assets_id, "idle")
