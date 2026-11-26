local prefab_id = "stella_magictool"
local assets_id = "stella_hammer"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin1.zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. "_skin1.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin1.xml"),

}

local prefabs =
{
    prefab_id,
}


---onequipfn
---@param inst ent
---@param owner ent
---@param from_ground boolean
local function onequip(inst, owner, from_ground)
    owner.AnimState:OverrideSymbol("swap_object", "swap_stella_hammer_skin1", "swap_stella_hammer")
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
end

---onunequipfn
---@param inst ent
---@param owner ent
local function onunequip(inst, owner)
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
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
    inst.MiniMapEntity:SetIcon(assets_id .. ".tex")

    inst:AddTag("nosteal")
    inst:AddTag("stella_magictool")

    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.2

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(68)

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
