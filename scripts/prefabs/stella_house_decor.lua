local Layout = require("stella_house/layout")
local Storage = require("stella_house/storage")

local assets =
{
    Asset("ANIM", "anim/stella_house_interior.zip"),
    Asset("ATLAS", "images/stella_house/house_item_slot.xml"),
    Asset("IMAGE", "images/stella_house/house_item_slot.tex"),
    Asset("ATLAS", "images/stella_house/house_storage_frame.xml"),
    Asset("IMAGE", "images/stella_house/house_storage_frame.tex"),
}

local prefabs =
{
    "container_classified",
}

local STYLES = { "sofa", "bed", "cabinet", "roses", "wardrobe", "bookshelf", "writing_desk", "tea_table",
    "vanity", "hanging_planter", "wall_picture", "lab_cabinet", "telescope", "rose_bed", "couch", "plant_stand", "storage_shelf" }
local STYLE_IDS, RADII = {}, {}
for id,style in ipairs(STYLES) do STYLE_IDS[style]=id;RADII[style]=.55 end
RADII.roses=.25;RADII.hanging_planter=0;RADII.wall_picture=0
local STORAGE={cabinet=true,wardrobe=true,bookshelf=true,writing_desk=true,vanity=true,lab_cabinet=true,storage_shelf=true}
local BEDS={bed=true,rose_bed=true}
local DEFAULT_NAMES = { sofa="粉色沙发",bed="粉色小床",cabinet="厨房储物柜",roses="室内玫瑰",wardrobe="粉色衣柜",
    bookshelf="玫瑰书架",writing_desk="书桌",tea_table="下午茶桌",vanity="梳妆台",hanging_planter="垂吊花盆",
    wall_picture="花卉挂画",lab_cabinet="炼金工作柜",telescope="天文望远镜",rose_bed="星月帷幔床",couch="玫瑰沙发",
    plant_stand="温室花架",storage_shelf="储藏货架" }
local InitializeDecor

local function IsInteger(value, minimum, maximum)
    return type(value) == "number"
        and value < math.huge
        and value >= minimum
        and (maximum == nil or value <= maximum)
        and value == math.floor(value)
end

local function GetStyle(inst)
    return STYLES[inst._stella_stylenet:value()] or STYLES[1]
end

local function GetDisplayName(inst)
    local style = GetStyle(inst)
    return STRINGS.NAMES["STELLA_HOUSE_DECOR_" .. string.upper(style)]
        or DEFAULT_NAMES[style]
        or STRINGS.NAMES.STELLA_HOUSE_DECOR
end

local function ApplyStyleVisuals(inst)
    local style = GetStyle(inst)
    inst._stella_style = style
    inst.AnimState:PlayAnimation(style, true)
    inst.Physics:SetCapsule(math.max(.05,RADII[style]), 2)
    inst:SetPhysicsRadiusOverride(RADII[style])
    if RADII[style]==0 then inst.Physics:ClearCollisionMask();inst:AddTag("NOBLOCK") end

    if BEDS[style] then
        -- The vanilla SLEEPIN action and Wilson's tent state require this tag;
        -- it reuses sleeping behavior, never the vanilla tent's visual build.
        inst:AddTag("tent")
    else
        inst:RemoveTag("tent")
    end
    if STORAGE[style] then
        inst:AddTag("chest")
        if not TheWorld.ismastersim and inst.replica.container ~= nil then
            inst.replica.container:WidgetSetup(Storage.WidgetName(style))
        end
    else
        inst:RemoveTag("chest")
    end
end

local function QueueInitialize(inst)
    if inst._stella_decor_init_task == nil then
        inst._stella_decor_init_task = inst:DoTaskInTime(0, function()
            inst._stella_decor_init_task = nil
            InitializeDecor(inst)
        end)
    end
end

local function AddStyleComponents(inst, style)
    if style == "sofa" or style == "couch" or style == "roses" or style == "plant_stand" then
        inst:AddComponent("sanityaura")
        local aura = inst.components.sanityaura
        aura.aura = style == "sofa" and TUNING.SANITYAURA_SMALL or TUNING.SANITYAURA_TINY
        aura.max_distsq = 3.5 * 3.5
        aura:SetBaseAuraName("stella_house_" .. style)
    elseif BEDS[style] then
        inst:AddComponent("sleepingbag")
        inst.components.sleepingbag.health_tick = TUNING.SLEEP_HEALTH_PER_TICK
        inst.components.sleepingbag.hunger_tick = TUNING.SLEEP_HUNGER_PER_TICK
        inst.components.sleepingbag.sanity_tick = TUNING.SLEEP_SANITY_PER_TICK
        inst.components.sleepingbag.dryingrate = math.max(0, -TUNING.SLEEP_WETNESS_PER_TICK / TUNING.SLEEP_TICK_PERIOD)
        -- Night sleeping, wakeup on phase change/removal, and the usual hunger
        -- cost come from sleepingbag/sleepingbaguser. No fragile custom SG/UI.
    elseif STORAGE[style] then
        inst:AddComponent("container")
        inst.components.container:WidgetSetup(Storage.WidgetName(style))
        inst.components.container:EnableInfiniteStackSize(true)
        inst.components.container.skipopensnd = true
        inst.components.container.skipclosesnd = true
        -- There are no borrowed open/close world animations or chest sounds.
    end
end

local function SetStyle(inst, style)
    local id = STYLE_IDS[style]
    if id == nil then
        return false, "INVALID_STYLE"
    end

    -- A container replica explicitly does not support RemoveFromEntity, and
    -- removing an in-use sleepingbag can wake a player in the middle of a
    -- state transition. Finalize behavior exactly once at spawn/load instead.
    if inst._stella_behaviourstyle ~= nil and inst._stella_behaviourstyle ~= style then
        return false, "STYLE_ALREADY_SET"
    end

    inst._stella_style = style
    inst._stella_stylenet:set(id)
    ApplyStyleVisuals(inst)
    if inst._stella_behaviourstyle == nil then
        inst._stella_behaviourstyle = style
        AddStyleComponents(inst, style)
    end
    QueueInitialize(inst)
    return true
end

local function Configure(inst, house_id, room_index, decor_index)
    if not IsInteger(house_id, 1)
        or not IsInteger(room_index, 1, #Layout.ROOMS)
        or (decor_index ~= nil and not IsInteger(decor_index, 1)) then
        return false
    end

    inst._stella_houseid = house_id
    inst._stella_roomindex = room_index
    inst._stella_decorindex = decor_index
    QueueInitialize(inst)
    return true
end

InitializeDecor = function(inst)
    if TheWorld == nil or not inst:IsValid() then
        return
    end
    ApplyStyleVisuals(inst)
    if not TheWorld.ismastersim then
        return
    end

    if inst._stella_behaviourstyle == nil then
        inst:SetStyle(inst._stella_style or "sofa")
    end
    local manager = TheWorld.components.stella_housemanager
    if manager ~= nil and manager.RegisterDecor ~= nil and IsInteger(inst._stella_houseid, 1) then
        manager:RegisterDecor(inst)
    end
end

local function OnSave(inst, data)
    data.style = inst._stella_style or GetStyle(inst)
    data.house_id = inst._stella_houseid
    data.room_index = inst._stella_roomindex
    data.decor_index = inst._stella_decorindex
    data.slot = inst._stella_slot
end

local function OnPreLoad(inst, data)
    -- Container components must exist before saved slot data is applied.
    inst:SetStyle(data ~= nil and data.style or "sofa")
end

local function OnLoad(inst, data)
    if data ~= nil then
        inst._stella_slot=data.slot
        Configure(inst, data.house_id, data.room_index, data.decor_index)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, RADII.sofa)
    inst:SetPhysicsRadiusOverride(RADII.sofa)
    inst:AddTag("structure")
    inst:AddTag("stella_house_decor")

    inst.AnimState:SetBank("stella_house_interior")
    inst.AnimState:SetBuild("stella_house_interior")
    inst.AnimState:PlayAnimation("sofa", true)
    inst.AnimState:SetMultColour(Layout.ART_BRIGHTNESS, Layout.ART_BRIGHTNESS, Layout.ART_BRIGHTNESS, 1)

    inst._stella_stylenet = net_smallbyte(inst.GUID, "stella_house_decor.style", "stella_house_decor_style_dirty")
    inst._stella_stylenet:set(STYLE_IDS.sofa)
    inst:ListenForEvent("stella_house_decor_style_dirty", ApplyStyleVisuals)
    inst.displaynamefn = GetDisplayName
    inst.OnEntityReplicated = ApplyStyleVisuals

    inst.entity:SetPristine()
    QueueInitialize(inst)

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("lootdropper")

    inst.SetStyle = SetStyle
    inst.Configure = Configure
    inst.OnSave = OnSave
    inst.OnPreLoad = OnPreLoad
    inst.OnLoad = OnLoad

    return inst
end

return Prefab("stella_house_decor", fn, assets, prefabs)
