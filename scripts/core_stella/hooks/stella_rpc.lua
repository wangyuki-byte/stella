-- 检查并消耗一次耐久度（上限100）
local function CheckAndConsumeBookDurability(inst)
    if not (inst and inst.components.finiteuses) then
        return false
    end
    if inst.components.finiteuses:GetUses() <= 0 then
        return false
    end
    inst.components.finiteuses:Use(1)
    return true
end

-- 花田魔法
local function FlowerFieldSpellFn(doer, inst)
    if not CheckAndConsumeBookDurability(inst) then
        return nil
    end
    local x, y, z = doer.Transform:GetWorldPosition()
    local radius = 15
    local flower_count = 100
    local butterfly_count = 15
    local flower_list = {}
    for i = 1, flower_count do
        local angle = math.random() * 2 * math.pi
        local dist = math.random() * radius
        local fx = x + math.cos(angle) * dist
        local fz = z + math.sin(angle) * dist
        table.insert(flower_list, { fx, fz })
    end
    local idx = 1
    local function spawn_next_flower()
        if idx <= #flower_list then
            local fx, fz = flower_list[idx][1], flower_list[idx][2]
            if TheWorld.Map:IsPassableAtPoint(fx, 0, fz) then
                local flower = SpawnPrefab("flower")
                if flower then
                    flower.Transform:SetPosition(fx, 0, fz)
                end
            end
            idx = idx + 1
            doer:DoTaskInTime(0.01, spawn_next_flower)
        else
            local butterfly_list = {}
            for i = 1, butterfly_count do
                local angle = math.random() * 2 * math.pi
                local dist = math.random() * radius
                local bx = x + math.cos(angle) * dist
                local bz = z + math.sin(angle) * dist
                table.insert(butterfly_list, { bx, bz })
            end
            local bidx = 1
            local function spawn_next_butterfly()
                if bidx <= #butterfly_list then
                    local bx, bz = butterfly_list[bidx][1], butterfly_list[bidx][2]
                    if TheWorld.Map:IsPassableAtPoint(bx, 0, bz) then
                        local butterfly = SpawnPrefab("butterfly")
                        if butterfly then
                            butterfly.Transform:SetPosition(bx, 0, bz)
                        end
                    end
                    bidx = bidx + 1
                    doer:DoTaskInTime(0.01, spawn_next_butterfly)
                end
            end
            spawn_next_butterfly()
        end
    end
    spawn_next_flower()
    return true
end

-- 范围收获
local exclude_tags = { 'INLIMBO', 'firefly', 'wateringcan', 'backpack' }
local exclude_prefabs = {
    powcake = true,
    plantregistryhat = true,
    amulet = true,
    reviver = true,
    nutrientsgoggleshat = true,
}
local function AreaPickSpellFn(doer, inst)
    if not CheckAndConsumeBookDurability(inst) then
        return nil
    end
    local x, y, z = doer.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 30, nil, exclude_tags)
    for _, v in ipairs(ents) do
        if v.components.pickable and v:HasTag('pickable') then
            v.components.pickable:Pick(doer)
        elseif v.components.harvestable and v:HasTag('harvestable') then
            v.components.harvestable:Harvest(doer)
        elseif v.components.inventoryitem and v.components.inventoryitem.owner == nil and v.prefab and exclude_prefabs[v.prefab] ~= true then
            if TUNING.MOD_STELLA.book then
                doer.components.inventory:GiveItem(v)
            end
        end
    end
    return true
end

-- 超级净化术
local function ClearBadEgg(smlval, tval, nz)
    if smlval == nil or smlval._modifiers == nil then return end
    if nz then
        for source, src_params in pairs(smlval._modifiers) do
            for k, v in pairs(src_params.modifiers) do
                if v > tval then
                    src_params.modifiers[k] = tval
                end
            end
        end
    else
        for source, src_params in pairs(smlval._modifiers) do
            for k, v in pairs(src_params.modifiers) do
                if v < tval then
                    src_params.modifiers[k] = tval
                end
            end
        end
    end
end

local function ClearDB(inst)
    KillThreadsWithID(inst.GUID)
    if inst.components.freezable ~= nil and inst.components.freezable:IsFrozen() then
        inst.components.freezable:Unfreeze()
    end
    if inst.components.pinnable ~= nil and inst.components.pinnable:IsStuck() then
        inst.components.pinnable:Unstick()
    end
    if inst.components.burnable ~= nil then
        inst.components.burnable:Extinguish()
    end

    local inkable = inst.components.inkable
    if inkable ~= nil and inkable.inktime > 0 then
        inkable.inktime = 0
        inkable.inked = nil
    end

    if inst.components.combat ~= nil then
        ClearBadEgg(inst.components.combat.externaldamagemultipliers, 1)
        ClearBadEgg(inst.components.combat.externaldamagetakenmultipliers, 1, true)
    end

    if inst.components.inventory and not inst:HasTag("wereplayer") then
        inst.components.inventory:Open()
        inst.components.inventory:Show()
        inst:ShowActions(true)
    end
    if inst.components.playercontroller ~= nil then
        inst.components.playercontroller:EnableMapControls(true)
        inst.components.playercontroller:Enable(true)
    end

    local locomotor = inst.components.locomotor
    if locomotor ~= nil then
        for source, t in pairs(locomotor._externalspeedmultipliers) do
            for key, m in pairs(t.multipliers) do
                if m < 1 then
                    locomotor:RemoveExternalSpeedMultiplier(source, key)
                end
            end
        end
    end

    local health = inst.components.health
    if health ~= nil then
        if health:IsDead() then
            return
        end
        if health.regen ~= nil and health.regen.amount and health.regen.amount < 0 then
            health:StopRegen()
        end
        if health.regensources ~= nil then
            local keytable = {}
            for source, rdata in pairs(health.regensources) do
                for key, v in pairs(rdata.tasks) do
                    if v.amount and v.amount < 0 then
                        table.insert(keytable, source)
                        break
                    end
                end
            end
            if #keytable > 0 then
                for k, v in pairs(keytable) do
                    health:RemoveRegenSource(v)
                end
            end
            keytable = nil
        end
        if health.absorb < 0 then
            health.absorb = 0
        end
        ClearBadEgg(health.externalabsorbmodifiers, 0)
        ClearBadEgg(health.externalfiredamagemultipliers, 1, true)
    end

    if inst.sg and inst.sg:HasState("idle") and (inst.sg:HasStateTag("busy") or inst.sg:HasStateTag("sleeping")) then
        inst.sg:GoToState("idle")
    end
end

local function TeamClearSpellFn(doer, inst)
    if not CheckAndConsumeBookDurability(inst) then
        return nil
    end
    local x, y, z = doer.Transform:GetWorldPosition()
    local radius = 25
    local ents = TheSim:FindEntities(x, y, z, radius, { "player" }, { "playerghost", "INLIMBO" })
    for _, ent in ipairs(ents) do
        ClearDB(ent)
    end
    return true
end

-- 催眠魔法
local SLEEPTARGETS_CANT_TAGS = { "playerghost", "FX", "DECOR", "INLIMBO" }
local SLEEPTARGETS_ONEOF_TAGS = { "sleeper", "player" }

local function doareasleep(inst, range, time)
    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, range, nil, SLEEPTARGETS_CANT_TAGS, SLEEPTARGETS_ONEOF_TAGS)
    for i, v in ipairs(ents) do
        -- 跳过玩家
        if not v:HasTag("player") then
            if not (v.components.freezable and v.components.freezable:IsFrozen())
                and not (v.components.pinnable and v.components.pinnable:IsStuck())
                and not (v.components.fossilizable and v.components.fossilizable:IsFossilized()) then
                local mount = v.components.rider and v.components.rider:GetMount() or nil
                if mount then
                    mount:PushEvent("ridersleep", { sleepiness = 7, sleeptime = time + math.random() })
                end
                if v.components.sleeper then
                    v.components.sleeper:AddSleepiness(100, time + math.random())
                elseif v.components.grogginess then
                    v.components.grogginess:AddGrogginess(4, time + math.random())
                else
                    v:PushEvent("knockedout")
                end
            end
        end
    end
end

local function AreaSleepSpellFn(doer, inst)
    if not CheckAndConsumeBookDurability(inst) then
        return nil
    end
    doareasleep(doer, 25, 15)
    return true
end

AddModRPCHandler("stella", "stella_cast_flowerfield", FlowerFieldSpellFn)
AddModRPCHandler("stella", "stella_cast_areapick", AreaPickSpellFn)
AddModRPCHandler("stella", "stella_cast_teamclear", TeamClearSpellFn)
AddModRPCHandler("stella", "stella_cast_areasleep", AreaSleepSpellFn)


AddModRPCHandler("STELLATravel", "stellaTravel", function(player, inst, index)
    local stella_travelable = inst.components.stella_travelable
    if stella_travelable ~= nil then stella_travelable:SkinTravel(player, index) end
end)


--===================================================================================================================
-- [[ 容器整理 ]] 来自 为爽而虐
--===================================================================================================================
-- 自定义排序
-- No.1 实体名称 prefab nameoverride 名称优先级
-- No.2 实体组件 组件优先级
-- No.3 实体标签 标签优先级
-- No.4 实体分组 分组优先级
-- No.5 特定属性
-- 仅物品栏内道具
-- 装备，堆叠，新鲜度，食物，燃料，耐久，护甲，角色配方，材料配方，治疗配方，
-- 单容器排序算法,下面代码来自[码到成功]
local ac_fns = {
    cmp = function(p1, p2)
        if not (p1 and p2) then return end
        return tostring(p1.prefab) < tostring(p2.prefab) and true or false
    end,
    isInventory = function(inst)
        return inst.components.inventoryitem and inst.components.inventoryitem
            .canonlygoinpocket
    end,
    isEquippable = function(inst) return inst.components.equippable end,
    isStackable = function(inst) return inst.components.stackable end,
    isPerishable = function(inst) return inst.components.perishable end,
    isEdible = function(inst) return inst.components.edible end,
    hasPercent = function(inst)
        if inst.components.fueled or inst.components.finiteuses or inst.components.armor then return true end
        return false
    end,
    isCHARACTER = function(inst)
        local recipes = CRAFTING_FILTERS.CHARACTER.recipes
        if recipes and type(recipes) == "table" then for _, v in ipairs(recipes) do if inst.prefab == v then return true end end end
        return false
    end,
    isREFINE = function(inst)
        if inst.prefab == "bearger_fur" then return false end
        local recipes = CRAFTING_FILTERS.REFINE.recipes
        if recipes and type(recipes) == "table" then for _, v in ipairs(recipes) do if inst.prefab == v then return true end end end
        return false
    end,
    isRESTORATION = function(inst)
        -- 遍历治疗制作栏
        local recipes = CRAFTING_FILTERS.RESTORATION.recipes
        if recipes and type(recipes) == "table" then for _, v in ipairs(recipes) do if inst.prefab == v then return true end end end
        if inst.prefab == "jellybean" then return true end
        return false
    end,
    isSilkFabric = function(inst)
        if inst:HasTag("cattoy") or inst.prefab == "silk" or inst.prefab == "bearger_fur" or inst.prefab == "furtuft" or inst.prefab == "shroom_skin" or
            inst.prefab == "dragon_scales" then
            return true
        end
        return false
    end,
    isRocks = function(inst)
        if inst:HasTag("molebait") or inst.prefab == "townportaltalisman" or inst.prefab == "moonrocknugget" then return true end
        return false
    end,
    genericResult = function(...)
        local args = { ... }
        local result = {}
        if #args > 0 then for _, tab in ipairs(args) do for _, v in ipairs(tab) do table.insert(result, v) end end end
        return result
    end
}
--[[
    优化后的容器整理算法
    作者: Gemini & 码到成功
    日期: 2025-07-28
    描述:
    通过为每个物品计算一个“分数”来简化原有的复杂分类逻辑。
    分数决定了物品在排序中的主要类别，分数越低，物品越靠前。
    如果分数相同，则按物品的 prefab 名称字母顺序排序。
    这种方法取代了原来创建和合并大量表格的复杂过程，提高了代码的可读性和可维护性。
]]
-- 为物品计算排序分数
local function getItemScore(item)
    -- 分数越低，优先级越高 (越靠前)
    -- 规则基于原版代码的最终排序结果
    -- 1xx: 仅限物品栏的物品 (如各种法杖)
    if ac_fns.isInventory(item) then return 100 end
    -- 2xx: 可装备 (非易腐)
    if ac_fns.isEquippable(item) and not ac_fns.isPerishable(item) then
        local equipslot = item.components.equippable.equipslot
        if equipslot == EQUIPSLOTS.HEAD then return 210 end
        if equipslot == EQUIPSLOTS.BODY then return 220 end
        if equipslot == EQUIPSLOTS.HANDS then return 230 end
        if not ac_fns.hasPercent(item) or item:HasTag("hide_percentage") then return 260 end
        return 250 -- 其他装备
    end

    -- 3xx: 不可堆叠 (非易腐)
    if not ac_fns.isStackable(item) and not ac_fns.isPerishable(item) then
        if ac_fns.hasPercent(item) then return 310 end
        return 320
    end

    -- 4xx: 可堆叠 (非易腐)
    if ac_fns.isStackable(item) and not ac_fns.isPerishable(item) then
        if ac_fns.isCHARACTER(item) then return 410 end
        if ac_fns.isRESTORATION(item) then return 420 end
        if ac_fns.isEdible(item) then return 430 end
        if item:HasTag("gem") then return 440 end
        if ac_fns.isRocks(item) then return 450 end
        if ac_fns.isSilkFabric(item) then return 460 end
        if ac_fns.isREFINE(item) then return 470 end
        if item:HasTag("fertilizerresearchable") then return 490 end
        return 480 -- 其他可堆叠
    end
    -- 8xx: 易腐 - 装备/不可堆叠
    if ac_fns.isEquippable(item) and ac_fns.isPerishable(item) then return 810 end
    if not ac_fns.isStackable(item) and ac_fns.isPerishable(item) then return 820 end

    -- 9xx: 易腐 - 可堆叠
    if ac_fns.isStackable(item) and ac_fns.isPerishable(item) then
        if item:HasTag("deployedfarmplant") then return 910 end
        if item:HasTag("preparedfood") then
            if ac_fns.isEdible(item) then
                if item.components.edible.foodtype == FOODTYPE.VEGGIE then return 960 end
                if item.components.edible.foodtype == FOODTYPE.MEAT then return 970 end
            end
            return 980 -- 其他料理
        end
        if ac_fns.isEdible(item) then
            if item.components.edible.foodtype == FOODTYPE.VEGGIE then return 920 end
            if item.components.edible.foodtype == FOODTYPE.MEAT then return 930 end
        end
        return 940 -- 其他易腐品
    end

    return 1000 -- 未分类的物品，放在最后
end

-- 新的精确分类函数
local function preciseClassification(slots)
    if slots == nil or #slots == 0 then
        return {}
    end
    -- 使用评分系统进行排序
    table.sort(slots, function(a, b)
        -- 确保物品有效，防止游戏崩溃
        if a == nil or not a:IsValid() then return false end
        if b == nil or not b:IsValid() then return true end

        local score_a = getItemScore(a)
        local score_b = getItemScore(b)

        if score_a ~= score_b then
            return score_a < score_b
        else
            -- 分数相同时，按字母顺序排序
            return tostring(a.prefab) < tostring(b.prefab)
        end
    end)

    return slots
end
-- 上面代码来自[码到成功]
-- 容器整理
local function dosort(inst)
    if not (inst.components.container and inst.components.container.acceptsstacks and not inst.components.container.usespecificslotsforitems or
            inst.components.inventory) then
        return
    end
    local container = inst.components.inventory or inst.components.container
    container.ignoresound = true
    container.ignoreoverstacked = true
    local totalslots = {}
    for k, v in pairs(container.itemslots or container.slots) do
        if v then
            local item = container:RemoveItemBySlot(k)
            if item ~= nil and item:IsValid() then
                item.prevslot = nil
                table.insert(totalslots, item)
            end
        end
    end
    totalslots = preciseClassification(totalslots)
    for i, item in ipairs(totalslots) do container:GiveItem(item) end
    container.ignoresound = false
    container.ignoreoverstacked = false
end
local function sortfn(inst)
    if inst.components.container and not inst.components.container.usespecificslotsforitems and
        inst.components.container.acceptsstacks then
        dosort(inst)
    end
end
--===================================================================================================================
-- [[ 容器整理 END ]]
--===================================================================================================================

AddModRPCHandler("stella_chester", "put_items", function(player, container_inst)
    if not (player and container_inst and container_inst.components.container) then
        return
    end
    -- if container_inst.prefab ~= 'stella_backpack' then
    --     local container = container_inst.components.container
    --     local items = {}
    --     container:ForEachItem(function(ent) items[ent.prefab] = true end)
    --     for _, v in ipairs(player.components.inventory:ReferenceAllItems()) do
    --         if items[v.prefab]
    --             and (not v.components.equippable or not v.components.equippable:IsEquipped())
    --             and container:CanAcceptCount(v) > 0
    --         then
    --             player.components.inventory:RemoveItem(v, true)
    --             container:GiveItem(v)
    --         end
    --     end
    -- end
    sortfn(container_inst)
end)


AddModRPCHandler("stella_trash_can", "destroy_items", function(player, container_inst)
    if not (container_inst and container_inst.components.container) then
        return
    end
    local container = container_inst.components.container
    for k, v in pairs(container.slots) do
        if v and v:IsValid() then
            v:Remove()
        end
    end
end)


local stella_followimage = require('widget/stella_followimage')
local modid = "stella"
-- 服务端：收到客户端请求，广播给其他玩家
AddModRPCHandler(modid, "show_stamp", function(player, xml, tex, time)
    for i, v in ipairs(AllPlayers) do
        if v ~= player then
            SendModRPCToClient(GetClientModRPC(modid, "show_stamp"), v.userid, player, xml, tex, time)
        end
    end
end)

-- 客户端：收到服务器广播，显示表情
AddClientModRPCHandler(modid, "show_stamp", function(target, xml, tex, time)
    if target and target.HUD then
        target.HUD:AddChild(stella_followimage(
            target,
            xml,
            tex,
            nil,
            Vector3(0, 150, 0),
            1,
            time or 3,
            nil
        ))
    end
end)

-- 客户端：触发表情（本地显示+RPC同步）
local function Stella_TriggerStamp(xml, tex, time)
    -- 先关闭上一个
    if ThePlayer.stella_stamp_ui ~= nil and ThePlayer.stella_stamp_ui.Kill then
        ThePlayer.stella_stamp_ui:Kill()
        ThePlayer.stella_stamp_ui = nil
    end
    -- 本地显示
    local ui = ThePlayer.HUD:AddChild(stella_followimage(
        ThePlayer,
        xml,
        tex,
        nil,
        Vector3(0, 150, 0), -- 偏移量
        1,                  -- 缩放
        time or 2,          -- 持续时间
        nil
    ))
    ThePlayer.stella_stamp_ui = ui
    -- 通知服务器同步给其他玩家
    SendModRPCToServer(GetModRPC(modid, "show_stamp"), xml, tex, time or 2)
end

--发表情
function Stella_Stamp_Send(num)
    local tex = num .. '.tex'
    local xml = 'images/stamps/stella_stamps.xml'
    Stella_TriggerStamp(xml, tex, 2)
end

AddModRPCHandler("stella", "stella_feijian", function(player)
    if player and player.components.stella_wheel then
        if player.components.stella_wheel.magic_1 then
            player.components.stella_wheel:RemoveMagic_1()
        else
            player.components.stella_wheel:StartMagic_1()
        end
    end
end)

AddModRPCHandler("stella", "stella_fly", function(player)
    if player and player.components.stella_wheel then
        if player.components.stella_wheel.magic_2 then
            player.components.stella_wheel:RemoveMagic_2()
        else
            player.components.stella_wheel:StartMagic_2()
        end
    end
end)

AddModRPCHandler("stella", "stella_tigershark", function(player)
    if player and player.components.stella_wheel then
        if player.components.stella_wheel.magic_3 then
            player.components.stella_wheel:RemoveMagic_3(player)
        else
            player.components.stella_wheel:StartMagic_3(player)
        end
    end
end)

-- AddModRPCHandler("stella", "stella_moon_falme", function(player)
--     if player and player.components.channelcaster and not player.components.channelcaster:IsChanneling() then
--         local fx = SpawnPrefab("stella_flamethrower_fx")
--         fx.entity:SetParent(player.entity)
--         fx:SetFlamethrowerAttacker(player)
--         local time = 5
--         local endtask = fx:DoTaskInTime(time, function()
--             if player.components.channelcaster then
--                 player.components.channelcaster:StopChanneling()
--             end
--         end)

--         fx:ListenForEvent("stopchannelcast", function()
--             if fx then
--                 endtask:Cancel()
--                 fx:KillFX()
--             end
--         end, player)

--         player.components.channelcaster:StartChanneling()
--     end
-- end)


-- AddModRPCHandler("stella", "stella_fly", function(player)
--     if player and player.components.stella_wheel then
--         if player.components.stella_wheel.magic_1 then
--             player.components.stella_wheel.magic_1 = false
--         else
--             player.components.stella_wheel.magic_1 = true
--         end
--     end
-- end)
