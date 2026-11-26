local assets = {
    Asset("ANIM", "anim/pycloud.zip"),
}

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("yun")
    inst.AnimState:SetBuild("pycloud")
    inst.AnimState:PlayAnimation("idle")
    inst.AnimState:SetFinalOffset(1) -- 让云渲染在人物之上
    inst:AddTag("FX")
    if not TheWorld.ismastersim then return inst end
    return inst
end

return Prefab("pycloud", fn, assets)
