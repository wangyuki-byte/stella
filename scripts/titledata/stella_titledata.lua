local TitleData = {
    {
        key = "星粉", -- 自定义名称 这个不需要关心 当作数据表的标记吧
        title_name = "STELLA_PINK", --地皮名称
        land = "LAND",
        texture = "carpet", -- 边缘纹理 没有 就用原版 牛毛地毯 carpet 棋盘 blocky 岩石 rocky
        noise_texture = "stella_pink_noise_texture", -- 地皮纹理 levels/texture 的tex名称
        -- 地皮行走声音
        runsound = "dontstarve/movement/run_marble",
        walksound = "dontstarve/movement/walk_marble",
        snowsound = "dontstarve/movement/run_ice",
        mudsound = "dontstarve/movement/run_mud",
        -- flashpoint_modifier = 1.5,                  -- 易燃系数 默认1 这个是乘法  已经弃用
        no_fire_spread = true,                            -- 阻止火焰蔓延
        flooring = true,                                  -- 标记为true则上面不能生长植物
        hard = false,                                     -- 标记为true则上面不可种植植物
        roadways = true,                                  -- 标记为true则玩家在上面可以加速，类似于卵石路
        cannotbedug = nil,                                -- 标记为true则不能挖掉
        mini_name = "map_edge",                           -- 懒得管就这里默认
        mini_noise_texture = "stella_pink_noise_texture", -- 小地图图片 地图上面显示的区块颜色
        product = "stella_pink",                          -- 掉落物的代码 配方要跟 turf_在前面
        product_anim = "stella_pink",                     -- idle状态的动画名称
        product_bank_build = "stella_pink",               -- 动画包的build和bank
        -- product_pickupsound = "vegetation_grassy",  -- 地皮被捡起来的声音 或许
    },

    {
        key = "蓝", -- 自定义名称 这个不需要关心 当作数据表的标记吧
        title_name = "STELLA_BLUE", --地皮名称
        land = "LAND",
        texture = "carpet", -- 边缘纹理 没有 就用原版 牛毛地毯 carpet 棋盘 blocky 岩石 rocky
        noise_texture = "stella_blue_noise_texture", -- 地皮纹理 levels/texture 的tex名称
        -- 地皮行走声音
        runsound = "dontstarve/movement/run_marble",
        walksound = "dontstarve/movement/walk_marble",
        snowsound = "dontstarve/movement/run_ice",
        mudsound = "dontstarve/movement/run_mud",
        -- flashpoint_modifier = 1.5,                  -- 易燃系数 默认1 这个是乘法  已经弃用
        no_fire_spread = true,                            -- 阻止火焰蔓延
        flooring = true,                                  -- 标记为true则上面不能生长植物
        hard = false,                                     -- 标记为true则上面不可种植植物
        roadways = true,                                  -- 标记为true则玩家在上面可以加速，类似于卵石路
        cannotbedug = nil,                                -- 标记为true则不能挖掉
        mini_name = "map_edge",                           -- 懒得管就这里默认
        mini_noise_texture = "stella_blue_noise_texture", -- 小地图图片 地图上面显示的区块颜色
        product = "stella_blue",                          -- 掉落物的代码 配方要跟 turf_在前面
        product_anim = "stella_blue",                     -- idle状态的动画名称
        product_bank_build = "stella_blue",               -- 动画包的build和bank
        -- product_pickupsound = "vegetation_grassy",  -- 地皮被捡起来的声音 或许
    },

    {
        key = "自然绿", -- 自定义名称 这个不需要关心 当作数据表的标记吧
        title_name = "STELLA_GREEN", --地皮名称
        land = "LAND",
        texture = "carpet", -- 边缘纹理 没有 就用原版 牛毛地毯 carpet 棋盘 blocky 岩石 rocky
        noise_texture = "stella_green_noise_texture", -- 地皮纹理 levels/texture 的tex名称
        -- 地皮行走声音
        runsound = "dontstarve/movement/run_marble",
        walksound = "dontstarve/movement/walk_marble",
        snowsound = "dontstarve/movement/run_ice",
        mudsound = "dontstarve/movement/run_mud",
        -- flashpoint_modifier = 1.5,                  -- 易燃系数 默认1 这个是乘法  已经弃用
        no_fire_spread = true,                             -- 阻止火焰蔓延
        flooring = true,                                   -- 标记为true则上面不能生长植物
        hard = false,                                      -- 标记为true则上面不可种植植物
        roadways = true,                                   -- 标记为true则玩家在上面可以加速，类似于卵石路
        cannotbedug = nil,                                 -- 标记为true则不能挖掉
        mini_name = "map_edge",                            -- 懒得管就这里默认
        mini_noise_texture = "stella_green_noise_texture", -- 小地图图片 地图上面显示的区块颜色
        product = "stella_green",                          -- 掉落物的代码 配方要跟 turf_在前面
        product_anim = "stella_green",                     -- idle状态的动画名称
        product_bank_build = "stella_green",               -- 动画包的build和bank
        -- product_pickupsound = "vegetation_grassy",  -- 地皮被捡起来的声音 或许
    },

    {
        key = "橘色", -- 自定义名称 这个不需要关心 当作数据表的标记吧
        title_name = "STELLA_ORANGE", --地皮名称
        land = "LAND",
        texture = "carpet", -- 边缘纹理 没有 就用原版 牛毛地毯 carpet 棋盘 blocky 岩石 rocky
        noise_texture = "stella_orange_noise_texture", -- 地皮纹理 levels/texture 的tex名称
        -- 地皮行走声音
        runsound = "dontstarve/movement/run_marble",
        walksound = "dontstarve/movement/walk_marble",
        snowsound = "dontstarve/movement/run_ice",
        mudsound = "dontstarve/movement/run_mud",
        -- flashpoint_modifier = 1.5,                  -- 易燃系数 默认1 这个是乘法  已经弃用
        no_fire_spread = true,                              -- 阻止火焰蔓延
        flooring = true,                                    -- 标记为true则上面不能生长植物
        hard = false,                                       -- 标记为true则上面不可种植植物
        roadways = true,                                    -- 标记为true则玩家在上面可以加速，类似于卵石路
        cannotbedug = nil,                                  -- 标记为true则不能挖掉
        mini_name = "map_edge",                             -- 懒得管就这里默认
        mini_noise_texture = "stella_orange_noise_texture", -- 小地图图片 地图上面显示的区块颜色
        product = "stella_orange",                          -- 掉落物的代码 配方要跟 turf_在前面
        product_anim = "stella_orange",                     -- idle状态的动画名称
        product_bank_build = "stella_orange",               -- 动画包的build和bank
        -- product_pickupsound = "vegetation_grassy",  -- 地皮被捡起来的声音 或许
    },

    {
        key = "紫色", -- 自定义名称 这个不需要关心 当作数据表的标记吧
        title_name = "STELLA_PURPLE", --地皮名称
        land = "LAND",
        texture = "carpet", -- 边缘纹理 没有 就用原版 牛毛地毯 carpet 棋盘 blocky 岩石 rocky
        noise_texture = "stella_purple_noise_texture", -- 地皮纹理 levels/texture 的tex名称
        -- 地皮行走声音
        runsound = "dontstarve/movement/run_marble",
        walksound = "dontstarve/movement/walk_marble",
        snowsound = "dontstarve/movement/run_ice",
        mudsound = "dontstarve/movement/run_mud",
        -- flashpoint_modifier = 1.5,                  -- 易燃系数 默认1 这个是乘法  已经弃用
        no_fire_spread = true,                              -- 阻止火焰蔓延
        flooring = true,                                    -- 标记为true则上面不能生长植物
        hard = false,                                       -- 标记为true则上面不可种植植物
        roadways = true,                                    -- 标记为true则玩家在上面可以加速，类似于卵石路
        cannotbedug = nil,                                  -- 标记为true则不能挖掉
        mini_name = "map_edge",                             -- 懒得管就这里默认
        mini_noise_texture = "stella_purple_noise_texture", -- 小地图图片 地图上面显示的区块颜色
        product = "stella_purple",                          -- 掉落物的代码 配方要跟 turf_在前面
        product_anim = "stella_purple",                     -- idle状态的动画名称
        product_bank_build = "stella_purple",               -- 动画包的build和bank
        -- product_pickupsound = "vegetation_grassy",  -- 地皮被捡起来的声音 或许
    },

    {
        key = "蓝色2", -- 自定义名称 这个不需要关心 当作数据表的标记吧
        title_name = "STELLA_BLUE2", --地皮名称
        land = "LAND",
        texture = "carpet", -- 边缘纹理 没有 就用原版 牛毛地毯 carpet 棋盘 blocky 岩石 rocky
        noise_texture = "stella_blue2_noise_texture", -- 地皮纹理 levels/texture 的tex名称
        -- 地皮行走声音
        runsound = "dontstarve/movement/run_marble",
        walksound = "dontstarve/movement/walk_marble",
        snowsound = "dontstarve/movement/run_ice",
        mudsound = "dontstarve/movement/run_mud",
        -- flashpoint_modifier = 1.5,                  -- 易燃系数 默认1 这个是乘法  已经弃用
        no_fire_spread = true,                             -- 阻止火焰蔓延
        flooring = true,                                   -- 标记为true则上面不能生长植物
        hard = false,                                      -- 标记为true则上面不可种植植物
        roadways = true,                                   -- 标记为true则玩家在上面可以加速，类似于卵石路
        cannotbedug = nil,                                 -- 标记为true则不能挖掉
        mini_name = "map_edge",                            -- 懒得管就这里默认
        mini_noise_texture = "stella_blue2_noise_texture", -- 小地图图片 地图上面显示的区块颜色
        product = "stella_blue2",                          -- 掉落物的代码 配方要跟 turf_在前面
        product_anim = "stella_blue2",                     -- idle状态的动画名称
        product_bank_build = "stella_blue2",               -- 动画包的build和bank
        -- product_pickupsound = "vegetation_grassy",  -- 地皮被捡起来的声音 或许
    },


    {
        key = "星空", -- 自定义名称 这个不需要关心 当作数据表的标记吧
        title_name = "STELLA_XINGKONG", --地皮名称
        land = "LAND",
        texture = "carpet", -- 边缘纹理 没有 就用原版 牛毛地毯 carpet 棋盘 blocky 岩石 rocky
        noise_texture = "stella_xingkong_noise_texture", -- 地皮纹理 levels/texture 的tex名称
        -- 地皮行走声音
        runsound = "dontstarve/movement/run_marble",
        walksound = "dontstarve/movement/walk_marble",
        snowsound = "dontstarve/movement/run_ice",
        mudsound = "dontstarve/movement/run_mud",
        -- flashpoint_modifier = 1.5,                  -- 易燃系数 默认1 这个是乘法  已经弃用
        no_fire_spread = true,                                -- 阻止火焰蔓延
        flooring = true,                                      -- 标记为true则上面不能生长植物
        hard = false,                                         -- 标记为true则上面不可种植植物
        roadways = true,                                      -- 标记为true则玩家在上面可以加速，类似于卵石路
        cannotbedug = nil,                                    -- 标记为true则不能挖掉
        mini_name = "map_edge",                               -- 懒得管就这里默认
        mini_noise_texture = "stella_xingkong_noise_texture", -- 小地图图片 地图上面显示的区块颜色
        product = "stella_xingkong",                          -- 掉落物的代码 配方要跟 turf_在前面
        product_anim = "anim_haian",                          -- idle状态的动画名称
        product_bank_build = "wanyuan_turf",                  -- 动画包的build和bank
        -- product_pickupsound = "vegetation_grassy",  -- 地皮被捡起来的声音 或许
    },

    {
        key = "薰衣草", -- 自定义名称 这个不需要关心 当作数据表的标记吧
        title_name = "STELLA_XUNYICAO", --地皮名称
        land = "LAND",
        texture = "carpet", -- 边缘纹理 没有 就用原版 牛毛地毯 carpet 棋盘 blocky 岩石 rocky
        noise_texture = "stella_xunyicao_noise_texture", -- 地皮纹理 levels/texture 的tex名称
        -- 地皮行走声音
        runsound = "dontstarve/movement/run_marble",
        walksound = "dontstarve/movement/walk_marble",
        snowsound = "dontstarve/movement/run_ice",
        mudsound = "dontstarve/movement/run_mud",
        -- flashpoint_modifier = 1.5,                  -- 易燃系数 默认1 这个是乘法  已经弃用
        no_fire_spread = true,                                -- 阻止火焰蔓延
        flooring = true,                                      -- 标记为true则上面不能生长植物
        hard = false,                                         -- 标记为true则上面不可种植植物
        roadways = true,                                      -- 标记为true则玩家在上面可以加速，类似于卵石路
        cannotbedug = nil,                                    -- 标记为true则不能挖掉
        mini_name = "map_edge",                               -- 懒得管就这里默认
        mini_noise_texture = "stella_xunyicao_noise_texture", -- 小地图图片 地图上面显示的区块颜色
        product = "stella_xunyicao",                          -- 掉落物的代码 配方要跟 turf_在前面
        product_anim = "anim_xunyicao",                       -- idle状态的动画名称
        product_bank_build = "wanyuan_turf",                  -- 动画包的build和bank
        -- product_pickupsound = "vegetation_grassy",  -- 地皮被捡起来的声音 或许
    },

}

return TitleData
