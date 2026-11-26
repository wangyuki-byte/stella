local assets = {
    Asset("ANIM", "anim/stella_xingyuan.zip")
}


local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("stella_xingyuan")
    inst.AnimState:SetBuild("stella_xingyuan")
    inst.AnimState:PlayAnimation("idle", true)

    inst.Transform:SetScale(0.9, 0.9, 0.9)

    inst:AddTag("FX")
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then return inst end

    inst.persists = false

    return inst
end

return Prefab("stella_xingyuan_armor", fn, assets)
