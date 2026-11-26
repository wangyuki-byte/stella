local assets = {
    Asset("ANIM", "anim/stella_feizhen.zip"),
    Asset("ANIM", "anim/stella_feizhen_tail.zip"),
}

local WEIGHTED_TAIL_FXS = {
    ["idle1"] = 1,
    ["idle2"] = .5,
}

local function CreateTailFx()
    local inst = CreateEntity()
    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst.entity:SetCanSleep(false)
    inst.persists = false

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.AnimState:SetBank("stella_feizhen_tail")
    inst.AnimState:SetBuild("stella_feizhen_tail")
    inst.AnimState:PlayAnimation(weighted_random_choice(WEIGHTED_TAIL_FXS))
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetLightOverride(0.3)
    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst:ListenForEvent("animover", inst.Remove)
    return inst
end

local function CalVelocity(pos, old_pos, dt)
    local dx = pos.x - old_pos.x
    local dz = pos.z - old_pos.z
    local speed = math.sqrt(dx * dx + dz * dz) / dt
    return speed
end

local function CalAngle(pos, old_pos)
    local x1 = old_pos.x
    local z1 = old_pos.z
    local x2 = pos.x
    local z2 = pos.z
    local angle = math.atan2(z1 - z2, x2 - x1) / DEGREES
    return angle
end

local function UpdateTail(inst)
    local x, _, z = inst.Transform:GetWorldPosition()
    local time = GetTime()
    if not inst:HasTag('NoTail') then
        local speed = CalVelocity({ x = x, z = z }, inst.last_pos, time - inst.last_time)
        speed = math.min(speed, 65)
        local scale = ((speed > 5) and ((speed / 30 - 1) * 0.6 + 1.2) or 0) * 1
        local tail = CreateTailFx()
        tail.Transform:SetScale(scale, scale, scale)
        tail.Transform:SetPosition(x, 0, z)
        local angle = CalAngle({ x = x, z = z }, inst.last_pos)
        tail.Transform:SetRotation(angle)
    end
    inst.last_pos = { x = x, z = z }
    inst.last_time = time
end

local function FindTarget(inst)
    local owner = inst.stella_owner
    if owner then
        local x, y, z = owner.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 8, { "_combat" }, { "player", "INLIMBO" })
        for _, v in ipairs(ents) do
            if v ~= owner and v.components.health and not v.components.health:IsDead() then
                return v
            end
        end
    end
end

local function AttackNearby(inst)
    local target = FindTarget(inst)
    if target and target.components.combat then
        target.components.combat:GetAttacked(inst.stella_owner, 34)
        -- 可加攻击特效
    end
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("stella_feizhen")
    inst.AnimState:SetBuild("stella_feizhen")
    inst.AnimState:PlayAnimation("idle", true)
    inst.AnimState:SetLightOverride(0.3)
    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.Transform:SetScale(1.5, 1.5, 1.5)
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")
    inst.entity:SetCanSleep(false)
    inst.persists = false

    -- 光效
    inst.entity:AddLight()
    inst.Light:SetFalloff(0.5)
    inst.Light:SetIntensity(0.8)
    inst.Light:SetRadius(2.5)
    inst.Light:SetColour(0.5, 0.7, 1)
    inst.Light:Enable(true)
    inst.Light:EnableClientModulation(true)

    MakeInventoryPhysics(inst)
    inst.Physics:ClearCollidesWith(COLLISION.LIMITS)
    inst.Physics:ClearCollisionMask()
    inst.Physics:CollidesWith(COLLISION.GROUND)
    MakeInventoryFloatable(inst, "med", 0.05, { 1.1, 0.5, 1.1 }, true, -9)

    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.stella_owner = nil

    -- 尾迹刷新
    local x, _, z = inst.Transform:GetWorldPosition()
    inst.last_pos = { x = x, z = z }
    inst.last_time = GetTime()
    inst:DoPeriodicTask(0, function() UpdateTail(inst) end)

    inst:AddComponent("stella_controller")
    -- 自动攻击
    inst:DoPeriodicTask(1, function() AttackNearby(inst) end)

    return inst
end

return Prefab("stella_feizhen", fn, assets)
