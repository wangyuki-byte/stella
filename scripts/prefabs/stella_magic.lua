local assets =
{
    Asset("ATLAS", "images/inventoryimages/stella_fullmoon.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_newmoon.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_fertilizer.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_recovery.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_rain.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_temperature.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_grass.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_twigs.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_berrybush.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_rockice.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_pitmagic.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_buildmagic.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_summonmagic.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_winter.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_autumn.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_spring.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_summer.xml"),
    -- Asset("ATLAS", "images/inventoryimages/stella_summer.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_convertmagic.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_tentacles.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_pigify.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_day.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_night.xml"),
}

local function fn_fullmoon()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_newmoon()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end


local function fn_fertilizer()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_recovery()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end



local function fn_rain()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_temperature()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_grass()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_twigs()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_berrybush()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_rockice()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end


local function fn_pitmagic()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_buildmagic()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_summonmagic()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

-- 冬季魔法
local function fn_winter()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

-- 秋季魔法
local function fn_autumn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

-- 春季魔法
local function fn_spring()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

-- 夏季魔法
local function fn_summer()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.Transform:SetTwoFaced()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_convertmagic()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_tentacles()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()



    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end

local function fn_pigify()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()



    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end



local function stella_day()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.Transform:SetTwoFaced()


    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end


local function stella_night()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.Transform:SetTwoFaced()
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem")
    return inst
end


return MakePlacer("stafflight_placer", "star_hot", "star_hot", "idle_loop"),
    MakePlacer("staffcoldlight_placer", "star_cold", "star_cold", "idle_loop"),
    MakePlacer("ancient_altar_placer", "crafting_table", "crafting_table", "idle"),
    Prefab("stella_fullmoon", fn_fullmoon, assets, prefabs),
    Prefab("stella_newmoon", fn_newmoon, assets, prefabs),
    Prefab("stella_fertilizer", fn_fertilizer, assets, prefabs),
    Prefab("stella_recovery", fn_recovery, assets, prefabs),
    Prefab("stella_rain", fn_rain, assets, prefabs),
    Prefab("stella_temperature", fn_temperature, assets, prefabs),
    Prefab("stella_grass", fn_grass, assets, prefabs),
    Prefab("stella_twigs", fn_twigs, assets, prefabs),
    Prefab("stella_berrybush", fn_berrybush, assets, prefabs),
    Prefab("stella_rockice", fn_rockice, assets, prefabs),
    Prefab("stella_pitmagic", fn_pitmagic, assets, prefabs),
    Prefab("stella_buildmagic", fn_buildmagic, assets, prefabs),
    Prefab("stella_summonmagic", fn_summonmagic, assets, prefabs),
    Prefab("stella_winter", fn_winter, assets, prefabs),
    Prefab("stella_autumn", fn_autumn, assets, prefabs),
    Prefab("stella_spring", fn_spring, assets, prefabs),
    Prefab("stella_summer", fn_summer, assets, prefabs),
    Prefab("stella_convertmagic", fn_convertmagic, assets, prefabs),
    Prefab("stella_tentacles", fn_tentacles, assets, prefabs),
    Prefab("stella_pigify", fn_pigify, assets, prefabs),
    Prefab("stella_day", stella_day, assets, prefabs),
    Prefab("stella_night", stella_night, assets, prefabs)
