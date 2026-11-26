local prefab_id = "stella_chair"
local assets_id = "stella_xingli_2"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
}

local prefabs =
{
    prefab_id,
}

local function OnHit(inst, worker, workleft, numworks)
    if inst.components.sittable then
        inst.components.sittable:EjectOccupier()
    end
end

local function OnHammered(inst, worker)
    inst.components.lootdropper:DropLoot()
    inst:Remove()
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeObstaclePhysics(inst, 0.5)

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle", true)
    inst.AnimState:SetFinalOffset(-1)

    inst:AddTag("structure")
    inst:AddTag("limited_chair")

    inst.sit_offset = { x = -0.2, z = 0.1, y = 0.5 }

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end


    inst:AddComponent("inspectable")
    inst:AddComponent("lootdropper")
    inst:AddComponent("sittable")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(5)
    inst.components.workable:SetOnWorkCallback(OnHit)
    inst.components.workable:SetOnFinishCallback(OnHammered)

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
