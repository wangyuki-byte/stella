-- ShaderCompiler.exe -little “stella_shader1” “stella_shader1.vs” “stella_shader1.ps” “stella_shader1.ksh” -oglsl

--着色器相关
-- AddModShadersInit(function()
-- 	local PostProcessor = GLOBAL.PostProcessor
-- 	local effect_path = resolvefilepath("shaders/stella_shader2.ksh")
-- 	GLOBAL.PostProcessorEffects.Stella = PostProcessor:AddPostProcessEffect(effect_path)
-- end)

-- AddModShadersSortAndEnable(function()
-- 	local PostProcessor = GLOBAL.PostProcessor
-- 	PostProcessor:SetPostProcessEffectAfter(GLOBAL.PostProcessorEffects.Stella, PostProcessorEffects.Lunacy)
-- 	PostProcessor:EnablePostProcessEffect(GLOBAL.PostProcessorEffects.Stella, true)
-- end)

--落水惩罚
TUNING.DROWNING_DAMAGE.STELLA = {
    HEALTH_PENALTY = 0,
    HUNGER = 0,
    SANITY = 0,
    WETNESS = 0
}

--不惊吓小动物
require "behaviours/runaway"
local notags = { "stella" }
local constructor = GLOBAL.RunAway._ctor
local prefablist = {
    babybeefalo = true,      -- 小牛
    koalefant_summer = true, -- 夏考拉大象
    koalefant_winter = true, -- 冬考拉大象
    butterfly = true,        -- 蝴蝶
    moonbutterfly = true,    -- 月娥
    rabbit = true,           -- 兔子
    lightninggoat = true,    -- 电羊
    spat = true,             -- 钢羊

}
GLOBAL.RunAway._ctor = function(self, inst, ...)
    constructor(self, inst, ...)
    if inst.prefab and prefablist[inst.prefab] then
        if self.hunternotags then
            table.insert(self.hunternotags, "stella")
        else
            self.hunternotags = notags
        end
    end
end

--无仇恨
local Combat = require "components/combat"
local fakeSetTarget = function(self, target, ...)
    if target and target:HasTag("stella") and target:HasTag('stella_alt') then
        return
    end
    if self.Adam_oldSetTarget then
        return self.Adam_oldSetTarget(self, target, ...)
    end
end
local oldTryRetarget = Combat.TryRetarget
function Combat:TryRetarget(...)
    self.Adam_oldSetTarget = self.SetTarget
    self.SetTarget = fakeSetTarget
    oldTryRetarget(self, ...)
    self.SetTarget = self.Adam_oldSetTarget
end

local oldSetTarget = Combat.SetTarget
function Combat:SetTarget(target, ...)
    if target and target.adam_notarget and target:HasTag("stella") and target:HasTag('stella_alt') then
        return
    end
    return oldSetTarget(self, target, ...)
end

local ChildSpawner = require "components/childspawner"
local oldDoSpawnChild = ChildSpawner.DoSpawnChild
function ChildSpawner:DoSpawnChild(target, prefab, radius, ...)
    if target then
        target.adam_notarget = true
        local child, b, c = oldDoSpawnChild(self, target, prefab, radius, ...)
        target.adam_notarget = nil
        return child, b, c
    end
    return oldDoSpawnChild(self, target, prefab, radius, ...)
end

--全部伤害视为位面(穿衣服时候)
--新版 combat 把 GetAttacked 拆成了 GetAttacked_Internal:
--  DoAttack / DoAreaAttack / 反伤 / 重定向伤害都直接调 Internal, 只包 GetAttacked 会漏掉这些路径。
--  旧版没有 Internal 时才回退包 GetAttacked。
local oldGetAttacked = Combat.GetAttacked_Internal
local wrap_internal = oldGetAttacked ~= nil
if not wrap_internal then
    oldGetAttacked = Combat.GetAttacked
end

local function OnGetAttacked(self, attacker, damage, weapon, stimuli, spdamage, from_doattack, ...)
    if attacker and attacker.components and attacker.components.inventory and attacker.components.inventory:EquipHasTag("stella_cloth") then
        spdamage = spdamage or {}
        if damage then
            spdamage.planar = (spdamage.planar or 0) + damage
        end
        damage = 0
    end
    return oldGetAttacked(self, attacker, damage, weapon, stimuli, spdamage, from_doattack, ...)
end

if wrap_internal then
    Combat.GetAttacked_Internal = OnGetAttacked
else
    Combat.GetAttacked = function(self, attacker, damage, weapon, stimuli, spdamage, ...)
        return OnGetAttacked(self, attacker, damage, weapon, stimuli, spdamage, nil, ...)
    end
end

--不惊动鸟
local oldFindEntity = GLOBAL.FindEntity
function GLOBAL.FindEntity(inst, radius, fn, musttags, canttags, mustoneoftags, ...)
    if inst and inst:HasTag("bird")
        and type(canttags) == "table" and not table.contains(canttags, "stella") then
        table.insert(canttags, "stella")
        GLOBAL.FindEntity = oldFindEntity
    end
    return oldFindEntity(inst, radius, fn, musttags, canttags, mustoneoftags, ...)
end

--顺手牵牛 p为初始牛的驯化度
local p = 0.8

local UseableTargetedItem = require "components/useabletargeteditem"

local _StartUsingItem = UseableTargetedItem.StartUsingItem
function UseableTargetedItem:StartUsingItem(target, doer, ...)
    local usesuccess, usefailreason = _StartUsingItem(self, target, doer, ...)

    if usesuccess and doer and doer:HasTag("stella") then
        if target and target.components.domesticatable and target.components.domesticatable.domestication < p then
            local old = target.components.domesticatable.domestication
            target.components.domesticatable.domestication = p
            target:PushEvent("domesticationdelta", { old = old, new = p })
        end
    end
    return usesuccess, usefailreason
end

--不会打滑


--收获蜂蜜不会激怒蜜蜂
local SkillTreeUpdater = require "components/skilltreeupdater"
local oldIsActivated = SkillTreeUpdater.IsActivated
function SkillTreeUpdater:IsActivated(skill, ...)
    if skill == "wormwood_bugs" and self.inst:HasTag('stella') then
        return true
    end
    return oldIsActivated(self, skill, ...)
end

--可以看见工具名字 就像女工那样
local tools = { "wagstaff_tool_1", "wagstaff_tool_2", "wagstaff_tool_3", "wagstaff_tool_4", "wagstaff_tool_5", }
for i, v in ipairs(tools) do
    AddPrefabPostInit(v, function(inst)
        local olddisplaynamefn = inst.displaynamefn
        inst.displaynamefn = function(_inst)
            if ThePlayer and ThePlayer:HasTag("stella") then
                return STRINGS.NAMES[string.upper(_inst.prefab)]
            end
            return olddisplaynamefn and olddisplaynamefn(_inst)
        end
    end)
end

--月灵不会主动攻击
local Inventory = require "components/inventory"
local oldEquipHasTag = Inventory.EquipHasTag
function Inventory:EquipHasTag(tag, ...)
    if self.inst:HasTag("stella") and tag == "gestaltprotection" then
        return true
    end
    return oldEquipHasTag(self, tag, ...)
end

--蚁狮不会主动攻击
local SinkholeSpawner = require "components/sinkholespawner"
local oldDoTargetWarning = SinkholeSpawner.DoTargetWarning
function SinkholeSpawner:DoTargetWarning(targetinfo)
    local client = targetinfo and targetinfo.client
    local prefab = client and client.prefab
    if prefab == "stella" then
        -- print("if prefab == junna then")
        RemoveByValue(self.targets, targetinfo)
        return
    end
    return oldDoTargetWarning(self, targetinfo)
end

--不受san的滤镜影响
AddComponentPostInit("playercontroller", function(self, inst)
    if inst ~= ThePlayer then return end
    if not ThePlayer:HasTag("stella") then return end
    local sanity_cc_idx = 1
    local lunacy_cc_idx = 2
    local PostProcessor_mt = getmetatable(PostProcessor)

    local PostProcessorSetColourCubeLerp = PostProcessor_mt.__index.SetColourCubeLerp
    PostProcessor_mt.__index.SetColourCubeLerp = function(self, channel, blend_amount)
        if channel == sanity_cc_idx then
            blend_amount = 0
        elseif channel == lunacy_cc_idx then
            blend_amount = 0
        end
        PostProcessorSetColourCubeLerp(self, channel, blend_amount)
    end
    PostProcessor:SetDistortionFactor(1)
    PostProcessor_mt.__index.SetDistortionFactor = function()
    end
    PostProcessor:SetOverlayBlend(0)
    PostProcessor_mt.__index.SetOverlayBlend = function()
    end
end)


--不被食人花，亮茄攻击
AddPrefabPostInit("lunarthrall_plant", function(inst)
    if TheWorld.ismastersim then
        local _CanTarget = inst.components.combat.CanTarget
        inst.components.combat.CanTarget = function(self, target)
            if target and target:HasTag("stella") then
                return false
            end
            return _CanTarget(self, target)
        end
    end
end)

AddPrefabPostInit("eyeplant", function(inst)
    if TheWorld.ismastersim then
        local _targetfn = inst.components.combat.targetfn
        inst.components.combat.targetfn = function(inst)
            local target = _targetfn(inst)
            if target and target:HasTag("stella") then
                return nil
            end
            return target
        end
    end
end)


--死亡不掉落物品
-- AddComponentPostInit("inventory", function(Inventory)
--     Inventory.oldDropEverythingFn = Inventory.DropEverything
--     function Inventory:DropEverything(ondeath, keepequip)
--         if (self.inst.prefab == "stella" or self.inst:HasTag("stella_keep_items")) and ondeath then
--             return
--         end
--         return Inventory:oldDropEverythingFn(ondeath, keepequip)
--     end
-- end)

--对话作物回san，减少作物压力值
AddComponentPostInit("farmplanttendable", function(farmplanttendable)
    local OldTendTo = farmplanttendable.TendTo
    farmplanttendable.TendTo = function(self, doer)
        if doer and doer:HasTag("stella") then
            if doer.components.sanity then
                doer.components.sanity:DoDelta(5)
            end

            if self.inst.components.farmplantstress ~= nil then
                self.inst.components.farmplantstress.stress_points = math.max(0,
                    self.inst.components.farmplantstress.stress_points - 2)
            end
        end
        return OldTendTo(self, doer)
    end
end)

--双倍浇水
AddComponentPostInit("wateryprotection", function(wateryprotection)
    local OldSpreadProtectionAtPoint = wateryprotection.SpreadProtectionAtPoint
    wateryprotection.SpreadProtectionAtPoint = function(self, x, y, z, dist, noextinguish)
        local oldaddwetness = wateryprotection.addwetness
        if self.inst:HasTag("wateringcan") then
            if self.inst.components.inventoryitem then
                local owner = self.inst.components.inventoryitem.owner
                if owner and owner:HasTag("stella") then
                    self.addwetness = oldaddwetness * 2
                end
            end
        end
        local result = OldSpreadProtectionAtPoint(self, x, y, z, dist, noextinguish)
        self.addwetness = oldaddwetness
        return result
    end
end)

--双倍施肥
local OldMakeDeployableFertilizer = _G.MakeDeployableFertilizer
_G.MakeDeployableFertilizer = function(inst)
    OldMakeDeployableFertilizer(inst)
    local oldOnDeploy = inst.components.deployable.ondeploy
    inst.components.deployable.ondeploy = function(inst, pt, deployer)
        if deployer ~= nil and deployer:HasTag("stella") then
            local tile_x, tile_z = TheWorld.Map:GetTileCoordsAtPoint(pt:Get())
            local nutrients = inst.components.fertilizer.nutrients
            TheWorld.components.farming_manager:AddTileNutrients(tile_x, tile_z, nutrients[1], nutrients[2], nutrients
                [3])
        end
        oldOnDeploy(inst, pt, deployer)
    end
end

--收割
-- local NORMAL_PICK = GLOBAL.ACTIONS.PICK
-- local STELLA_AREAPICK = AddAction("STELLA_AREAPICK", "收割", function(act)
--     local equip = act.invobject or act.doer.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
--     if act.doer ~= nil and act.target ~= nil and equip ~= nil and equip.components.stella_areapicker ~= nil then
--         local sameprefab =
--             (act.doer.components.playercontroller ~= nil
--                 and not act.doer.components.playercontroller:IsControlPressed(GLOBAL.CONTROL_ACTION))
--             and not (act.target:HasTag("farm_plant") or string.find(act.target.prefab, "flower_cave"))
--         return equip.components.stella_areapicker:Pick(act.doer, act.target, sameprefab)
--     end
-- end)

-- STELLA_AREAPICK.priority = NORMAL_PICK.priority + 1
-- STELLA_AREAPICK.canforce = true
-- STELLA_AREAPICK.rangecheckfn = NORMAL_PICK.rangecheckfn
-- STELLA_AREAPICK.extra_arrive_dist = NORMAL_PICK.extra_arrive_dist
-- STELLA_AREAPICK.mount_valid = true

-- local function ComponentActionFn(inst, doer, target, actions, right)
--     if right and inst:HasTag("areapicker") and inst:HasTag("stella_hammer_closed") and (target:HasTag("plant") and target:HasTag("pickable")) then
--         table.insert(actions, STELLA_AREAPICK)
--     end
-- end

-- AddComponentAction("USEITEM", "stella_areapicker", ComponentActionFn)
-- AddComponentAction("EQUIPPED", "stella_areapicker", ComponentActionFn)

-- local handler = GLOBAL.ActionHandler(STELLA_AREAPICK, "dojostleaction")

-- AddStategraphActionHandler("wilson", handler)
-- AddStategraphActionHandler("wilson_client", handler)

local cooking = require("cooking")
local AutoCook = require("core_stella/autocook")

AddComponentPostInit("stewer", function(stewer)
    stewer.StartCooking = AutoCook.WrapPlayerCooking(stewer.StartCooking)

    local OldHarvest = stewer.Harvest
    stewer.Harvest = function(self, picker, ...)
        if not picker then return OldHarvest(self, picker, ...) end
        local rec = cooking.GetRecipe(self.inst.prefab, self.testproduct)
        local sta = rec and rec.stacksize or 1
        if self.done and picker:HasTag("stella") and math.random() <= 0.2 then
            if self.product ~= nil then
                local loot = GLOBAL.SpawnPrefab(self.product)
                if loot ~= nil then
                    if sta > 1 then
                        loot.components.stackable:SetStackSize(sta)
                    end
                    if picker ~= nil and picker.components.inventory ~= nil then
                        picker.components.inventory:GiveItem(loot, nil, self.inst:GetPosition())
                    else
                        GLOBAL.LaunchAt(loot, self.inst, nil, 1, 1)
                    end
                end
            end
        end
        return OldHarvest(self, picker, ...)
    end
end)

--烤制食物有概率多一份
AddComponentPostInit("cooker", function(cooker)
    local OldCookItem = cooker.CookItem
    cooker.CookItem = function(self, item, chef)
        local newitem = OldCookItem(self, item, chef)

        if math.random() <= 0.2 and chef:HasTag("stella") then
            local extraItem = SpawnPrefab(newitem.prefab)
            if extraItem ~= nil and chef.components.inventory ~= nil then
                chef.components.inventory:GiveItem(extraItem)
            end
        end

        return newitem
    end
end)

--五倍雇佣
AddComponentPostInit("follower", function(follower)
    local OldAddLoyaltyTime = follower.AddLoyaltyTime
    follower.AddLoyaltyTime = function(self, time)
        local leader = self.leader
        if leader and leader:HasTag("stella") then
            time = time * 5
            if leader.components.inventory then
                if leader.components.inventory:HasItemWithTag("monkey_token", 1) then
                    if leader.components.cursable then
                        leader.components.cursable:RemoveCurse('MONKEY', 1)
                    end
                end
            end
        end
        return OldAddLoyaltyTime(self, time)
    end
end)
AddPrefabPostInit("pigman", function(inst)
    if inst.components.trader and inst.components.trader.test then
        local oldtest = inst.components.trader.test
        inst.components.trader.test = function(inst, item, giver, ...)
            if giver and giver:HasTag("stella") and (item.prefab == "monstermeat" or item.prefab == "cookedmonstermeat" or item.prefab == "monstermeat_dried") then
                return true
            else
                if oldtest then
                    return oldtest(inst, item, giver, ...)
                end
            end
        end
    end
end)


--使用其他人物品
AddComponentPostInit("equippable", function(self)
    local old_IsRestricted = self.IsRestricted
    function self:IsRestricted(target)
        if target and target.prefab == "stella" then
            return false
        end
        return old_IsRestricted(self, target)
    end
end)
AddClassPostConstruct("components/equippable_replica", function(self)
    local old_IsRestricted = self.IsRestricted
    function self:IsRestricted(target)
        if target and target.prefab == "stella" then
            return false
        end
        return old_IsRestricted(self, target)
    end
end)

--兔人
AddComponentPostInit("combat", function(self)
    local old_CanTarget = self.CanTarget
    function self:CanTarget(target, ...)
        if self.inst and self.inst.prefab == "bunnyman" and target and target:HasTag("stella_bunnyman_friend") then
            return false
        end
        return old_CanTarget(self, target, ...)
    end
end)




--蘑菇灯和菌丝灯的发光
local function UpdateStellaGemLight(inst)
    if inst.components and inst.components.container then
        local items = inst.components.container:FindItems(function(item)
            return item.prefab == "stella_gem1"
        end)
        if #items > 0 and inst.Light then
            -- 固定白色自然光，半径6
            inst.Light:SetRadius(6)
            inst.Light:SetFalloff(0.7)
            inst.Light:SetIntensity(0.7)
            inst.Light:SetColour(1, 1, 1)
            if inst.AnimState then
                inst.AnimState:SetMultColour(1, 1, 1, 1)
            end
        end
    end
end

local function AddStellaGemLightTask(inst)
    if inst._stellagemlighttask == nil then
        inst._stellagemlighttask = inst:DoPeriodicTask(0.1, function() UpdateStellaGemLight(inst) end)
    end
end

AddPrefabPostInit("mushroom_light", function(inst)
    inst:DoTaskInTime(0, function() AddStellaGemLightTask(inst) end)
end)
AddPrefabPostInit("mushroom_light2", function(inst)
    inst:DoTaskInTime(0, function() AddStellaGemLightTask(inst) end)
end)

--去除护目镜的黑边
AddClassPostConstruct("widgets/gogglesover", function(self)
    local oldToggleGoggles = self.ToggleGoggles
    function self:ToggleGoggles(show, ...)
        if self.owner and self.owner.replica.inventory and self.owner.replica.inventory:EquipHasTag("stella_hat") then
            show = false
        end
        return oldToggleGoggles(self, show, ...)
    end
end)

--一直显示特殊制作烂
-- AddClassPostConstruct("widgets/redux/craftingmenu_widget", function(self)
--     if self.owner and self.owner:HasTag("stella") then
--         self.crafting_station_filter.Hide = function(...)
--             self.crafting_station_filter:Show()
--         end
--     end
-- end)

--随从上下地
local MIGRATABLE_FOLLOWERS = {
    --有这些tag的可以上下地
    TAGS = {
        "pig",
        "stella_friendly_dragonfly",
    },
    --这些prefab可以上下地
    PREFABS = {
        stella_tigershark = true,
        stella_sharkitten = true,
        stella_cat_entity = true,
        stella_fenshen = true,
    }
}

local function is_migratable_follower(inst)
    return
        (inst.HasAnyTag and inst:HasAnyTag(MIGRATABLE_FOLLOWERS.TAGS)) or
        MIGRATABLE_FOLLOWERS.PREFABS[inst.prefab] ~= nil
end

AddPlayerPostInit(function(inst)
    local old_on_despawn = inst.OnDespawn
    inst.all_followers = {}

    inst.OnDespawn = function(inst, migrationdata, ...)
        for k, v in pairs(inst.components.leader.followers) do
            if is_migratable_follower(k) then
                local savedata = k:GetSaveRecord()
                table.insert(inst.all_followers, savedata)
                -- remove followers
                k:AddTag("notarget")
                k:AddTag("NOCLICK")
                k.persists = false
                if k.components.health then
                    k.components.health:SetInvincible(true)
                end
                k:DoTaskInTime(math.random() * 0.2, function(k)
                    local fx = GLOBAL.SpawnPrefab("spawn_fx_small")
                    fx.Transform:SetPosition(k.Transform:GetWorldPosition())
                    if not k.components.colourtweener then
                        k:AddComponent("colourtweener")
                    end
                    k.components.colourtweener:StartTween({ 0, 0, 0, 1 }, 13 * GLOBAL.FRAMES, k.Remove)
                end)
            end
        end
        return old_on_despawn and old_on_despawn(inst, migrationdata, ...) or nil
    end

    local old_on_save = inst.OnSave
    inst.OnSave = function(inst, data, ...)
        data.all_followers = inst.all_followers
        if old_on_save ~= nil then
            return old_on_save(inst, data, ...)
        end
    end

    local old_on_load = inst.OnLoad
    inst.OnLoad = function(inst, data, ...)
        if data and data.all_followers then
            for k, v in pairs(data.all_followers) do
                inst:DoTaskInTime(0.2 * math.random(), function(inst)
                    local follower = GLOBAL.SpawnSaveRecord(v)
                    inst.components.leader:AddFollower(follower)
                    follower:DoTaskInTime(0, function(follower)
                        if inst:IsValid() and not follower:IsNear(inst, 8) then
                            follower.Transform:SetPosition(inst.Transform:GetWorldPosition())
                            if follower.sg then
                                follower.sg:GoToState("idle")
                            end
                        end
                    end)
                    local fx = GLOBAL.SpawnPrefab("spawn_fx_small")
                    fx.Transform:SetPosition(follower.Transform:GetWorldPosition())
                end)
            end
        end
        if old_on_load ~= nil then
            return old_on_load(inst, data, ...)
        end
    end
end)


--种子种在地上
AddComponentPostInit("deployable", function(self)
    local old_IsDeployable = self.IsDeployable
    self.IsDeployable = function(self, deployer, ...)
        if deployer ~= nil and deployer:HasTag("stella") then
            local rider = deployer.components.rider or nil
            if not (rider and rider:IsRiding()) then
                return true
            end
        end
        return old_IsDeployable(self, deployer, ...)
    end
end)

AddClassPostConstruct("components/inventoryitem_replica", function(self)
    local old_IsDeployable = self.IsDeployable
    self.IsDeployable = function(self, deployer, ...)
        if deployer ~= nil and deployer:HasTag("stella") then
            if self.inst.components.deployable ~= nil then
                return self.inst.components.deployable:IsDeployable(deployer)
            elseif self.classified == nil or self.classified.deploymode:value() == DEPLOYMODE.NONE then
                return false
            end
            local rider = deployer and deployer.replica.rider or nil
            if rider and rider:IsRiding() then
                return self.inst:HasTag("projectile")
            end
            return true
        end
        return old_IsDeployable(self, deployer, ...)
    end
end)


--百宝囊
AddPlayerPostInit(function(inst)
    inst.stella_bbn = net_bool(inst.GUID, "stella_bbn", "hasbbndirty")
    if TheWorld.ismastersim then
        inst:AddComponent("stella_bbn_container")
    end
end)

local function openbbn(inst)
    if inst:HasTag("playerghost") or inst.components.health:IsDead() then return end
    if inst.components.stella_bbn_container ~= nil then
        inst.components.stella_bbn_container:OpenChester()
    end
end
AddModRPCHandler("stella_theme", "bbn", openbbn)

local ImageButton = require "widgets/imagebutton"

local function MakeDragableUI(self, dragtype, dragdata)
    self.candrag_drag = true
    local dragpos_btn = {}

    local function loadDragPos_btn()
        TheSim:GetPersistentString("drag_bbn_btn_pos", function(load_success, data)
            if load_success and data ~= nil then
                local success, allpos = RunInSandbox(data)
                if success and allpos then
                    for k, v in pairs(allpos) do
                        if dragpos_btn[k] == nil then
                            dragpos_btn[k] = Vector3(v.x or 0, v.y or 0, v.z or 0)
                        end
                    end
                end
            end
        end)
    end

    local function saveDragPos_btn()
        if next(dragpos_btn) then
            local str = DataDumper(dragpos_btn, nil, true)
            TheSim:SetPersistentString("drag_bbn_btn_pos", str, false)
        end
    end

    function GetBbnBtnDragPos(dragtype)
        if dragpos_btn[dragtype] == nil then
            loadDragPos_btn()
        end
        return dragpos_btn[dragtype]
    end

    function self:Passive_OnControl(control, down)
        if self.focus and control == CONTROL_SECONDARY then
            if down then
                self:StartDrag()
            else
                self:EndDrag()
            end
        end
    end

    function self:SetDragPosition(x, y, z)
        local pos
        if type(x) == "number" then
            pos = Vector3(x, y, z)
        else
            pos = x
        end
        local self_scale = self:GetScale()
        local offset = dragdata and dragdata.drag_offset or 1
        local newpos = self.p_startpos + (pos - self.m_startpos) / (self_scale.x / offset)
        self:SetPosition(newpos)
    end

    function self:StartDrag()
        if not self.followhandler then
            local mousepos = TheInput:GetScreenPosition()
            self.m_startpos = mousepos
            self.p_startpos = self:GetPosition()
            self.followhandler = TheInput:AddMoveHandler(function(x, y)
                self:SetDragPosition(x, y, 0)
                if not Input:IsMouseDown(MOUSEBUTTON_RIGHT) then
                    self:EndDrag()
                end
            end)
            self:SetDragPosition(mousepos)
        end
    end

    function self:EndDrag()
        if self.followhandler then
            self.followhandler:Remove()
        end
        self.followhandler = nil
        self.m_startpos = nil
        self.p_startpos = nil
        local newpos = self:GetPosition()
        if dragtype then
            dragpos_btn[dragtype] = newpos
        end
        saveDragPos_btn()
    end

    -- 打开时设置坐标
    local newpos = GetBbnBtnDragPos(dragtype) or (dragdata and dragdata.pos)
    if newpos then
        self:SetPosition(newpos)
    end
end

local function AddBnnButton(self)
    self.inst:ListenForEvent("hasbbndirty", function()
        if self.owner.stella_bbn ~= nil and self.owner.stella_bbn:value() then
            if not self.bbnbutton then
                self.bbnbutton = self:AddChild(ImageButton("images/inventoryimages/stella_bbn.xml", "stella_bbn.tex"))
                local x1, y1, z1 = self.stomach:GetPosition():Get()
                self.bbnbutton:SetPosition(x1 - 200, y1, 0)
                self.bbnbutton:SetOnClick(function()
                    SendModRPCToServer(MOD_RPC["stella_theme"]["bbn"])
                end)
                -- 加入拖拽功能
                MakeDragableUI(self.bbnbutton, "bbn_btn", { drag_offset = 1 })
                local oldOnControl = self.bbnbutton.OnControl
                self.bbnbutton.OnControl = function(btnself, control, down)
                    if btnself.Passive_OnControl then
                        btnself:Passive_OnControl(control, down)
                    end
                    if oldOnControl then
                        return oldOnControl(btnself, control, down)
                    end
                end
            end
        elseif self.bbnbutton then
            self.bbnbutton:Kill()
            self.bbnbutton = nil
        end
    end, self.owner)

    local old_SetGhostMode = self.SetGhostMode
    function self:SetGhostMode(ghostmode, ...)
        old_SetGhostMode(self, ghostmode, ...)
        if self.bbnbutton then
            if ghostmode then
                self.bbnbutton:Hide()
            else
                self.bbnbutton:Show()
            end
        end
    end
end
AddClassPostConstruct("widgets/statusdisplays", AddBnnButton)

--免疫燃烧
AddComponentPostInit("health", function(self)
    local old_GetFireDamageScale = self.GetFireDamageScale
    self.GetFireDamageScale = function(self, ...)
        if self.inst and self.inst.components.inventory and self.inst.components.inventory:EquipHasTag("stella_amulet") then
            return 0
        end
        return old_GetFireDamageScale(self, ...)
    end
    local old_IsInvincible = self.IsInvincible
    self.IsInvincible = function(self, ...)
        local item = self.inst and self.inst.components.honkaibuffable and
            self.inst.components.honkaibuffable:GetBuffItem("head")
        if item and item._fx then
            return true
        end
        return old_IsInvincible(self, ...)
    end
end)

--免疫冰冻
AddComponentPostInit("freezable", function(self)
    local old_AddColdness = self.AddColdness
    function self:AddColdness(coldness, freezetime, nofreeze)
        local body = self.inst.components.inventory and self.inst.components.inventory:GetEquippedItem(EQUIPSLOTS.BODY)
        if body and body.prefab == "stella_amulet" then
            return
        end
        return old_AddColdness(self, coldness, freezetime, nofreeze)
    end
end)


--删除技能树后多余的技能点一直跳出来，这里处理一下不让一直弹出ui(啥比科雷技能点存本地)
AddPlayerPostInit(function(inst)
    if inst.prefab ~= 'stella' then
        return
    end
    inst:ListenForEvent("newskillpointupdated", function()
        inst.new_skill_available_popup = false
    end)
end)


--背负重物和装备的减速效果不会使星璃减速
local equippable = require("components/equippable")
local oldGetWalkSpeedMult = equippable.GetWalkSpeedMult
function equippable:GetWalkSpeedMult(...)
    local oldmult = oldGetWalkSpeedMult(self, ...)
    local inventoryitem = self.inst.components.inventoryitem
    local owner = inventoryitem and inventoryitem:GetGrandOwner()
    if owner and owner:HasTag("stella") and oldmult and oldmult < 1 then
        oldmult = 1
    end
    return oldmult
end

--延迟补偿的处理
local InventoryItem = require("components/inventoryitem_replica")
local oldinvGetWalkSpeedMult = InventoryItem.GetWalkSpeedMult
function InventoryItem:GetWalkSpeedMult(...)
    local oldmult = oldinvGetWalkSpeedMult(self, ...)
    local owner = self.inst and self.inst.entity:GetParent()
    if owner and owner:HasTag("stella") and oldmult and oldmult < 1 then
        oldmult = 1
    end
    return oldmult
end

local LocoMotor = require("components/locomotor")
-- local oldTempGroundSpeedMultiplier = LocoMotor.TempGroundSpeedMultiplier
-- function LocoMotor:TempGroundSpeedMultiplier()
--     local old = oldTempGroundSpeedMultiplier(self)
--     local owner = self.inst
--     if owner and owner:HasTag("stella") then
--         return 1
--     end
--     return old
-- end

local oldSetExternalSpeedMultiplier = LocoMotor.SetExternalSpeedMultiplier
function LocoMotor:SetExternalSpeedMultiplier(source, key, m)
    local owner = self.inst
    if owner and owner:HasTag("stella")
        and m and m < 1 then
        return oldSetExternalSpeedMultiplier(self, source, key, 1)
    end
    return oldSetExternalSpeedMultiplier(self, source, key, m)
end

local StormWatcher = require("components/stormwatcher")
local oldCheckStorms = StormWatcher.CheckStorms
function StormWatcher:CheckStorms(...)
    local owner = self.inst
    if owner and owner:HasTag("stella") then
        self.stormlevel = 0
        self.currentstorm = STORM_TYPES.NONE
        return
    end
    return oldCheckStorms(self, ...)
end

--免疫黑暗瘴气的负面效果。
local MiasmaWatcher = require "components/miasmawatcher"
local oldAddMiasmaSource = MiasmaWatcher.AddMiasmaSource
function MiasmaWatcher:AddMiasmaSource(src)
    if self.inst and self.inst.components.inventory
        and self.inst.components.inventory:EquipHasTag("stella_cloth") then
        return
    end
    return oldAddMiasmaSource(self, src)
end

--霸体
local controltable = {
    ["knockback"] = true,
    ["mindcontrolled"] = true,
    ["devoured"] = true,
    ["repelled"] = true,
    ["startled"] = true,
    ["snared"] = true,
    ["attacked"] = true,
    ["suspended"] = true,
    ["feetslipped"] = true,
    ["consumehealthcost"] = true,
    ["onfallinvoid"] = true,
    ["toolbroke"] = true,
    ["armorbroke"] = true,
    ["knockedout"] = true,
    yawn = true,
    pinned = true,
    freeze = true,
    wonteatfood = true,
    spooked = true,
    acting = true,
    monkeycursehit = true,
    electrocute = true,
}

local function HasStellaCloth(inst)
    return inst.components and inst.components.inventory and inst.components.inventory:EquipHasTag("stella_cloth")
end

local oldStateGraphInstancePushEvent = StateGraphInstance.PushEvent
function StateGraphInstance:PushEvent(eventname, data, ...)
    if eventname == 'equip' and data and data.item and data.item:HasTag("stella_hat") then
        return
        ---@cast data event_data_unequip
    elseif eventname == 'unequip' and data and data.item and data.item:HasTag("stella_hat") then
        return
    end
    if controltable[eventname] then
        local inst = self.inst
        if inst and HasStellaCloth(inst) then
            return
        end
    end
    return oldStateGraphInstancePushEvent(self, eventname, data, ...)
end

local oldHandleEvent = StateGraphInstance.HandleEvent
function StateGraphInstance:HandleEvent(eventname, data, ...)
    if controltable[eventname] then
        local inst = self.inst
        if inst and HasStellaCloth(inst) then
            return
        end
    end
    return oldHandleEvent(self, eventname, data, ...)
end

-- --夜视的处理
-- local vision = {
--     spring = {
--         -- day = "images/colour_cubes/spring_day_cc.tex",
--         dust = "images/colour_cubes/spring_day_cc.tex",
--         night = "images/colour_cubes/spring_day_cc.tex",
--     },
--     summer = {
--         -- day = "images/colour_cubes/summer_day_cc.tex",
--         dust = "images/colour_cubes/summer_day_cc.tex",
--         night = "images/colour_cubes/summer_day_cc.tex",
--     },
--     autumn = {
--         -- day = "images/colour_cubes/day05_cc.tex",
--         dust = "images/colour_cubes/day05_cc.tex",
--         night = "images/colour_cubes/day05_cc.tex",
--     },
--     winter = {
--         -- day = "images/colour_cubes/snow_cc.tex",
--         dust = "images/colour_cubes/snow_cc.tex",
--         night = "images/colour_cubes/snow_cc.tex",
--     },

-- }
-- local function OnForcedNightVisionDirty(inst)
--     if inst.components.playervision ~= nil then
--         if inst._enable_better_nightvision:value() then
--             inst.components.playervision:PushForcedNightVision(inst, 1, vision[TheWorld.state.season], true)
--         else
--             inst.components.playervision:PopForcedNightVision(inst)
--         end
--     end
-- end

-- local function OnPlayerDeactivated(inst)
--     inst:RemoveEventCallback("onremove", OnPlayerDeactivated)
--     if not TheNet:IsDedicated() then
--         inst:RemoveEventCallback("on_enable_better_nightvision_dirty", OnForcedNightVisionDirty)
--         inst:RemoveEventCallback("equip", OnForcedNightVisionDirty)
--         inst:RemoveEventCallback("unequip", OnForcedNightVisionDirty)
--     end
-- end

-- local function OnPlayerActivated(inst)
--     inst:ListenForEvent("onremove", OnPlayerDeactivated)
--     if not TheNet:IsDedicated() then
--         inst:ListenForEvent("stella_on_enable_better_nightvision_dirty", OnForcedNightVisionDirty)
--         inst:ListenForEvent("equip", OnForcedNightVisionDirty)
--         inst:ListenForEvent("unequip", OnForcedNightVisionDirty)
--         OnForcedNightVisionDirty(inst)
--     end
-- end
-- AddPlayerPostInit(function(inst)
--     inst._enable_better_nightvision = net_bool(inst.GUID, "_enable_better_nightvision",
--         "stella_on_enable_better_nightvision_dirty")

--     inst:ListenForEvent("playeractivated", OnPlayerActivated)
--     inst:ListenForEvent("playerdeactivated", OnPlayerDeactivated)
-- end)


-- --去除鼹鼠帽滤镜
AddGamePostInit(function()
    local PostProcessor = GLOBAL.PostProcessor
    local mt = GLOBAL.getmetatable(PostProcessor)
    if mt and mt.__index then
        local NullFunction = function() end
        -- mt.__index.SetDistortionFactor = NullFunction
        -- mt.__index.SetDistortionRadii = NullFunction
        -- mt.__index.SetColourModifier = NullFunction
        -- mt.__index.SetColourCubeLerp = NullFunction
        mt.__index.SetColourCubeData = NullFunction
        -- mt.__index.SetEffectTime = NullFunction
    end
end)

-- 皮肤界面 runar的更优解
AddClassPostConstruct("components/container_replica", function(self)
    local Old_GetWidget = self.GetWidget
    function self:GetWidget(...)
        local widget = Old_GetWidget(self, ...)
        local skinname = self.inst and self.inst.replica.stella_container_skin and
            self.inst.replica.stella_container_skin:GetSkinName() or nil
        if skinname and skinname ~= 'normal' then
            return self[skinname]
        end
        return widget
    end
end)

--免疫采集常规植物带来的伤害
local thorny_plant =
{
    ["cactus"] = true,
    ["oasis_cactus"] = true,
    ["flower_rose"] = true,
    ["marsh_bush"] = true,
    ["flower"] = true,
}

AddPrefabPostInit("stella", function(inst)
    if not TheWorld.ismastersim then
        return
    end
    --同样要包 GetAttacked_Internal(新版引擎的普攻/范围/反伤/重定向都走这里);
    -- 旧版没有 Internal 时回退包 GetAttacked。
    local combat = inst.components.combat
    local oldattack = combat.GetAttacked_Internal
    local wrap_internal = oldattack ~= nil
    if not wrap_internal then
        oldattack = combat.GetAttacked
    end

    local function OnGetAttacked(self, attacker, damage, weapon, stimuli, spdamage, from_doattack, ...)
        --如果在给定的植物列表中，则免疫伤害，免疫采集带来的伤害
        if attacker and (thorny_plant[attacker.prefab] or attacker.components.pickable) then
            if damage >= 0 then
                damage = 0
            end
            if spdamage ~= nil then
                spdamage = nil
            end
        end
        if oldattack then
            oldattack(self, attacker, damage, weapon, stimuli, spdamage, from_doattack, ...)
        end
    end

    if wrap_internal then
        combat.GetAttacked_Internal = OnGetAttacked
    else
        combat.GetAttacked = function(self, attacker, damage, weapon, stimuli, spdamage, ...)
            return OnGetAttacked(self, attacker, damage, weapon, stimuli, spdamage, nil, ...)
        end
    end
end)

--星之岛恒温
-- AddComponentPostInit("areaaware", function(self)
--     local old_UpdatePosition = self.UpdatePosition
--     function self:UpdatePosition(x, y, z)
--         if self.inst and self.inst.components.temperature then
--             local area = self:GetCurrentArea()
--             if area and area.id and string.find(area.id, "stella_land") then
--                 self.inst.components.temperature:SetTemp(30)
--             else
--                 if self.inst and self.inst.components.inventory and (not self.inst.components.inventory:EquipHasTag('stella_hat2')) then
--                     self.inst.components.temperature:SetTemp(nil)
--                 end
--             end
--         end
--         return old_UpdatePosition(self, x, y, z)
--     end
-- end)

-- --星之岛上不会有鼠潮
-- AddComponentPostInit("ratcheck", function(self)
--     --不生成鼠潮
--     local old_IsEligible = self.IsEligible
--     self.IsEligible = function(doer)
--         local area = doer and doer.components and doer.components.areaaware
--         local current_area = area and area:GetCurrentArea()
--         local area_id = current_area and current_area.id or ""
--         if string.find(area_id, "stella task") then
--             return false
--         end
--         return old_IsEligible(doer)
--     end

--     --不生成鼠洞
--     local old_MakeRatBurrow = self.MakeRatBurrow
--     self.MakeRatBurrow = function(inst)
--         local area = inst and inst.components and inst.components.areaaware
--         local current_area = area and area:GetCurrentArea()
--         local area_id = current_area and current_area.id or ""
--         if string.find(area_id, "stella task") then
--             return
--         end
--         return old_MakeRatBurrow(inst)
--     end

--     --不生成老鼠
--     local old_SpawnRaid = self.SpawnRaid
--     self.SpawnRaid = function(inst)
--         local area = inst and inst.components and inst.components.areaaware
--         local current_area = area and area:GetCurrentArea()
--         local area_id = current_area and current_area.id or ""
--         if string.find(area_id, "stella task") then
--             return
--         end
--         return old_SpawnRaid(inst)
--     end
-- end)




--咕咕嘎嘎
AddPlayerPostInit(function(inst)
    inst:AddComponent("stella_magictool")
end)

--奔雷冲刺无前摇
AddStategraphPostInit("wilson", function(sg)
    sg.states["combat_lunge_start"].onenter = function(inst)
        inst.AnimState:PlayAnimation("lunge_lag")
        inst:PerformBufferedAction()
    end
    sg.events['combat_lunge_start'] = EventHandler("animover", function(inst)
    end)
end)

-- --咕咕嘎嘎
-- AddPlayerPostInit(function(inst)
--     local Old_SaveFn = inst.OnSave
--     local Old_LoadFn = inst.OnLoad

--     inst.OnSave = function(inst, data)
--         if inst.mod_data and next(inst.mod_data) then
--             data.mod_data = inst.mod_data
--         end
--         if Old_SaveFn then
--             Old_SaveFn(inst, data)
--         end
--     end

--     inst.OnLoad = function(inst, data)
--         if data.mod_data and next(data.mod_data) then
--             inst.mod_data = data.mod_data
--         end
--         if Old_LoadFn then
--             Old_LoadFn(inst, data)
--         end
--     end
--     -- 换人时保存数据表
--     local Old_SaveForReroll = inst.SaveForReroll
--     inst.SaveForReroll = function(inst)
--         local data = Old_SaveForReroll(inst)
--         if data then
--             data.mod_data = inst.mod_data
--         end
--         return data
--     end
--     local Old_LoadForReroll = inst.LoadForReroll
--     inst.LoadForReroll = function(inst, data)
--         if data.mod_data then
--             inst.mod_data = data.mod_data
--         end
--         if Old_LoadForReroll then
--             Old_LoadForReroll(inst, data)
--         end
--     end
-- end)

-- AddStategraphPostInit("wilson", function(sg)
--     local old_sitting_onenter = sg.states["sitting"].onenter
--     sg.states["sitting"].onenter = function(inst, data)
--         if old_sitting_onenter then
--             old_sitting_onenter(inst, data)
--         end
--         local chair = nil
--         if EntityScript.is_instance(data) then
--             chair = data
--         elseif data ~= nil then
--             chair = data.chair
--         end
--         if chair and chair.sit_offset then
--             local x, y, z = chair.Transform:GetWorldPosition()
--             x = x + (chair.sit_offset.x or 0)
--             z = z + (chair.sit_offset.z or 0)
--             y = y + (chair.sit_offset.y or 0)
--             inst.Physics:Teleport(x, y, z)
--         end
--     end
-- end)
