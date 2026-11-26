local prefab_id = "stella_alchemy_machine"
local assets_id = "stella_xianglu"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
}

local prefabs =
{
    prefab_id,
}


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
    inst.entity:SetPristine()

    inst:AddTag("structure")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(4)
    inst.components.workable:SetOnFinishCallback(function(inst, worker)
        inst.components.lootdropper:DropLoot()
        inst:Remove()
    end)

    inst:AddComponent("prototyper")
    inst.components.prototyper.trees = TUNING.PROTOTYPER_TREES["STELLA_ALCHEMY_MACHINE_1"]

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs),
    MakePlacer("common/" .. prefab_id .. "_placer", assets_id, assets_id, "idle")
