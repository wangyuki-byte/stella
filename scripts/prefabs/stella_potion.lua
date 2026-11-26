local assets = {
    Asset("ANIM", "anim/stella_potion_speed.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_speed.xml"),
    Asset("ANIM", "anim/stella_potion_power.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_power.xml"),
    Asset("ANIM", "anim/stella_potion_float.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_float.xml"),
    Asset("ANIM", "anim/stella_potion_invisible.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_invisible.xml"),
    Asset("ANIM", "anim/stella_potion_twist.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_twist.xml"),
    Asset("ANIM", "anim/stella_potion_health.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_health.xml"),
    Asset("ANIM", "anim/stella_potion_hunger.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_hunger.xml"),
    Asset("ANIM", "anim/stella_potion_poison.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_poison.xml"),
    Asset("ANIM", "anim/stella_potion_copy.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_copy.xml"),
    Asset("ANIM", "anim/stella_potion_eternal_life.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_eternal_life.xml"),
    Asset("ANIM", "anim/stella_potion_starlight.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_starlight.xml"),
    Asset("ANIM", "anim/stella_potion_thunder.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_thunder.xml"),
    Asset("ANIM", "anim/stella_potion_lucky.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_potion_lucky.xml"),
}

------------------ 加速药水 ------------------
local function ondrink_speed(inst, doer)
    if doer then
        doer:AddDebuff("stella_speed", "buff_stella_speed")
    end
end

local function fn_speed()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_speed")
    inst.AnimState:SetBuild("stella_potion_speed")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_speed"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_speed.xml"
    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible:SetOnEatenFn(ondrink_speed)
    return inst
end

------------------ 强壮药水 ------------------
local function ondrink_power(inst, doer)
    if doer then
        doer:AddDebuff("stella_power", "buff_stella_power")
    end
end

local function fn_power()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_power")
    inst.AnimState:SetBuild("stella_potion_power")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_power"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_power.xml"
    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible:SetOnEatenFn(ondrink_power)
    return inst
end

------------------ 踏空药水 ------------------
local function ondrink_float(inst, doer)
    if doer then
        doer:AddDebuff("stella_float", "buff_stella_float")
    end
end

local function fn_float()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_float")
    inst.AnimState:SetBuild("stella_potion_float")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_float"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_float.xml"
    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible:SetOnEatenFn(ondrink_float)
    return inst
end

------------------ 隐形药水 ------------------
local function ondrink_invisible(inst, doer)
    if doer then
        doer:AddDebuff("stella_invisible", "buff_stella_invisible")
    end
end

local function fn_invisible()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_invisible")
    inst.AnimState:SetBuild("stella_potion_invisible")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_invisible"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_invisible.xml"
    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible:SetOnEatenFn(ondrink_invisible)
    return inst
end


------------------ 扭曲药水 ------------------
local function fn_twist()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_twist")
    inst.AnimState:SetBuild("stella_potion_twist")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_twist"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_twist.xml"
    return inst
end

------------------ 生命药水 ------------------
local function ondrink_health(inst, doer)

end

local function fn_health()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_health")
    inst.AnimState:SetBuild("stella_potion_health")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_health"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_health.xml"
    inst:AddComponent("edible")
    inst.components.edible.healthvalue = 200 -- 增加50点生命值
    inst.components.edible.hungervalue = 0
    inst.components.edible.sanityvalue = 0
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible:SetOnEatenFn(ondrink_health)
    return inst
end

------------------ 饱腹药水 ------------------
local function ondrink_hunger(inst, doer)
    if doer then
        doer:AddDebuff("stella_hunger", "buff_stella_hunger")
    end
end

local function fn_hunger()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_hunger")
    inst.AnimState:SetBuild("stella_potion_hunger")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_hunger"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_hunger.xml"
    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible.healthvalue = 0
    inst.components.edible.hungervalue = 0
    inst.components.edible.sanityvalue = 0
    inst.components.edible:SetOnEatenFn(ondrink_hunger)
    return inst
end

------------------ 毒药水 ------------------
local function ondrink_poison(inst, doer)
    if doer and doer.components.health then
        doer.components.health:Kill() -- 立即死亡
    end
end

local function fn_poison()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_poison")
    inst.AnimState:SetBuild("stella_potion_poison")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst:AddTag("honey")
    inst:AddTag("meat")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_poison"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_poison.xml"
    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible.healthvalue = 0
    inst.components.edible.hungervalue = 0
    inst.components.edible.sanityvalue = 0
    inst.components.edible:SetOnEatenFn(ondrink_poison)
    return inst
end

------------------ 复制药水 ------------------
local function fn_copy()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_copy")
    inst.AnimState:SetBuild("stella_potion_copy")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_copy"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_copy.xml"
    return inst
end

------------------ 永恒生命药水 ------------------
local function ondrink_eternal_life(inst, doer)
    if doer and doer.components.health then
        -- 初始化累计加成
        doer.eternal_health_bonus = doer.eternal_health_bonus or 0
        local base_max = TUNING.STELLA_BASE_MAXHEALTH or 150 -- 你角色的基础最大生命值
        local cur_bonus = doer.eternal_health_bonus
        if cur_bonus < 100 then
            local add = math.min(5, 100 - cur_bonus)
            doer.eternal_health_bonus = cur_bonus + add
            doer.components.health.save_maxhealth = true
            doer.components.health:SetMaxHealth(base_max + doer.eternal_health_bonus)
            if doer.components.talker then
                doer.components.talker:Say("我的生命值上限增加了！")
            end
        end
    end
end

local function fn_eternal_life()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_eternal_life")
    inst.AnimState:SetBuild("stella_potion_eternal_life")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_eternal_life"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_eternal_life.xml"
    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible.healthvalue = 0
    inst.components.edible.hungervalue = 0
    inst.components.edible.sanityvalue = 0
    inst.components.edible:SetOnEatenFn(ondrink_eternal_life)
    return inst
end

-- 星辉药水效果---
local function ondrink_starlight(inst, doer)
    if doer then
        doer:AddDebuff("stella_starlight", "buff_stella_starlight")
    end
end

local function fn_starlight()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_starlight")
    inst.AnimState:SetBuild("stella_potion_starlight")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_starlight"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_starlight.xml"
    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible.healthvalue = 0
    inst.components.edible.hungervalue = 0
    inst.components.edible.sanityvalue = 0
    inst.components.edible:SetOnEatenFn(ondrink_starlight)
    return inst
end

-- 雷霆药水效果
local function ondrink_thunder(inst, doer)
    if doer then
        doer:AddDebuff("stella_thunder", "buff_stella_thunder")
    end
end

local function fn_thunder()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_thunder")
    inst.AnimState:SetBuild("stella_potion_thunder")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_thunder"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_thunder.xml"
    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible.healthvalue = 0
    inst.components.edible.hungervalue = 0
    inst.components.edible.sanityvalue = 0
    inst.components.edible:SetOnEatenFn(ondrink_thunder)
    return inst
end


local function ondrink_lucky(inst, doer)
    if doer then
        doer:AddDebuff("stella_lucky", "buff_stella_lucky")
    end
end

local function fn_lucky()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_potion_lucky")
    inst.AnimState:SetBuild("stella_potion_lucky")
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("stella_potion")
    inst:AddTag("potion")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent('stackable')
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_potion_lucky"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_potion_lucky.xml"
    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.GOODIES
    inst.components.edible.healthvalue = 0
    inst.components.edible.hungervalue = 0
    inst.components.edible.sanityvalue = 0
    inst.components.edible:SetOnEatenFn(ondrink_lucky)
    return inst
end





return Prefab("stella_potion_speed", fn_speed, assets),
    Prefab("stella_potion_power", fn_power, assets),
    Prefab("stella_potion_float", fn_float, assets),
    Prefab("stella_potion_invisible", fn_invisible, assets),
    Prefab("stella_potion_twist", fn_twist, assets),
    Prefab("stella_potion_health", fn_health, assets),
    Prefab("stella_potion_hunger", fn_hunger, assets),
    Prefab("stella_potion_poison", fn_poison, assets),
    Prefab("stella_potion_copy", fn_copy, assets),
    Prefab("stella_potion_eternal_life", fn_eternal_life, assets),
    Prefab("stella_potion_starlight", fn_starlight, assets),
    Prefab("stella_potion_thunder", fn_thunder, assets),
    Prefab("stella_potion_lucky", fn_lucky, assets)
