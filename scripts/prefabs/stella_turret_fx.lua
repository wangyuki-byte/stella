local function fx()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddNetwork()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    inst:AddTag("FX")

    inst.AnimState:SetBank("yinji")
    inst.AnimState:SetBuild("dapao")
    inst.AnimState:PlayAnimation("star_1")
    inst.AnimState:PushAnimation("over_1", false)

    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetLayer(LAYER_BACKGROUND)
    inst.AnimState:SetSortOrder(3)
    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false
    inst:DoTaskInTime(1.5, inst.Remove)

    --inst.SoundEmitter:PlaySound("dontstarve/common/blackpowder_explo")

    return inst
end

return Prefab("dapao_fx", fx)