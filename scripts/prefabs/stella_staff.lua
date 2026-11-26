local prefab_id = "stella_staff"
local assets_id = "stella_staff"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_2.zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. "_skin_2.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_2.xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_3.zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. "_skin_3.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_3.xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_4.zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. "_skin_4.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_4.xml"),
    Asset("MINIMAP_IMAGE", assets_id),
}

local prefabs =
{
    prefab_id,
}

local function onsave(inst, data)
    data.custom_dmg = inst.components.weapon.damage
end


local function onload(inst, data)
    if data then
        if data.custom_dmg ~= nil and inst.components.weapon then
            inst.components.weapon:SetDamage(data.custom_dmg)
        end
    end
end

local function onequip(inst, owner, from_ground)
    if inst["pifu"] then
        if inst["pifu"] == 'swap_stella_hammer_skin1' then
            owner.AnimState:OverrideSymbol("swap_object", inst["pifu"], "swap_stella_hammer")
        else
            owner.AnimState:OverrideSymbol("swap_object", inst["pifu"], inst["pifu"])
        end
    else
        owner.AnimState:OverrideSymbol("swap_object", "swap_" .. assets_id, "swap_" .. assets_id)
    end

    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
    if inst.Light then
        inst.Light:Enable(true)
        inst.entity:SetParent(owner.entity)
    end
end

local function onunequip(inst, owner)
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
    if inst.Light then
        inst.Light:Enable(true)
        inst.entity:SetParent(nil)
    end
end

local function onattack(inst, attacker, target)
    if target and target.components.health and not target.components.health:IsDead() then
        if target.components.combat then
            target.components.combat:GetAttacked(attacker, (target.components.health.maxhealth or 100) * 0.01)
        end
    end
    if target and target:IsValid() then
        local bbx1, bby1, bbx2, bby2 = target.AnimState:GetVisualBB()
        local fx = SpawnPrefab("round_puff_fx_sm")
        fx.entity:SetParent(target.entity)
        fx.Transform:SetPosition(0, (bby2 - bby1) * 0.2, 0)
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

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst.entity:AddLight()
    inst.Light:SetFalloff(0.9)
    inst.Light:SetIntensity(.9)
    inst.Light:SetRadius(5)
    inst.Light:SetColour(255 / 255, 255 / 255, 128 / 255) -- 淡黄色
    inst.Light:Enable(true)

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    inst:AddTag("nosteal")
    inst:AddTag("staffcast")
    inst:AddTag("stella_magictool2")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("stella_magictool")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.3

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(34)
    inst.components.weapon:SetRange(10, 15)
    inst.components.weapon:SetOnAttack(onattack)

    inst:AddComponent('blinkstaff')

    -- inst:AddComponent("stella_gezhixing_sword_lvlup")
    inst:AddComponent("stella_sword_killbonus")

    inst:AddComponent("planardamage")
    inst.components.planardamage:SetBaseDamage(0)

    -- inst.OnSave = onsave
    -- inst.OnLoad = onload

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
