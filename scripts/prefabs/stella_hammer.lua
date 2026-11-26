local prefab_id = "stella_hammer"
local assets_id = "stella_hammer"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin1.zip"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_2.zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. "_skin1.zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. "_skin_2.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin1.xml"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_2.xml"),
    Asset("MINIMAP_IMAGE", assets_id),

}

local prefabs =
{
    prefab_id,
}


---@param owner ent 监听事件的实体，即玩家
---@param data {target: ent, action: table} 事件数据
local function onfinishedwork_doubleloot(owner, data)
    -- 检查完成工作的目标是否存在，并且拥有 lootdropper 组件
    if data and data.target and data.target.components.lootdropper then
        -- 从玩家的装备栏获取手持的物品
        local equipped_tool = owner.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)

        -- 检查手持的物品是否存在
        if equipped_tool and equipped_tool.drop_num and equipped_tool.drop_num > 0 then
            -- 使用概率计算来处理小数倍率
            local drop_multiplier = equipped_tool.drop_num

            -- 计算保底的额外掉落次数
            local guaranteed_drops = math.floor(drop_multiplier)
            if guaranteed_drops > 0 then
                for i = 1, guaranteed_drops do
                    data.target.components.lootdropper:DropLoot()
                end
            end
            -- 计算概率的额外掉落次数
            local chance_for_one_more = drop_multiplier - guaranteed_drops
            if chance_for_one_more > 0 and math.random() < chance_for_one_more then
                data.target.components.lootdropper:DropLoot()
            end
        end
    end
end

local function onwork_override(owner, data)
    if data and data.target and data.target.prefab == "daywalker_pillar" and data.target.OnCollided then
        local equipped = owner.components.inventory and owner.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if equipped and equipped.prefab == "stella_hammer" then
            data.target:OnCollided(owner)
        end
    end
end

---onequipfn
---@param inst ent
---@param owner ent
---@param from_ground boolean
local function onequip(inst, owner, from_ground)
    if inst["pifu"] then
        if inst["pifu"] == "swap_stella_hammer_skin1" then
            owner.AnimState:OverrideSymbol("swap_object", inst["pifu"], "swap_stella_hammer")
        else
            owner.AnimState:OverrideSymbol("swap_object", inst["pifu"], inst["pifu"])
        end
    else
        owner.AnimState:OverrideSymbol("swap_object", "swap_stella_hammer", "swap_stella_hammer")
    end

    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
    -- 监听 finishedwork 事件
    owner:ListenForEvent("finishedwork", onfinishedwork_doubleloot)
end

---onunequipfn
---@param inst ent
---@param owner ent
local function onunequip(inst, owner)
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
    owner:RemoveEventCallback("finishedwork", onfinishedwork_doubleloot)
end

local function reticule_target_function(inst)
    return Vector3(ThePlayer.entity:LocalToWorldSpace(3.5, 0.001, 0))
end

local function ReticuleValidFn(inst, reticule, targetpos, alwayspassable, allowwater, deployradius)
    return TheWorld.Map:IsOceanAtPoint(targetpos.x, targetpos.y, targetpos.z, false) and
        not TheWorld.Map:IsGroundTargetBlocked(targetpos)
end

local INITIAL_LAUNCH_HEIGHT = 0.1
local SPEED = 8
local function launch_away(inst, position)
    local ix, iy, iz = inst.Transform:GetWorldPosition()
    inst.Physics:Teleport(ix, iy + INITIAL_LAUNCH_HEIGHT, iz)

    local px, py, pz = position:Get()
    local angle = (180 - inst:GetAngleToPoint(px, py, pz)) * DEGREES
    local sina, cosa = math.sin(angle), math.cos(angle)
    inst.Physics:SetVel(SPEED * cosa, 4 + SPEED, SPEED * sina)
end

local function do_water_explosion_effect(inst, affected_entity, owner, position)
    if affected_entity.components.health then
        local ae_combat = affected_entity.components.combat
        if ae_combat then
            if ae_combat:CanBeAttacked(owner) then
                ae_combat:GetAttacked(owner, 50, inst) -- 你可以自定义伤害
            end
        else
            affected_entity.components.health:DoDelta(-50, nil, inst.prefab, nil, owner)
        end
    elseif affected_entity.components.oceanfishable ~= nil then
        if affected_entity.components.weighable ~= nil then
            affected_entity.components.weighable:SetPlayerAsOwner(owner)
        end

        local projectile = affected_entity.components.oceanfishable:MakeProjectile()
        local ae_cp = projectile.components.complexprojectile
        if ae_cp then
            ae_cp:SetHorizontalSpeed(16)
            ae_cp:SetGravity(-30)
            ae_cp:SetLaunchOffset(Vector3(0, 0.5, 0))
            ae_cp:SetTargetOffset(Vector3(0, 0.5, 0))

            local v_position = affected_entity:GetPosition()
            local launch_position = v_position + (v_position - position):Normalize() * SPEED
            ae_cp:Launch(launch_position, projectile, ae_cp.owningweapon)
        else
            launch_away(projectile, position)
        end
    elseif affected_entity.prefab == "bullkelp_plant" then
        local ae_x, ae_y, ae_z = affected_entity.Transform:GetWorldPosition()
        if affected_entity.components.pickable and affected_entity.components.pickable:CanBePicked() then
            local product = affected_entity.components.pickable.product
            local loot = SpawnPrefab(product)
            if loot ~= nil then
                loot.Transform:SetPosition(ae_x, ae_y, ae_z)
                if loot.components.inventoryitem ~= nil then
                    loot.components.inventoryitem:InheritWorldWetnessAtTarget(affected_entity)
                end
                if loot.components.stackable ~= nil
                    and affected_entity.components.pickable.numtoharvest > 1 then
                    loot.components.stackable:SetStackSize(affected_entity.components.pickable.numtoharvest)
                end
                launch_away(loot, position)
            end
        end

        local uprooted_kelp_plant = SpawnPrefab("bullkelp_root")
        if uprooted_kelp_plant ~= nil then
            uprooted_kelp_plant.Transform:SetPosition(ae_x, ae_y, ae_z)
            launch_away(uprooted_kelp_plant, position + Vector3(0.5 * math.random(), 0, 0.5 * math.random()))
        end

        affected_entity:Remove()
    elseif affected_entity.components.inventoryitem ~= nil then
        launch_away(affected_entity, position)
        affected_entity.components.inventoryitem:SetLanded(false, true)
    elseif affected_entity.waveactive then
        affected_entity:DoSplash()
    elseif affected_entity.components.workable ~= nil and affected_entity.components.workable:GetWorkAction() == ACTIONS.MINE then
        affected_entity.components.workable:WorkedBy(owner, 1)
    end
end

local PLANT_TAGS = { "tendable_farmplant" }
local CANT_HAVE_SPELL_TAGS = { "INLIMBO", "outofreach", "DECOR" }
local FX_RADIUS = 3
local function create_water_explosion(inst, target, position)
    local owner = inst.components.inventoryitem:GetGrandOwner()
    if owner == nil then
        return
    end

    local px, py, pz = position:Get()
    local affected_entities = TheSim:FindEntities(px, py, pz, FX_RADIUS, nil, CANT_HAVE_SPELL_TAGS, nil)
    for _, v in ipairs(affected_entities) do
        if v:IsOnOcean(false) then
            do_water_explosion_effect(inst, v, owner, position)
        end
    end

    -- 生成水柱特效
    for i = 1, 4 do
        local angle = math.rad((i - 1) * 90)
        local ox = px + FX_RADIUS * math.cos(angle)
        local oz = pz + FX_RADIUS * math.sin(angle)
        if TheWorld.Map:IsOceanTileAtPoint(ox, py, oz) and not TheWorld.Map:IsVisualGroundAtPoint(ox, py, oz) then
            local fx = SpawnPrefab("crab_king_waterspout")
            fx.Transform:SetPosition(ox, py, oz)
        end
    end
end


local function ToggleHammer(inst)
    if inst:HasTag("stella_hammer_closed") then
        inst:RemoveTag("stella_hammer_closed")
        inst.all_actions = true
        if inst.components.tool then
            inst.components.tool:SetAction(ACTIONS.HAMMER, 5)
            inst.components.tool:SetAction(ACTIONS.DIG, 5) -- 恢复铲子功能
        end
    else
        inst:AddTag("stella_hammer_closed")
        if inst.components.tool then
            inst.all_actions = nil
            inst.components.tool.actions[ACTIONS.HAMMER] = nil
            inst.components.tool.actions[ACTIONS.DIG] = nil -- 移除铲子功能
            inst:RemoveTag(ACTIONS.HAMMER.id .. "_tool")
            inst:RemoveTag(ACTIONS.DIG.id .. "_tool")
        end
    end
end

local function onsave(inst, data)
    data.all_actions = inst.all_actions
end

local function onload(inst, data)
    if data and data.all_actions then
        inst.all_actions = data.all_actions
        inst:RemoveTag("stella_hammer_closed")
        if inst.components.tool then
            inst.components.tool:SetAction(ACTIONS.HAMMER, 5)
            inst.components.tool:SetAction(ACTIONS.DIG, 5)
        end
    end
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

    -- 指示器
    inst:AddComponent("reticule")
    inst.components.reticule.targetfn = reticule_target_function
    inst.components.reticule.validfn = ReticuleValidFn
    inst.components.reticule.ease = true
    inst.components.reticule.ispassableatallpoints = true

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(assets_id .. ".tex")

    inst:AddTag("nosteal")
    inst:AddTag("stella_hammer")
    inst:AddTag("stella_hammer_closed")
    inst:AddTag("areapicker")
    inst:AddTag("allow_action_on_impassable")
    inst:AddTag('toughworker')
    inst:AddTag("stella_magictool")
    -- inst:AddTag("shears")

    -- inst.MiniMapEntity:SetIcon(prefab_id..".tex")

    if not TheWorld.ismastersim then
        return inst
    end

    inst.drop_num = 0

    inst.all_actions = nil

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"
    -- inst.components.inventoryitem:SetOnDroppedFn(function()
    -- end)

    inst:AddComponent("stella_magictool")

    inst:AddComponent("spellcaster")
    inst.components.spellcaster:SetSpellFn(create_water_explosion)
    inst.components.spellcaster.canuseonpoint_water = true

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.2
    -- inst.components.equippable.dapperness = 2

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(168)
    -- inst.components.weapon:SetOnAttack(onattack)

    inst:AddComponent('tool')
    inst.components.tool:SetAction(ACTIONS.CHOP, 5)
    inst.components.tool:SetAction(ACTIONS.MINE, 5)
    inst.components.tool:SetAction(ACTIONS.NET, 5)
    inst.components.tool:SetAction(ACTIONS.SCYTHE)
    inst.components.tool:EnableToughWork(true)

    -- inst:AddComponent("dislodger")

    -- 添加范围收割组件
    inst:AddComponent("stella_areapicker")
    inst.components.stella_areapicker:SetRadius(7)

    inst.OnSave = onsave
    inst.OnLoad = onload
    inst.ToggleHammer = ToggleHammer

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
