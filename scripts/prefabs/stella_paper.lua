local assets = {
    Asset("ANIM", "anim/stella_paper.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_paper.xml"),
}

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("stella_paper")
    inst.AnimState:SetBuild("stella_paper")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("stella_paper")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_paper.xml"
    inst.components.inventoryitem.imagename = "stella_paper"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    return inst
end

return Prefab("stella_paper", fn, assets)
