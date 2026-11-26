local prefab_id = "stella_gun"
local assets_id = "stella_gun"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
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
    owner.AnimState:OverrideSymbol("swap_object", "swap_" .. assets_id, "swap_" .. assets_id)
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
    if owner.components.damagetypebonus then
        owner.components.damagetypebonus:AddBonus("shadow_aligned", inst, 1.5)
        owner.components.damagetypebonus:AddBonus("lunar_aligned", inst, 1.5)
    end
end

---onunequipfn
---@param inst ent
---@param owner ent
local function onunequip(inst, owner)
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
    if owner.components.damagetypebonus then
        owner.components.damagetypebonus:RemoveBonus("shadow_aligned", inst)
        owner.components.damagetypebonus:RemoveBonus("lunar_aligned", inst)
    end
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

---onattack
---@param inst ent
---@param attacker ent
---@param target ent
local function onattack(inst, attacker, target)
    local bbx1, bby1, bbx2, bby2 = target.AnimState:GetVisualBB()
    local fx = SpawnPrefab("stella_gun_fx")
    fx.entity:SetParent(target.entity)
    fx.Transform:SetPosition(0, (bby2 - bby1) * 0.2, 0)
    -- 20%增加2层冰冻
    if target and math.random() < 0.2 then
        if target.components.freezable then
            target.components.freezable:AddColdness(2)
            target.components.freezable:SpawnShatterFX()
            target:DoTaskInTime(1, function()
                if target.components.freezable then
                    target.components.freezable:Unfreeze()
                end
            end)
        end
    end
    -- 30%再造成一次本次攻击力的真实伤害
    if target and math.random() < 0.3 then
        if target.components.health and not target.components.health:IsDead() then
            target.components.health:DoDelta(-inst.components.weapon.damage)
        end
    end
    --范围伤害
    stella_DoAreaAttack(
        target,   -- 以目标为中心
        attacker, -- 攻击者
        4,        -- 攻击范围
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

local function onsave(inst, data)
    data.custom_dmg = inst.components.weapon.damage
end


local function onload(inst, data)
    if data and data.custom_dmg then
        inst.components.weapon.damage = data.custom_dmg
    end
end


local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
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
    inst:AddTag("weapon")
    inst:AddTag("stella_gun")

    inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    if not TheWorld.ismastersim then
        return inst
    end

    -- inst:AddComponent("talker")
    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"
    -- inst.components.inventoryitem:SetOnDroppedFn(function()
    -- end)

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = "stella"
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.35
    -- inst.components.equippable.dapperness = 2

    -- inst.OnLoad = onload
    -- inst.OnSave = onsave

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(100)
    inst.components.weapon:SetRange(18)
    inst.components.weapon:SetOnAttack(onattack)

    inst:AddComponent("planardamage")
    inst.components.planardamage:SetBaseDamage(150)

    inst:AddComponent("stella_sword_killbonus")
    -- inst:AddComponent("stella_gezhixing_sword_lvlup")

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
