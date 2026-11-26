local assets = {
    Asset("ANIM", "anim/stella_hat_skin_1_plus.zip"),
}

local function RemoveBodyFx(inst, owner, fx_index)
    if owner[fx_index] ~= nil then
        owner[fx_index]:Remove()
        owner[fx_index] = nil
    end
end

local function AddBodyFx(inst, owner, fx_index, anim_name, offset_x, offset_y, offset_z)
    if not owner then
        return
    end

    inst:RemoveBodyFx(owner, fx_index)

    owner[fx_index] = inst
    if owner[fx_index] then
        if owner[fx_index]["AnimState"] then
            owner[fx_index]["AnimState"]:PlayAnimation(anim_name, true)
        end
        owner[fx_index]["entity"]:AddFollower()
        owner[fx_index]["entity"]:SetParent(owner["entity"])
        owner[fx_index]["Follower"]:FollowSymbol(owner["GUID"], "swap_hat", offset_x, offset_y, offset_z)
    end
end


local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("stella_hat_skin_1_plus")
    inst.AnimState:SetBuild("stella_hat_skin_1_plus")
    inst.AnimState:PlayAnimation("idle", true)
    inst.Transform:SetFourFaced()
    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst.AddBodyFx = AddBodyFx
    inst.RemoveBodyFx = RemoveBodyFx
    inst.persists = false
    return inst
end

return Prefab("stella_hat_skin_1_plus_fx", fn, assets)
