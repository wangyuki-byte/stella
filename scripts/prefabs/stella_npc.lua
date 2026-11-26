local assets = {
    Asset("ANIM", "anim/stella.zip"),
}

local prefabs = {}


--被攻击时的回调
local function OnAttacked(inst, data)

end

--死亡时的处理
local function onplayerdied(inst, data)
    local fx = SpawnPrefab("collapse_small")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    inst:Remove()
end

--给予不需要进食等能力
local function giveDollsAbility(inst)
    inst.components.hunger:Pause()
    inst.components.moisture:ForceDry(true, inst)
    inst.components.temperature:SetTemp(TUNING.STARTING_TEMP)
    inst.components.sanity.ignore = true
end

--复活
local function respawnedfromghost(inst, data)
    giveDollsAbility(inst)
    inst:RemoveTag("h_isdead")
    if inst.components.workable then
        inst:RemoveComponent("workable")
    end
end
--建造时回调
local function OnBuiltFn(inst, builder)

end

--保存
local function OnSave(inst, data)
end

--加载
local function OnLoad(inst, data)
end

local function overridestarvefn(inst, dt)

end
--避免非装备物品被拒绝
local function fakeCanTakeItemInSlot(self, item, slot, ...)
    return item ~= nil
        and item.replica.inventoryitem ~= nil
        and not (GetGameModeProperty("non_item_equips") and item.replica.equippable ~= nil)
        and (self.itemtestfn == nil or self:itemtestfn(item, slot))
end
local function OnEntityReplicated(inst)
    if inst.replica.container then
        inst.replica.container.CanTakeItemInSlot = fakeCanTakeItemInSlot
    end
end

local function fn()
    local inst = Prefabs["stella"].fn()

    table.removearrayvalue(AllPlayers, inst)

    inst:AddComponent("revivablecorpse")
    inst.components.revivablecorpse:SetCorpse(false)

    inst.OnEntityReplicated = OnEntityReplicated

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = true

    giveDollsAbility(inst)

    inst:AddComponent("follower")
    inst.components.follower:KeepLeaderOnAttacked()

    inst.components.combat:SetDefaultDamage(150)
    inst.components.health:SetMaxHealth(2000)
    inst.components.health:SetAbsorptionAmount(0.95)
    inst.components.health.disable_penalty = true --禁用黑血

    inst.components.hunger.overridestarvefn = overridestarvefn

    if inst.components.grue then
        inst.components.grue:AddImmunity("stella_haru")
    end

    inst.components.planardefense:SetBaseDefense(15)

    --沙尘暴中不减速
    if inst.components.playervision then
        inst.components.playervision:ForceGoggleVision(true)
    end

    inst:ListenForEvent("playerdied", onplayerdied)
    inst:ListenForEvent("attacked", OnAttacked)
    inst:ListenForEvent("ms_respawnedfromghost", respawnedfromghost)

    inst.OnBuiltFn = OnBuiltFn

    inst:SetBrain(require "brains/stella_npc")
    inst:SetStateGraph("SGstella_npc")

    inst:DoTaskInTime(0, function()
        if inst:HasTag("playerghost") then
        else
            inst.AnimState:SetBuild("stella")
        end
        local tool = SpawnPrefab("stella_hammer", "stella_hammer_skin1")
        if tool and inst.components.inventory then
            inst.components.inventory:Equip(tool)
        end
    end)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.USAGE
    inst.components.fueled:InitializeFuelLevel(500)
    inst.components.fueled:SetDepletedFn(function()
        if inst and inst:IsValid() then
            inst:Remove()
        end
    end)

    return inst
end

return Prefab("stella_fenshen", fn, assets, prefabs),
    MakePlacer("stella_fenshen_placer", "stella", "stella", "idle")
