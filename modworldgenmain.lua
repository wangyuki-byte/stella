---@diagnostic disable: lowercase-global, undefined-global, trailing-space
GLOBAL.setmetatable(env, { __index = function(t, k) return GLOBAL.rawget(GLOBAL, k) end })
-- 地形相关
local Layouts = require("map/layouts").Layouts
local StaticLayout = require("map/static_layout")
local TitleData = require("titledata/stella_titledata")
for i, data in pairs(TitleData) do
    -- 前端每次重载模组列表都会在同一个 Lua VM 里再跑一遍本文件，
    -- 地皮已经注册过就必须跳过，否则 AddTile 会 assert "Tile ... is already defined"。
    if WORLD_TILES[data.title_name] == nil then
        AddTile(
            data.title_name,
            data.land,
            {
                ground_name = data.key,
            },
            {
                name = data.texture,
                noise_texture = data.noise_texture,
                runsound = data.runsound,
                walksound = data.walksound,
                snowsound = data.snowsound,
                mudsound = data.mudsound,

                flooring = data.flooring,
                hard = data.hard,
                roadways = data.roadways,
                cannotbedug = data.cannotbedug,
            },
            {
                name = data.mini_name,
                noise_texture = data.mini_noise_texture,
            },
            -- 挖掉的定义
            {
                name = data.product,
                anim = data.product_anim,
                bank_build = data.product_bank_build,
            }
        )
        ChangeTileRenderOrder(WORLD_TILES[data.title_name], WORLD_TILES.FARMING_SOIL)
    end
end


local min_world = GetModConfigData('stella_kaifa_2') or false
if min_world then
    --地图大小
    TUNING.WANDERINGTRADER_ENABLED = false -- 是否启用流浪商人，由世界设置管理
    local map_max = 35

    if rawget(GLOBAL, "WorldSim") and map_max > 0 then
        local idx = getmetatable(WorldSim).__index
        local SetWorldSize_ = idx.SetWorldSize
        local ConvertToTileMap_ = idx.ConvertToTileMap
        idx.SetWorldSize = function(self, a, b) SetWorldSize_(self, map_max, map_max) end
        idx.ConvertToTileMap = function(self, x) ConvertToTileMap_(self, map_max) end
    end

    --参考了地图DIY
    local Layouts = require("map/layouts").Layouts
    local StaticLayout = require("map/static_layout")
    require("constants")
    require("map/tasks")
    require("map/level")

    --新加static_layout 注意这个里面必须有大门否则地图无法生成
    Layouts["MyStaticLayout"] = StaticLayout.Get("map/static_layouts/my_default_start", {
        start_mask = PLACE_MASK.IGNORE_IMPASSABLE_BARREN_RESERVED,
        fill_mask = PLACE_MASK.IGNORE_IMPASSABLE_BARREN_RESERVED,
        layout_position = LAYOUT_POSITION.CENTER,
        disable_transform = true,
        defs = {
            welcomitem = {}
        },
    })

    AddStartLocation("MyNewStart", {
        name = STRINGS.UI.SANDBOXMENU.DEFAULTSTART,
        location = "forest",
        start_setpeice = "MyStaticLayout",
        start_node = "Blank",
    })

    AddTask("Make a NewPick", {
        locks = {},
        keys_given = {},
        room_choices = {
            ["Blank"] = 1,
        },
        room_bg = GROUND.GRASS,
        background_room = "Blank",
        colour = { r = 0, g = 1, b = 0, a = 1 }
    })

    AddLevelPreInitAny(function(level)
        if level.location ~= "forest" then
            return
        end
        level.ocean_population = nil        --海洋生态 礁石 海带之类的
        level.ocean_prefill_setpieces = nil --海洋奇遇 特指奶奶岛之类的
        level.tasks = { "Make a NewPick" }

        level.numoptionaltasks = 0
        level.optionaltasks = {}
        level.valid_start_tasks = nil
        level.set_pieces = {}

        level.random_set_pieces = {}
        level.ordered_story_setpieces = {}
        level.numrandom_set_pieces = 0

        level.overrides.start_location = "MyNewStart"
        level.overrides.keep_disconnected_tiles = true
        --level.overrides.world_size = "small" --世界大小
        level.overrides.roads = "never"  --路
        level.overrides.birds = "never"  --没鸟
        level.overrides.has_ocean = true --海
        level.required_prefabs = {}      --温蒂更新后的修复
    end)
    return
end

--星辉石矿
local rooms = {
    'Rocky',
    "BGRocky",
    "WalrusHut_Rocky",
    "Tallbirdfield",
    "Moundfield",
    "SpiderVillage",
    "BGDirt",
    "BGChessRocky",
    "RockyBuzzards",
}
for _, room in ipairs(rooms) do
    AddRoomPreInit(room, function(self)
        if self.contents.countprefabs == nil then
            self.contents.countprefabs = {}
        end
        self.contents.distributeprefabs.stella_xinghui = 0.15
    end)
end


AddRoom("Stella_CoffeePatch", {
    colour = { r = .8, g = 1, b = .8, a = .50 },
    value = WORLD_TILES.GRASS, --青草地皮
    contents = {
        countprefabs = {
            stella_coffee = function() return 2 + math.random(3) end
        },
        distributepercent = 0.2,
        distributeprefabs = {
            fireflies = 0.1,
            pond = 0.04,
            flower = 0.7,
            twiggytree = 0.52,
            evergreen = 0.22,
            berrybush = 0.2,
            green_mushroom = 0.21
        }
    }
})

AddRoom("Stella_RosePatch", {
    colour = { r = .8, g = 1, b = .8, a = .50 },
    value = WORLD_TILES.DECIDUOUS, --季节性地皮
    contents = {
        countprefabs = {
            stella_rose = function() return 2 + math.random(3) end
        },
        distributepercent = 0.2,
        distributeprefabs = {
            fireflies = 0.1,
            flower = 0.35,
            flower_rose = 0.35,
            deciduoustree = 0.52,
            catcoonden = 0.05,
            red_mushroom = 0.21,
            sapling = 0.2
        }
    }
})

AddTaskPreInit("Make a pick", function(task) --“咖啡丛区域”会出现在绚丽大门附近
    task.room_choices["Stella_CoffeePatch"] = 1
end)

AddTaskPreInit("Speak to the king", function(task) --“夜蔷薇花丛区域”会出现在猪王村附近
    task.room_choices["Stella_RosePatch"] = 1
end)



--地下地形
local modinfo_cave = GetModConfigData('stella_cave')
if modinfo_cave then
    --蘑菇灯地形
    AddRoom("STELLA_PINK_LOAD", {
        colour = { r = .8, g = 1, b = .8, a = .50 }, -- 房间在编辑器中的颜色
        value = WORLD_TILES.STELLA_BLUE2,            -- 使用蓝色地皮
        tags = { "RoadPoison" },
        contents = {
            countprefabs = {
                -- 生成2~4个stella_coffee（咖啡树）
                stella_coffee = function() return math.random(5) end,
                mushroom_light = function() return 1 end, -- 生成1个蘑菇灯
            },
            distributepercent = 0.2,                      -- 分布密度为20%
            distributeprefabs = {
                moon_tree = 0.1,
                moonbutterfly = 0.25,
            }
        }
    })
    AddTaskPreInit("MudLights", function(task) --“蘑菇灯地形”会出现在荧光果平原附近
        task.room_choices["STELLA_PINK_LOAD"] = 2
    end)
end

--地上地形
local modinfo_island = GetModConfigData('stella_island') --是否生成地形

local data = StaticLayout.Get("map/static_layouts/stella_land",
    {
        add_topology = {
            room_id = "StaticLayoutIsland:stella_land",
            tags = { "RoadPoison", "nohunt", "nohasslers", "not_mainland" }
        },
        min_dist_from_land = 0,
        start_mask = PLACE_MASK.IGNORE_IMPASSABLE_BARREN_RESERVED,
        fill_mask = PLACE_MASK.IGNORE_IMPASSABLE_BARREN_RESERVED,
        layout_position = LAYOUT_POSITION.CENTER,
        disable_transform = true,
        areas = {
            goat_area = function(area, data)
                -- 返回3-5只电羊
                local goats = {}
                local count = 5 + math.random(0, 8)
                for i = 1, count do
                    table.insert(goats, "lightninggoat")
                end
                return goats
            end,
        },
    })
Layouts["stella_land"] = data

if modinfo_island then
    AddLevelPreInitAny(function(level)
        if level.location == "forest" then
            if level.ocean_prefill_setpieces then
                level.ocean_prefill_setpieces["stella_land"] = 1
            end
        end
    end)
    modimport("scripts/map/retrofit/stella_retrofit_engine.lua") --支持旧档生成
end




-------------------------------------------旧代码-------------------------------------------



--固定的布局
-- Layouts["stella_default"] = StaticLayout.Get("map/static_layouts/my_default_start", {
--     start_mask = PLACE_MASK.IGNORE_IMPASSABLE,
--     fill_mask = PLACE_MASK.IGNORE_IMPASSABLE,
--     force_rotation = LAYOUT_ROTATION.NORTH,
--     areas = {},
-- })

-- local stella_tiles = {
--     ['WORLD_TILES.BRICK'] = WORLD_TILES.BRICK,
--     ['WORLD_TILES.SAVANNA'] = WORLD_TILES.SAVANNA,
--     ['WORLD_TILES.GRASS'] = WORLD_TILES.GRASS,
--     ['WORLD_TILES.FOREST'] = WORLD_TILES.FOREST,
--     ['WORLD_TILES.DECIDUOUS'] = WORLD_TILES.DECIDUOUS,
--     ['WORLD_TILES.MONKEY_GROUND'] = WORLD_TILES.MONKEY_GROUND,
--     ['WORLD_TILES.SHELLBEACH'] = WORLD_TILES.SHELLBEACH,
--     ['WORLD_TILES.STELLA_PINK'] = WORLD_TILES.STELLA_PINK,
--     ['WORLD_TILES.STELLA_BLUE'] = WORLD_TILES.STELLA_BLUE,
--     ['WORLD_TILES.STELLA_GREEN'] = WORLD_TILES.STELLA_GREEN,
--     ['WORLD_TILES.STELLA_ORANGE'] = WORLD_TILES.STELLA_ORANGE,
--     ['WORLD_TILES.STELLA_PURPLE'] = WORLD_TILES.STELLA_PURPLE,
--     ['WORLD_TILES.STELLA_BLUE2'] = WORLD_TILES.STELLA_BLUE2,
--     ['WORLD_TILES.STELLA_XINGKONG'] = WORLD_TILES.STELLA_XINGKONG,
--     ['WORLD_TILES.STELLA_XUNYICAO'] = WORLD_TILES.STELLA_XUNYICAO,
-- }


-- local modinfo_island_size = GetModConfigData('stella_island_size')                     --地形大小
-- local modinfo_island_base = GetModConfigData('stella_island_base')                     --地形地皮
-- local stella_island_base = stella_tiles[modinfo_island_base] or WORLD_TILES.SHELLBEACH --真实地形地皮
-- local precious = GetModConfigData('stella_island_precious')                            --珍惜资源数量
-- local resources = GetModConfigData('stella_island_resources')                          --普通资源数量
-- local modinfo_static_island = GetModConfigData('stella_static_island')                 --预设岛屿

-- if modinfo_static_island then
-- Layouts["stella_land_1"] = StaticLayout.Get("map/static_layouts/stella_land_" .. modinfo_static_island,
--     {
--         start_mask = PLACE_MASK.IGNORE_IMPASSABLE_BARREN_RESERVED,
--         fill_mask = PLACE_MASK.IGNORE_IMPASSABLE_BARREN_RESERVED,
--         layout_position = LAYOUT_POSITION.CENTER,
--         disable_transform = true,
--     }
-- )
-- AddLevelPreInitAny(function(level)
--     if level.location == "forest" then
--         if level.ocean_prefill_setpieces ~= nil then
--             level.ocean_prefill_setpieces["stella_land_1"] = 1
--         end
--     end
-- end)
-- else



-- --地形
-- AddRoom("STELLA_LAND", {
--     colour = { r = .8, g = 1, b = .8, a = .50 },
--     value = stella_island_base or WORLD_TILES.SHELLBEACH,     -- 地皮
--     tags = { "RoadPoison" },
--     contents = {
--         countprefabs = {
--             oceantree = 1,                 -- 疙瘩树
--             stella_wisteria = 1,           -- 紫藤树
--             pond_cave = 2,                 -- 小池塘
--             oasislake = 1,                 -- 湖泊
--             researchlab3 = 1,              -- 暗影操控仪
--             stella_maodian = 1,            -- 锚点
--             stella_cookpot = 2,            -- 电饭煲
--             gezhixing_fountain = 1,        -- 鸽之喷泉
--             gezhixing_chester = 1,         -- 鸽子大秘宝
--             stella_wall_tigerpond = 1,     -- 温泉
--         },
--     }
-- })

-- AddRoom("STELLA_LAND_1", {
--     colour = { r = .8, g = 1, b = .8, a = .50 },
--     value = stella_island_base or WORLD_TILES.SHELLBEACH,
--     tags = { "RoadPoison" },
--     contents = {
--         countprefabs = {
--             bananabush       = function() return math.random(0, precious) end or 0,     -- 香蕉丛
--             pighouse         = function() return math.random(0, precious) end or 0,     -- 猪屋
--             mandrake_planted = function() return math.random(0, precious) end or 0,     -- 曼德拉草
--             stella_coffee    = function() return math.random(0, precious) end or 0,     -- 咖啡丛
--         },
--         distributepercent = resources or 0,
--         distributeprefabs = {
--             grass   = 0.4,
--             sapling = 0.4,
--             reeds   = 0.1,
--             flint   = 0.08,
--             rock    = 0.02,
--         },
--     }
-- })
-- --添加task
-- AddTask("stella task",
--     {
--         locks = LOCKS.NONE,
--         keys_given = KEYS.NONE,
--         region_id = modinfo_island or "island",
--         entrance_room = "STELLA_LAND",
--         room_choices = {
--             ["STELLA_LAND_1"] = modinfo_island_size or 9,
--         },
--         room_choices_special = nil,
--         room_bg = stella_island_base or WORLD_TILES.SHELLBEACH,
--         background_room = "STELLA_LAND_1",
--         cove_room_chance = 0,
--         cove_room_max_edges = 1,
--         colour = { r = 1, g = 1, b = 0, a = 1 },
--         crosslink_factor = modinfo_island_size * 3,
--         make_loop = nil,
--     })
-- --插入地形
-- AddTaskSetPreInit("default", function(taskset)
--     if taskset.tasks then
--         table.insert(taskset.tasks, "stella task")
--     end
-- end)
-- end
