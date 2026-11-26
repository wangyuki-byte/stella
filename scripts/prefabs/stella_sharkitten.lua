---@diagnostic disable: undefined-global, lowercase-global, inject-field
local assets = {
    Asset("ANIM", "anim/sharkitten_basic.zip"),
    Asset("ANIM", "anim/sharkitten_build.zip"),
}

local prefabs = {}

local SharkUtil = require "core_stella/utils/sharkutil"

local function OnSave(inst, data)
    data.build = inst.build
end

local function OnLoad(inst, data)
    if data ~= nil then
        inst.build = data.build
    end
end


local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddDynamicShadow()
    inst.entity:AddNetwork()

    MakeCharacterPhysics(inst, 1, .25)
    inst.DynamicShadow:SetSize(2, 1)
    inst.Transform:SetFourFaced()

    inst:AddTag("stella_sharkitten")
    inst:AddTag("scarytoprey")
    -- inst:AddTag("prey")
    inst:AddTag("container")

    inst.AnimState:SetBank("sharkitten")
    inst.AnimState:SetBuild("sharkitten_build")
    inst.AnimState:PlayAnimation("idle", true)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("locomotor")
    inst.components.locomotor.walkspeed = 10
    inst.components.locomotor.runspeed = 15

    -- inst:AddComponent("inventory")


    if inst.Physics then
        inst.Physics:ClearCollidesWith(COLLISION.BOAT_LIMITS)
        inst.Physics:ClearCollidesWith(COLLISION.LAND_OCEAN_LIMITS)
    end

    inst:AddComponent("talker")

    inst:AddComponent("health")
    inst.components.health:SetMaxHealth(2000)
    inst.components.health:StartRegen(10, 1)

    inst:AddComponent('talker')

    inst:AddComponent("stella_sharkittengrowth")

    inst:AddComponent("hunger")
    inst.components.hunger:SetMax(500)
    inst.components.hunger:SetRate(1)

    inst:AddComponent("combat")
    inst.components.combat:SetDefaultDamage(200)
    inst.components.combat:SetAttackPeriod(2)
    inst.components.combat:SetRange(2)

    -- ★ 只打怪物，绝对不伤玩家
    SharkUtil.ApplyMonsterOnlyCombat(inst)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup('stella_sharkitten')
    inst.components.container.skipclosesnd = true
    inst.components.container.skipopensnd = true

    inst:ListenForEvent("death", function(inst)
        -- 掉落容器物品
        if inst.components.container then
            local x, y, z = inst.Transform:GetWorldPosition()
            inst.components.container:DropEverything(Vector3(x, y, z))
        end
        local owner = inst.components.follower and inst.components.follower.leader
        -- 延迟3秒生成新的0级虎鲨
        local x, y, z = inst.Transform:GetWorldPosition()
        inst:DoTaskInTime(1, function()
            local new_shark = SpawnPrefab("stella_sharkitten")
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
    inst.components.tool:SetAction(ACTIONS.CHOP, 1)
    inst.components.tool:SetAction(ACTIONS.MINE, 1)

    inst:AddComponent("lootdropper")

    inst:AddComponent("follower")
    inst.components.follower:KeepLeaderOnAttacked()
    inst.components.follower.neverexpire = true
    inst.components.follower.keepdeadleader = true
    inst.components.follower.keepleaderduringminigame = true
    inst.components.follower.maxfollowtime = 63999
    inst:ListenForEvent("finishedwork", SharkUtil.OnFinishedWork)

    -- ★ 保证任何情况下都不会掉跟随（"只打怪物"在 combat 那一段已经包好了）
    inst:AddComponent("stella_sharkfollow")

    inst:AddComponent("eater")

    inst:AddComponent("worker")
    inst.components.worker:SetAction(ACTIONS.CHOP, 1)
    inst.components.worker:SetAction(ACTIONS.MINE, 1)

    local brain = require "brains/stella_sharkittenbrain"
    inst:SetBrain(brain)
    inst:SetStateGraph("SGstella_sharkitten")

    inst.OnLoad = OnLoad
    inst.OnSave = OnSave

    return inst
end

return Prefab("stella_sharkitten", fn, assets, prefabs)
