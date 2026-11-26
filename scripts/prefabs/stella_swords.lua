local function MakeStellaSword(prefab_id, assets_id, damage)
    local assets = {
        Asset("ANIM", "anim/" .. assets_id .. ".zip"),
        Asset("ANIM", "anim/swap_" .. assets_id .. ".zip"),
        Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
        Asset("ANIM", "anim/stella_sword5_skin_1.zip"),
        Asset("ANIM", "anim/swap_stella_sword5_skin_1.zip"),
        Asset("ATLAS", "images/inventoryimages/stella_sword5_skin_1.xml"),
        Asset("MINIMAP_IMAGE", assets_id),
    }

    local prefabs = {}

    local function onequip(inst, owner)
        if inst["pifu"] then
            owner.AnimState:OverrideSymbol("swap_object", inst["pifu"], inst["pifu"])
        else
            owner.AnimState:OverrideSymbol("swap_object", "swap_" .. assets_id, "swap_" .. assets_id)
        end
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    end

    local function onunequip(inst, owner)
        owner.AnimState:Hide("ARM_carry")
        owner.AnimState:Show("ARM_normal")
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

        inst.entity:SetPristine()
        inst.MiniMapEntity:SetIcon(assets_id .. ".tex")

        inst:AddTag("nosteal")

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

        inst:AddComponent("weapon")
        inst.components.weapon:SetDamage(damage)

        return inst
    end

    return Prefab(prefab_id, fn, assets, prefabs)
end

-- 生成四把武器
local stella_sword2 = MakeStellaSword("stella_sword2", "stella_sword2", 68)
local stella_sword3 = MakeStellaSword("stella_sword3", "stella_sword3", 80)
local stella_sword4 = MakeStellaSword("stella_sword4", "stella_sword4", 68)
local stella_sword5 = MakeStellaSword("stella_sword5", "stella_sword5", 50)

return stella_sword2, stella_sword3, stella_sword4, stella_sword5
