local assets = {
    Asset("ANIM", "anim/zisesansejin.zip"),
}

local prefabs = {

}


local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:AddMiniMapEntity()

    MakeCharacterPhysics(inst, 50, .5)
    inst.Physics:SetMass(1000)
    inst.Physics:SetDamping(10)

    inst.AnimState:SetBank("wilson")
    inst.AnimState:SetBuild("zisesansejin")
    inst.AnimState:PlayAnimation("idle_loop")

    inst.MiniMapEntity:SetIcon("stella.tex")

    inst:AddTag("stella_market")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    return inst
end

return Prefab("stella_market", fn, assets, prefabs)
