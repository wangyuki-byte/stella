require "prefabutil"

local assets =
{
    Asset("ANIM", "anim/stella_house.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_house.xml"),
    Asset("IMAGE", "images/inventoryimages/stella_house.tex"),
}

local prefabs =
{
    "stella_house_room",
    "stella_house_door",
    "stella_house_decor",
    "stella_house_barrier",
}

local WORK_LEFT = 4

local function IsHouseID(value)
    return type(value) == "number" and value > 0 and value < math.huge and value == math.floor(value)
end

local function GetManager(inst)
    local world = TheWorld
    -- SaveGame only serializes entities. Reset/shutdown, however, must never
    -- interpret the engine removing entities as the player demolishing a house.
    if world == nil
        or not world.ismastersim
        or inst._stella_worldremoving
        or rawget(_G, "SimTearingDown")
        or rawget(_G, "SimShuttingDown")
        or Ents[world.GUID] ~= world then
        return nil
    end
    return world.components.stella_housemanager
end

local function PlayPlace(inst)
    inst.AnimState:PlayAnimation("place")
    inst.AnimState:PushAnimation("idle", true)
end

local function PlayHit(inst)
    inst.AnimState:PlayAnimation("hit")
    inst.AnimState:PushAnimation("idle", true)
end

local function InitializeHouse(inst)
    local manager = GetManager(inst)
    if manager == nil then
        return
    end

    manager:RegisterHouse(inst)
    if IsHouseID(inst._stella_houseid) then
        inst.components.stella_houseportal:Configure(inst._stella_houseid, 0, 1)
    end

    -- Loading a saved entrance only registers it. The manager restores saved
    -- rooms in its postpass; only a real build/use is allowed to create rooms.
    if inst._stella_house_justbuilt then
        inst._stella_house_justbuilt = nil
        manager:EnsureHouse(inst)
    end
end

local function OnBuilt(inst)
    inst._stella_place:push()
    PlayPlace(inst)
    inst._stella_house_justbuilt = true
    InitializeHouse(inst)
end

local function OnWorked(inst)
    inst._stella_hit:push()
    PlayHit(inst)
end

local function TryDestroyHouse(inst, worker)
    if inst._stella_house_destroyed then
        return true
    elseif inst._stella_house_destroying then
        return false, "HOUSE_BUSY"
    end

    local manager = GetManager(inst)
    if manager == nil then
        return false, "HOUSE_UNAVAILABLE"
    end

    inst._stella_house_destroying = true
    local success, reason = manager:DestroyHouse(inst, worker)
    inst._stella_house_destroying = nil
    if success == true then
        inst._stella_house_destroyed = true
    end
    return success == true, reason
end

local function OnHammered(inst, worker)
    local success, reason = TryDestroyHouse(inst, worker)
    if not success then
        inst.components.workable:SetWorkLeft(WORK_LEFT)
        if worker ~= nil and worker.components.talker ~= nil then
            local messages = STRINGS.STELLA_HOUSE
            worker.components.talker:Say(
                messages ~= nil and (messages[reason] or messages.DESTROY_FAILED)
                or "暂时不能拆除房屋，请等屋内人员安全离开。"
            )
        end
        return
    end

    inst.components.lootdropper:DropLoot()
    inst:Remove()
end

local function OnWorldRemoving(inst)
    inst._stella_worldremoving = true
end

local function OnRemove(inst)
    -- Removing an entrance must also unregister it when invoked outside hammering.
    if not inst._stella_house_destroyed
        and not inst._stella_house_destroying
        and IsHouseID(inst._stella_houseid)
        and GetManager(inst) ~= nil then
        TryDestroyHouse(inst)
    end
end

local function OnSave(inst, data)
    if IsHouseID(inst._stella_houseid) then
        data.house_id = inst._stella_houseid
    end
end

local function OnLoad(inst, data)
    if data ~= nil and IsHouseID(data.house_id) then
        inst._stella_houseid = data.house_id
        inst.components.stella_houseportal:Configure(data.house_id, 0, 1)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, 1.1)
    inst:SetPhysicsRadiusOverride(1.1)
    inst:SetDeploySmartRadius(1.1)

    inst:AddTag("structure")
    inst:AddTag("stella_house_portal")

    inst.AnimState:SetBank("stella_house")
    inst.AnimState:SetBuild("stella_house")
    inst.AnimState:PlayAnimation("idle", true)
    inst.MiniMapEntity:SetIcon("stella_house.tex")

    inst._stella_place = net_event(inst.GUID, "stella_houseplacedirty")
    inst._stella_hit = net_event(inst.GUID, "stella_househitdirty")
    -- net_event uses its second argument as the dirty-event name (there is
    -- no third argument). The master plays immediately in the work/build
    -- callbacks; only clients listen, avoiding a second local animation reset.
    if not TheWorld.ismastersim then
        inst:ListenForEvent("stella_houseplacedirty", PlayPlace)
        inst:ListenForEvent("stella_househitdirty", PlayHit)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("lootdropper")

    inst:AddComponent("stella_houseportal")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(WORK_LEFT)
    inst.components.workable:SetOnWorkCallback(OnWorked)
    inst.components.workable:SetOnFinishCallback(OnHammered)

    inst:ListenForEvent("onbuilt", OnBuilt)
    inst:ListenForEvent("onremove", OnRemove)
    inst:ListenForEvent("onremove", function() OnWorldRemoving(inst) end, TheWorld)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad
    inst:DoTaskInTime(0, InitializeHouse)

    return inst
end

return Prefab("stella_house", fn, assets, prefabs),
    MakePlacer("stella_house_placer", "stella_house", "stella_house", "idle")
