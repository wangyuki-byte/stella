local prefab_id = "stella_knife"
local assets_id = "stella_knife"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),

    Asset("ANIM", "anim/stella_sword_skin2.zip"),
    Asset("ANIM", "anim/swap_stella_sword_skin2.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_sword_skin2.xml"),

    Asset("ANIM", "anim/stella_sword_skin3.zip"),
    Asset("ANIM", "anim/swap_stella_sword_skin3.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_sword_skin3.xml"),
}

local prefabs =
{
    prefab_id,
}

---onequipfn
---@param inst ent
---@param owner ent
---@param from_ground boolean
local function onequip(inst, owner, from_ground)
    if inst["pifu"] then
        owner.AnimState:OverrideSymbol("swap_object", inst["pifu"], inst["pifu"])
    else
        owner.AnimState:OverrideSymbol("swap_object", "swap_" .. assets_id, "swap_" .. assets_id)
    end
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
end

---onunequipfn
---@param inst ent
---@param owner ent
local function onunequip(inst, owner)
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
end

local AREAATTACK_MUST_TAGS = { "_combat" }
local excludetags_AreaAttack = { "INLIMBO" }
local function stella_DoAreaAttack(centerinst, attacker, range, validfn, attackfn, data)
    if not centerinst then return end
    data = data or {}
    local centerpos = centerinst
    if not centerinst.x then
        centerinst = centerinst:GetPosition()
        centerpos = centerinst
    end
    local combat = attacker.components.combat
    local hitcount = 0
    local x, y, z = centerpos:Get()
    local ents = TheSim:FindEntities(x, y, z, range, AREAATTACK_MUST_TAGS, excludetags_AreaAttack)
    for i, ent in ipairs(ents) do
        if (data.attackself or ent ~= attacker) and
            combat:IsValidTarget(ent) and
            combat:CanTarget(ent) and
            (validfn == nil or validfn(ent, attacker)) then
            if attackfn then
                attackfn(ent, attacker, data)
            else
                local dmg, spdmg = combat:CalcDamage(ent, data.weapon, combat.areahitdamagepercent)
                dmg = data.dmg or dmg
                spdmg = data.spdmg or spdmg
                ent.components.combat:GetAttacked(combat.inst, dmg, data.weapon, data.stimuli, spdmg)
            end
            hitcount = hitcount + 1
        end
    end
    return hitcount
end

local function onattack(inst, attacker, target)
    if target and target.components.health then
        local dmg = target.components.health.currenthealth * 0.005
        target.components.health:DoDelta(-dmg)
    end
    stella_DoAreaAttack(
        attacker,                                        -- 以攻击者为中心
        attacker,                                        -- 攻击者
        attacker.components.combat:GetAttackRange() + 1, -- 攻击范围
        function(ent, doer)
            -- 过滤函数：排除友军、玩家、本次主目标、建筑和墙体
            return not doer.components.combat:IsAlly(ent)
                and (TheNet:GetPVPEnabled() or not ent:HasTag("player"))
                and target ~= ent
                and not (ent:HasTag("structure") or ent:HasTag("wall"))
        end,
        function(ent, doer)
            -- 攻击函数：对每个目标计算伤害并造成伤害
            local dmg, spdmg = doer.components.combat:CalcDamage(ent, inst)
            ent.components.combat:GetAttacked(doer, dmg, inst, nil, spdmg)
        end
    )
end


local function Lightning_ReticuleTargetFn()
    --Cast range is 8, leave room for error (6.5 lunge)
    return Vector3(ThePlayer.entity:LocalToWorldSpace(6.5, 0, 0))
end

local function Lightning_ReticuleMouseTargetFn(inst, mousepos)
    if mousepos ~= nil then
        local x, y, z = inst.Transform:GetWorldPosition()
        local dx = mousepos.x - x
        local dz = mousepos.z - z
        local l = dx * dx + dz * dz
        if l <= 0 then
            return inst.components.reticule.targetpos
        end
        l = 6.5 / math.sqrt(l)
        return Vector3(x + dx * l, 0, z + dz * l)
    end
end

local function Lightning_ReticuleUpdatePositionFn(inst, pos, reticule, ease, smoothing, dt)
    local x, y, z = inst.Transform:GetWorldPosition()
    reticule.Transform:SetPosition(x, 0, z)
    local rot = -math.atan2(pos.z - z, pos.x - x) / DEGREES
    if ease and dt ~= nil then
        local rot0 = reticule.Transform:GetRotation()
        local drot = rot - rot0
        rot = Lerp((drot > 180 and rot0 + 360) or (drot < -180 and rot0 - 360) or rot0, rot, dt * smoothing)
    end
    reticule.Transform:SetRotation(rot)
end

local function Lightning_SpellFn(weapon, doer, pos)
    doer:PushEvent("combat_lunge", { targetpos = pos, weapon = weapon })
end

local function Lightning_ResetElectric(inst)
    inst._electric_lunge_task = nil
end

local function Lightning_OnPreLunge(inst, doer, startingpos, targetpos)
    --@V2C: #HACK so that during lunge, we can trigger electrocute even when dry
    if inst._electric_lunge_task then
        inst._electric_lunge_task:Cancel()
    end
    --@V2C: #HACK delayed because targets' stategraph events are deferred, and they will be checking the electric mults
    inst._electric_lunge_task = inst:DoTaskInTime(2 * FRAMES, Lightning_ResetElectric)
end

local function Lightning_OnLunged(inst, doer, startingpos, targetpos)
    local fx = SpawnPrefab("spear_wathgrithr_lightning_lunge_fx")
    fx.Transform:SetPosition(targetpos:Get())
    fx.Transform:SetRotation(doer:GetRotation())

    -- inst.components.rechargeable:Discharge(inst._cooldown)

    -- inst._lunge_hit_count = nil
end

local function Lightning_OnLungedHit(inst, doer, target)
    -- inst._lunge_hit_count = inst._lunge_hit_count or 0

    -- if inst._lunge_hit_count < TUNING.SPEAR_WATHGRITHR_LIGHTNING_CHARGED_MAX_REPAIRS_PER_LUNGE and
    --     inst.components.upgradeable == nil and
    --     doer.IsValidVictim ~= nil and
    --     doer.IsValidVictim(target)
    -- then
    --     inst._lunge_hit_count = inst._lunge_hit_count + 1
    -- end
end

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
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst.entity:SetPristine()

    inst:AddTag("nosteal")
    inst:AddTag("aoeweapon_lunge")
    inst:AddTag("stella_knife")

    -- inst.MiniMapEntity:SetIcon(prefab_id..".tex")

    inst:AddComponent("aoetargeting")
    inst.components.aoetargeting:SetAllowRiding(false)
    inst.components.aoetargeting:SetAllowWater(true)
    inst.components.aoetargeting:SetRange(99)
    inst.components.aoetargeting.reticule.reticuleprefab = "reticuleline"
    inst.components.aoetargeting.reticule.pingprefab = "reticulelineping"
    inst.components.aoetargeting.reticule.targetfn = Lightning_ReticuleTargetFn
    inst.components.aoetargeting.reticule.mousetargetfn = Lightning_ReticuleMouseTargetFn
    inst.components.aoetargeting.reticule.updatepositionfn = Lightning_ReticuleUpdatePositionFn
    inst.components.aoetargeting.reticule.validcolour = { 1, .75, 0, 1 }
    inst.components.aoetargeting.reticule.invalidcolour = { .5, 0, 0, 1 }
    inst.components.aoetargeting.reticule.ease = true
    inst.components.aoetargeting.reticule.mouseenabled = true

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"
    -- inst.components.inventoryitem:SetOnDroppedFn(function()
    -- end)

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.2

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(168)
    inst.components.weapon:SetRange(3)
    inst.components.weapon:SetOnAttack(onattack)

    inst:AddComponent("planardamage")
    inst.components.planardamage.basedamage = 32

    inst:AddComponent("aoespell")
    inst.components.aoespell:SetSpellFn(Lightning_SpellFn)

    inst:AddComponent("stella_sword_killbonus")

    inst:AddComponent("aoeweapon_lunge")
    inst.components.aoeweapon_lunge:SetDamage(200)
    inst.components.aoeweapon_lunge:SetSound("meta3/wigfrid/spear_lighting_lunge")
    inst.components.aoeweapon_lunge:SetSideRange(1)
    inst.components.aoeweapon_lunge:SetOnPreLungeFn(Lightning_OnPreLunge)
    inst.components.aoeweapon_lunge:SetOnLungedFn(Lightning_OnLunged)
    inst.components.aoeweapon_lunge:SetOnHitFn(Lightning_OnLungedHit)
    inst.components.aoeweapon_lunge:SetStimuli("electric")
    inst.components.aoeweapon_lunge:SetWorkActions()
    inst.components.aoeweapon_lunge:SetTags("_combat")
    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
