local prefab_id = "stella_chester"
local assets_id = "stella_chester"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin1.zip"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin2.zip"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin3.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin1.xml"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin3.xml"),
    Asset("MINIMAP_IMAGE", assets_id),
}

local prefabs =
{
    prefab_id,
}

local SOUNDS = {
    open  = "dontstarve/wilson/chest_open",
    close = "dontstarve/wilson/chest_close",
    built = "dontstarve/common/chest_craft",
}

local function onopen(inst)
    -- inst.AnimState:PlayAnimation("open")
    inst.SoundEmitter:PlaySound(inst.sounds.open, "open")
end

local function onclose(inst)
    -- inst.AnimState:PlayAnimation("close")
    -- inst.AnimState:PushAnimation("closed", false)
    inst.SoundEmitter:PlaySound(inst.sounds.close, "close")
end

local function onhammered(inst, worker)
    inst.components.lootdropper:DropLoot()
    if inst.components.container ~= nil then
        inst.components.container:DropEverything()
    end
    local fx = SpawnPrefab("collapse_small")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    fx:SetMaterial("wood")
    inst:Remove()
end

local function onhit(inst, worker)
    if inst.components.container ~= nil then
        inst.components.container:DropEverything()
        inst.components.container:Close()
    end
    -- inst.AnimState:PlayAnimation("hit")
    -- inst.AnimState:PushAnimation("close", false)
end


-- 自动收集全图地上物品
local function CheckItem(inst, item, should_accept)
    return item.components.inventoryitem
        and item.components.inventoryitem.is_landed
        and not item:HasTag("INLIMBO")
        and not item.components.inventoryitem.owner
        and (not should_accept or inst.components.container:CanAcceptCount(item) > 0)
end

local function TeleportItem(item, inst)
    item:RemoveTag("stella_teleportprepare")
    item._stella_teleporttarget = nil
    if inst:IsValid() then
        if CheckItem(inst, item) then
            SpawnAt("sand_puff", item)
            inst.components.container:GiveItem(item)
        end
    end
end

local function TryGiveItem(inst, item, instant)
    if not (TUNING.MOD_STELLA and TUNING.MOD_STELLA.chester) then
        return false
    end

    -- 只收集箱子里已有的物品类型
    local prefab_types = {}
    for _, v in pairs(inst.components.container.slots) do
        if v and v.prefab then
            prefab_types[v.prefab] = true
        end
    end

    local items = {}
    local ents = Ents
    for _, v in pairs(ents) do
        if prefab_types[v.prefab] and CheckItem(inst, v, true) then
            table.insert(items, v)
        end
    end
    for _, v in ipairs(items) do
        v:AddTag("stella_teleportprepare")
        v._stella_teleporttarget = inst
        v:DoTaskInTime(5, TeleportItem, inst)
    end
    return #items > 0
end

local function OnItemGet(inst, data)
    if not inst.items[data.item.prefab] then
        inst.items[data.item.prefab] = true
        TryGiveItem(inst)
    end
end

local function OnItemLose(inst, data)
    local p = data.prev_item and data.prev_item.prefab
    if p and not inst.components.container:FindItem(function(ent) return ent.prefab == p end) then
        inst.items[p] = nil
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle", true)

    inst:AddTag("structure")
    inst:AddTag("chest")

    MakeSnowCoveredPristine(inst)

    inst:SetDeploySmartRadius(0.5)

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    -- inst._skinname = net_string(inst.GUID, "stella_chester_skin")

    if not TheWorld.ismastersim then
        return inst
    end
    -- inst:DoTaskInTime(0, function()
    --     inst._skinname:set(inst:GetSkinBuild() or "None")
    -- end)

    inst.sounds = SOUNDS
    inst.TryGiveItem = TryGiveItem
    inst.items = {}

    inst:AddComponent("inspectable")

    inst:AddComponent("container")
    inst.components.container.type = "chest"
    inst.components.container:WidgetSetup(prefab_id)
    inst.components.container.onopenfn = onopen
    inst.components.container.onclosefn = onclose
    inst.components.container.skipclosesnd = true
    inst.components.container.skipopensnd = true
    inst.components.container:EnableInfiniteStackSize(true)

    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(8)
    inst.components.workable:SetOnFinishCallback(onhammered)
    inst.components.workable:SetOnWorkCallback(onhit)

    inst:AddComponent("preserver")
    inst.components.preserver:SetPerishRateMultiplier(0)

    inst:ListenForEvent("itemget", OnItemGet)
    inst:ListenForEvent("itemlose", OnItemLose)

    inst:DoPeriodicTask(5, function() inst:TryGiveItem() end)

    inst:AddComponent("stella_container_skin")

    -- inst:DoPeriodicTask(1, function()
    --     inst._skinname:set(inst:GetSkinBuild() or "None")
    -- end)

    MakeSnowCovered(inst)
    AddHauntableDropItemOrWork(inst)

    return inst
end

return Prefab(prefab_id, fn, assets, prefabs),
    MakePlacer(prefab_id .. "_placer", assets_id, assets_id, "idle")
