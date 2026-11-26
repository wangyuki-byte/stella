local assets = {
    Asset("ANIM", "anim/stella_arrow.zip"),
}

-- 生成投掷物 prefab
local function MakeProjectile(prefab, data)
    local bank = data.anim.bank
    local build = data.anim.build
    local animation = data.anim.anim
    local onground = data.anim.onground == true

    local function fn()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        inst.prefabname = prefab

        -- 物理属性
        inst:AddTag("projectile")
        MakeInventoryPhysics(inst)
        inst.Physics:SetFriction(0)
        inst.Physics:SetDamping(10)
        inst.Physics:SetRestitution(0)

        inst.AnimState:SetBank(bank)
        inst.AnimState:SetBuild(build)
        inst.AnimState:PlayAnimation(animation, true)
        -- if onground then
        --     inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
        -- end

        inst.persists = false

        if data.commonfn then
            data.commonfn(inst)
        end

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("projectile")
        inst.components.projectile:SetSpeed(20)
        inst.components.projectile:SetHoming(false)
        inst.components.projectile:SetHitDist(2)
        inst.components.projectile:SetOnHitFn(function(inst, attacker, target)
            if target and target:IsValid() and target.components.health then
                target.components.health:DoDelta(-20, false, inst)
            end
            inst:Remove()
        end)
        inst.components.projectile:SetOnMissFn(inst.Remove)

        if data.masterfn then
            data.masterfn(inst)
        end

        return inst
    end

    return Prefab(prefab, fn, data.assets)
end


local function arrow_common(inst)
    inst.AnimState:SetLightOverride(0.5)
    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
end


local function arrow_master(inst)
    inst:AddComponent("stella_projectile")
end

return MakeProjectile("stella_arrow", {
    anim = { bank = "stella_arrow", build = "stella_arrow", anim = "idle", onground = true },
    assets = assets,
    masterfn = arrow_master,
    commonfn = arrow_common,
})
