local prefabs = {}

-- 小麦
local wheat_id = "stella_wheat"
local wheat_assets = {
    Asset("ANIM", "anim/" .. wheat_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. wheat_id .. ".xml"),
}

local function fn_wheat()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(wheat_id)
    inst.AnimState:SetBuild(wheat_id)
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst.entity:SetPristine()
    inst:AddTag("nosteal")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = wheat_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. wheat_id .. ".xml"

    return inst
end

-- 大米
local rice_id = "stella_rice"
local rice_assets = {
    Asset("ANIM", "anim/" .. rice_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. rice_id .. ".xml"),
}

local function fn_rice()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(rice_id)
    inst.AnimState:SetBuild(rice_id)
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst.entity:SetPristine()
    inst:AddTag("nosteal")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = rice_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. rice_id .. ".xml"

    return inst
end

-- 米曲
local wineyeast_id = "stella_miqu"
local wineyeast_assets = {
    Asset("ANIM", "anim/" .. wineyeast_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. wineyeast_id .. ".xml"),
}

local function fn_wineyeast()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(wineyeast_id)
    inst.AnimState:SetBuild(wineyeast_id)
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst.entity:SetPristine()
    inst:AddTag("nosteal")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = wineyeast_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. wineyeast_id .. ".xml"

    return inst
end

return Prefab("common/inventory/" .. wheat_id, fn_wheat, wheat_assets, prefabs),
    Prefab("common/inventory/" .. rice_id, fn_rice, rice_assets, prefabs),
    Prefab("common/inventory/" .. wineyeast_id, fn_wineyeast, wineyeast_assets, prefabs)
