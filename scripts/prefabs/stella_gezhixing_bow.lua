local prefab_id = "stella_gezhixing_bow"
local assets_id = "stella_gezhixing_bow"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("MINIMAP_IMAGE", assets_id),
}

local assets_fx = {
    Asset("ANIM", "anim/stella_arrow_fx.zip"),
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


local function Calc(data, charge, isspecialcharge)
    if isspecialcharge then
        return data[3] or 50
    else
        return (data[1] or 20) + (data[2] or 10) * (charge or 0)
    end
end

local function Launch(inst, owner, charge, isspecialcharge)
    inst.components.weapon:SetProjectile("stella_arrow" .. (isspecialcharge and "_magic" or ""))

    local data = inst.stella_projectile_data or { 20, 10, 50 }
    data.maxhits = isspecialcharge and math.huge or 1
    data.infinite_range = isspecialcharge == true
    data.damage1 = Calc(data, charge, isspecialcharge)
    data.speed = 20

    -- 计算目标点（这里用角色面前8格）
    local x, y, z = owner.Transform:GetWorldPosition()
    local angle = -owner.Transform:GetRotation() * DEGREES
    local tx = x + math.cos(angle) * 8
    local tz = z + math.sin(angle) * 8
    local target = CreateEntity()
    target.entity:AddTransform():SetPosition(tx, y + 100, tz)
    target:DoTaskInTime(0, target.Remove)

    inst.components.weapon:LaunchProjectile(owner, target)
    inst.components.weapon:SetProjectile(nil)
end

local function ReticuleTargetFn()
    local player = ThePlayer
    if not player then return Vector3(0, 0, 0) end
    local x, y, z = player.Transform:GetWorldPosition()
    local angle = -player.Transform:GetRotation() * DEGREES
    local tx = x + math.cos(angle) * 8
    local tz = z + math.sin(angle) * 8
    return Vector3(tx, y, tz)
end


local function onsave(inst, data)
    data.custom_dmg = inst.components.weapon.damage or 0
end


local function onload(inst, data)
    inst.components.weapon.damage = data.custom_dmg or 0
end

--发射！范围打击！！！
local function FireArrow(inst, owner)
    -- 获取目标位置
    local x, y, z = owner.Transform:GetWorldPosition()
    local angle = -owner.Transform:GetRotation() * DEGREES
    local tx = x + math.cos(angle) * 8
    local tz = z + math.sin(angle) * 8
    local target_pos = Vector3(tx, y, tz)
    -- 发射子弹
    local num = math.random(10, 15) -- 随机生成 10~15 个子弹
    for i = 1, num do
        inst:DoTaskInTime(math.random() * 3, function()
            local bullet = SpawnPrefab("stella_arrow_fx")
            bullet.damage = 10 + inst.components.weapon.damage / 5                     -- 每个子弹的伤害
            bullet.planardamage = 2 + inst.components.planardamage:GetBaseDamage() / 5 -- 每个子弹的位面伤害

            local random_angle = math.random() * 2 * PI
            local random_radius = math.random() * 8
            bullet.Transform:SetPosition(
                target_pos.x + math.sin(random_angle) * random_radius,
                10,
                target_pos.z + math.cos(random_angle) * random_radius
            )
        end)
    end
end

local function OnRightClick(inst, owner)
    if not TheWorld.ismastersim then
        return
    end
    inst:AddTag('is_attack_fx') --标记一下捏
    FireArrow(inst, owner)
    inst:RemoveTag('is_attack_fx')
end


local function OnCharged(inst)
    inst:AddTag("stella_gezhixing_bow_notcd")
end

local function OnDischarged(inst)
    inst:RemoveTag("stella_gezhixing_bow_notcd")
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

    -- (已移除此处重复的 MakeInventoryPhysics —— 第 144 行已调用过一次，
    --  对同一实体二次 AddPhysics 会叠加物理碰撞体，是原生层崩溃隐患)
    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst:AddTag("stella_gezhixing_bow")

    inst:AddComponent("reticule")
    inst.components.reticule.targetfn = ReticuleTargetFn
    inst.components.reticule.ease = true

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(assets_id .. ".tex")

    inst:AddTag("nosteal")
    inst:AddTag(prefab_id)

    if not TheWorld.ismastersim then
        return inst
    end

    -- inst.OnSave = onsave
    -- inst.OnLoad = onload

    inst.stella_projectile_data = { 20, 10, 50 }

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = 'gezhixing'
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.2

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(0)
    inst.components.weapon:SetRange(20)

    inst:AddComponent("planardamage")
    inst.components.planardamage:SetBaseDamage(0)

    inst:AddComponent("rechargeable")
    inst.components.rechargeable:SetChargeTime(15)
    inst.components.rechargeable:SetOnChargedFn(OnCharged)
    inst.components.rechargeable:SetOnDischargedFn(OnDischarged)
    inst.components.rechargeable:SetCharge(1, true)

    --升级组件
    -- inst:AddComponent("stella_gezhixing_sword_lvlup")
    inst:AddComponent("stella_sword_killbonus")

    inst.OnRightClick = OnRightClick

    inst.Launch = Launch

    return inst
end

local BOMB_MUST_TAGS = { "_combat", "_health" }
local BOMB_CANT_TAGS = { "player", "companion", "INLIMBO" }
local function Drop(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    y = y - 2
    inst.Transform:SetPosition(x, y, z)
    if y <= 1 then
        SpawnPrefab("explode_small").Transform:SetPosition(x, 0, z)
        local ents = TheSim:FindEntities(x, y or 0, z, 4, BOMB_MUST_TAGS, BOMB_CANT_TAGS)
        for k, v in pairs(ents) do
            if v:IsValid() and not v.components.health:IsDead() and v.components.combat then
                v.components.combat:GetAttacked(nil, inst.damage, nil, nil, { planar = inst.planardamage })
            end
        end
        inst:Remove()
    end
end

local function bullet()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.AnimState:SetBank("stella_arrow_fx")
    inst.AnimState:SetBuild("stella_arrow_fx")
    inst.AnimState:PlayAnimation("idle", true)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:DoTaskInTime(0, inst.DoPeriodicTask, FRAMES, Drop)

    return inst
end

return Prefab("stella_arrow_fx", bullet, assets_fx),
    Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
