local prefab_id = "stella_libao"
local assets_id = "stella_libao"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
}

local prefabs =
{
    prefab_id,
}


local function onopen(doer)
    if doer and doer.components and doer.components.inventory then
        for i = 1, 100 do
            local new_prefab_1 = SpawnPrefab("cutgrass")
            if new_prefab_1 then
                doer.components.inventory:GiveItem(new_prefab_1)
            end
            local new_prefab_2 = SpawnPrefab("rocks")
            if new_prefab_2 then
                doer.components.inventory:GiveItem(new_prefab_2)
            end
            local new_prefab_3 = SpawnPrefab("log")
            if new_prefab_3 then
                doer.components.inventory:GiveItem(new_prefab_3)
            end
            local new_prefab_4 = SpawnPrefab("flint")
            if new_prefab_4 then
                doer.components.inventory:GiveItem(new_prefab_4)
            end
            local new_prefab_5 = SpawnPrefab("twigs")
            if new_prefab_5 then
                doer.components.inventory:GiveItem(new_prefab_5)
            end
            local new_prefab_6 = SpawnPrefab("goldnugget")
            if new_prefab_6 then
                doer.components.inventory:GiveItem(new_prefab_6)
            end
        end
    end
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

    MakeInventoryFloatable(inst, "big", nil, 0.75)

    inst.entity:SetPristine()

    inst:AddTag("nosteal")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"

    inst.onopen = onopen

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
