local prefab_id = "stella_armor"
local assets_id = "stella_armor"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
}

local prefabs =
{
    prefab_id,
}

local equipslot = {
    EQUIPSLOTS.BELLY,
    EQUIPSLOTS.BODY
}

local equipslotnum = TUNING.MOD_STELLA.equip or 1


local equip_slot = equipslot[equipslotnum] or EQUIPSLOTS.BODY

---onequipfn
---@param inst ent
---@param owner ent
---@param from_ground boolean
local function onequip(inst, owner, from_ground)
    owner.atk_speed = 1.5
    owner.AnimState:OverrideSymbol("swap_body", assets_id, "swap_body")
end

---onunequipfn
---@param inst ent
---@param owner ent
local function onunequip(inst, owner)
    owner.atk_speed = 1
    owner.AnimState:ClearOverrideSymbol("swap_body")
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
    inst.AnimState:PlayAnimation("anim", true)

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    -- inst.Light:SetFalloff(0.5)
    -- inst.Light:SetIntensity(.8)
    -- inst.Light:SetRadius(1.3)
    -- inst.Light:SetColour(128/255, 20/255, 128/255)
    -- inst.Light:Enable(true)

    inst.entity:SetPristine()

    inst:AddTag("nosteal")
    inst:AddTag('hide_percentage')
    inst:AddTag("stella_armor")

    -- inst.MiniMapEntity:SetIcon(prefab_id..".tex")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"
    -- inst.components.inventoryitem:SetOnDroppedFn(function()
    -- end)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = equip_slot
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.2

    inst:AddComponent("armor")
    inst.components.armor:InitIndestructible(0.99)

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
