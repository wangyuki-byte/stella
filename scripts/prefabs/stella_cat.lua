local assets_id = "stella_chester"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. "_skin1.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin1.xml"),
    Asset("MINIMAP_IMAGE", assets_id),
    Asset("ANIM", "anim/stella_cat_skin1.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_cat_skin1.xml"),
    Asset("ANIM", "anim/stella_cat_skin2.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_cat_skin2.xml"),
    Asset("ANIM", "anim/stella_cat_skin3.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_cat_skin3.xml"),

}

-- 弱键表：队长实体被移除后可被 GC 回收，避免长局累积引用
local stella_leader_containers = setmetatable({}, { __mode = "k" })

local function Stella_AutoSetMasterByLeader(inst)
    if inst.components.follower ~= nil then
        local leader = inst.components.follower.leader
        if leader ~= nil then
            if stella_leader_containers[leader] == nil or not stella_leader_containers[leader]:IsValid() then
                stella_leader_containers[leader] = SpawnPrefab("treasurechest")
            end
            inst.components.container_proxy:SetMaster(stella_leader_containers[leader])
            return
        end
    end
    inst.components.container_proxy:SetMaster(nil)
end

local function ChangeToItem(inst)
    local pifu = inst["pifu"]
    local item = SpawnPrefab("stella_cat_item", pifu)
    item.Transform:SetPosition(inst.Transform:GetWorldPosition())
    item.cat = inst:GetSaveRecord()
    inst:Remove()
end

local function onhammered(inst, worker)
    ChangeToItem(inst)
end

--小木牌上写的内容
local function OnWritingEnded(inst)
    local text = inst.components.writeable:GetText()
    inst.components.named:SetName(text)
end

local function OnLoadPostPass(inst)
    OnWritingEnded(inst)
end

local function OnHaunt(inst, haunter)
    if haunter:HasTag("playerghost") then
        haunter:PushEvent("respawnfromghost")
        haunter:DoTaskInTime(0.1, function()
            local x, y, z = haunter.Transform:GetWorldPosition()
            SpawnPrefab("spawnlight_multiplayer").Transform:SetPosition(x, y, z)
        end)
        if haunter.net_travel_respawn_light then
            haunter.net_travel_respawn_light:set(true)
        end
        return true
    end
    return false
end

-- local function OnWritingEnded(inst)
--     local text = inst.components.writeable:GetText()
--     inst.net_text:set(text or "")
-- end


local function add_light(inst)
    if TUNING.MOD_STELLA.cat_light then
        inst.entity:AddLight()
        inst.Light:SetFalloff(0.5)
        inst.Light:SetIntensity(.8)
        inst.Light:SetRadius(9)
        inst.Light:SetColour(255 / 255, 220 / 255, 100 / 255)
        inst.Light:Enable(true)
    end
end

-- 漂浮猫猫实体
local function cat_entity_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(assets_id .. "_skin1")
    inst.AnimState:SetBuild(assets_id .. "_skin1")
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    add_light(inst)

    inst:AddTag("stella_cat_entity")
    inst:AddTag("NOBLOCK")
    inst:AddTag("aquatic")
    inst:AddTag("ignorewalkableplatforms")


    if inst.Physics then
        inst.Physics:ClearCollidesWith(COLLISION.BOAT_LIMITS)
        inst.Physics:ClearCollidesWith(COLLISION.LAND_OCEAN_LIMITS)
        inst.Physics:ClearCollidesWith(COLLISION.OBSTACLES)      --所有物体碰撞
        inst.Physics:ClearCollidesWith(COLLISION.SMALLOBSTACLES) --小物体碰撞
    end
    -- inst:AddComponent("container_proxy")

    -- inst.entity:AddLabel()
    -- inst.Label:SetFontSize(30)
    -- inst.Label:SetFont(TITLEFONT)
    -- inst.Label:SetWorldOffset(0, 2.5, 0)
    -- inst.Label:SetColour(1, 1, 1)
    -- inst.Label:Enable(true)
    -- inst.Label:SetText("")
    -- inst.net_text = net_string(inst.GUID, "stella_cat_text", "stella_cat_text_dirty")
    -- inst:ListenForEvent("stella_cat_text_dirty", function()
    --     inst.Label:SetText(inst.net_text:value())
    -- end)

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(assets_id .. "_skin1.tex")


    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(inst)
            inst.replica.container:WidgetSetup("stella_cat")
        end
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("follower")
    inst.components.follower.keepdeadleader = true
    inst.components.follower.noleashing = false
    inst.components.follower.maxfollowtime = 9999

    inst:AddComponent("writeable")
    -- inst.components.writeable:SetOnWritingEndedFn(OnWritingEnded)
    -- inst.OnLoadPostPass = OnLoadPostPass

    --传送组件
    inst:AddComponent("stella_travelable")
    inst.components.stella_travelable.ownership = false

    inst:AddComponent("named")

    -- if inst.components.container_proxy ~= nil then
    --     inst:DoPeriodicTask(0.1, function()
    --         Stella_AutoSetMasterByLeader(inst)
    --     end)
    -- end

    -- inst:AddComponent("workable")
    -- inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    -- inst.components.workable:SetWorkLeft(25)
    -- inst.components.workable:SetOnFinishCallback(onhammered)

    inst.onhammered = onhammered

    inst:AddComponent("container")
    inst.components.container.type = "chest"
    inst.components.container:WidgetSetup("stella_cat")
    inst.components.container:EnableInfiniteStackSize(true)

    inst:AddComponent("locomotor")
    inst.components.locomotor.walkspeed = 10
    inst.components.locomotor.runspeed = 25

    inst:AddComponent("hauntable") --可闹鬼的,复活用
    inst.components.hauntable.cooldown = TUNING.HAUNT_COOLDOWN_TINY
    inst.components.hauntable:SetHauntValue(TUNING.HAUNT_TINY)
    inst.components.hauntable:SetOnHauntFn(OnHaunt)

    inst:SetBrain(require("brains/stella_cat"))
    inst:SetStateGraph("SGstella_cat")
    return inst
end


local function ondeploy(inst, pt, deployer)
    local cat
    if inst.cat then
        cat = SpawnSaveRecord(inst.cat)
        inst.cat = nil
    else
        local pifu = inst["pifu"]
        cat = SpawnPrefab("stella_cat_entity", pifu)
    end
    if cat ~= nil then
        if deployer then
            cat.components.follower:SetLeader(deployer)
            --开始写名字
            cat.components.writeable:BeginWriting(deployer)
        end
        cat.Transform:SetPosition(pt.x, 0, pt.z)
        cat.AnimState:PlayAnimation("idle")
        inst:Remove()
    end
end

-- 猫猫物品实体
local function cat_item_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.entity:AddMiniMapEntity()

    inst.AnimState:SetBank(assets_id .. "_skin1")
    inst.AnimState:SetBuild(assets_id .. "_skin1")
    inst.AnimState:PlayAnimation("idle", true)

    inst.Transform:SetScale(0.5, 0.5, 0.5)


    inst:AddTag("cat_item")
    inst:AddTag("NOBLOCK")
    inst:AddTag("deploykititem")
    inst.entity:SetPristine()
    -- inst.MiniMapEntity:SetIcon(assets_id .. "_skin1.tex")
    if not TheWorld.ismastersim then
        return inst
    end

    inst.cat = nil

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id .. "_skin1"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. "_skin1.xml"

    inst:AddComponent("deployable")
    inst.components.deployable.ondeploy = ondeploy
    inst.components.deployable:SetDeploySpacing(0)
    inst.components.deployable:SetDeployTossSymbolOverride("idle")

    inst.OnSave = function(inst, data)
        if inst.cat ~= nil then
            data.cat = inst.cat
        end
    end

    inst.OnLoad = function(inst, data)
        if data ~= nil and data.cat ~= nil then
            inst.cat = data.cat
        end
    end

    return inst
end


local function onhammered2(inst, worker)
    inst.components.lootdropper:DropLoot()
    if inst.components.container ~= nil then
        inst.components.container:DropEverything()
    end
    local fx = SpawnPrefab("collapse_small")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    inst:Remove()
end

local function cat_entity_fn2()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    -- inst.entity:AddLight()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()


    inst.AnimState:SetBank(assets_id .. "_skin1")
    inst.AnimState:SetBuild(assets_id .. "_skin1")
    inst.AnimState:PlayAnimation("idle", true)

    -- inst.Light:SetFalloff(0.5)
    -- inst.Light:SetIntensity(.8)
    -- inst.Light:SetRadius(9)
    -- inst.Light:SetColour(255 / 255, 220 / 255, 100 / 255)
    -- inst.Light:Enable(true)
    add_light(inst)
    -- inst.entity:AddLabel()
    -- inst.Label:SetFontSize(30)
    -- inst.Label:SetFont(TITLEFONT)
    -- inst.Label:SetWorldOffset(0, 2.5, 0)
    -- inst.Label:SetColour(1, 1, 1)
    -- inst.Label:Enable(true)
    -- inst.Label:SetText("")
    -- inst.net_text = net_string(inst.GUID, "stella_cat_text", "stella_cat_text_dirty")
    -- inst:ListenForEvent("stella_cat_text_dirty", function()
    --     inst.Label:SetText(inst.net_text:value())
    -- end)

    inst:AddTag("stella_cat_entity")
    inst:AddTag("NOBLOCK")

    -- inst:AddComponent("container_proxy")

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(assets_id .. "_skin1.tex")


    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(inst)
            inst.replica.container:WidgetSetup("stella_cat")
        end
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("writeable")
    -- inst.components.writeable:SetOnWritingEndedFn(OnWritingEnded)

    --传送组件
    inst:AddComponent("stella_travelable")
    inst.components.stella_travelable.ownership = false
    -- inst.components.writeable:SetOnWritingEndedFn(OnWritingEnded)
    -- inst.OnLoadPostPass = OnLoadPostPass

    inst:AddComponent("named")

    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(1)
    inst.components.workable:SetOnFinishCallback(onhammered2)

    inst:AddComponent("container")
    inst.components.container.type = "chest"
    inst.components.container:WidgetSetup("stella_cat")
    inst.components.container:EnableInfiniteStackSize(true)

    inst:AddComponent("hauntable") --可闹鬼的,复活用
    inst.components.hauntable.cooldown = TUNING.HAUNT_COOLDOWN_TINY
    inst.components.hauntable:SetHauntValue(TUNING.HAUNT_TINY)
    inst.components.hauntable:SetOnHauntFn(OnHaunt)

    return inst
end

return Prefab("stella_cat_entity", cat_entity_fn, assets),
    Prefab("stella_cat_item", cat_item_fn, assets),
    Prefab("stella_cat_entity_2", cat_entity_fn2, assets),
    MakePlacer("stella_cat_item_placer", assets_id .. "_skin1", assets_id .. "_skin1", "idle"),
    MakePlacer("stella_cat_entity_2_placer", assets_id .. "_skin1", assets_id .. "_skin1", "idle")
