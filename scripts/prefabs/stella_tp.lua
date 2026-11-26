local assets = {
    Asset("ANIM", "anim/stella_tp_scroll.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_tp_scroll.xml"),
    Asset("IMAGE", "images/inventoryimages/stella_tp_scroll.tex"),
}

local function OnSpawnPortal(inst, data)
    -- data: { doer = 玩家, pos = 目标点 }
    local doer = data.doer
    local pos = data.pos
    if not (doer and pos) then return end

    local start_pt = doer:GetPosition()
    local end_pt = pos

    -- 生成入口和出口传送门
    local portal_entrance = SpawnPrefab("stella_portal_entrance")
    local portal_exit = SpawnPrefab("stella_portal_exit")
    portal_entrance.Transform:SetPosition(start_pt:Get())
    portal_entrance.Transform:SetRotation(math.random() * 360)
    portal_exit.Transform:SetPosition(end_pt:Get())
    portal_entrance.components.teleporter:Target(portal_exit)
    portal_exit.components.teleporter:Target(portal_entrance)
    portal_exit.components.teleporter:SetEnabled(false)

    doer.SoundEmitter:PlaySound("wanda1/wanda/portal_entrance_pre")
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_tp_scroll")
    inst.AnimState:SetBuild("stella_tp_scroll")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("stella_tp_scroll")

    if not TheWorld.ismastersim then
        return inst
    end

    inst.entity:SetPristine()

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_tp_scroll.xml"
    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    -- 监听地图传送事件
    inst:ListenForEvent("stella_spawn_portal", OnSpawnPortal)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("stella_tp_scroll", fn, assets)
