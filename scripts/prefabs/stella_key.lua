local assets = {
    Asset("ANIM", "anim/stella_key.zip"), 
    Asset("ATLAS", "images/inventoryimages/stella_key.xml"),
    Asset("IMAGE", "images/inventoryimages/stella_key.tex"),
}

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("stella_key")
    inst.AnimState:SetBuild("stella_key")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("stella_key")

    if not TheWorld.ismastersim then
        return inst
    end

    inst.entity:SetPristine()

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_key"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_key.xml"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst:AddComponent("inspectable")

    return inst
end

return Prefab("stella_key", fn, assets)
