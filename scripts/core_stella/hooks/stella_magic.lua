local AutoCook = require("core_stella/autocook")

-- 延迟0秒收集所有食材
AddSimPostInit(function()
    TheWorld:DoTaskInTime(0, function()
        local cooking = require("cooking")
        local ingredients = cooking.ingredients
        TUNING.MOD_STELLA.AUTOCOOK_INGREDIENTS = {}
        for name, data in pairs(ingredients) do
            -- 跳过树枝
            if name ~= "twigs" then
                -- 跳过有怪物度的食材
                local tags = data.tags or {}
                if not tags.monster or tags.monster <= 0 then
                    table.insert(TUNING.MOD_STELLA.AUTOCOOK_INGREDIENTS, name)
                end
            end
        end
    end)
end)

-- 随机获取四个食材
local function get_random_ingredients()
    local pool = TUNING.MOD_STELLA.AUTOCOOK_INGREDIENTS or {}
    local result = {}
    for i = 1, 4 do
        if #pool > 0 then
            table.insert(result, pool[math.random(#pool)])
        else
            table.insert(result, "carrot")
        end
    end
    return result
end


AddPrefabPostInit("cookpot", function(inst)
    if not TheWorld.ismastersim then return end

    local function StartAutoCook(pot)
        if pot.stella_autocook_task then
            pot.stella_autocook_task:Cancel()
        end
        pot.stella_autocook_task = pot:DoPeriodicTask(300, function()
            if pot.components.stewer and not pot.components.stewer:IsDone() and not pot.components.stewer:IsCooking() then
                local recipe = get_random_ingredients()
                for j = 1, 4 do
                    if not pot.components.container:IsFull() then
                        pot.components.container:GiveItem(SpawnPrefab(recipe[j]))
                    end
                end
                AutoCook.Start(pot)
            end
        end)
    end

    -- 保存/恢复stella_buildmagic字段
    local _OnSave = inst.OnSave
    inst.OnSave = function(inst2, data)
        if inst2.stella_buildmagic then
            data.stella_buildmagic = true
        end
        if _OnSave then
            return _OnSave(inst2, data)
        end
    end

    local _OnLoad = inst.OnLoad
    inst.OnLoad = function(inst2, data)
        if data and data.stella_buildmagic then
            inst2.stella_buildmagic = true
        end
        if _OnLoad then
            return _OnLoad(inst2, data)
        end
    end
    if TUNING.MOD_STELLA.autocook then
        AutoCook.Attach(inst)
        -- 始终监听onload事件
        inst:ListenForEvent("onload", function(inst2)
            if inst2.stella_buildmagic then
                StartAutoCook(inst2)
            end
        end)

        -- 生成时也要判断
        inst:DoTaskInTime(0, function()
            if inst.stella_buildmagic then
                StartAutoCook(inst)
            end
        end)

        inst:ListenForEvent("onremove", function(inst2)
            if inst2.stella_autocook_task then
                inst2.stella_autocook_task:Cancel()
                inst2.stella_autocook_task = nil
            end
        end)
    end
end)

-- 物品转换链
local magic_convert_map = {
    ice = "charcoal",
    charcoal = "ice",
    -- 岩石->燧石->硝石
    rocks = "flint",
    flint = "nitre",
    nitre = "rocks",
    -- 宝石
    redgem = "bluegem",
    bluegem = "redgem",
    orangegem = "yellowgem",
    yellowgem = "orangegem",
    purplegem = "greengem",
    greengem = "purplegem",
    -- 金子->元宝
    goldnugget = "lucky_goldnugget",
    lucky_goldnugget = "goldnugget",
    -- 蘑菇系列
    -- 孢子
    spore_small = "spore_medium",
    spore_medium = "spore_tall",
    spore_tall = "spore_small",
    -- 蘑菇
    red_mushroom = "green_mushroom",
    green_mushroom = "blue_mushroom",
    blue_mushroom = "red_mushroom",
    -- 蘑菇树
    mushtree_small = "mushtree_medium",
    mushtree_medium = "mushtree_tall",
    mushtree_tall = "mushtree_small",
    mushtree_small_stump = "mushtree_medium_stump",
    mushtree_medium_stump = "mushtree_tall_stump",
    mushtree_tall_stump = "mushtree_small_stump",
    -- 采下的蘑菇
    red_cap = "green_cap",
    green_cap = "blue_cap",
    blue_cap = "moon_cap",
    moon_cap = "red_cap",
    -- 烤蘑菇
    red_cap_cooked = "green_cap_cooked",
    green_cap_cooked = "blue_cap_cooked",
    blue_cap_cooked = "red_cap_cooked",
    -- 荧光花
    flower_cave = "flower_cave_double",
    flower_cave_double = "flower_cave_triple",
    flower_cave_triple = "flower_cave",

    -- 花
    flower = "flower_evil",
    flower_evil = "flower",
    petals = "petals_evil",
    petals_evil = "petals",
    -- 浆果丛
    -- berrybush="berrybush2",
    -- berrybush2="berrybush_juicy",
    -- berrybush_juicy="berrybush",
    -- 树苗 月树苗
    dug_sapling = "dug_sapling_moon",
    dug_sapling_moon = "dug_sapling",
    dug_berrybush = "dug_berrybush2",
    dug_berrybush2 = "dug_berrybush_juicy",
    dug_berrybush_juicy = "dug_berrybush",
    -- 浆果
    berries = "berries_juicy",
    berries_juicy = "berries",
    berries_cooked = "berries_juicy_cooked",
    berries_juicy_cooked = "berries_cooked",
    -- 蛙腿鸡腿
    froglegs = "drumstick",
    drumstick = "froglegs",
    -- 牛角电羊角海象牙
    horn = "walrus_tusk",
    walrus_tusk = "lightninggoathorn",
    lightninggoathorn = "horn",
    -- 羽毛
    feather_crow = "feather_robin",
    feather_robin = "feather_robin_winter",
    feather_robin_winter = "feather_crow",
    -- 蜂刺狗牙
    stinger = "houndstooth",
    houndstooth = "stinger",
    -- 牛毛蜘蛛丝
    silk = "beefalowool",
    beefalowool = "beardhair",
    beardhair = "silk",
    -- 蜘蛛腺 蚊子血囊
    spidergland = "mosquitosack",
    mosquitosack = "spidergland",
    -- 猪皮兔毛触手皮
    tentaclespots = "manrabbit_tail",
    manrabbit_tail = "pigskin",
    pigskin = "tentaclespots",
    -- 冰狗火狗
    firehound = "icehound",
    icehound = "firehound",
    -- 龙鳞魔蛤皮
    shroom_skin = "dragon_scales",
    dragon_scales = "shroom_skin",
    -- 粪便-鸟粪
    poop = "guano",
    guano = "poop",
    -- 骨片-化石碎片
    boneshard = "fossil_piece",
    fossil_piece = "boneshard",
    -- 玻璃 月亮石
    moonglass = "moonrocknugget",
    moonrocknugget = "moonglass",
    -- 蝴蝶-月娥
    butterfly = "moonbutterfly",
    moonbutterfly = "butterfly",
    -- 翅膀-黄油
    butterflywings = "butter",
    moonbutterflywings = "butter",

    -- 蒜粉 辣椒 糖

    spice_chili = "spice_garlic",

    spice_garlic = "spice_chili",
    spice_sugar = "spice_salt",
    spice_salt = "spice_sugar",
    -- 大蒜->洋葱->辣椒
    garlic = "onion",
    onion = "pepper",
    pepper = "garlic",

    evergreen = "evergreen_sparse_tall",
    evergreen_sparse = "rock_petrified_tree_tall",
    rock_petrified_tree = "evergreen_tall",

    -- 大理石--玄武岩
    marbleshrub = "marbletree",
    marbletree = "basalt",
    basalt = "basalt_pillar",
    basalt_pillar = "marblepillar",
    marblepillar = "statueharp",
    statueharp = "statue_marble",
    statue_marble_pawn = "statue_marble",
    statue_marble = "statuemaxwell",
    statuemaxwell = "marbleshrub",

    moonbase = "moondial",
    moondial = "moonbase",
    -- 胡萝卜-胡萝卜鼠-曼德拉草
    carrot_planted = "carrat_planted",
    carrat_planted = "mandrake_planted",
    carrat = "mandrake_planted",
    mandrake_planted = "carrot_planted",
    -- 地毯-贝壳
    turf_carpetfloor = "turf_shellbeach",
    turf_shellbeach = "turf_carpetfloor",
    -- 邪天翁羽毛-鹅毛
    malbatross_feather = "goose_feather",
    goose_feather = "malbatross_feather",
    -- 蜂巢 杀人蜂巢
    wasphive = "beehive",
    beehive = "wasphive",
    -- 壳碎片 饼干切割机壳
    slurtle_shellpieces = "cookiecuttershell",
    cookiecuttershell = "slurtle_shellpieces",
    -- 棋盘-卵石路
    turf_road = "turf_checkerfloor",
    turf_checkerfloor = "turf_road",
    dug_rosebush = "dug_orchidbush",
    dug_orchidbush = "dug_lilybush",
    dug_lilybush = "dug_rosebush",
    cutted_rosebush = "dug_orchidbush",
    cutted_orchidbush = "dug_lilybush",
    cutted_lilybush = "dug_rosebush",
    monkeytail = "reeds",
    reeds = "monkeytail",
    ccs_sakura1 = "ccs_sakura2",
    ccs_sakura2 = "ccs_sakura3",
    ccs_sakura3 = "ccs_sakura1",
    --纯粹辉煌 纯粹恐惧
    horrorfuel = 'purebrilliance',
    purebrilliance = 'horrorfuel'
}



local function DoMagicConvertNearby(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 25, nil, { "INLIMBO", "player", "FX" })
    for _, ent in ipairs(ents) do
        if ent and ent:IsValid() and magic_convert_map[ent.prefab] then
            -- 添加特效
            local ex, ey, ez = ent.Transform:GetWorldPosition()
            local fx = SpawnPrefab("monkey_morphin_power_players_fx")
            if fx then
                fx.Transform:SetPosition(ex, ey, ez)
            end
            -- 物品转换
            local new_prefab = magic_convert_map[ent.prefab]
            local stacksize = ent.components.stackable and ent.components.stackable:StackSize() or 1
            ent:Remove()
            for i = 1, stacksize do
                local newitem = SpawnPrefab(new_prefab)
                if newitem then
                    newitem.Transform:SetPosition(ex, ey, ez)
                end
            end
        end
    end
end


-- local function trygrowth(inst, doer)
--     if inst:IsInLimbo() then
--         return
--     end

--     if inst.components.pickable ~= nil then
--         if inst.components.pickable:CanBePicked() and inst.components.pickable.caninteractwith then
--             return
--         end
--         local nomagic = nil
--         if inst.components.pickable.nomagic then
--             inst.components.pickable.nomagic = nil
--             nomagic = true
--         end
--         inst.components.pickable:FinishGrowing()
--         inst.components.pickable.nomagic = nomagic
--     end

--     if inst.components.crop ~= nil then
--         inst.components.crop:DoGrow(TUNING.TOTAL_DAY_TIME * 6, true)
--     end
--     if inst.components.timer ~= nil and inst.components.timer:TimerExists("grow") then
--         inst.components.timer:StopTimer("grow")
--         inst:PushEvent("timerdone", {
--             name = "grow"
--         })
--     end
--     if inst.components.timer ~= nil and inst.components.timer:TimerExists("growth") then
--         inst.components.timer:StopTimer("growth")
--         inst:PushEvent("timerdone", {
--             name = "growth"
--         })
--     end
--     if inst.components.timer ~= nil and inst.components.timer:TimerExists("growup") then
--         inst.components.timer:StopTimer("growup")
--         inst:PushEvent("timerdone", {
--             name = "growup"
--         })
--     end

--     if inst.components.worldsettingstimer and inst.components.worldsettingstimer:TimerExists("grow") then
--         inst.components.worldsettingstimer:StopTimer("grow")
--         inst:PushEvent("timerdone", {
--             name = "grow"
--         })
--     end
--     if inst.components.worldsettingstimer and inst.components.worldsettingstimer:TimerExists("growth") then
--         inst.components.worldsettingstimer:StopTimer("growth")
--         inst:PushEvent("timerdone", {
--             name = "growth"
--         })
--     end
--     if inst.components.crop_legion ~= nil then
--         inst.components.crop_legion:DoGrow(TUNING.TOTAL_DAY_TIME * 6, true) -- 增加3天生长时间
--     end
--     if inst.components.perennialcrop ~= nil then
--         inst.components.perennialcrop:DoMagicGrowth(doer, TUNING.TOTAL_DAY_TIME * 3) -- 增加3天生长时间
--     end
--     if inst.components.perennialcrop2 ~= nil then
--         inst.components.perennialcrop2:DoMagicGrowth(doer, TUNING.TOTAL_DAY_TIME * 3) -- 增加3天生长时间
--     end
--     -- if inst.components.growable ~= nil and
--     --     (inst:HasTag("tree") or inst:HasTag("peachtree") or inst:HasTag("plant") or inst:HasTag("winter_tree") or
--     --         inst:HasTag("boulder") or inst:HasTag("siving_derivant") or inst.components.growable.magicgrowable) then
--     --     local stage = inst.components.growable.stage
--     --     local maxstage = #inst.components.growable.stages
--     --     if inst:HasTag("evergreens") then
--     --         maxstage = maxstage - 1
--     --     end
--     --     if inst:HasTag("siving_derivant") then
--     --         inst.components.growable:DoGrowth()
--     --         inst.components.growable:DoMagicGrowth()
--     --         inst.components.growable:DoMagicGrowth()
--     --         inst.components.growable:DoMagicGrowth()
--     --     else
--     --         if stage == maxstage then
--     --             inst.components.growable:Pause()
--     --         elseif stage == maxstage - 1 then
--     --             inst.components.growable:DoGrowth()
--     --             inst.components.growable:Pause()
--     --         else
--     --             inst.components.growable:DoGrowth()
--     --         end
--     --     end
--     -- end

--     if inst.components.growable ~= nil and
--         (inst:HasTag("tree") or inst:HasTag("peachtree") or inst:HasTag("plant") or inst:HasTag("winter_tree") or
--             inst:HasTag("boulder") or inst:HasTag("siving_derivant") or inst.components.growable.magicgrowable) then
--         local maxstage = #inst.components.growable.stages
--         if inst:HasTag("evergreens") then
--             maxstage = maxstage - 1
--         end
--         -- 反复调用直到最大stage
--         while inst.components.growable.stage < maxstage do
--             inst.components.growable:DoGrowth()
--         end
--         -- 到最大stage后可暂停
--         inst.components.growable:Pause()
--     end

--     if inst.components.harvestable ~= nil and (inst:HasTag("mushroom_farm")) then
--         if inst.components.harvestable.task then
--             inst.components.harvestable:Grow()
--             inst.components.harvestable:Grow()
--             inst.components.harvestable:Grow()
--             inst.components.harvestable:Grow()
--             inst.components.harvestable:Grow()
--             inst.components.harvestable:Grow()
--         end
--     end
-- end


-- local function grow_next(targets, inst, idx)
--     if idx <= #targets then
--         local target = targets[idx]
--         --大理石和农作物
--         if target and target.IsValid and target:IsValid() then
--             -- 草，树枝，浆果等采集物
--             if target.components and target.components.pickable ~= nil then
--                 if (not target.components.pickable:CanBePicked() or not target.components.pickable.caninteractwith) then
--                     if target.components.pickable.FinishGrowing and target.components.pickable:FinishGrowing() then
--                         if target.components.pickable.ConsumeCycles then
--                             target.components.pickable:ConsumeCycles(1)
--                         end
--                     end
--                 end
--             end

--             if target.components and target.components.crop ~= nil and (target.components.crop.rate or 0) > 0 then
--                 if target.components.crop.DoGrow then
--                     target.components.crop:DoGrow(1 / (target.components.crop.rate or 1), true)
--                 end
--             end

--             if target.components and target.components.harvestable ~= nil and target.components.harvestable.CanBeHarvested and target.components.harvestable:CanBeHarvested() and (target:HasTag("mushroom_farm")) then
--                 if target.components.harvestable.IsMagicGrowable and target.components.harvestable:IsMagicGrowable() then
--                     if target.components.harvestable.DoMagicGrowth then
--                         target.components.harvestable:DoMagicGrowth()
--                     end
--                 else
--                     if target.components.harvestable.Grow then
--                         target.components.harvestable:Grow()
--                     end
--                 end
--             end

--             if target.components.harvestable ~= nil and (target:HasTag("mushroom_farm")) then
--                 if target.components.harvestable.task then
--                     target.components.harvestable:Grow()
--                     target.components.harvestable:Grow()
--                     target.components.harvestable:Grow()
--                     target.components.harvestable:Grow()
--                     target.components.harvestable:Grow()
--                     target.components.harvestable:Grow()
--                 end
--             end
--             if target.components.harvestable ~= nil and target:HasTag("beebox") then
--                 -- 强制多次 Grow，直到满
--                 for i = 1, 6 do
--                     target.components.harvestable:Grow()
--                 end
--             end
--             if target.components.timer ~= nil and target.components.timer:TimerExists("grow") then
--                 target.components.timer:StopTimer("grow")
--                 target:PushEvent("timerdone", {
--                     name = "grow"
--                 })
--             end

--             if target.components.timer ~= nil and target.components.timer:TimerExists("growth") then
--                 target.components.timer:StopTimer("growth")
--                 target:PushEvent("timerdone", {
--                     name = "growth"
--                 })
--             end

--             if target.components.timer ~= nil and target.components.timer:TimerExists("growup") then
--                 target.components.timer:StopTimer("growup")
--                 target:PushEvent("timerdone", {
--                     name = "growup"
--                 })
--             end

--             if target.components.worldsettingstimer and target.components.worldsettingstimer:TimerExists("grow") then
--                 target.components.worldsettingstimer:StopTimer("grow")
--                 target:PushEvent("timerdone", {
--                     name = "grow"
--                 })
--             end

--             if target.components.worldsettingstimer and target.components.worldsettingstimer:TimerExists("growth") then
--                 target.components.worldsettingstimer:StopTimer("growth")
--                 target:PushEvent("timerdone", {
--                     name = "growth"
--                 })
--             end

--             if target.components.crop_legion ~= nil then
--                 target.components.crop_legion:DoGrow(TUNING.TOTAL_DAY_TIME * 15, true) -- 增加15天生长时间
--             end

--             if target.components.perennialcrop ~= nil then
--                 target.components.perennialcrop:DoMagicGrowth(inst, TUNING.TOTAL_DAY_TIME * 15) -- 增加15天生长时间
--             end

--             if target.components.perennialcrop2 ~= nil then
--                 target.components.perennialcrop2:DoMagicGrowth(inst, TUNING.TOTAL_DAY_TIME * 15) -- 增加15天生长时间
--             end
--             if target.components.growable ~= nil and
--                 (target:HasTag("tree") or target:HasTag("peachtree") or target:HasTag("plant") or target:HasTag("winter_tree") or
--                     target:HasTag("boulder") or target:HasTag("siving_derivant") or target.components.growable.magicgrowable) then
--                 local maxstage = #target.components.growable.stages
--                 if target:HasTag("evergreens") then
--                     maxstage = maxstage - 1
--                 end
--                 if target:HasTag("farm_plant") then
--                     maxstage = maxstage - 1
--                 end
--                 -- 反复调用直到最大stage
--                 while target.components.growable.stage < maxstage do
--                     target.components.growable:DoGrowth()
--                 end
--                 -- 到最大stage后可暂停
--                 target.components.growable:Pause()
--             end
--         end
--         idx = idx + 1
--         if inst and inst.DoTaskInTime then
--             inst:DoTaskInTime(0.05, function()
--                 grow_next(targets, inst, idx)
--             end)
--         end
--     end
-- end

local function stella_grow(target, inst)
    --大理石和农作物
    if target and target.IsValid and target:IsValid() then
        --施肥
        local poop = SpawnPrefab("compostwrap")
        --水中木
        if target.prefab == "oceantree" or target.prefab == "oceantree_normal" or target.prefab == "oceantree_tall" or target.prefab == "oceantree_short" then
            local x, _, z = target.Transform:GetWorldPosition()
            local pillar = SpawnPrefab("oceantree_pillar")
            pillar.Transform:SetPosition(x, 0, z)
            target:Remove()
        end
        -- 草，树枝，浆果等采集物
        if target.components and target.components.pickable ~= nil then
            target.components.pickable:Fertilize(poop, inst)
            if (not target.components.pickable:CanBePicked() or not target.components.pickable.caninteractwith) then
                if target.components.pickable.FinishGrowing and target.components.pickable:FinishGrowing() then
                    if target.components.pickable.ConsumeCycles then
                        target.components.pickable:ConsumeCycles(1)
                    end
                end
            end
        end
        --农作物？
        if target.components and target.components.crop ~= nil and (target.components.crop.rate or 0) > 0 then
            target.components.crop:Fertilize(poop)
            if target.components.crop.DoGrow then
                target.components.crop:DoGrow(1 / (target.components.crop.rate or 1), true)
            end
        end
        --蜂箱，蘑菇农场等
        if target.components and target.components.harvestable ~= nil and target.components.harvestable.CanBeHarvested and target.components.harvestable:CanBeHarvested() and (target:HasTag("mushroom_farm")) then
            if target.components.harvestable.IsMagicGrowable and target.components.harvestable:IsMagicGrowable() then
                if target.components.harvestable.DoMagicGrowth then
                    target.components.harvestable:DoMagicGrowth()
                end
            else
                if target.components.harvestable.Grow then
                    target.components.harvestable:Grow()
                end
            end
        end
        if target.components.harvestable ~= nil and (target:HasTag("mushroom_farm")) then
            if target.components.harvestable.task then
                target.components.harvestable:Grow()
                target.components.harvestable:Grow()
                target.components.harvestable:Grow()
                target.components.harvestable:Grow()
                target.components.harvestable:Grow()
                target.components.harvestable:Grow()
            end
        end
        if target.components.harvestable ~= nil and target:HasTag("beebox") then
            -- 强制多次 Grow，直到满
            for i = 1, 6 do
                target.components.harvestable:Grow()
            end
        end
        --大理石种子阶段等
        if target.components.timer ~= nil and target.components.timer:TimerExists("grow") then
            target.components.timer:StopTimer("grow")
            target:PushEvent("timerdone", {
                name = "grow"
            })
        end

        if target.components.timer ~= nil and target.components.timer:TimerExists("growth") then
            target.components.timer:StopTimer("growth")
            target:PushEvent("timerdone", {
                name = "growth"
            })
        end

        if target.components.timer ~= nil and target.components.timer:TimerExists("growup") then
            target.components.timer:StopTimer("growup")
            target:PushEvent("timerdone", {
                name = "growup"
            })
        end

        if target.components.worldsettingstimer and target.components.worldsettingstimer:TimerExists("grow") then
            target.components.worldsettingstimer:StopTimer("grow")
            target:PushEvent("timerdone", {
                name = "grow"
            })
        end

        if target.components.worldsettingstimer and target.components.worldsettingstimer:TimerExists("growth") then
            target.components.worldsettingstimer:StopTimer("growth")
            target:PushEvent("timerdone", {
                name = "growth"
            })
        end
        --棱镜
        if target.components.crop_legion ~= nil then
            target.components.crop_legion:DoGrow(TUNING.TOTAL_DAY_TIME * 15, true) -- 增加15天生长时间
        end

        if target.components.perennialcrop ~= nil then
            target.components.perennialcrop:DoMagicGrowth(inst, TUNING.TOTAL_DAY_TIME * 15) -- 增加15天生长时间
        end

        if target.components.perennialcrop2 ~= nil then
            target.components.perennialcrop2:DoMagicGrowth(inst, TUNING.TOTAL_DAY_TIME * 15) -- 增加15天生长时间
        end
        --农作物，大理石灌木等
        if target.components.growable ~= nil and
            (target:HasTag("tree") or target:HasTag("peachtree") or target:HasTag("plant") or target:HasTag("winter_tree") or
                target:HasTag("boulder") or target:HasTag("siving_derivant") or target.components.growable.magicgrowable) then
            local maxstage = #target.components.growable.stages
            if target.prefab == "farm_plant_randomseed" then
                target.components.growable:DoMagicGrowth()
                return
            end
            if target:HasTag("evergreens") then
                maxstage = maxstage - 1
            end
            if target:HasTag("farm_plant") then
                maxstage = maxstage - 1
            end
            if target.prefab == 'rock_avocado_bush' then
                maxstage = maxstage - 1
            end
            if target.prefab == 'seeds' then
                maxstage = maxstage - 1
            end
            -- 反复调用直到最大stage
            local count = 0
            while target.components.growable.stage < maxstage and count < 10 do
                target.components.growable:DoGrowth()
                count = count + 1 --加上保险，防止死循环
            end
            --附带压力清零操作
            if target.components.farmplantstress then
                for stressor, _ in pairs(target.components.farmplantstress.stressors) do
                    target.components.farmplantstress:SetStressed(stressor, false)
                end
                target.components.farmplantstress.stress_points = 0
                target.components.farmplantstress.final_stress_state = nil
            end
            -- 到最大stage后可暂停
            -- target.components.growable:Pause()
        end
        --顺带灭个火
        if target.components.burnable ~= nil then
            if target.components.burnable.burning then
                target.components.burnable:Extinguish()
            end
            if target.components.burnable.smoldering then
                target.components.burnable:StopSmoldering(-1)
            end
        end
        if poop ~= nil then
            poop:Remove()
        end
    end
end

local function GrowAll(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local range = 60
    -- 只筛选有生长相关组件的实体
    local ents = TheSim:FindEntities(x, y, z, range, nil, { "INLIMBO", "player", "FX", "stump", "withered" })
    -- local targets = {}
    for _, v in ipairs(ents) do
        if v and ((v.components and (
                v.components.pickable ~= nil or
                v.components.crop ~= nil or
                v.components.growable ~= nil or
                v.components.harvestable ~= nil or
                v.components.crop_legion ~= nil or
                v.components.perennialcrop ~= nil or
                v.components.perennialcrop2 ~= nil or
                v.components.simplemagicgrower ~= nil or
                (v.components.farmplanttendable and v.components.farmplantstress) or
                v.components.worldsettingstimer or
                v.components.timer
            ))) then
            -- table.insert(targets, v)
            v.force_oversized = true -- 可巨大化的直接巨大化
            stella_grow(v, inst)
        end
    end
    -- if #targets > 0 then
    --     grow_next(targets, inst, 1)
    -- end
end


AddPrefabPostInit('stella', function(inst)
    inst:ListenForEvent("builditem", function(inst, data)
        --满月魔法
        if data and data.item and data.item.prefab == "stella_fullmoon" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            -- 转换月相为满月
            if TheWorld and TheWorld:HasTag("forest") and TheWorld.state.moonphase ~= "full" then
                TheWorld:PushEvent("ms_setmoonphase", { moonphase = "full" })
                -- TheWorld:PushEvent("ms_setclocksegs", { day = 16, dusk = 0, night = 0 })
                TheWorld:PushEvent("ms_setphase", "night")
            end
        end
        --新月魔法
        if data and data.item and data.item.prefab == "stella_newmoon" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            -- 转换月相为新月
            if TheWorld and TheWorld:HasTag("forest") and TheWorld.state.moonphase ~= "new" then
                TheWorld:PushEvent("ms_setmoonphase", { moonphase = "new", iswaxing = true })
                -- TheWorld:PushEvent("ms_setclocksegs", { day = 0, dusk = 0, night = 16 })
                TheWorld:PushEvent("ms_setphase", "night")
            end
        end

        if data and data.item and data.item.prefab == "stella_day" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            --转换全天为白天
            if TheWorld and TheWorld:HasTag("forest") then
                TheWorld:PushEvent("ms_setclocksegs", { day = 16, dusk = 0, night = 0 })
                TheWorld:PushEvent("ms_setphase", "day")
            end
        end

        if data and data.item and data.item.prefab == "stella_night" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            --转换全天为白天
            if TheWorld and TheWorld:HasTag("forest") then
                TheWorld:PushEvent("ms_setclocksegs", { day = 0, dusk = 0, night = 16 })
                TheWorld:PushEvent("ms_setphase", "night")
            end
        end

        -- 催熟魔法
        if data and data.item and data.item.prefab == "stella_fertilizer" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            GrowAll(inst)
        end
        --治愈魔法
        if data and data.item and data.item.prefab == "stella_recovery" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            local x, y, z = inst.Transform:GetWorldPosition()
            local players = FindPlayersInRange(x, y, z, 10, true)
            for _, player in ipairs(players) do
                if player.components.health and not player.components.health:IsDead() then
                    if player.stella_recovery_task then
                        player.stella_recovery_task:Cancel()
                    end
                    player.stella_recovery_time = 100
                    player.stella_recovery_task = player:DoPeriodicTask(1, function()
                        if player.components.health and not player.components.health:IsDead() then
                            player.components.health:DoDelta(2, true)
                        end
                        player.stella_recovery_time = player.stella_recovery_time - 1
                        if player.stella_recovery_time <= 0 then
                            if player.stella_recovery_task then
                                player.stella_recovery_task:Cancel()
                                player.stella_recovery_task = nil
                            end
                        end
                    end)
                end
            end
        end
        --降雨魔法
        if data and data.item and data.item.prefab == "stella_rain" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            inst:DoTaskInTime(1, function()
                if TheWorld.state.precipitation ~= "none" then
                    TheWorld:PushEvent("ms_forceprecipitation", false)
                else
                    TheWorld:PushEvent("ms_forceprecipitation", true)
                end
            end)
        end
        --温度魔法
        if data and data.item and data.item.prefab == "stella_temperature" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            local x, y, z = inst.Transform:GetWorldPosition()
            local players = FindPlayersInRange(x, y, z, 30, true)
            for _, player in pairs(players) do
                if player.components.temperature then
                    player.components.temperature:SetTemp(30)
                end
                if player.components.moisture then
                    player.components.moisture:SetMoistureLevel(0)
                end
            end
        end


        --种植魔法-草
        if data and data.item and data.item.prefab == "stella_grass" then
            if data.item:IsValid() then
                data.item:Remove()
            end

            -- 获取玩家当前位置
            local x, y, z = inst.Transform:GetWorldPosition()
            local range = 20
            local min_dist = nil
            local tile_pos = nil

            -- 搜索最近的可用地皮
            for dx = -range, range do
                for dz = -range, range do
                    local tx, tz = x + dx, z + dz
                    if TheWorld.Map:IsPassableAtPoint(tx, 0, tz) then
                        local ground = TheWorld.Map:GetTileAtPoint(tx, 0, tz)
                        if ground ~= GROUND.IMPASSABLE and ground ~= GROUND.INVALID then
                            -- 排除玩家当前位置
                            if math.abs(tx - x) > 1 or math.abs(tz - z) > 1 then
                                local dist = dx * dx + dz * dz
                                if not min_dist or dist < min_dist then
                                    min_dist = dist
                                    tile_pos = { x = tx, z = tz }
                                end
                            end
                        end
                    end
                end
            end
            if tile_pos then
                -- 以该地皮为中心生成6x6草丛，草之间距离最短
                local size = 6
                local spacing = 1
                local start_x = tile_pos.x - (size / 2) * spacing + spacing / 2
                local start_z = tile_pos.z - (size / 2) * spacing + spacing / 2

                local grass_list = {}
                for i = 1, size do
                    for j = 1, size do
                        local gx = start_x + (i - 1) * spacing
                        local gz = start_z + (j - 1) * spacing
                        if TheWorld.Map:IsPassableAtPoint(gx, 0, gz) then
                            table.insert(grass_list, { gx, gz })
                        end
                    end
                end
                -- 依次生成草并播放动画
                local idx = 1
                local function spawn_next_grass()
                    if idx <= #grass_list then
                        local gx, gz = grass_list[idx][1], grass_list[idx][2]
                        local grass = SpawnPrefab("grass")
                        if grass then
                            grass.Transform:SetPosition(gx, 0, gz)
                            if grass.AnimState then
                                grass.AnimState:PlayAnimation("grow")
                                grass.AnimState:PushAnimation("idle", false)
                            end
                        end
                        idx = idx + 1
                        inst:DoTaskInTime(0.05, spawn_next_grass)
                    end
                end
                spawn_next_grass()
            end
        end
        --种植魔法-树枝
        -- 生成树枝
        if data and data.item and data.item.prefab == "stella_twigs" then
            if data.item:IsValid() then
                data.item:Remove()
            end

            -- 获取玩家当前位置
            local x, y, z = inst.Transform:GetWorldPosition()
            local range = 20
            local min_dist = nil
            local tile_pos = nil

            -- 搜索最近的可用地皮（非虚空且可通行，且玩家不在上面）
            for dx = -range, range do
                for dz = -range, range do
                    local tx, tz = x + dx, z + dz
                    if TheWorld.Map:IsPassableAtPoint(tx, 0, tz) then
                        local ground = TheWorld.Map:GetTileAtPoint(tx, 0, tz)
                        if ground ~= GROUND.IMPASSABLE and ground ~= GROUND.INVALID then
                            if math.abs(tx - x) > 1 or math.abs(tz - z) > 1 then
                                local dist = dx * dx + dz * dz
                                if not min_dist or dist < min_dist then
                                    min_dist = dist
                                    tile_pos = { x = tx, z = tz }
                                end
                            end
                        end
                    end
                end
            end

            if tile_pos then
                -- 以该地皮为中心生成6x6树枝，树枝之间距离1格
                local size = 6
                local spacing = 1
                local start_x = tile_pos.x - (size / 2) * spacing + spacing / 2
                local start_z = tile_pos.z - (size / 2) * spacing + spacing / 2

                local twigs_list = {}
                for i = 1, size do
                    for j = 1, size do
                        local gx = start_x + (i - 1) * spacing
                        local gz = start_z + (j - 1) * spacing
                        if TheWorld.Map:IsPassableAtPoint(gx, 0, gz) then
                            table.insert(twigs_list, { gx, gz })
                        end
                    end
                end

                -- 依次生成树枝并播放动画
                local idx = 1
                local function spawn_next_twigs()
                    if idx <= #twigs_list then
                        local gx, gz = twigs_list[idx][1], twigs_list[idx][2]
                        local twig = SpawnPrefab("sapling")
                        if twig then
                            twig.Transform:SetPosition(gx, 0, gz)
                            if twig.AnimState then
                                twig.AnimState:PlayAnimation("grow")
                                twig.AnimState:PushAnimation("idle", false)
                            end
                        end
                        idx = idx + 1
                        inst:DoTaskInTime(0.05, spawn_next_twigs)
                    end
                end
                spawn_next_twigs()
            end
        end
        --土坑
        if data and data.item and data.item.prefab == "stella_pitmagic" then
            if data.item:IsValid() then
                data.item:Remove()
            end

            -- 获取玩家当前位置
            local x, y, z = inst.Transform:GetWorldPosition()
            local range = 20
            local min_dist = nil
            local tile_pos = nil

            -- 搜索最近的可用地皮
            for dx = -range, range do
                for dz = -range, range do
                    local tx, tz = x + dx, z + dz
                    if TheWorld.Map:IsPassableAtPoint(tx, 0, tz) then
                        local ground = TheWorld.Map:GetTileAtPoint(tx, 0, tz)
                        if ground ~= GROUND.IMPASSABLE and ground ~= GROUND.INVALID then
                            if math.abs(tx - x) > 1 or math.abs(tz - z) > 1 then
                                local dist = dx * dx + dz * dz
                                if not min_dist or dist < min_dist then
                                    min_dist = dist
                                    tile_pos = { x = tx, z = tz }
                                end
                            end
                        end
                    end
                end
            end

            if tile_pos then
                -- 以该地皮为中心生成6x6土坑，土坑之间距离1格
                local size = 6
                local spacing = 1
                local start_x = tile_pos.x - (size / 2) * spacing + spacing / 2
                local start_z = tile_pos.z - (size / 2) * spacing + spacing / 2

                local soil_list = {}
                for i = 1, size do
                    for j = 1, size do
                        local gx = start_x + (i - 1) * spacing
                        local gz = start_z + (j - 1) * spacing
                        if TheWorld.Map:IsPassableAtPoint(gx, 0, gz) then
                            table.insert(soil_list, { gx, gz })
                        end
                    end
                end

                -- 依次生成土坑，无需动画
                local idx = 1
                local function spawn_next_soil()
                    if idx <= #soil_list then
                        local gx, gz = soil_list[idx][1], soil_list[idx][2]
                        local soil = SpawnPrefab("farm_soil")
                        if soil then
                            soil.Transform:SetPosition(gx, 0, gz)
                        end
                        idx = idx + 1
                        inst:DoTaskInTime(0.05, spawn_next_soil)
                    end
                end
                spawn_next_soil()
            end
        end
        --浆果丛
        -- 生成浆果丛（3x3）
        if data and data.item and data.item.prefab == "stella_berrybush" then
            if data.item:IsValid() then
                data.item:Remove()
            end

            -- 获取玩家当前位置
            local x, y, z = inst.Transform:GetWorldPosition()
            local range = 20
            local min_dist = nil
            local tile_pos = nil

            -- 搜索最近的可用地皮（非虚空且可通行，且玩家不在上面）
            for dx = -range, range do
                for dz = -range, range do
                    local tx, tz = x + dx, z + dz
                    if TheWorld.Map:IsPassableAtPoint(tx, 0, tz) then
                        local ground = TheWorld.Map:GetTileAtPoint(tx, 0, tz)
                        if ground ~= GROUND.IMPASSABLE and ground ~= GROUND.INVALID then
                            if math.abs(tx - x) > 1 or math.abs(tz - z) > 1 then
                                local dist = dx * dx + dz * dz
                                if not min_dist or dist < min_dist then
                                    min_dist = dist
                                    tile_pos = { x = tx, z = tz }
                                end
                            end
                        end
                    end
                end
            end

            if tile_pos then
                -- 以该地皮为中心生成3x3浆果丛，距离1格
                local size = 3
                local spacing = 2.2
                local start_x = tile_pos.x - (size / 2) * spacing + spacing / 2
                local start_z = tile_pos.z - (size / 2) * spacing + spacing / 2

                local berry_list = {}
                for i = 1, size do
                    for j = 1, size do
                        local gx = start_x + (i - 1) * spacing
                        local gz = start_z + (j - 1) * spacing
                        if TheWorld.Map:IsPassableAtPoint(gx, 0, gz) then
                            table.insert(berry_list, { gx, gz })
                        end
                    end
                end

                -- 依次生成浆果丛并播放动画
                local idx = 1
                local function spawn_next_berry()
                    if idx <= #berry_list then
                        local gx, gz = berry_list[idx][1], berry_list[idx][2]
                        local bush = SpawnPrefab("berrybush")
                        if bush then
                            bush.Transform:SetPosition(gx, 0, gz)
                            if bush.AnimState then
                                bush.AnimState:PlayAnimation("grow")
                                bush.AnimState:PushAnimation("idle", false)
                            end
                        end
                        idx = idx + 1
                        inst:DoTaskInTime(0.05, spawn_next_berry)
                    end
                end
                spawn_next_berry()
            end
        end
        --龙蝇
        -- 召唤友好龙蝇
        if data and data.item and data.item.prefab == "stella_rockice" then
            if data.item:IsValid() then
                data.item:Remove()
            end

            -- 召唤友好龙蝇前，检查数量限制
            local x, y, z = inst.Transform:GetWorldPosition()
            local max_friendly_dragonfly = 2
            local count = 0
            local dragonflies = TheSim:FindEntities(x, y, z, 100, { "stella_friendly_dragonfly" })
            for _, d in ipairs(dragonflies) do
                if d.components.follower and d.components.follower.leader == inst then
                    count = count + 1
                end
            end

            if count >= max_friendly_dragonfly then
                if inst.components.talker then
                    inst.components.talker:Say("我的龙蝇已经够多了！")
                end
                return
            end

            local dragonfly = SpawnPrefab("dragonfly")
            if dragonfly then
                dragonfly.Transform:SetPosition(x + 2, 0, z + 2)
                dragonfly:AddTag("stella_friendly_dragonfly")
                if not dragonfly.components.follower then
                    dragonfly:AddComponent("follower")
                end
                dragonfly.components.follower:SetLeader(inst)
                dragonfly.stella_owner = inst
                if dragonfly.components.combat then
                    dragonfly.components.combat:GiveUp()
                end
                if dragonfly.components.knownlocations then
                    dragonfly.components.knownlocations:RememberLocation("spawnpoint", Vector3(x + 2, y, z + 2))
                end
                dragonfly:DoTaskInTime(1000, function(inst)
                    if inst and inst:IsValid() then
                        inst:Remove()
                    end
                end)
            end
        end

        -- 建筑魔法
        if data and data.item and data.item.prefab == "stella_buildmagic" then
            if data.item:IsValid() then
                data.item:Remove()
            end

            local x, y, z = inst.Transform:GetWorldPosition()
            -- 先生成冰箱
            local fridge = SpawnPrefab("icebox", 'icebox_crystal')
            if fridge then
                fridge.Transform:SetPosition(x, 0, z)
            end

            -- 锅的位置计算
            local pot_count = 6
            local pot_radius = 3
            local PI2 = 2 * math.pi
            local pot_pos = {}
            for i = 1, pot_count do
                local angle = PI2 * (i - 1) / pot_count
                local px = x + math.cos(angle) * pot_radius
                local pz = z + math.sin(angle) * pot_radius
                table.insert(pot_pos, { px, pz })
            end

            -- 依次生成锅并播放建造动画
            local pots = {}
            local idx = 1
            local function spawn_next_pot()
                if idx <= #pot_pos then
                    local px, pz = pot_pos[idx][1], pot_pos[idx][2]
                    local pot = SpawnPrefab("cookpot", 'cookpot_kitchen')
                    if pot then
                        pot.stella_buildmagic = true
                        AutoCook.Attach(pot, inst)
                        pot.Transform:SetPosition(px, 0, pz)
                        pot.AnimState:PlayAnimation("place") -- 播放建造动画
                        pot.AnimState:PushAnimation("idle_empty", false)
                        table.insert(pots, pot)
                    end
                    idx = idx + 1
                    inst:DoTaskInTime(0.2, spawn_next_pot) -- 每0.2秒生成一个锅
                else
                    -- 全部锅生成完毕后，判断是否自动做饭
                    if TUNING.MOD_STELLA.autocook then
                        inst:DoTaskInTime(1, function()
                            for _, pot in ipairs(pots) do
                                if pot.components.stewer and not pot.components.stewer:IsDone() and not pot.components.stewer:IsCooking() then
                                    local ingredients = get_random_ingredients()
                                    for j = 1, 4 do
                                        if not pot.components.container:IsFull() then
                                            pot.components.container:GiveItem(SpawnPrefab(ingredients[j]))
                                        end
                                    end
                                    AutoCook.Start(pot)
                                end
                                if pot.stella_autocook_task then pot.stella_autocook_task:Cancel() end
                                pot.stella_autocook_task = pot:DoPeriodicTask(300, function()
                                    if pot.components.stewer and not pot.components.stewer:IsDone() and not pot.components.stewer:IsCooking() then
                                        local ingredients = get_random_ingredients()
                                        for j = 1, 4 do
                                            if not pot.components.container:IsFull() then
                                                pot.components.container:GiveItem(SpawnPrefab(ingredients[j]))
                                            end
                                        end
                                        AutoCook.Start(pot)
                                    end
                                end)
                            end
                        end)
                    end
                end
            end
            spawn_next_pot()
        end

        -- 召唤友好猪人
        if data and data.item and data.item.prefab == "stella_summonmagic" then
            if data.item:IsValid() then
                data.item:Remove()
            end

            local x, y, z = inst.Transform:GetWorldPosition()
            -- 限制最多16头友好猪猪
            local max_friendly_pig = 16
            local count = 0
            local pigs = TheSim:FindEntities(x, y, z, 100, { "stella_friendly_pig" })
            for _, pig in ipairs(pigs) do
                if pig.components.follower and pig.components.follower.leader == inst then
                    count = count + 1
                end
            end
            if count >= max_friendly_pig then
                if inst.components.talker then
                    inst.components.talker:Say("我的猪人已经够多了！")
                end
                return
            end

            local pig_count = math.min(8, max_friendly_pig - count)
            local pig_radius = 4
            local PI2 = 2 * math.pi
            local pig_pos = {}
            for i = 1, pig_count do
                local angle = PI2 * (i - 1) / pig_count
                local px = x + math.cos(angle) * pig_radius
                local pz = z + math.sin(angle) * pig_radius
                table.insert(pig_pos, { px, pz })
            end

            local pig_talks = {
                "保护星璃大人！",
                "敢欺负星璃，看我不打死你！",
                "星璃大人我是你的猪啊！",
                "星璃大人别怕，有我在！",
                "谁敢欺负星璃！",
                "星璃大人万岁！",
                "冲啊，为了星璃！",
                "星璃大人快闪开，我来！",
            }

            local idx = 1
            local function spawn_next_pig()
                if idx <= #pig_pos then
                    local px, pz = pig_pos[idx][1], pig_pos[idx][2]
                    local pig = SpawnPrefab("pigman")
                    if pig then
                        pig.Transform:SetPosition(px, 0, pz)
                        -- 播放出场动画
                        if pig.AnimState then
                            if pig.AnimState:IsCurrentAnimation("idle") then
                                pig.AnimState:PlayAnimation("emote_jumpcheer", false)
                                pig.AnimState:PushAnimation("idle", false)
                            end
                        end
                        pig:AddTag("stella_friendly_pig")
                        -- 跟随stella
                        if not pig.components.follower then
                            pig:AddComponent("follower")
                        end
                        pig.components.follower:SetLeader(inst)
                        pig.stella_owner = inst
                        -- 设定血量
                        if pig.components.health then
                            pig.components.health:SetMaxHealth(1000)
                            pig.components.health:SetPercent(1)
                        end
                        -- 设定攻击力
                        if pig.components.combat then
                            pig.components.combat:SetDefaultDamage(50)
                        end
                        -- 装备铥矿皇冠
                        local crown = SpawnPrefab("ruinshat")
                        if crown and pig.components.inventory then
                            pig.components.inventory:Equip(crown)
                        end
                        -- 召唤时说台词
                        if pig.components.talker then
                            local talk_idx = ((idx - 1) % #pig_talks) + 1
                            pig:DoTaskInTime(0.066, function()
                                if pig.components.talker then
                                    pig.components.talker:Say(pig_talks[talk_idx])
                                end
                            end)
                        end
                        -- 雇佣1000秒
                        if pig.components.follower then
                            pig.components.follower:AddLoyaltyTime(1000)
                        end
                        pig:DoTaskInTime(1000, function(inst)
                            if inst and inst:IsValid() then
                                inst:Remove()
                            end
                        end)
                    end
                    idx = idx + 1
                    inst:DoTaskInTime(0.1, spawn_next_pig)
                end
            end
            spawn_next_pig()
        end


        -- 冬季魔法（切换冬季+造冰术）
        if data and data.item and data.item.prefab == "stella_winter" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            -- 切换为冬季
            if TheWorld then
                TheWorld:PushEvent("ms_setseason", "winter")
            end
            -- 造冰术
            local x, y, z = inst.Transform:GetWorldPosition()
            local center = Vector3(x, 0, z)
            local radius = 8
            local count = 8
            local PI = math.pi
            local function IsValidPosition(pos)
                local px, py, pz = pos:Get()
                return TheSim:CountEntities(px, 0, pz, 2, nil, { "INLIMBO", "NOBLOCK", "FX" }) <= 0
                    and TheWorld.Map:IsSurroundedByLand(px, 0, pz, 2)
            end
            for i = 1, count do
                local angle = 2 * PI * (i - 1) / count
                local offset = FindWalkableOffset(center, angle, radius, 16, nil, nil, IsValidPosition)
                if offset ~= nil then
                    local pos = center + offset
                    local glacier = SpawnPrefab("rock_ice")
                    if glacier then
                        glacier.Transform:SetPosition(pos:Get())
                        glacier:DoTaskInTime(0, function()
                            if glacier.SetStage then
                                glacier:SetStage("tall")
                            end
                            if glacier.components.meltable then
                                glacier.components.meltable:Freeze()
                            end
                            if glacier.AnimState then
                                glacier.AnimState:PlayAnimation("full", false)
                            end
                        end)
                    end
                end
            end
        end

        -- 秋季魔法（切换秋季）
        if data and data.item and data.item.prefab == "stella_autumn" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            if TheWorld then
                TheWorld:PushEvent("ms_setseason", "autumn")
            end
        end

        -- 夏季魔法（切换夏季）
        if data and data.item and data.item.prefab == "stella_summer" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            if TheWorld then
                TheWorld:PushEvent("ms_setseason", "summer")
            end
        end

        -- 春季魔法（切换春季+花田魔法）
        if data and data.item and data.item.prefab == "stella_spring" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            if TheWorld then
                TheWorld:PushEvent("ms_setseason", "spring")
            end
            -- 花田魔法
            local x, y, z = inst.Transform:GetWorldPosition()
            local radius = 10
            local flower_count = 30
            local butterfly_count = 10
            -- 生成鲜花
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
                    inst:DoTaskInTime(0.01, spawn_next_flower)
                else
                    -- 鲜花生成完毕后再生成蝴蝶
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
                            inst:DoTaskInTime(0.01, spawn_next_butterfly)
                        end
                    end
                    spawn_next_butterfly()
                end
            end
            spawn_next_flower()
        end

        -- 转换魔法
        if data and data.item and data.item.prefab == "stella_convertmagic" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            DoMagicConvertNearby(inst)
        end

        -- 触手魔法
        if data and data.item and data.item.prefab == "stella_tentacles" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            local x, y, z = inst.Transform:GetWorldPosition()
            local numtentacles = 5
            local PI = math.pi
            local tentacle_radius = 6

            local tentacle_positions = {}
            for i = 1, numtentacles do
                local angle = 2 * PI * (i - 1) / numtentacles
                local tx = x + math.cos(angle) * tentacle_radius
                local tz = z + math.sin(angle) * tentacle_radius
                table.insert(tentacle_positions, { tx, tz })
            end

            local idx = 1
            local function spawn_next_tentacle()
                if idx <= #tentacle_positions then
                    local tx, tz = tentacle_positions[idx][1], tentacle_positions[idx][2]
                    if TheWorld.Map:IsPassableAtPoint(tx, 0, tz) then
                        local tentacle = SpawnPrefab("tentacle")
                        if tentacle then
                            tentacle.Transform:SetPosition(tx, 0, tz)
                            tentacle:AddTag("stella_tentacle")
                            tentacle:AddTag("companion")
                            if tentacle.components.combat then
                                tentacle.components.combat:SetRetargetFunction(2, function(inst)
                                    return FindEntity(inst, TUNING.TENTACLE_ATTACK_DIST, function(guy)
                                        return guy:IsValid() and not guy:HasTag("player") and
                                            not guy:HasTag("companion") and guy.components.health and
                                            not guy.components.health:IsDead()
                                    end, { "_combat", "_health" })
                                end)
                            end
                            tentacle:DoTaskInTime(60, tentacle.Remove) -- 60秒后自动消失
                            -- 召唤特效
                            SpawnPrefab("splash_ocean").Transform:SetPosition(tx, 0, tz)
                        end
                    end
                    idx = idx + 1
                    inst:DoTaskInTime(0.1, spawn_next_tentacle)
                end
            end
            spawn_next_tentacle()
        end

        if data and data.item and data.item.prefab == "stella_pigify" then
            if data.item:IsValid() then
                data.item:Remove()
            end
            local x, y, z = inst.Transform:GetWorldPosition()
            local players = TheSim:FindEntities(x, y, z, 10, { "player" }, { "INLIMBO", "playerghost" })
            for _, v in ipairs(players) do
                if v ~= inst and v:IsValid() and not v:HasTag("playerghost") then
                    v:AddTag("stella_pigify")
                    v.AnimState:SetBuild("werepig_build")
                    v.AnimState:SetBank("pigman")
                    v.AnimState:PlayAnimation("idle", true)
                    if v.components.talker then
                        v.components.talker:Say("呜呜呜！我变成猪了！", 2)
                    end
                    v:DoTaskInTime(30, function(inst2)
                        inst2:RemoveTag("stella_pigify")
                        if inst2.prefab and inst2.AnimState then
                            inst2.AnimState:SetBuild(inst2.prefab)
                            inst2.AnimState:SetBank(inst2.prefab)
                            inst2.AnimState:PlayAnimation("idle", true)
                        end
                    end)
                end
            end
        end
    end)
end)
