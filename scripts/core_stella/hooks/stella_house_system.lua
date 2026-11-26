local Layout = require("stella_house/layout")
local cn = TUNING.MOD_STELLA.lang ~= "en"

STRINGS.NAMES.STELLA_HOUSE = cn and "星璃·玫糖小屋" or "Stella's Rose-Sugar Cottage"
STRINGS.NAMES.STELLA_HOUSE_DOOR = cn and "玫糖房门" or "Rose-Sugar Door"
STRINGS.NAMES.STELLA_HOUSE_DECOR = cn and "玫糖家具" or "Rose-Sugar Furniture"
STRINGS.RECIPE_DESC.STELLA_HOUSE = cn and "所有入口共享七个温馨房间。" or "Every entrance leads to one shared seven-room home."
STRINGS.CHARACTERS.GENERIC.DESCRIBE.STELLA_HOUSE = cn and "小小的门，通向一个甜甜的家。" or "A little door to a very sweet home."
STRINGS.CHARACTERS.GENERIC.DESCRIBE.STELLA_HOUSE_DOOR = cn and "门后还有另一个房间。" or "Another cosy room awaits."
STRINGS.CHARACTERS.GENERIC.DESCRIBE.STELLA_HOUSE_DECOR = cn and "粉色、奶油色，还有一点玫瑰香。" or "Pink, cream, and a hint of roses."

local travel = AddAction("STELLA_HOUSE_TRAVEL", cn and "进入小屋" or "Enter cottage", function(act)
    local portal = act.target ~= nil and act.target.components.stella_houseportal or nil
    if portal == nil or act.doer == nil then
        return false
    end
    return portal:Travel(act.doer)
end)
travel.priority = 3
travel.distance = 2.4
travel.ghost_valid = true
travel.strfn = function(act)
    if act.target == nil or act.target._stella_targetkind == nil then
        return "ENTER"
    end
    local kind = act.target._stella_targetkind:value()
    return kind == 0 and "LEAVE" or ("ROOM" .. tostring(kind))
end
STRINGS.ACTIONS.STELLA_HOUSE_TRAVEL = {
    GENERIC = cn and "进入小屋" or "Enter cottage",
    ENTER = cn and "进入小屋" or "Enter cottage",
    LEAVE = cn and "回到外面" or "Go outside",
    ROOM1 = cn and "前往客厅" or "To parlour",
    ROOM2 = cn and "前往卧室" or "To bedroom",
    ROOM3 = cn and "前往厨房" or "To kitchen",
    ROOM4 = cn and "前往花房" or "To rose garden",
    ROOM5 = cn and "前往储藏间" or "To storage",
    ROOM6 = cn and "前往研究室" or "To laboratory",
    ROOM7 = cn and "前往书房" or "To library",
}
STRINGS.NAMES.STELLA_HOUSE_PANEL = "玫糖房间导览"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.STELLA_HOUSE_PANEL = "选一个房间，或回到我进入的小屋旁。"
local panelaction = AddAction("STELLA_HOUSE_PANEL", "房间导览", function(act)
    if act.target and act.doer and TheWorld.components.stella_housemanager then
        return TheWorld.components.stella_housemanager:OpenPanel(act.target,act.doer)
    end
    return false
end)
panelaction.priority=4;panelaction.distance=math.huge;panelaction.ghost_valid=true
AddComponentAction("SCENE", "stella_houseportal", function(inst, doer, actions, right)
    if not right and doer:HasTag("player") then
        table.insert(actions, inst:HasTag("stella_house_panel") and panelaction or travel)
    end
end)
for _,sg in ipairs({"wilson","wilson_client"}) do AddStategraphActionHandler(sg,ActionHandler(panelaction,"doshortaction")) end
for _,sg in ipairs({"wilsonghost","wilsonghost_client"}) do AddStategraphActionHandler(sg,ActionHandler(panelaction,"haunt_pre")) end
AddClientModRPCHandler("stella_house","open",function(panel)
    if not ThePlayer or not ThePlayer.HUD or not panel or not panel:IsValid() then return end
    if ThePlayer.HUD.stella_house_screen then ThePlayer.HUD.stella_house_screen:Close() end
    local Screen=require("screen/stella_house_screen")
    local screen=Screen(ThePlayer,panel)
    ThePlayer.HUD.stella_house_screen=screen
    TheFrontEnd:PushScreen(screen)
end)
AddModRPCHandler("stella_house","select",function(player,panel,index)
    local manager=TheWorld.components.stella_housemanager
    if manager then manager:SelectRoom(panel,player,index) end
end)
AddStategraphActionHandler("wilson", ActionHandler(travel, "doshortaction"))
AddStategraphActionHandler("wilson_client", ActionHandler(travel, "doshortaction"))
AddStategraphActionHandler("wilsonghost", ActionHandler(travel, "haunt_pre"))
AddStategraphActionHandler("wilsonghost_client", ActionHandler(travel, "haunt_pre"))

local function FindRoom(x, z, margin)
    local rooms = TheWorld ~= nil and TheWorld._stella_house_rooms or nil
    if rooms == nil or x == nil or z == nil then
        return nil
    end
    for room in pairs(rooms) do
        if room:IsValid() then
            local cx, _, cz = room.Transform:GetWorldPosition()
            if Layout.Contains(cx, cz, x, z, margin or 0, room._stella_roomindex) then
                return room
            end
        end
    end
end

AddComponentPostInit("inventoryitemmoisture", function(self)
    local oldtarget = self.GetTargetMoisture
    self.GetTargetMoisture = function(component)
        local inst = component.inst
        local item = inst.components.inventoryitem
        if not component.externallycontrolled and item ~= nil and not item:IsHeld()
            and not inst:IsInLimbo() then
            local x, _, z = inst.Transform:GetWorldPosition()
            if FindRoom(x, z) ~= nil then return 0 end
        end
        return oldtarget(component)
    end
end)

local IndoorPath = require("stella_house/indoor_path")
AddComponentPostInit("locomotor", function(self)
    IndoorPath.Install(self, FindRoom, Layout)
end)

-- Only registered rectangular floors are land; unrelated void/ocean stays untouched.
require("components/map")
local oldtile = Map.GetTileAtPoint
Map.GetTileAtPoint = function(self, x, y, z, ...)
    if FindRoom(x, z) ~= nil then
        return WORLD_TILES.WOODFLOOR
    end
    return oldtile(self, x, y, z, ...)
end
local function GroundMethod(name, value)
    local old = Map[name]
    if old ~= nil then
        Map[name] = function(self, x, y, z, ...)
            if FindRoom(x, z) ~= nil then
                return value
            end
            return old(self, x, y, z, ...)
        end
    end
end
GroundMethod("IsVisualGroundAtPoint", true)
GroundMethod("IsAboveGroundAtPoint", true)
GroundMethod("IsOceanAtPoint", false)
GroundMethod("IsPassableAtPoint", true)
GroundMethod("IsPassableAtPointWithPlatformRadiusBias", true)
GroundMethod("CanTerraformAtPoint", false)
GroundMethod("CanPlaceTurfAtPoint", false)
GroundMethod("CanTillSoilAtPoint", false)
GroundMethod("CanPointHaveRain", false)
GroundMethod("CanPointHaveAcidRain", false)
GroundMethod("CanPointHaveQuaker", false)
local oldcenter = Map.GetTileCenterPoint
Map.GetTileCenterPoint = function(self, x, y, z, ...)
    -- The two-argument form receives tile indices, not world coordinates.
    if z ~= nil and FindRoom(x, z) ~= nil then
        return math.floor(x / 4) * 4 + 2, 0, math.floor(z / 4) * 4 + 2
    end
    return oldcenter(self, x, y, z, ...)
end
local oldhole = Map.IsPointNearHole
Map.IsPointNearHole = function(self, pt, ...)
    if pt ~= nil and FindRoom(pt.x, pt.z, .5) ~= nil then
        return false
    end
    return oldhole(self, pt, ...)
end
local oldtemperature = GetTemperatureAtXZ
GLOBAL.GetTemperatureAtXZ = function(x, z, ...)
    if FindRoom(x, z) ~= nil then
        return 25
    end
    return oldtemperature(x, z, ...)
end

local function UpdatePhysics(inst, inside)
    if inst.Physics == nil or inst:HasTag("FX") or inst:HasTag("INLIMBO")
        or inst:HasTag("stella_house_barrier") then
        return
    end
    if inst:HasTag("playerghost") then
        inst._stella_house_limits_removed = nil
        return
    end
    if inside then
        local terrestrial = inst:HasTag("player") or inst.components.inventoryitem ~= nil
            or (inst.components.locomotor ~= nil and inst.components.locomotor:IsTerrestrial())
        if terrestrial then
            -- WORLD also contains GROUND; only remove shoreline/boat limits.
            inst.Physics:ClearCollidesWith(COLLISION.LIMITS)
            inst._stella_house_limits_removed = true
            if TheWorld ~= nil and TheWorld._stella_house_physics ~= nil then
                TheWorld._stella_house_physics[inst] = true
            end
        end
    elseif inst._stella_house_limits_removed then
        inst.Physics:CollidesWith(COLLISION.LIMITS)
        inst._stella_house_limits_removed = nil
    end
end
AddPrefabPostInitAny(function(inst)
    if inst.Physics ~= nil then
        inst:ListenForEvent("stella_house_beforeteleport", function(ent, data)
            UpdatePhysics(ent, data ~= nil and data.inside)
        end)
    end
end)
AddPrefabPostInit("world", function(inst)
    inst._stella_house_rooms = inst._stella_house_rooms or {}
    inst._stella_house_physics = setmetatable({}, { __mode = "k" })
    if inst.ismastersim then
        inst:AddComponent("stella_housemanager")
        inst:DoPeriodicTask(.5, function()
            for room in pairs(inst._stella_house_rooms) do
                if room:IsValid() then
                    local cx, _, cz = room.Transform:GetWorldPosition()
                    for _, ent in ipairs(TheSim:FindEntities(cx, 0, cz, Layout.QUERY_RADIUS, nil, { "FX", "INLIMBO", "NOCLICK" })) do
                        local x, _, z = ent.Transform:GetWorldPosition()
                        if Layout.Contains(cx, cz, x, z, 0, room._stella_roomindex) then
                            UpdatePhysics(ent, true)
                        end
                    end
                end
            end
            for ent in pairs(inst._stella_house_physics) do
                if ent:IsValid() then
                    local x, _, z = ent.Transform:GetWorldPosition()
                    if FindRoom(x, z) == nil then
                        UpdatePhysics(ent, false)
                        inst._stella_house_physics[ent] = nil
                    end
                else
                    inst._stella_house_physics[ent] = nil
                end
            end
        end)
    end
end)

local weather_fx = setmetatable({}, { __mode = "k" })
for _, name in ipairs({ "rain", "snow", "pollen", "lunarhail", "caverain", "caveacidrain" }) do
    AddPrefabPostInit(name, function(inst)
        if not TheNet:IsDedicated() then weather_fx[inst] = true end
    end)
end
local weather_hidden = false
local function WeatherVolume(volume)
    if TheWorld ~= nil and TheWorld.SoundEmitter ~= nil then
        TheWorld.SoundEmitter:SetVolume("rain", volume)
    end
    if TheFocalPoint ~= nil and TheFocalPoint.SoundEmitter ~= nil then
        for _, channel in ipairs({ "treerainsound", "umbrellarainsound", "barriersound" }) do
            TheFocalPoint.SoundEmitter:SetVolume(channel, volume)
        end
    end
end
local function LocalWeather()
    if TheNet:IsDedicated() then return end
    local inside = false
    if ThePlayer ~= nil and ThePlayer:IsValid() then
        local x, _, z = ThePlayer.Transform:GetWorldPosition()
        inside = FindRoom(x, z) ~= nil
    end
    for fx in pairs(weather_fx) do
        if fx:IsValid() then
            if inside then
                if not fx._stella_house_hidden and fx.VFXEffect ~= nil then
                    fx.VFXEffect:ClearAllParticles(0)
                end
                fx.particles_per_tick = 0
                fx.splashes_per_tick = 0
                fx.num_particles_to_emit = 0
                fx.num_splashes_to_emit = 0
                fx._stella_house_hidden = true
            else
                fx._stella_house_hidden = nil
            end
        end
    end
    if inside then
        WeatherVolume(0)
    elseif weather_hidden then
        WeatherVolume(1)
    end
    weather_hidden = inside
end
for _, name in ipairs({ "weather", "caveweather" }) do
    AddComponentPostInit(name, function(self)
        local oldupdate = self.OnUpdate
        self.OnUpdate = function(component, dt, ...)
            -- Host weather must advance normally; only local particles/audio are hidden.
            local result = oldupdate(component, dt, ...)
            LocalWeather()
            return result
        end
    end)
end

-- The far-zoom cloud is a HUD overlay, not world fog. Match the vanilla exit
-- path so the "high" mix and wind channel do not leak after leaving a room.
AddClassPostConstruct("screens/playerhud", function(self)
    local oldclouds=self.UpdateClouds
    self.UpdateClouds=function(hud,camera)
        local owner=hud.owner
        local room
        if owner and owner:IsValid() then
            local x,_,z=owner.Transform:GetWorldPosition();room=FindRoom(x,z)
        end
        if room then
            if hud.clouds_on then
                hud.clouds_on=false
                if TheFocalPoint and TheFocalPoint.SoundEmitter then TheFocalPoint.SoundEmitter:KillSound("windsound") end
                TheMixer:PopMix("high")
            end
            if hud.clouds then hud.clouds:Hide();hud.clouds:GetAnimState():SetMultColour(1,1,1,0) end
            camera.should_push_down=false;camera.time_since_zoom=nil
            return
        end
        return oldclouds(hud,camera)
    end
end)

local camera_state
local restoring_camera = false
local function RestoreCamera()
    if camera_state == nil or TheCamera == nil then
        return
    end
    local state = camera_state
    camera_state = nil
    TheCamera:SetDefault()
    TheCamera:SetHeadingTarget(state.heading)
    TheCamera:SetDistance(state.distance)
    TheCamera:SetPitchRange(state.minpitch, state.maxpitch)
    TheCamera:SetFOV(state.fov)
    TheCamera:SetOffset(state.offset)
    TheCamera:SetControllable(state.controllable)
    TheCamera.cutscene = state.cutscene
    TheCamera:SetTarget(state.target ~= nil and state.target:IsValid() and state.target or TheFocalPoint)
    restoring_camera = true
    TheCamera:Snap()
    restoring_camera = false
end
local function UpdateCamera(room)
    if TheCamera == nil then
        return
    end
    if room == nil then
        RestoreCamera()
        return
    end
    if camera_state == nil then
        camera_state = {
            heading = TheCamera:GetHeadingTarget(), distance = TheCamera:GetDistance(),
            minpitch = TheCamera.mindistpitch, maxpitch = TheCamera.maxdistpitch, fov = TheCamera:GetFOV(),
            offset = Vector3(TheCamera.targetoffset:Get()),
            controllable = TheCamera:IsControllable(), cutscene = TheCamera.cutscene,
            target = TheCamera.target,
        }
    end
    local sw, sh = TheSim:GetScreenSize()
    local aspect = sh > 0 and sw / sh or 1.6
    if camera_state.room ~= room or camera_state.aspect ~= aspect
        or camera_state.room_index ~= room._stella_roomindex then
        camera_state.room = room
        camera_state.aspect = aspect
        camera_state.room_index = room._stella_roomindex
        local fit = Layout.Camera(aspect, room._stella_roomindex)
        TheCamera:SetTarget(room)
        TheCamera:SetHeadingTarget(0)
        TheCamera:SetDistance(fit.distance)
        TheCamera:SetFOV(fit.fov)
        TheCamera:SetPitchRange(fit.pitch, fit.pitch)
        TheCamera:SetOffset(Vector3(0, fit.offset_y, 0))
        TheCamera:SetControllable(false)
        TheCamera.cutscene = false
        TheCamera.time_since_zoom = nil
        TheCamera:Snap()
    end
end

local function InstallHouseCamera(camera)
    if camera._stella_house_apply_hook then return end
    camera._stella_house_apply_hook = true
    local apply = camera.Apply
    local adjusting = false
    camera.Apply = function(self, ...)
        if self == TheCamera and not adjusting and not restoring_camera and ThePlayer and ThePlayer:IsValid() then
            local x, _, z = ThePlayer.Transform:GetWorldPosition()
            adjusting = true
            UpdateCamera(FindRoom(x, z))
            adjusting = false
        end
        return apply(self, ...)
    end
end
if not TheNet:IsDedicated() then
    AddClassPostConstruct("cameras/followcamera", InstallHouseCamera)
    if TheCamera then InstallHouseCamera(TheCamera) end
end

local function ApplyEnvironment(inst, room)
    local grue = inst.components.grue
    if inst._stella_grue ~= grue or inst._stella_grueroom ~= room then
        if inst._stella_grue ~= nil and inst._stella_grueroom ~= nil then
            inst._stella_grue:RemoveImmunity(inst._stella_grueroom)
        end
        inst._stella_grue = grue
        inst._stella_grueroom = room
        if grue ~= nil and room ~= nil then grue:AddImmunity(room) end
    end
    if inst.components.moisture ~= nil then
        if room ~= nil then
            inst.components.moisture.waterproofnessmodifiers:SetModifier(inst, 1, "stella_house")
        else
            inst.components.moisture.waterproofnessmodifiers:RemoveModifier(inst, "stella_house")
        end
    end
    if inst._stella_currentroom == room then
        return
    end
    inst._stella_currentroom = room
    inst:PushEvent("stella_house_roomchanged", { room = room })
end
AddPlayerPostInit(function(inst)
    if TheWorld.ismastersim then inst:AddComponent("stella_houseguest") end
    inst:DoPeriodicTask(.2, function()
        if TheWorld == nil then
            return
        end
        local x, _, z = inst.Transform:GetWorldPosition()
        local room = FindRoom(x, z)
        UpdatePhysics(inst, room ~= nil)
        if TheWorld.ismastersim then
            ApplyEnvironment(inst, room)
        end
        if not TheNet:IsDedicated() and inst == ThePlayer then
            if inst._stella_localroom ~= room then
                inst._stella_localroom = room
                if TheWorld:HasTag("cave") then
                    local area = inst.components.areaaware ~= nil and inst.components.areaaware:GetCurrentArea() or nil
                    inst:PushEvent("changearea", area)
                end
            end
        end
    end)
    inst:ListenForEvent("onremove", function()
        if inst == ThePlayer then
            RestoreCamera()
        end
    end)
end)
