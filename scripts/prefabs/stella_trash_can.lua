local prefab_id = "stella_trash_can"
local assets_id = "stella_trash_can"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
}

local prefabs =
{
    prefab_id,
}


local function douseitem(inst)
    local container = inst.components.container
    if not container then return end
    for k, v in pairs(container.slots) do
        if v and v.components.finiteuses then
            v.components.finiteuses:Use(1)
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
    inst.components.container:WidgetSetup("stella_trash_can")
    inst.components.container.onopenfn = function(inst)
        inst.AnimState:PushAnimation("open", true)
    end
    inst.components.container.onclosefn = function(inst)
        inst.AnimState:PushAnimation("idle", true)
    end

    inst:AddComponent("preserver")
    inst.components.preserver:SetPerishRateMultiplier(2)

    inst:DoPeriodicTask(15, douseitem)

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs),
    MakePlacer("common/inventory/" .. prefab_id .. "_placer", "stella_trash_can", "stella_trash_can", "idle")
