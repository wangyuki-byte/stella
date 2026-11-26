local Layout = require("stella_house/layout")

-- A short custom action calls this component; deliberately not a teleporter.
local function IsInteger(value, minimum, maximum)
    return type(value) == "number" and value == value and value % 1 == 0
        and value >= minimum and value <= maximum
end

local StellaHousePortal = Class(function(self, inst)
    self.inst = inst
    self.house_id = 0
    self.source_room = 0
    self.target_room = 1
    inst:AddTag("stella_house_portal")
end)

function StellaHousePortal:Configure(house_id, source_room, target_room)
    if not IsInteger(house_id, 0, 2147483647)
        or not IsInteger(source_room, 0, #Layout.ROOMS)
        or not IsInteger(target_room, 0, #Layout.ROOMS)
        or source_room == target_room
        or (house_id == 0 and source_room ~= 0) then
        return false, "INVALID_CONFIG"
    end
    self.house_id = house_id
    self.source_room = source_room
    self.target_room = target_room
    self.inst._stella_houseid = house_id > 0 and house_id or nil
    self.inst._stella_source_room = source_room
    self.inst._stella_target_room = target_room
    if source_room > 0 then
        self.inst._stella_roomindex = source_room
    end
    return true
end

local function GetManager(inst)
    if not TheWorld.ismastersim or not inst:IsValid() then
        return nil
    end
    return TheWorld.components.stella_housemanager
end

function StellaHousePortal:CanTravel(doer)
    local manager = GetManager(self.inst)
    if manager == nil then
        return false, "NO_MANAGER"
    end
    return manager:CanTravel(self.inst, doer)
end

function StellaHousePortal:Travel(doer)
    local manager = GetManager(self.inst)
    if manager == nil then
        return false, "NO_MANAGER"
    end
    -- Exterior registration, lazy construction and every destination check are
    -- authoritative in the manager. CanTravel never spawns an interior.
    return manager:Travel(self.inst, doer)
end

function StellaHousePortal:OnSave()
    return
    {
        house_id = self.house_id,
        source_room = self.source_room,
        target_room = self.target_room,
    }
end

function StellaHousePortal:OnLoad(data)
    if data ~= nil then
        self:Configure(data.house_id, data.source_room, data.target_room)
    end
end

function StellaHousePortal:OnRemoveFromEntity()
    self.inst:RemoveTag("stella_house_portal")
end

return StellaHousePortal
