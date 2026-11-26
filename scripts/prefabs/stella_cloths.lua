local prefab_id = "stella_cloth"
local assets_id = "stella_cloth"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/" .. "swap_" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("MINIMAP_IMAGE", assets_id),
}

local equipslot = {
    EQUIPSLOTS.BELLY,
    EQUIPSLOTS.BODY
}

local equipslotnum = TUNING.MOD_STELLA.equip or 1


local equip_slot = equipslot[equipslotnum] or EQUIPSLOTS.BODY

local prefabs =
{
    prefab_id,
}

local function onequip(inst, owner, from_ground)
    if owner.components.combat then
        owner.components.combat.damagemultiplier = 1.5
    end
    if owner.components.drownable then
        owner.components.drownable.enabled = false
    end
    if owner.Physics then
        owner.Physics:ClearCollidesWith(COLLISION.BOAT_LIMITS)
        owner.Physics:ClearCollidesWith(COLLISION.LAND_OCEAN_LIMITS)
    end
    -- 水花特效
    inst.stella_float_fx_task = inst:DoPeriodicTask(0.3, function()
        if owner.components.drownable and owner.components.drownable:IsOverWater() then
            if owner.sg ~= nil and owner.sg:HasStateTag("moving") then
                local waterfx = SpawnPrefab("weregoose_splash_med1")
                local waterfx2 = SpawnPrefab("weregoose_splash_less1")
                waterfx.entity:SetParent(owner.entity)
                waterfx2.entity:SetParent(owner.entity)
            end
        end
    end)
    --覆盖通道
    if not owner.stella_skin_fine_1 then
        owner.AnimState:OverrideSymbol("torso", "swap_stella_cloth", "torso")
        owner.AnimState:OverrideSymbol("arm_lower", "swap_stella_cloth", "arm_lower")
        owner.AnimState:OverrideSymbol("arm_upper", "swap_stella_cloth", "arm_upper")
        owner.AnimState:OverrideSymbol("arm_upper_skin", "swap_stella_cloth", "arm_upper_skin")
    end
end

local function onunequip(inst, owner)
    if owner.components.combat then
        owner.components.combat.damagemultiplier = 1
    end
    if owner.Physics then
        owner.Physics:CollidesWith(COLLISION.BOAT_LIMITS)
        owner.Physics:CollidesWith(COLLISION.LAND_OCEAN_LIMITS)
    end
    -- 清理水花特效任务
    if inst.stella_float_fx_task then
        inst.stella_float_fx_task:Cancel()
        inst.stella_float_fx_task = nil
    end
    --清除通道覆盖
    if not owner.stella_skin_fine_1 then
        owner.AnimState:ClearOverrideSymbol("torso")
        owner.AnimState:ClearOverrideSymbol("arm_lower")
        owner.AnimState:ClearOverrideSymbol("arm_upper")
        owner.AnimState:ClearOverrideSymbol("arm_upper_skin")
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
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    inst:AddTag("nosteal")
    inst:AddTag("hide_percentage")
    inst:AddTag("stella_cloth")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"


    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = equip_slot
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.2
    inst.components.equippable.dapperness = 6 / 54

    inst:AddComponent("armor")
    inst.components.armor:InitIndestructible(0.99)

    inst:AddComponent("planardefense")
    inst.components.planardefense.basedefense = 0

    -- inst.OnSave = onsave
    -- inst.OnPreLoad = onpreload

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
