local Layout = require("stella_house/layout")

local assets =
{
    Asset("ANIM", "anim/stella_house_interior.zip"),
    Asset("ANIM", "anim/stella_house_exit.zip"),
}

local DEFAULT_NAMES =
{
    [0] = "通往屋外",
    "通往客厅",
    "通往卧室",
    "通往厨房",
    "通往花房",
}

local InitializeDoor

local function IsInteger(value, minimum, maximum)
    return type(value) == "number"
        and value < math.huge
        and value >= minimum
        and (maximum == nil or value <= maximum)
        and value == math.floor(value)
end

local function GetDisplayName(inst)
    local target = inst._stella_targetkind:value()
    local room = Layout.ROOMS[target]
    local suffix = room ~= nil and string.upper(room.key) or "EXIT"
    return STRINGS.NAMES["STELLA_HOUSE_DOOR_" .. suffix]
        or (room and "前往"..room.name)
        or DEFAULT_NAMES[target]
        or STRINGS.NAMES.STELLA_HOUSE_DOOR
end

local function OnTargetKindDirty(inst)
    local target=inst._stella_targetkind:value()
    if not TheWorld.ismastersim then inst._stella_target_room=target end
    if target==0 then
        inst.AnimState:SetBank("stella_house_exit");inst.AnimState:SetBuild("stella_house_exit")
        inst.AnimState:PlayAnimation("exit_rug",true)
        inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
        inst.AnimState:SetLayer(LAYER_WORLD_BACKGROUND)
        inst.AnimState:SetFinalOffset(2)
    else
        inst.AnimState:SetBank("stella_house_interior");inst.AnimState:SetBuild("stella_house_interior")
        inst.AnimState:PlayAnimation("door",true)
        inst.AnimState:SetOrientation(ANIM_ORIENTATION.BillBoard)
        inst.AnimState:SetLayer(LAYER_WORLD);inst.AnimState:SetFinalOffset(0)
    end
end

local function QueueInitialize(inst)
    if inst._stella_door_init_task == nil then
        inst._stella_door_init_task = inst:DoTaskInTime(0, function()
            inst._stella_door_init_task = nil
            InitializeDoor(inst)
        end)
    end
end

local function Configure(inst, house_id, source_room, target_room)
    if not IsInteger(house_id, 1)
        or not IsInteger(source_room, 0, #Layout.ROOMS)
        or not IsInteger(target_room, 0, #Layout.ROOMS) then
        return false
    end

    inst._stella_houseid = house_id
    inst._stella_source_room = source_room
    inst._stella_target_room = target_room
    inst._stella_roomindex = source_room
    inst._stella_targetkind:set(target_room)
    OnTargetKindDirty(inst)
    inst.components.stella_houseportal:Configure(house_id, source_room, target_room)
    QueueInitialize(inst)
    return true
end

InitializeDoor = function(inst)
    if TheWorld == nil or not inst:IsValid() then
        return
    end
    local manager = TheWorld.components.stella_housemanager
    if manager ~= nil and manager.RegisterDoor ~= nil and IsInteger(inst._stella_houseid, 1) then
        manager:RegisterDoor(inst)
    end
end

local function OnSave(inst, data)
    data.house_id = inst._stella_houseid
    data.source_room = inst._stella_source_room
    data.target_room = inst._stella_target_room
    data.slot = inst._stella_slot
end

local function OnLoad(inst, data)
    if data ~= nil then
        inst._stella_slot=data.slot
        Configure(inst, data.house_id, data.source_room, data.target_room)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    -- Retain a small action radius without placing an obstacle across a door.
    MakeObstaclePhysics(inst, 0.3)
    inst.Physics:ClearCollisionMask()
    inst:RemoveTag("blocker")
    inst:SetPhysicsRadiusOverride(0.3)

    inst:AddTag("NOBLOCK")
    inst:AddTag("structure")
    inst:AddTag("stella_house_portal")

    inst.AnimState:SetBank("stella_house_interior")
    inst.AnimState:SetBuild("stella_house_interior")
    inst.AnimState:PlayAnimation("door", true)
    inst.AnimState:SetMultColour(Layout.ART_BRIGHTNESS, Layout.ART_BRIGHTNESS, Layout.ART_BRIGHTNESS, 1)

    inst._stella_targetkind = net_tinybyte(inst.GUID, "stella_house_door.targetkind", "stella_house_door_kind_dirty")
    inst._stella_targetkind:set(0)
    OnTargetKindDirty(inst)
    inst:ListenForEvent("stella_house_door_kind_dirty", OnTargetKindDirty)
    inst.displaynamefn = GetDisplayName

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("stella_houseportal")
    -- No vanilla teleporter or player-only check: the custom portal action
    -- handles both living players and ghosts through the house manager.

    inst.Configure = Configure
    inst.OnSave = OnSave
    inst.OnLoad = OnLoad
    QueueInitialize(inst)

    return inst
end

return Prefab("stella_house_door", fn, assets)
