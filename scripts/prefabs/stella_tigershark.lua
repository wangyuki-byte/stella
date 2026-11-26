---@diagnostic disable: undefined-global, lowercase-global
-- 虎鲨（成年体）
-- 能力参考 workshop 1505270912 的虎鲨：跳跃扑击 + 落地震荡、嘲讽、进食回血、顺手采集
-- 但所有能力都只对怪物生效，对玩家 / 玩家的随从 / 玩家的建筑没有任何伤害和负面效果

local assets = {
    Asset("ANIM", "anim/tigershark_ground_build.zip"),
    Asset("ANIM", "anim/tigershark_ground.zip"),
    -- 水里那套。tigershark_water.zip（动画库）和 tigershark_water_ripples_build.zip
    -- 本来就在，只有 tigershark_water_build.zip 是从参考 mod 复制过来的
    Asset("ANIM", "anim/tigershark_water_build.zip"),
    Asset("ANIM", "anim/tigershark_water.zip"),
    Asset("ANIM", "anim/tigershark_water_ripples_build.zip"),
}

local prefabs = {
    "stella_tigershark_shadow",
    "groundpound_fx",
    "groundpoundring_fx",
}

local brain = require "brains/stella_tigersharkbrain"
local SharkUtil = require "core_stella/utils/sharkutil"

local function OnSave(inst, data)
    data.build = inst.build
end

local function OnLoad(inst, data)
    if data ~= nil then
        inst.build = data.build
    end
end

-- 跳跃扑击的落地震荡：只对怪物造成伤害，不破坏任何建筑、不推船、不掀翻玩家物品
local function SetupGroundPounder(inst)
    inst:AddComponent("groundpounder")
    local gp = inst.components.groundpounder

    gp:UseRingMode() -- 同一个目标只会被打到一次
    gp.numRings = 3
    gp.initialRadius = 2
    gp.radiusStepDistance = 4
    gp.ringWidth = 3
    gp.ringDelay = 0.1
    gp.damageRings = 3
    gp.destructionRings = 0     -- ★ 不破坏任何东西
    gp.platformPushingRings = 0 -- ★ 不推船
    gp.inventoryPushingRings = 0-- ★ 不掀翻地上的物品
    gp.burner = false
    gp.destroyer = false
    gp.workefficiency = nil
    gp.groundpounddamagemult = 1

    -- 双保险：就算哪天 Combat:CanTarget 被绕过，这些标签的东西也不会被震荡波碰到
    gp.noTags = {
        "FX", "NOCLICK", "DECOR", "INLIMBO", "groundpound_immune",
        "player", "playerghost", "playercontrolled", "companion", "structure",
        "stella_tigershark", "stella_sharkitten",
    }

    -- 落地顺手把附近的天然树木/石头采了（只采天然资源，绝不碰玩家建筑）
    gp.groundpoundFn = function(shark)
        SharkUtil.StompHarvest(shark, 8)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddDynamicShadow()
    inst.entity:AddNetwork()
    inst.Transform:SetFourFaced()
    inst.DynamicShadow:SetSize(6, 3)
    inst.Transform:SetScale(0.8, 0.8, 0.8)
    inst:AddTag("scarytoprey")
    inst:AddTag("stella_tigershark")
    inst:AddTag("largecreature")
    -- inst:AddTag("epic")
    inst:AddTag("notargetstun")
    -- inst:AddTag("monster")

    MakeCharacterPhysics(inst, 10, 0.5)
    inst.AnimState:SetBank("tigershark")
    inst.AnimState:SetBuild("tigershark_ground_build")
    inst.AnimState:PlayAnimation("idle", true)
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.leap_ready = true -- 跳跃扑击的冷却好了没
    inst._stella_aquatic = false -- 现在是水里形态还是陆地形态（false = 陆地）
    inst.CanFly = false -- 水里扑击攒够两刀才能用，参考 mod 同名字段
    inst.AttackCounter = 0 -- 水里的咬击计数，满 2 次就接一次跃出水面

    inst:AddComponent("inspectable")
    inst:AddComponent("locomotor")
    inst.components.locomotor.walkspeed = 20
    inst.components.locomotor.runspeed = 25

    if inst.Physics then
        inst.Physics:ClearCollidesWith(COLLISION.BOAT_LIMITS)
        inst.Physics:ClearCollidesWith(COLLISION.LAND_OCEAN_LIMITS)
    end

    inst:AddComponent("health")
    inst.components.health:SetMaxHealth(300000)
    inst.components.health.absorb = 0.8
    inst.components.health:StartRegen(100, 1)

    inst:AddComponent("combat")
    inst.components.combat:SetDefaultDamage(5000)
    inst.components.combat.playerdamagepercent = 0.5
    inst.components.combat:SetRange(4, 4)
    inst.components.combat:SetAttackPeriod(3)

    inst:AddComponent('planardamage')
    inst.components.planardamage.basedamage = 1000

    inst:AddComponent('planardefense')
    inst.components.planardefense.basedefense = 500

    -- ★ 只打怪物，绝对不伤玩家。
    -- 放在其它组件之前：groundpounder 落地震荡的伤害也是走 combat:DoAttack 出去的，
    -- 先包好 combat，后面任何组件拿到的都是"只对怪物生效"的版本。
    SharkUtil.ApplyMonsterOnlyCombat(inst)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup('stella_tigershark')
    inst.components.container:EnableInfiniteStackSize(true)
    inst.components.container.skipclosesnd = true
    inst.components.container.skipopensnd = true

    -- 会自己捡地上的东西吃，吃完回血（参考 mod 的虎鲨也是只有 eater 没有 hunger）
    inst:AddComponent("eater")
    inst.components.eater.foodprefs = { "MEAT" }
    inst.components.eater.ablefoods = { "MEAT", "VEGGIE", "GENERIC" }

    inst:ListenForEvent("death", function(inst)
        -- 掉落容器物品
        if inst.components.container then
            local x, y, z = inst.Transform:GetWorldPosition()
            inst.components.container:DropEverything(Vector3(x, y, z))
        end
        local owner = inst.components.follower and inst.components.follower.leader
        -- 延迟1秒生成新的0级虎鲨
        local x, y, z = inst.Transform:GetWorldPosition()
        inst:DoTaskInTime(1, function()
            local new_shark = SpawnPrefab("stella_tigershark")
            if new_shark then
                new_shark.Transform:SetPosition(x + math.random(-2, 2), y, z + math.random(-2, 2))
                if owner and owner:IsValid() then
                    new_shark.components.follower:SetLeader(owner)
                    new_shark.stella_owner = owner
                end
            end
        end)
    end)

    inst:AddComponent("tool")
    inst.components.tool:SetAction(ACTIONS.CHOP, 99)
    inst.components.tool:SetAction(ACTIONS.MINE, 99)

    inst:AddComponent("lootdropper")

    SetupGroundPounder(inst)

    inst:SetBrain(brain)
    inst:SetStateGraph("SGstella_tigershark_ground")

    -- ★ 水陆切换：踩到海里自动换成水中形态（水中状态机 + 水的模型），上岸自动换回来。
    -- 低频轮询就够了，而且不管虎鲨是走过去的、被传送过去的、还是读档读到海里的都能认出来。
    inst:DoTaskInTime(0, function(shark)
        SharkUtil.UpdateWaterForm(shark)
        shark._stella_waterform_task = shark:DoPeriodicTask(0.5, SharkUtil.UpdateWaterForm)
    end)
    inst:ListenForEvent("onremove", function(shark)
        if shark._stella_waterform_task ~= nil then
            shark._stella_waterform_task:Cancel()
            shark._stella_waterform_task = nil
        end
    end)

    inst:AddComponent("follower")
    inst.components.follower.maxfollowtime = 63999
    inst.components.follower.keepdeadleader = true
    inst.components.follower.keepleaderduringminigame = true
    inst.components.follower.neverexpire = true
    inst:ListenForEvent("finishedwork", SharkUtil.OnFinishedWork)

    -- ★ 保证任何情况下都不会掉跟随（"只打怪物"在 combat 那一段已经包好了）
    inst:AddComponent("stella_sharkfollow")

    inst.OnLoad = OnLoad
    inst.OnSave = OnSave

    return inst
end

return Prefab("stella_tigershark", fn, assets, prefabs)
