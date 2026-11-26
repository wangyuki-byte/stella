local assets = {
    Asset("ANIM", "anim/stella_package.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_package.xml"),
}

local function ondeploy(inst, pt, deployer)
    if inst.components.stella_pack then
        inst.components.stella_pack:Unpack(pt)
        inst:Remove()
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("stella_package")
    inst.AnimState:SetBuild("stella_package")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("stella_package")
    inst:AddTag("canpeek")
    inst:AddTag("nonpackable")

    inst.entity:SetPristine()
    inst:DoTaskInTime(0, function(i)
        if i.replica.inventoryitem then
            i.replica.inventoryitem.CanDeploy = function() return true end
        end
        if i.components.deployable then
            i.components.deployable.CanDeploy = function() return true end
        end
    end)
    if not TheWorld.ismastersim then
        return inst
    end


    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_package.xml"
    inst.components.inventoryitem.imagename = "stella_package"


    inst:AddComponent("deployable")
    inst.components.deployable.ondeploy = ondeploy
    inst.components.deployable:SetDeployMode(DEPLOYMODE.DEFAULT)


    inst:AddComponent("named")
    inst:AddComponent("stella_pack")

    return inst
end

return Prefab("stella_package", fn, assets),
    MakePlacer("stella_package_placer", "stella_package", "stella_package", "idle")
