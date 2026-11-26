local DATA=require("core_stella/data/talents")
local assets={}
for id,def in pairs(DATA.items) do
    assets[#assets+1]=Asset("ANIM","anim/"..def.asset..".zip")
    assets[#assets+1]=Asset("ATLAS","images/inventoryimages/"..id..".xml")
    assets[#assets+1]=Asset("IMAGE","images/inventoryimages/"..id..".tex")
end
local function Make(id)
    return function()
        local def=DATA.items[id]
        local inst=CreateEntity()
        inst.entity:AddTransform();inst.entity:AddAnimState();inst.entity:AddNetwork()
        MakeInventoryPhysics(inst)
        inst.AnimState:SetBank(def.asset);inst.AnimState:SetBuild(def.asset);inst.AnimState:PlayAnimation("idle",true)
        inst:AddTag("stella_talent_item")
        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end
        inst:AddComponent("inspectable");inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.imagename=id
        inst.components.inventoryitem.atlasname="images/inventoryimages/"..id..".xml"
        if id=="stella_universal_stardust" then
            inst:AddComponent("stackable")
            inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM
        end
        MakeHauntableLaunch(inst)
        return inst
    end
end
return Prefab("stella_universal_stardust",Make("stella_universal_stardust"),assets),
    Prefab("stella_abundance_bell",Make("stella_abundance_bell"),assets,{"stella_talent_ring"})
