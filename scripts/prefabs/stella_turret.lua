local assets =
{
    Asset("ANIM", "anim/dapao.zip"),
    Asset("ATLAS", "images/inventoryimages/dapao.xml"),
    Asset("MINIMAP_IMAGE", "dapao"),
}

local brain = require "brains/eyeturretbrain"

-- 被锤子摧毁时的回调，掉落物品并播放崩塌特效
local function onhammered(inst, worker)
    inst.components.lootdropper:DropLoot()

    local fx = SpawnPrefab("collapse_small")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    fx:SetMaterial("wood")
    inst:Remove()
end

-- 建造完成时播放音效
local function onbuilt(inst)
    inst.SoundEmitter:PlaySound("dontstarve/common/sign_craft")
end

local RETARGET_MUST_TAGS = { "_combat" }
local RETARGET_CANT_TAGS = { "INLIMBO", "player", "eyeturret", "engineering" }

-- 选择新目标的函数，优先攻击玩家正在攻击的目标或攻击自己的目标
local function retargetfn(inst)
    local target = inst.components.combat.target
    if target ~= nil and
        target:IsValid() and
        inst:IsNear(target, TUNING.EYETURRET_RANGE + 3) then
        -- 保持当前目标
        return
    end

    local playertargets = {}
    for i, v in ipairs(AllPlayers) do
        if v.components.combat.target ~= nil then
            playertargets[v.components.combat.target] = true
        end
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, TUNING.EYETURRET_RANGE + 3, RETARGET_MUST_TAGS, RETARGET_CANT_TAGS)
    for i, v in ipairs(ents) do
        if v ~= inst and
            v ~= target and
            v.entity:IsVisible() and
            inst.components.combat:CanTarget(v) and
            (playertargets[v] or
                v.components.combat:TargetIs(inst) or
                (v.components.combat.target ~= nil and v.components.combat.target:HasTag("player"))
            ) then
            return v
        end
    end
    return nil
end

-- 判断是否应继续保持当前目标
local function shouldKeepTarget(inst, target)
    return target ~= nil
        and target:IsValid()
        and target.components.health ~= nil
        and not target.components.health:IsDead()
        and inst:IsNear(target, TUNING.EYETURRET_RANGE + 3)
end

-- 用于判断分享目标的实体（同类炮台）
local function ShareTargetFn(dude)
    return dude:HasTag("eyeturret")
end

-- 判断是否对目标激活仇恨（PVP时对玩家，否则对所有）
local function ShouldAggro(combat, target)
    if target:HasTag("player") then
        return TheNet:GetPVPEnabled()
    end
    return true
end

--[[
-- 发射炮弹的函数
local function LaunchProjectile(inst, target)
    if not (inst and target and target:IsValid()) then return end

    local x, y, z = inst.Transform:GetWorldPosition()
    local tx, ty, tz = target.Transform:GetWorldPosition()
    local projectile = SpawnPrefab("stella_turret_project") -- 炮弹预制体

    if projectile then
        projectile.Transform:SetPosition(x, y + 1, z) -- 炮口高度
        if projectile.components.complexprojectile == nil then
            projectile:AddComponent("complexprojectile")
        end
        projectile.components.complexprojectile:SetHorizontalSpeed(15)
        projectile.components.complexprojectile:SetGravity(-25)
        projectile.components.complexprojectile:Launch(Vector3(tx, ty, tz), inst, inst)
    end
end
]] --

-- 被攻击时的回调，设置攻击者为目标并通知附近炮台协同攻击
local function OnAttacked(inst, data)
    local attacker = data ~= nil and data.attacker or nil
    if attacker ~= nil and not PreventTargetingOnAttacked(inst, attacker, "player") then
        inst.components.combat:SetTarget(attacker)
        inst.components.combat:ShareTarget(attacker, 15, ShareTargetFn, 10)
    end
end

local area_range = 8 --攻击范围

-- 武器攻击回调，对目标及周围单位造成伤害和破坏
local function onattack(inst, owner, target)
    -- if target and inst:IsNear(target, 40) then
    --     LaunchProjectile(inst, target)
    -- end
    if target ~= nil and target:IsValid() then
        local fx = SpawnPrefab("dapao_fx")
        fx.Transform:SetPosition(target:GetPosition():Get())

        local x, y, z = target.Transform:GetWorldPosition()
        local exclude_tags = { 'FX', 'NOCLICK', 'INLIMBO', 'player', 'noauradamage', 'companion', "structure",
            "eyeturret", "stella_turret" }
        local ents = TheSim:FindEntities(x, y, z, area_range, nil, exclude_tags)
        for k, v in ipairs(ents) do
            if v and v.components.combat and v ~= target then
                v.components.combat:GetAttacked(inst, inst.components.weapon.damage)
            end

            if v and v.components.workable and v.components.workable:CanBeWorked()
                and v.components.workable.action ~= ACTIONS.NET then
                v.components.workable:Destroy(inst)
            end
        end
    end
end

-- 给炮台装备武器（只在未装备时执行）
local function EquipWeapon(inst)
    if inst.components.inventory and not inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS) then
        local weapon = CreateEntity()
        --[[Non-networked entity]]
        weapon.entity:AddTransform()
        weapon:AddComponent("weapon")
        weapon.components.weapon:SetDamage(inst.components.combat.defaultdamage)
        weapon.components.weapon:SetRange(inst.components.combat.attackrange, inst.components.combat.attackrange + 4)
        -- weapon.components.weapon:SetProjectile("dapao_project")
        weapon.components.weapon:SetOnAttack(onattack)
        weapon:AddComponent("inventoryitem")
        weapon.persists = false
        weapon.components.inventoryitem:SetOnDroppedFn(weapon.Remove)
        weapon:AddComponent("equippable")

        inst.components.inventory:Equip(weapon)
    end
end

-- 炮台主体
local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, .5)

    inst.AnimState:SetBank("dapao")
    inst.AnimState:SetBuild("dapao")
    inst.AnimState:PlayAnimation("idle")

    inst.Transform:SetFourFaced()

    inst:AddTag("stella_turret")
    inst:AddTag("structure")
    inst:AddTag("eyeturret")
    inst:AddTag("smashable_protection")

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon("dapao.tex")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("lootdropper")

    inst:AddComponent("inventory")
    inst:DoTaskInTime(1, EquipWeapon)

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(4)
    inst.components.workable:SetOnFinishCallback(onhammered)

    inst:AddComponent("health")
    inst.components.health:SetMaxHealth(2000) --2000血量
    inst.components.health:StartRegen(5, 1)   --回血

    inst:AddComponent("combat")
    inst.components.combat:SetRange(50)          --攻击距离
    inst.components.combat:SetDefaultDamage(200) --伤害
    inst.components.combat:SetAttackPeriod(3)    --攻击间隔
    inst.components.combat:SetRetargetFunction(1, retargetfn)
    inst.components.combat:SetKeepTargetFunction(shouldKeepTarget)
    inst.components.combat:SetShouldAggroFn(ShouldAggro)

    inst:ListenForEvent("attacked", OnAttacked)
    --inst:ListenForEvent("onhitother", OnHitOther)

    inst:SetStateGraph("SGdapao")
    inst:SetBrain(brain)

    return inst
end

-- 炮弹命中时的回调，移除自身
local function onhit(inst, attacker, target)
    --if target and attacker then  --and attacker.bullet
    --local fx = SpawnPrefab("explosivehit")
    --fx.Transform:SetPosition(target:GetPosition():Get())
    --end

    inst:Remove()
end

-- 炮弹Prefab构造函数
local function project()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    RemovePhysicsColliders(inst)

    inst.AnimState:SetBank("dandao")
    inst.AnimState:SetBuild("dapao")
    inst.AnimState:PlayAnimation("idle", true)
    --inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    --inst.Transform:SetScale(1.2, 1.2, 1.2)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:AddComponent("projectile")
    inst.components.projectile:SetSpeed(15)
    inst.components.projectile:SetLaunchOffset(Vector3(3, 0, 0))
    inst.components.projectile:SetOnHitFn(onhit)

    return inst
end

return Prefab("stella_turret", fn, assets),
    Prefab("stella_turret_project", project, assets),
    MakePlacer("stella_turret_placer", "dapao", "dapao", "idle")
