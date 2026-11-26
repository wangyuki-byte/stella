local prefab_id = "stella_butterfly_fx"
local assets_id = "stella_butterfly_fx"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
}

local prefabs =
{
}

local function butterfly_fx(name)
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        -- inst.entity:AddLight()
        inst.entity:AddMiniMapEntity()
        inst.entity:AddNetwork()
        inst.entity:AddSoundEmitter()
        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank(assets_id)
        inst.AnimState:SetBuild(assets_id)
        inst.AnimState:PlayAnimation(name, false)

        inst.entity:SetPristine()
        inst:AddTag("fx")

        inst.Transform:SetScale(1.3, 1.3, 1.3)

        if not TheWorld.ismastersim then
            return inst
        end

        inst:ListenForEvent("animover", function()
            inst:Remove()
        end)

        return inst
    end
    return Prefab("stella_butterfly_" .. name, fn, assets, prefabs)
end

return butterfly_fx("backtome"),
    butterfly_fx("qingjunwusi"),
    butterfly_fx("startlightfx")
