local prefab_id = "stella_sword"
local assets_id = "stella_sword"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),

    Asset("ANIM", "anim/nagisa_sword.zip"),
    Asset("ANIM", "anim/swap_nagisa_sword.zip"),
    Asset("ATLAS", "images/inventoryimages/nagisa_sword.xml"),

    Asset("ANIM", "anim/stella_sword_skin2.zip"),
    Asset("ANIM", "anim/swap_stella_sword_skin2.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_sword_skin2.xml"),

    Asset("ANIM", "anim/stella_sword_skin3.zip"),
    Asset("ANIM", "anim/swap_stella_sword_skin3.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_sword_skin3.xml"),

    Asset("MINIMAP_IMAGE", assets_id),
}

local prefabs =
{
    prefab_id,
}

local function onequip(inst, owner, from_ground)
    if inst["pifu"] then
        owner.AnimState:OverrideSymbol("swap_object", inst["pifu"], inst["pifu"])
    else
        owner.AnimState:OverrideSymbol("swap_object", "swap_" .. assets_id, "swap_" .. assets_id)
    end
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
    -- local skin_build = inst:GetSkinBuild()
    -- if skin_build ~= nil then
    --     owner:PushEvent("equipskinneditem", inst:GetSkinName())
    --     owner.AnimState:OverrideItemSkinSymbol("swap_object", skin_build, "swap_stella_sword", inst.GUID,
    --     "swap_stella_sword")
    -- else
    --     owner.AnimState:OverrideSymbol("swap_object", "swap_stella_sword", "swap_stella_sword")
    -- end
    -- owner.AnimState:Show("ARM_carry")
    -- owner.AnimState:Hide("ARM_normal")
    -- local delta1 = inst.components.stella_sword_lvlup and inst.components.stella_sword_lvlup:Get('purebrilliance') or 0
    -- local delta2 = inst.components.stella_sword_lvlup and inst.components.stella_sword_lvlup:Get('horrorfuel') or 0
    local delta1 = inst.shadow_buff or 0
    local delta2 = inst.moon_buff or 0
    inst.shadow_aligned_buff = 1 + delta1 * 0.01
    inst.lunar_aligned_buff = 1 + delta2 * 0.01
    if owner.components.damagetypebonus then
        owner.components.damagetypebonus:AddBonus("shadow_aligned", inst, inst.shadow_aligned_buff)
        owner.components.damagetypebonus:AddBonus("lunar_aligned", inst, inst.lunar_aligned_buff)
    end
end

---onunequipfn
---@param inst ent
---@param owner ent
local function onunequip(inst, owner)
    -- owner.AnimState:Hide("ARM_carry")
    -- owner.AnimState:Show("ARM_normal")
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
    local skin_build = inst:GetSkinBuild()
    if skin_build ~= nil then
        owner:PushEvent("unequipskinneditem", inst:GetSkinName())
    end
    if owner.components.damagetypebonus then
        owner.components.damagetypebonus:RemoveBonus("shadow_aligned", inst)
        owner.components.damagetypebonus:RemoveBonus("lunar_aligned", inst)
    end
end


local function onsave(inst, data)
    -- 保存
    data.custom_walkspeed = inst.components.equippable.walkspeedmult
    data.custom_dmg = inst.components.weapon.damage
    data.custom_pdmg = inst.components.planardamage:GetBaseDamage()
    data.custom_shadow_aligned_buff = inst.shadow_aligned_buff
    data.custom_lunar_aligned_buff = inst.lunar_aligned_buff
end


local function onload(inst, data)
    -- 加载
    inst.components.equippable.walkspeedmult = data.custom_walkspeed
    inst.components.weapon.damage = data.custom_dmg
    inst.components.planardamage:SetBaseDamage(data.custom_pdmg)
    inst.shadow_aligned_buff = data.custom_shadow_aligned_buff
    inst.lunar_aligned_buff = data.custom_lunar_aligned_buff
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
    -- if inst.components.talker then
    --     inst.components.talker:Say("战斗吧！")
    -- end
end

local function ReticuleTargetFn()
    local player = ThePlayer
    local ground = TheWorld.Map
    local pos = Vector3()
    -- 射程16，留点余量
    -- AOE范围默认为4
    for r = 14, 0, -.25 do
        pos.x, pos.y, pos.z = player.entity:LocalToWorldSpace(r, 0, 0)
        if ground:IsPassableAtPoint(pos:Get()) and not ground:IsGroundTargetBlocked(pos) then
            return pos
        end
    end
    return pos
end


---@param weapon ent 武器本身
---@param doer ent 使用者
---@param pos Vector3 目标位置
---@return boolean|nil, string|nil success, reason
local function SuperJumpSpellFn(weapon, doer, pos)
    -- 触发超级大跳事件
    doer:PushEvent("combat_superjump", {
        targetpos = pos,
        weapon = weapon
    })
    return true
end


---@param weapon ent 武器
---@param doer ent 使用者
---@param startingpos Vector3 起始位置
---@param targetpos Vector3 目标位置
local function OnSuperJumpLand(weapon, doer, startingpos, targetpos)
    if not targetpos then return end
    local x, y, z = targetpos:Get()
    local superjump_fx = SpawnPrefab("superjump_fx")
    if superjump_fx then
        superjump_fx:SetTarget(doer)
    end
    local groundpound = SpawnPrefab("groundpound_fx")
    if groundpound then
        groundpound.Transform:SetPosition(x, y, z)
        local scale = 1
        scale = math.clamp(scale, 1, 2)
        groundpound.Transform:SetScale(scale, scale, scale)
    end
    local ring = SpawnPrefab("groundpoundring_fx")
    if ring then
        ring.Transform:SetPosition(x, y, z)
    end
    local shake_intensity = 0.4
    shake_intensity = math.clamp(shake_intensity, 0.4, 0.8)
    ShakeAllCameras(CAMERASHAKE.VERTICAL, shake_intensity, 0.02, 0.8, doer, 20)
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
    inst.MiniMapEntity:SetIcon(assets_id .. ".tex")
    inst:AddTag("nosteal")
    inst:AddTag("stella_sword")

    inst:AddTag("aoeweapon_leap")
    inst:AddTag("superjump")

    inst.controller_use_attack_distance = 99999

    if not TUNING.IS_SANHEYI then
        inst:AddComponent("aoetargeting")
        inst.components.aoetargeting:SetAllowRiding(false)
        inst.components.aoetargeting:SetRange(99999) -- 射程99999
        inst.components.aoetargeting.reticule.reticuleprefab = "reticuleaoesmall"
        inst.components.aoetargeting.reticule.pingprefab = "reticuleaoesmallping"
        inst.components.aoetargeting.reticule.targetfn = ReticuleTargetFn
        inst.components.aoetargeting.reticule.validcolour = { 1, .75, 0, 1 }
        inst.components.aoetargeting.reticule.invalidcolour = { .5, 0, 0, 1 }
        inst.components.aoetargeting.reticule.ease = true
        inst.components.aoetargeting.reticule.mouseenabled = true
    end

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 28
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(.9, .4, .4)
    inst.components.talker.offset = Vector3(0, 0, 0)
    inst.components.talker.symbol = "swap_object"

    if not TheWorld.ismastersim then
        return inst
    end

    -- inst:AddComponent("talker")

    inst.shadow_buff = 0
    inst.moon_buff = 0

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"

    inst:AddComponent("stella_sword_killbonus")

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = "stella"
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.25

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(85)
    inst.components.weapon:SetRange(2)
    inst.components.weapon:SetOnAttack(onattack)

    if not TUNING.IS_SANHEYI then
        inst:AddComponent("aoeweapon_leap")
        inst.components.aoeweapon_leap.notags = { "player", "structure" }
        inst.components.aoeweapon_leap:SetAOERadius(8) -- 半径8
        inst.components.aoeweapon_leap:SetOnLeaptFn(OnSuperJumpLand)
        inst.components.aoeweapon_leap:SetDamage(250)
    end

    --位面
    inst:AddComponent("planardamage")
    inst.components.planardamage:SetBaseDamage(15)

    inst:AddComponent("locomotor")
    inst.components.locomotor:SetTriggersCreep(false) -- 禁用触手感知
    inst.components.locomotor.walkspeed = 6

    inst:AddComponent("aoespell")
    inst.components.aoespell:SetSpellFn(SuperJumpSpellFn)

    -- inst.OnSave = onsave
    -- inst.OnLoad = onload

    return inst
end

return Prefab(prefab_id, fn, assets, prefabs)
