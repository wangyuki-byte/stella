local prefab_id = "stella_icebox"
local assets_id = "stella_icebox"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_1.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_1.xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_2.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_2.xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_3.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_3.xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_4.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_4.xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_5.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_5.xml"),
    Asset("MINIMAP_IMAGE", assets_id),
}

local prefabs =
{
    prefab_id,
}

local SOUNDS = {
    open  = "dontstarve/wilson/chest_open",
    close = "dontstarve/wilson/chest_close",
    built = "dontstarve/common/chest_craft",
}

local function onopen(inst)
    -- inst.AnimState:PlayAnimation("open")
    inst.SoundEmitter:PlaySound(inst.sounds.open, "open")
end

local function onclose(inst)
    -- inst.AnimState:PlayAnimation("close")
    -- inst.AnimState:PushAnimation("closed", false)
    inst.SoundEmitter:PlaySound(inst.sounds.close, "close")
end

local function onhammered(inst, worker)
    inst.components.lootdropper:DropLoot()
    if inst.components.container ~= nil then
        inst.components.container:DropEverything()
    end
    local fx = SpawnPrefab("collapse_small")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    fx:SetMaterial("wood")
    inst:Remove()
end

local function onhit(inst, worker)
    if inst.components.container ~= nil then
        inst.components.container:DropEverything()
        inst.components.container:Close()
    end
    -- inst.AnimState:PlayAnimation("hit")
    -- inst.AnimState:PushAnimation("close", false)
end



local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    -- inst.entity:AddLight()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle", true)

    inst:AddTag("fridge")
    inst:AddTag("structure")
    inst:AddTag("chest")

    MakeSnowCoveredPristine(inst)

    inst:SetDeploySmartRadius(0.5)

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(assets_id .. ".tex")

    if not TheWorld.ismastersim then
        return inst
    end


    inst.sounds = SOUNDS

    inst:AddComponent("inspectable")

    inst:AddComponent("container")
    inst.components.container:WidgetSetup(prefab_id)
    inst.components.container.onopenfn = onopen
    inst.components.container.onclosefn = onclose
    inst.components.container:EnableInfiniteStackSize(true)

    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(8)
    inst.components.workable:SetOnFinishCallback(onhammered)
    inst.components.workable:SetOnWorkCallback(onhit)

    inst:AddComponent("preserver")
    inst.components.preserver:SetPerishRateMultiplier(-2)

    -- 每30秒自动生成一个冰块
    inst:DoPeriodicTask(30, function(inst)
        if TUNING.MOD_STELLA.icebox then
            if inst.components.container and not inst.components.container:IsFull() then
                local ice = SpawnPrefab("ice")
                if ice then
                    inst.components.container:GiveItem(ice)
                end
            end
        end
    end)

    MakeSnowCovered(inst)

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs),
    MakePlacer("common/" .. prefab_id .. "_placer", assets_id, assets_id, "idle")
