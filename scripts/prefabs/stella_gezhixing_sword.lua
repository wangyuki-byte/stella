local prefab_id = "stella_gezhixing_sword"
local assets_id = "stella_gezhixing_sword"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("MINIMAP_IMAGE", assets_id),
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
end

---onunequipfn
---@param inst ent
---@param owner ent
local function onunequip(inst, owner)
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
end

local function onfinished(inst)
    inst:Remove()
end


-- 这里抄的alt，自己加了点注释
local AREAATTACK_MUST_TAGS = { "_combat" }
local excludetags_AreaAttack = { "INLIMBO" }
-- 区域攻击辅助函数
-- centerinst: 区域中心实体或坐标
-- attacker: 发起攻击的实体
-- range: 攻击半径
-- validfn: 过滤目标的函数，返回true则可攻击
-- attackfn: 对每个目标执行的攻击函数（可自定义），若为nil则用默认攻击方式
-- data: 附加数据表，可自定义传递参数
local function stella_DoAreaAttack(centerinst, attacker, range, validfn, attackfn, data)
    if not centerinst then return end -- 没有中心实体直接返回
    data = data or {}                 -- 确保data为table
    local centerpos = centerinst
    if not centerinst.x then
        -- 如果传入的是实体而不是坐标，则获取实体坐标
        centerinst = centerinst:GetPosition()
        centerpos = centerinst
    end
    local combat = attacker.components.combat -- 攻击者的战斗组件
    local hitcount = 0                        -- 记录命中的目标数量
    local x, y, z = centerpos:Get()
    -- 查找范围内所有带有"_combat"标签且不带"INLIMBO"标签的实体
    local ents = TheSim:FindEntities(x, y, z, range, AREAATTACK_MUST_TAGS, excludetags_AreaAttack)
    for i, ent in ipairs(ents) do
        -- 检查目标是否有效
        if (data.attackself or ent ~= attacker) and         -- 不攻击自己，除非attackself为true
            combat:IsValidTarget(ent) and                   -- 是有效目标
            combat:CanTarget(ent) and                       -- 可以被攻击
            (validfn == nil or validfn(ent, attacker)) then -- 通过自定义过滤
            if attackfn then
                -- 如果有自定义攻击函数，调用它
                attackfn(ent, attacker, data)
            else
                -- 默认攻击方式，计算伤害
                local dmg, spdmg = combat:CalcDamage(ent, data.weapon, combat.areahitdamagepercent)
                dmg = data.dmg or dmg -- 支持自定义伤害
                spdmg = data.spdmg or spdmg
                ent.components.combat:GetAttacked(combat.inst, dmg, data.weapon, data.stimuli, spdmg)
            end
            hitcount = hitcount + 1 -- 命中数+1
        end
    end
    return hitcount -- 返回命中目标数
end


---onattack
---@param inst ent
---@param attacker ent
---@param target ent
local function onattack(inst, attacker, target)
    -- 25%概率三连刺标记
    if math.random() < 0.25 then
        inst:AddTag("stella_triple_atk")
        -- 裂伤增伤
        if target and target:IsValid() then
            if target.stella_bleed_task then
                target.stella_bleed_task:Cancel()
                target.stella_bleed_task = nil
            end
            target:AddTag("stella_bleed")
            local mult = 1.1
            if attacker and (attacker.prefab == "stella" or attacker.prefab == "gezhixing") then
                mult = 1.4
            end
            if target.components.combat then
                --新版引擎的普攻/范围/反伤/重定向都直接调 GetAttacked_Internal,
                --  只替身 GetAttacked 会完全失效; 旧版没有 Internal 时回退替身 GetAttacked。
                local combat = target.components.combat
                local field = combat.GetAttacked_Internal ~= nil and "GetAttacked_Internal" or "GetAttacked"
                if not target._stella_bleed_old_GetAttacked then
                    target._stella_bleed_old_GetAttacked = combat[field]
                    target._stella_bleed_field = field
                end
                combat[field] = function(self, attacker2, damage, weapon, ...)
                    if target:HasTag("stella_bleed") and damage then
                        damage = damage * mult
                    end
                    return target._stella_bleed_old_GetAttacked(self, attacker2, damage, weapon, ...)
                end
                target.stella_bleed_task = target:DoTaskInTime(60, function()
                    target:RemoveTag("stella_bleed")
                    if target._stella_bleed_old_GetAttacked then
                        local c = target.components.combat
                        if c then
                            c[target._stella_bleed_field or field] = target._stella_bleed_old_GetAttacked
                        end
                        target._stella_bleed_old_GetAttacked = nil
                        target._stella_bleed_field = nil
                    end
                    target.stella_bleed_task = nil
                end)
            end
        end
    end

    -- 20%概率生成藤蔓
    if math.random() < 0.2 and attacker and target and target:IsValid() then
        local x, y, z = target.Transform:GetWorldPosition()
        local vine = SpawnPrefab("lunarthrall_plant_vine_end")
        if vine then
            vine.Transform:SetPosition(x, y, z)
            vine.AnimState:PlayAnimation("atk")
            if target.components.combat then
                target.components.combat:GetAttacked(attacker, 34, inst)
            end
            vine:ListenForEvent("animover", function(v)
                v:Remove()
            end)
        end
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

local function onsave(inst, data)
    data.custom_dmg = inst.components.weapon.damage
end


local function onload(inst, data)
    inst.components.weapon.damage = data.custom_dmg
end

local function Counterattack_base(inst, doer, attacker, data, range, atk) -- 反击时
    local x, y, z = doer.Transform:GetWorldPosition()
    local snap
    if inst._dd_fxfn ~= nil then
        snap = inst._dd_fxfn(inst, doer, attacker)
    else
        snap = SpawnPrefab("impact")
        snap.Transform:SetScale(1.5, 1.5, 1.5)
    end
    if inst.components.stella_weaponblock:Counterattack(doer, attacker, data, range, atk) then
        local x1, y1, z1 = attacker.Transform:GetWorldPosition()
        local angle = -math.atan2(z1 - z, x1 - x)
        snap.Transform:SetRotation(angle * RADIANS)
        snap.Transform:SetPosition(x1, y1, z1)
        return true
    else
        snap.Transform:SetPosition(x, y, z)
        return false
    end
end

local function ShieldAtk_sand(inst, doer, attacker, data)
    Counterattack_base(inst, doer, attacker, data, 8, 3) -- 8距离 3倍率
end

local function ShieldAtkStay_sand(inst, doer, attacker, data)
    inst.components.stella_weaponblock:Counterattack(doer, attacker, data, 8, 1.5) -- 同上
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

    -- inst.Light:SetFalloff(0.5)
    -- inst.Light:SetIntensity(.8)
    -- inst.Light:SetRadius(1.3)
    -- inst.Light:SetColour(128/255, 20/255, 128/255)
    -- inst.Light:Enable(true)

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(assets_id .. ".tex")

    inst:AddTag("nosteal")
    inst:AddTag("stella_gezhixing_sword")

    -- inst.MiniMapEntity:SetIcon(prefab_id..".tex")

    if not TheWorld.ismastersim then
        return inst
    end


    -- inst.OnSave = onsave
    -- inst.OnLoad = onload

    -- inst:AddComponent("talker")
    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"
    -- inst.components.inventoryitem:SetOnDroppedFn(function()
    -- end)
    -- inst:AddComponent("stella_gezhixing_sword_lvlup")
    inst:AddComponent("stella_sword_killbonus")


    inst:AddComponent("stella_weaponblock")                              -- 振刀
    inst.components.stella_weaponblock.atkfn = ShieldAtk_sand            -- 应该是首次振刀的
    inst.components.stella_weaponblock.atkstayingfn = ShieldAtkStay_sand -- 应该是后续振刀的

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = 'gezhixing'
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1
    -- inst.components.equippable.dapperness = 2

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(108)
    inst.components.weapon:SetOnAttack(onattack)

    inst:AddComponent("planardamage")
    inst.components.planardamage:SetBaseDamage(20)

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
