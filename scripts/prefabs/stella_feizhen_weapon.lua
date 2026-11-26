local assets = {
    Asset("ANIM", "anim/stella_feizhen_weapon.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_feizhen_weapon.xml"),
}

local function OnRightClick(inst, owner)
    if inst.feizhens then
        for _, v in ipairs(inst.feizhens) do
            if v and v:IsValid() then v:Remove() end
        end
    end
    inst.feizhens = {}

    for i = 1, 3 do
        local feizhen = SpawnPrefab("stella_feizhen")
        feizhen.components.stella_controller:Init(owner, i)
        inst.feizhens[i] = feizhen
    end
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("stella_feizhen_weapon")
    inst.AnimState:SetBuild("stella_feizhen_weapon")
    inst.AnimState:PlayAnimation("idle", true)
    inst:AddTag("weapon")
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_feizhen_weapon"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_feizhen_weapon.xml"
    inst:AddComponent("equippable")
    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(34)

    -- 右键施法
    inst.OnRightClick = OnRightClick

    return inst
end

return Prefab("stella_feizhen_weapon", fn, assets)
