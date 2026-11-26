local assets = {
    Asset("ANIM", "anim/stella_nongsuo.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_nongsuo.xml"),
}

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("stella_nongsuo")
    inst.AnimState:SetBuild("stella_nongsuo")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("stella_nongsuo")

    if not TheWorld.ismastersim then
        return inst
    end

    inst.entity:SetPristine()

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_nongsuo"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_nongsuo.xml"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    return inst
end

return Prefab("stella_nongsuo", fn, assets)
