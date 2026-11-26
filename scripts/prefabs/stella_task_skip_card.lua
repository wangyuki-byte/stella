local assets={
    Asset("ANIM","anim/stella_task_skip_card.zip"),
    Asset("ATLAS","images/inventoryimages/stella_task_skip_card.xml"),
    Asset("IMAGE","images/inventoryimages/stella_task_skip_card.tex"),
}
local function fn()
    local inst=CreateEntity()
    inst.entity:AddTransform();inst.entity:AddAnimState();inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_task_skip_card")
    inst.AnimState:SetBuild("stella_task_skip_card")
    inst.AnimState:PlayAnimation("idle",true)
    inst:AddTag("stella_task_skip_card")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename="stella_task_skip_card"
    inst.components.inventoryitem.atlasname="images/inventoryimages/stella_task_skip_card.xml"
    inst:AddComponent("stackable")
    inst.components.stackable.maxsize=TUNING.STACK_SIZE_SMALLITEM
    MakeHauntableLaunch(inst)
    return inst
end
return Prefab("stella_task_skip_card",fn,assets)
