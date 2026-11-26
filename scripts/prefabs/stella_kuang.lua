local prefab_id = "stella_xinghui"
local assets_id = "stella_xinghui"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("MINIMAP_IMAGE", assets_id),
}

local prefabs =
{
    "stella_xinghui",
    "rock_break_fx",
}

local function OnWork(inst, worker, workleft)
    if workleft <= 0 then
        local pt = inst:GetPosition()

        -- 登记矿石再生：被采后一段时间在原位/附近重新长出（见 hooks/stella_xinghui.lua）
        if TheWorld.components.stella_regrowth ~= nil then
            TheWorld.components.stella_regrowth:RequestRegrowth("stella_xinghui", pt)
        end

        SpawnPrefab("rock_break_fx").Transform:SetPosition(pt.x, pt.y, pt.z)
        inst.components.lootdropper:DropLoot(pt)
        inst:Remove()
    else
        local anim =
            (workleft < 5 and "low") or
            (workleft < 10 and "med") or
            "full"
        inst.AnimState:PlayAnimation(anim)
    end
end

local function onload(inst, data)
    if inst.components.workable then
        local workleft = inst.components.workable.workleft or 15
        local anim =
            (workleft < 5 and "low") or
            (workleft < 10 and "med") or
            "full"
        inst.AnimState:PlayAnimation(anim)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, 1)

    inst.MiniMapEntity:SetIcon(assets_id .. ".tex")

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("full")

    inst:AddTag("boulder")
    inst:AddTag("stella_xinghui")

    MakeSnowCoveredPristine(inst)
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("lootdropper")
    inst.components.lootdropper:SetLoot({ 'stella_xinghuishi', 'stella_xinghuishi', 'rocks', 'rocks', 'ice' })

    local workable = inst:AddComponent("workable")
    workable:SetWorkAction(ACTIONS.MINE)
    workable:SetWorkLeft(15)
    workable:SetOnWorkCallback(OnWork)

    inst:AddComponent("inspectable")
    inst.components.inspectable.nameoverride = "stella_xinghui"

    MakeSnowCovered(inst)
    MakeHauntableWork(inst)

    inst.OnLoad = onload

    return inst
end

return Prefab(prefab_id, fn, assets, prefabs)
