local prefab_id = "stella_magic_stone"
local assets_id = "brilliance_projectile_fx"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    -- Asset("ANIM", "anim/brilliance_projectile_fx.zip"),
}

local prefabs =
{
    prefab_id,
}

local function OnUpdate(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 2.5, { "_combat" }, { "INLIMBO", "player", "wall", "structure" })
    for _, v in ipairs(ents) do
        if v:IsValid() and v.components.health and not v.components.health:IsDead() then
            -- 造成效果
            local sp = 200
            local planar = math.floor(sp * 0.5)
            if v.components.combat then
                v.components.combat:GetAttacked(inst._owner, sp, inst, nil, { planar = planar })
            end
            inst:Remove()
            return
        end
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle_loop", true)
    inst.entity:SetPristine()
    inst:AddTag("projectile")
    inst:AddTag("NOBLOCK")
    inst.AnimState:SetSymbolMultColour("light_bar", 1, 1, 1, .5)
    inst.AnimState:SetSymbolBloom("light_bar")
    --inst.AnimState:SetSymbolBloom("pb_energy_loop")
    inst.AnimState:SetSymbolBloom("glow")
    --inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetLightOverride(.5)

    inst.Transform:SetScale(1.2, 1.2, 1.2)
    -- 设置固定朝向
    -- inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    -- 设置渲染层和排序顺序
    -- inst.AnimState:SetLayer(LAYER_BACKGROUND)
    -- inst.AnimState:SetSortOrder(2) -- 数字越小，越靠近地面

    if not TheWorld.ismastersim then
        return inst
    end
    MakeInventoryPhysics(inst)
    if inst.Physics then
        inst.Physics:ClearCollidesWith(COLLISION.BOAT_LIMITS)
        inst.Physics:ClearCollidesWith(COLLISION.LAND_OCEAN_LIMITS)
    end
    inst.persists = false

    inst:DoPeriodicTask(0, OnUpdate)

    inst:DoTaskInTime(1.5, function() inst:Remove() end)

    return inst
end

return Prefab(prefab_id, fn, assets, prefabs)
