local prefab_id = "stella_hat2"
local assets_id = "stella_hat2"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/" .. assets_id .. "2.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("MINIMAP_IMAGE", assets_id),
}

local prefabs =
{
    prefab_id,
}




local function onequip(inst, owner, from_ground)
    owner.if_save = true
    --未开启皮肤时
    inst:DoTaskInTime(0, function()
        if not owner.stella_skin_fine_1 then
            owner.AnimState:OverrideSymbol("swap_hat", assets_id, 'swap_hat')
            owner.AnimState:Show("HAT")
            owner.AnimState:Hide("HAIR_HAT")
            owner.AnimState:Show("HAIR_NOHAT")
            owner.AnimState:Show("HAIR")

            owner.AnimState:Show("HEAD")
            owner.AnimState:Hide("HEAD_HAT")
            owner.AnimState:Hide("HEAD_HAT_NOHELM")
            owner.AnimState:Hide("HEAD_HAT_HELM")
        else
            owner.AnimState:OverrideSymbol("swap_hat", assets_id .. '2', 'swap_hat')
            owner.AnimState:Show("HAT")
            owner.AnimState:Hide("HAIR_HAT")
            owner.AnimState:Show("HAIR_NOHAT")
            owner.AnimState:Show("HAIR")

            owner.AnimState:Show("HEAD")
            owner.AnimState:Hide("HEAD_HAT")
            owner.AnimState:Hide("HEAD_HAT_NOHELM")
            owner.AnimState:Hide("HEAD_HAT_HELM")
        end
    end)
    if owner and owner.components.temperature then
        owner.components.temperature:SetTemp(30)
    end
    -- if inst.fx ~= nil then
    --     inst.fx:Remove()
    -- end
    -- inst.fx = SpawnPrefab("stella_hat_fx")
    -- local follower = inst.fx.entity:AddFollower()
    -- if follower ~= nil then
    --     follower:FollowSymbol(owner.GUID, "swap_hat", -90, -100, 0)
    -- end
    -- inst.fx.entity:SetParent(owner.entity)
    -- inst.fx.Transform:SetPosition(0, 1.8, 0)
end


local function onunequip(inst, owner)
    owner.if_save = false
    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:ClearOverrideSymbol("headbase_hat")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAIR_HAT")
    owner.AnimState:Show("HAIR_NOHAT")
    owner.AnimState:Show("HAIR")

    if owner:HasTag("player") then
        owner.AnimState:Show("HEAD")
        owner.AnimState:Hide("HEAD_HAT")
        owner.AnimState:Hide("HEAD_HAT_NOHELM")
        owner.AnimState:Hide("HEAD_HAT_HELM")
    end
    if owner and owner.components.temperature then
        owner.components.temperature:SetTemp(nil)
    end
    -- if inst.fx ~= nil then
    --     inst.fx:Remove()
    --     inst.fx = nil
    -- end
end



local function onsave(inst, data)
    if inst.isfull then
        data.isfull = inst.isfull
    end
end


local function onload(inst, data)
    if data then
        if data.isfull then
            inst.isfull = data.isfull
        end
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
    inst.AnimState:PlayAnimation("anim")

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(assets_id .. ".tex")

    inst:AddTag("nosteal")
    inst:AddTag("stella_hat2")
    inst:AddTag("hide_percentage")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"


    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.HAT or EQUIPSLOTS.HEAD
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.15
    inst.components.equippable.dapperness = 12 / 54
    inst.components.equippable.insulated = true

    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(9.99)

    inst:AddComponent("armor")
    inst.components.armor:InitIndestructible(0.8)

    inst.OnSave = onsave
    inst.OnLoad = onload

    -- inst:DoPeriodicTask(1200, function()
    --     if inst.components.inventoryitem and inst.components.inventoryitem.owner then
    --         inst.components.inventoryitem.owner.if_save = true
    --     end
    -- end)

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
