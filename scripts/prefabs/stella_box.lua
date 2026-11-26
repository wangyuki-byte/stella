local assets = {
    Asset("ANIM", "anim/stella_box.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_box.xml"),
    Asset("IMAGE", "images/inventoryimages/stella_box.tex"),
}

local function OnOpen(inst, doer)
    if doer and doer.components.inventory then
        -- 随机掉落
        local loot_table = TUNING.MOD_STELLA.STELLA_BOX_LOOT
        local rand = math.random()
        local acc = 0
        for _, v in ipairs(loot_table) do
            acc = acc + v.chance
            if rand <= acc then
                local loot = SpawnPrefab(v.prefab)
                if loot then
                    doer.components.inventory:GiveItem(loot)
                end
                break
            end
        end
    end
    if inst.components.stackable and inst.components.stackable:StackSize() > 1 then
        inst.components.stackable:Get(1):Remove()
    else
        inst:Remove()
    end
end

local function OnUnlockWithKey(inst, doer, key)
    -- 消耗钥匙
    if key and key:IsValid() then
        if key.components.stackable and key.components.stackable:StackSize() > 1 then
            key.components.stackable:Get(1):Remove()
        else
            key:Remove()
        end
        -- 掉落奖励
        if inst.OnOpenStellaBox then
            inst:OnOpenStellaBox(doer)
        end
    end
end


local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_box")
    inst.AnimState:SetBuild("stella_box")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("stella_box")

    if not TheWorld.ismastersim then
        return inst
    end

    inst.entity:SetPristine()

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_box"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_box.xml"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst.OnOpenStellaBox = OnOpen
    inst.OnUnlockWithKey = OnUnlockWithKey

    return inst
end

return Prefab("stella_box", fn, assets)
