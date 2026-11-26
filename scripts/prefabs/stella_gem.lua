local assets = {
    Asset("ANIM", "anim/stella_gem1.zip"),
    Asset("ANIM", "anim/stella_gem3.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_gem1.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_gem3.xml"),
}

local function MakeGem(num)
    return function()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank("stella_gem" .. num)
        inst.AnimState:SetBuild("stella_gem" .. num)
        inst.AnimState:PlayAnimation("idle")

        inst:AddTag("stella_gem")
        inst:AddTag("lightbattery")

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_gem" .. num .. ".xml"
        inst.components.inventoryitem.imagename = "stella_gem" .. num

        inst:AddComponent("fuel")
        inst.components.fuel.fueltype = FUELTYPE.STELLA_LIGHTBURN
        inst.components.fuel.fuelvalue = 480

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

        inst:AddComponent("tradable")
        inst.components.tradable.rocktribute = 18
        inst.components.tradable.goldvalue = 40

        return inst
    end
end

return Prefab("stella_gem1", MakeGem(1), assets),
    Prefab("stella_gem3", MakeGem(3), assets)
