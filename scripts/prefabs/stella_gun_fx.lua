local prefab_id = "stella_gun_fx"
local assets_id = "stella_gun_fx"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
}

local prefabs =
{
}
local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()

    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:SetBank('slingshotammo')
    inst.AnimState:PlayAnimation('used_gunpowder', false)
    inst.entity:SetPristine()
    inst:AddTag("fx")
    inst:AddTag("NOBLOCK")
    -- inst.Transform:SetScale(1.3, 1.3, 1.3)
    if not TheWorld.ismastersim then
        return inst
    end

    inst:ListenForEvent("animover", function()
        inst:Remove()
    end)
    return inst
end
return Prefab(prefab_id, fn, assets, prefabs)
