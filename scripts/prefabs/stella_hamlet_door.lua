local assets = {
    Asset("ANIM", "anim/acorn.zip"),
    Asset("ANIM", "anim/pig_shop_doormats.zip"), --出口地毯
}

local function OnActivate(inst, doer)
    if doer:HasTag("player") then
        if doer.components.talker ~= nil then
            doer.components.talker:ShutUp()
        end

        --Sounds are triggered in player's stategraph
    elseif inst.SoundEmitter ~= nil then
        inst.SoundEmitter:PlaySound("dontstarve/common/pighouse_door")
    end
end

local function StartTravelSound(inst, doer)
    inst.SoundEmitter:PlaySound("dontstarve/common/pighouse_door")
end

local function OnHaunt(inst, haunter)
    inst.components.teleporter:Activate(haunter)
end

local function OnSave(inst, data)
    data.side = inst.side
    data.initData = inst.initData
    data.hamlet_houseexit = inst:HasTag("hamlet_houseexit") or nil
end

local function OnLoad(inst, data)
    if data == nil then return end

    inst.side = data.side
    if data.initData then
        TheWorld.components.stella_InteriorSpawner:InitHouseInteriorPrefab(inst, data.initData)
        inst.initData = data.initData
    end
    if data.hamlet_houseexit then
        inst:AddTag("hamlet_houseexit") --没有单机版的小地图，目前通过鼠标悬停时的“进入”和“离开”来判断出口
    end
end

local function onaccept(inst, giver, item)
    inst.components.teleporter:Activate(item)
end

local function common(bank, build, anim)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank(bank)
    inst.AnimState:SetBuild(build)
    if anim then
        inst.AnimState:PlayAnimation(anim)
    end
    inst.AnimState:SetSortOrder(0)
    -- inst.AnimState:SetLayer(LAYER_WORLD_BACKGROUND)

    inst:AddTag("NOBLOCK")
    inst:AddTag("trader")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.side = nil --门所在墙边

    inst:AddComponent("inspectable")

    inst:AddComponent("trader")
    inst.components.trader.acceptnontradable = true
    inst.components.trader.onaccept = onaccept
    inst.components.trader.deleteitemonaccept = false

    inst:AddComponent("teleporter")
    inst.components.teleporter.onActivate = OnActivate
    inst.components.teleporter.offset = 0
    inst.components.teleporter.travelcameratime = 0
    inst.components.teleporter.travelarrivetime = 0
    inst:ListenForEvent("starttravelsound", StartTravelSound) -- triggered by player stategraph

    inst:AddComponent("hauntable")
    inst.components.hauntable:SetOnHauntFn(OnHaunt)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    return inst
end

local function playerHouseExitDoorFn()
    local inst = common("pig_shop_doormats", "pig_shop_doormats", "idle_old")
    inst:AddTag("hamlet_houseexit")
    return inst
end

return
-- 出口门
    Prefab("stella_playerhouse_city_exit_door", playerHouseExitDoorFn, assets)
-- 出口门anim：
-- idle_antiquities、idle_bank、idle_basic、idle_deli、idle_flag、idle_florist、idle_general、idle_giftshop、idle_hoofspa、idle_old、idle_produce、idle_tinker
