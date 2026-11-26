local RADIUS = 0.6
local HEIGHT = 3

local function Configure(inst, house_id, room_index)
    inst._stella_houseid = house_id
    inst._stella_roomindex = room_index
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, RADIUS, HEIGHT)
    inst.Physics:SetCylinder(RADIUS, HEIGHT)
    inst:SetPhysicsRadiusOverride(RADIUS)

    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")
    inst:AddTag("stella_house_barrier")

    -- The floor owns and rebuilds these colliders. Saving each one separately
    -- would duplicate the boundary every time a saved room was restored.
    inst.persists = false
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.Configure = Configure

    return inst
end

return Prefab("stella_house_barrier", fn)
