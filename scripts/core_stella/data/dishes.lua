---@diagnostic disable: undefined-field, inject-field
---@diagnostic disable: lowercase-global, undefined-global, trailing-space

---@type data_dish
local dishes = {} -- 键为料理名的料理定义表

-- 我只是一个例子,请把我注释掉
-- dishes.lan_m_chips = {
--     test = function(cooker, names, tags) -- 料理的测试函数，条件进行数值比较前必须判空
--         return ((names.potato or 0) + (names.potato_cooked or 0)) == 3 and (names.butter or 0) == 1
--     end,
--     weight = 10, -- 食谱权重
--     priority = 99, -- @Runar: 料理优先级，严格的测试函数配合设定合理的料理优先级才能铸就好的料理。无端99还条件简单的无疑是给自己和其他模组添麻烦
--     foodtype = FOODTYPE.VEGGIE, -- 食物类型
--     perishtime = 7, --腐烂时间/天
--     hunger = 20,
--     sanity = 1,
--     health = 1,
--     cooktime = 5, -- 烹饪时间/s
--     floater = {'med', nil, 0.55}, -- 设置料理漂浮水面的数据
--     potlevel = "low", -- 动画在烹饪锅的位置高低,建议一个mod中所有料理固定一个值
--     -- prefabs = {}, -- 该料理被注册为预制物之前需要先加载的预制物
--     -- tags = { "honeyed" }, -- 将被添加到预制物的tags
--     -- oneat_desc = "juice!", -- 烹饪指南中会显示的描述语
--     oneatenfn = function(inst, eater) -- 食用后执行的函数，在此实现buff
--         -- eater:AddDebuff("buff_electricattack", "buff_electricattack")
--     end,
--     -- card_def = {ingredient = {{ "potato", 3 }, { "butter", 1 }}}, -- 将生成对应的食谱卡
--     -- imagename = "lan_m_chips", -- 贴图,不写则用prefab名
--     -- atlasname = "images/inventoryimages/lan_m_chips.xml", -- 图集,不写则用inventoryimages
--     -- cookbook_tex = "lan_m_chips_cookbook", -- 烹饪指南中显示的图片名,不写则用prefab名
--     -- cookbook_atlas = "images/inventoryimages/lan_m_chips_cookbook.xml", -- 烹饪指南中显示的图片图集,不写则用inventoryimages

--     lan = {
--         -- noedible = true,
--         -- nostackable = true,
--         -- nospiced = true,
--     },


--     -- isMasterfood = true, -- 是否大厨料理
--     -- maxstacksize = 40, -- 最大堆叠数量 不清楚的童鞋不要填这一项
--     -- onperishreplacement = nil, -- 腐烂产物，默认为腐烂物
--     -- perishfn = nil, -- 腐烂时的回调函数

-- }

dishes.stella_juice = {
    test = function(cooker, names, tags)
        -- 需要2个berries和1个ice，不能有meat
        return ((names.berries or 0) + (names.berries_cooked or 0)) >= 2
            and (names.ice or 0) >= 1
            and (tags.meat or 0) == 0
    end,
    weight = 5,
    priority = 30,
    foodtype = FOODTYPE.GOODIES,
    perishtime = 15,
    hunger = 10,
    sanity = 30,
    health = 15,
    cooktime = 15,
    floater = { 'med', nil, 0.55 },
    potlevel = "low",
    oneatenfn = function(inst, eater)
        eater:AddDebuff("stella_juice", "buff_stella_juice")
        if eater and eater.components.stella_corelia then
            eater.components.stella_corelia:DoDelta(50)
        end
    end,
    oneat_desc = "清爽果汁，饮用后短时间内移动速度提升。",
    lan = {},
}

dishes.stella_chocolate = {
    test = function(cooker, names, tags)
        -- 需要2个蜂蜜（honey），不能有肉，至少一个冰
        return (names.honey or 0) >= 2
            and (names.ice or 0) >= 1
            and (tags.meat or 0) == 0
    end,
    weight = 5,
    priority = 30,
    foodtype = FOODTYPE.GOODIES,
    perishtime = 10,
    hunger = 50,
    sanity = 25,
    health = 5,
    cooktime = 10,
    floater = { 'med', nil, 0.55 },
    potlevel = "low",
    oneatenfn = function(inst, eater)
        eater:AddDebuff("stella_chocolate", "buff_stella_chocolate")
        if eater and eater.components.stella_corelia then
            eater.components.stella_corelia:DoDelta(50)
        end
    end,
    oneat_desc = "甜蜜巧克力，短时间内提升精神恢复。",
    lan = {},
}

dishes.stella_cupcake = {
    test = function(cooker, names, tags)
        -- 需要1个黄油（butter），1个蛋（egg），1个浆果（berries或berries_cooked）1个冰（ice），不能有肉
        return (names.butter or 0) == 1
            and (names.bird_egg or 0) == 1
            and (names.berries or 0) == 1
            and (names.ice or 0) == 1
    end,
    weight = 5,
    priority = 99,
    foodtype = FOODTYPE.GOODIES,
    perishtime = 8,
    hunger = 30,
    sanity = 15,
    health = 10,
    cooktime = 8,
    floater = { 'med', nil, 0.55 },
    potlevel = "low",
    oneatenfn = function(inst, eater)
        eater:AddDebuff("stella_cupcake", "buff_stella_cupcake")
        if eater and eater.components.stella_corelia then
            eater.components.stella_corelia:DoDelta(50)
        end
    end,
    oneat_desc = "可爱小蛋糕，短时间内提升防御。",
    lan = {},
}

dishes.stella_nuggets = {
    test = function(cooker, names, tags)
        -- 需要2个鸟腿（drumstick），1个肉（meat），不能有鱼
        return (names.drumstick or 0) == 2
            and (names.meat or 0) == 1
            and (names.bird_egg or 0) == 1
            and (tags.fish or 0) == 0
    end,
    weight = 5,
    priority = 70,
    foodtype = FOODTYPE.GOODIES,
    perishtime = 12,
    hunger = 75,
    sanity = 5,
    health = 10,
    cooktime = 12,
    floater = { 'med', nil, 0.55 },
    potlevel = "low",
    oneatenfn = function(inst, eater)
        eater:AddDebuff("stella_nuggets", "buff_stella_nuggets")
        if eater and eater.components.stella_corelia then
            eater.components.stella_corelia:DoDelta(50)
        end
    end,
    oneat_desc = "香脆炸鸡块，短时间内提升攻击力。",
    lan = {},
}

dishes.stella_cc_coffee = {
    --材料：咖啡果x2，橙子x1，冰块x1
    test = function(cooker, names, tags)
        return (names.stella_coffee_fruit or 0) == 2
            and (names.fx_stella_orange or 0) == 1
            and (names.ice or 0) == 1
    end,
    weight = 10,
    priority = 99,
    foodtype = FOODTYPE.GOODIES,
    perishtime = 25,
    hunger = 15,
    sanity = 55,
    health = 20,
    cooktime = 60,
    floater = { 'med', nil, 0.55 },
    potlevel = "low",
    oneatenfn = function(inst, eater)
        eater:AddDebuff("stella_cc_coffee", "buff_stella_cc_coffee")
        if eater and eater.components.stella_corelia then
            eater.components.stella_corelia:DoDelta(50)
        end
    end,
    oneat_desc = "橙c美式，精神百倍。",
    lan = {},
}


dishes.stella_orange_cake = {
    --材料：橙子x2，黄油x1，蜂王浆x1
    test = function(cooker, names, tags)
        return
            (names.fx_stella_orange or 0) == 2
            and (names.butter or 0) == 1
            and (names.royal_jelly or 0) == 1
    end,
    weight = 10,
    priority = 99,
    foodtype = FOODTYPE.GOODIES,
    perishtime = 300,
    hunger = 999,
    sanity = 999,
    health = 999,
    cooktime = 15,
    floater = { 'med', nil, 0.55 },
    potlevel = "low",
    oneatenfn = function(inst, eater)
        if eater and eater.components.stella_corelia then
            eater.components.stella_corelia:DoDelta(50)
        end
    end,
    oneat_desc = "橙香蛋糕，心情愉悦。",
    lan = {},
}

dishes.stella_rose_cake = {
    --材料：夜蔷薇x2，黄油x1
    test = function(cooker, names, tags)
        return
            (names.stella_rose_flower or 0) >= 2
            and (names.butter or 0) == 1
    end,
    weight = 10,
    priority = 99,
    foodtype = FOODTYPE.GOODIES,
    perishtime = 300,
    hunger = 60,
    sanity = 30,
    health = 30,
    cooktime = 15,
    floater = { 'med', nil, 0.55 },
    potlevel = "low",
    oneatenfn = function(inst, eater)
        if eater and eater.components.stella_corelia then
            eater.components.stella_corelia:DoDelta(50)
        end
    end,
    oneat_desc = "夜蔷薇蛋糕，心情愉悦。",
    lan = {},
}

dishes.stella_rose_juice = {
    --材料：夜蔷薇x1，冰块x2
    test = function(cooker, names, tags)
        return
            (names.stella_rose_flower or 0) >= 1
            and (names.ice or 0) >= 2
            and (tags.veggie or 0) == 0
            and (tags.fruit or 0) >= 1
    end,
    weight = 10,
    priority = 99,
    foodtype = FOODTYPE.GOODIES,
    perishtime = 300,
    hunger = 10,
    sanity = 30,
    health = 40,
    cooktime = 15,
    floater = { 'med', nil, 0.55 },
    potlevel = "low",
    oneatenfn = function(inst, eater)
        if eater and eater.components.stella_corelia then
            eater.components.stella_corelia:DoDelta(50)
        end
    end,
    oneat_desc = "夜蔷薇汁，心情愉悦。",
    lan = {},
}

dishes.stella_rose_tea = {
    --材料：夜蔷薇x1，冰块x
    test = function(cooker, names, tags)
        return
            (names.stella_rose_flower or 0) >= 1
            and (names.ice or 0) >= 1
            and (tags.veggie or 0) == 0
            and (tags.meat or 0) == 0
            and (tags.fish or 0) == 0
    end,
    weight = 10,
    priority = 30,
    foodtype = FOODTYPE.GOODIES,
    perishtime = 300,
    hunger = 5,
    sanity = 60,
    health = 15,
    cooktime = 15,
    floater = { 'med', nil, 0.55 },
    potlevel = "low",
    oneatenfn = function(inst, eater)
        if eater and eater.components.stella_corelia then
            eater.components.stella_corelia:DoDelta(50)
        end
    end,
    oneat_desc = "夜蔷薇茶，心情愉悦。",
    lan = {},
}



-- -- 酒坯
-- dishes.stella_wineyeast = {
--     test = function(cooker, names, tags)
--         -- 玉米x1，大米x1，米曲x1，小麦x1
--         return (names.corn or 0) == 1
--             and (names.stella_rice or 0) == 1
--             and (names.stella_wineyeast or 0) == 1
--             and (names.stella_wheat or 0) == 1
--     end,
--     weight = 5,
--     priority = 100,
--     foodtype = FOODTYPE.VEGGIE,
--     perishtime = 20,
--     hunger = 5,
--     sanity = 0,
--     health = 0,
--     cooktime = 1200 / 40,
--     floater = { 'med', nil, 0.55 },
--     potlevel = "low",
--     oneat_desc = "酿酒原料，可用于制作各类酒。",
--     stella_wine = true,
--     lan = {},
-- }

-- -- 秋香杂果酿
-- dishes.stella_autumnwine = {
--     test = function(cooker, names, tags)
--         return (names.stella_wineyeast or 0) == 1
--             and (names.birchnut or 0) == 2
--             and ((names.berries or 0) + (names.berries_cooked or 0)) == 1
--     end,
--     weight = 5,
--     priority = 100,
--     foodtype = FOODTYPE.VEGGIE,
--     perishtime = 20,
--     hunger = 20,
--     sanity = 10,
--     health = 5,
--     cooktime = 1200 / 40,
--     floater = { 'med', nil, 0.55 },
--     potlevel = "low",
--     oneat_desc = "秋香杂果酿，果香浓郁。",
--     stella_wine = true,
--     lan = {},
-- }

-- -- 翡翠之春
-- dishes.stella_springwine = {
--     test = function(cooker, names, tags)
--         return (names.stella_wineyeast or 0) == 1
--             and (names.honey or 0) == 2
--             and (names.carrot or 0) == 1
--     end,
--     weight = 5,
--     priority = 100,
--     foodtype = FOODTYPE.VEGGIE,
--     perishtime = 20,
--     hunger = 20,
--     sanity = 15,
--     health = 5,
--     cooktime = 1200 / 40,
--     floater = { 'med', nil, 0.55 },
--     potlevel = "low",
--     oneat_desc = "翡翠之春，清新甘甜。",
--     stella_wine = true,
--     lan = {},
-- }

-- -- 远古蜜酿
-- dishes.stella_ancientwine = {
--     test = function(cooker, names, tags)
--         return (names.stella_wineyeast or 0) == 1
--             and (names.dust or 0) == 1
--             and (names.honey or 0) == 2
--     end,
--     weight = 5,
--     priority = 100,
--     foodtype = FOODTYPE.VEGGIE,
--     perishtime = 20,
--     hunger = 25,
--     sanity = 20,
--     health = 10,
--     cooktime = 1200 / 40,
--     floater = { 'med', nil, 0.55 },
--     potlevel = "low",
--     oneat_desc = "远古蜜酿，神秘醇厚。",
--     stella_wine = true,
--     lan = {},
-- }

-- -- 独眼威士忌
-- dishes.stella_deerwhisky = {
--     test = function(cooker, names, tags)
--         return (names.stella_wineyeast or 0) == 1
--             and (names.deerclops_eyeball or 0) == 1
--             and (names.ice or 0) == 2
--     end,
--     weight = 5,
--     priority = 100,
--     foodtype = FOODTYPE.MEAT,
--     perishtime = 20,
--     hunger = 30,
--     sanity = 25,
--     health = 15,
--     cooktime = 1200 / 40,
--     floater = { 'med', nil, 0.55 },
--     potlevel = "low",
--     oneat_desc = "独眼威士忌，强劲烈酒。",
--     stella_wine = true,
--     lan = {},
-- }

-- -- 火龙之颚
-- dishes.stella_dragonwine = {
--     test = function(cooker, names, tags)
--         local meat_count = (names.meat or 0) + (names.largemeat or 0) + (names.smallmeat or 0) + (names.drumstick or 0)
--         return (names.stella_wineyeast or 0) == 1
--             and (names.dragon_scales or 0) == 1
--             and meat_count == 1
--             and (names.dragonfruit or 0) == 1
--     end,
--     weight = 5,
--     priority = 100,
--     foodtype = FOODTYPE.MEAT,
--     perishtime = 20,
--     hunger = 35,
--     sanity = 10,
--     health = 20,
--     cooktime = 1200 / 40,
--     floater = { 'med', nil, 0.55 },
--     potlevel = "low",
--     oneat_desc = "火龙之颚，辛辣刺激。",
--     stella_wine = true,
--     lan = {},
-- }

-- -- 幽暗之穴
-- dishes.stella_cavewine = {
--     test = function(cooker, names, tags)
--         local cond1 = (names.stella_wineyeast or 0) == 1
--             and (names.lightbulb or 0) == 1
--             and (names.glowberry or 0) == 2
--         local cond2 = (names.stella_wineyeast or 0) == 1
--             and (names.lightbulb_small or 0) == 2
--             and (names.glowberry or 0) == 1
--         return cond1 or cond2
--     end,
--     weight = 5,
--     priority = 100,
--     foodtype = FOODTYPE.VEGGIE,
--     perishtime = 20,
--     hunger = 20,
--     sanity = 20,
--     health = 10,
--     cooktime = 1200 / 40,
--     floater = { 'med', nil, 0.55 },
--     potlevel = "low",
--     oneat_desc = "幽暗之穴，神秘荧光。",
--     stella_wine = true,
--     lan = {},
-- }

-- -- 水晶朗姆酒
-- dishes.stella_rumwine = {
--     test = function(cooker, names, tags)
--         return (names.stella_wineyeast or 0) == 1
--             and (names.fig or 0) == 2
--             and (names.honey or 0) == 1
--     end,
--     weight = 5,
--     priority = 100,
--     foodtype = FOODTYPE.VEGGIE,
--     perishtime = 20,
--     hunger = 25,
--     sanity = 15,
--     health = 10,
--     cooktime = 1200 / 40,
--     floater = { 'med', nil, 0.55 },
--     potlevel = "low",
--     oneat_desc = "水晶朗姆酒，清甜爽口。",
--     stella_wine = true,
--     lan = {},
-- }

-- -- 可怖尖牙
-- dishes.stella_fangwine = {
--     test = function(cooker, names, tags)
--         return (names.stella_wineyeast or 0) == 1
--             and ((names.monstermeat or 0) + (names.monstermeat_cooked or 0)) == 2
--             and (names.houndstooth or 0) == 1
--     end,
--     weight = 5,
--     priority = 100,
--     foodtype = FOODTYPE.MEAT,
--     perishtime = 20,
--     hunger = 30,
--     sanity = -10,
--     health = 5,
--     cooktime = 1200 / 40,
--     floater = { 'med', nil, 0.55 },
--     potlevel = "low",
--     oneat_desc = "可怖尖牙，危险之酒。",
--     stella_wine = true,
--     lan = {},
-- }

-- -- 蛋奶酒
-- dishes.stella_eggnog = {
--     test = function(cooker, names, tags)
--         local cond1 = (names.stella_wineyeast or 0) == 1
--             and (names.milk_white or 0) == 1
--             and (names.bird_egg or 0) == 2
--         local cond2 = (names.stella_wineyeast or 0) == 1
--             and (names.goatmilk or 0) == 1
--             and (names.bird_egg or 0) == 2
--         return cond1 or cond2
--     end,
--     weight = 5,
--     priority = 100,
--     foodtype = FOODTYPE.VEGGIE,
--     perishtime = 20,
--     hunger = 25,
--     sanity = 20,
--     health = 15,
--     cooktime = 1200 / 40,
--     floater = { 'med', nil, 0.55 },
--     potlevel = "low",
--     oneat_desc = "蛋奶酒，香浓顺滑。",
--     stella_wine = true,
--     lan = {},
-- }























for k, v in pairs(dishes) do
    v.name = k                   -- 设置料理名
    v.basename = k               -- 设置调味料理基础名
    v.weight = v.weight or 1     -- 设置料理权重
    v.priority = v.priority or 0 -- 设置料理优先级
    v.perishtime = (v.perishtime or 3) * 480
    v.cooktime = (v.cooktime or 15) / 40
    v.potlevel = v.potlevel or 'low'                                                  -- 贴图相对位置
    v.overridebuild = v.overridebuild or
        k                                                                             -- 设置料理锅上动画（贴图）所在的build压缩包（有时build名不一定为压缩包名）
    v.floater = v.floater or { "small", .05, .7 }                                     -- 设置料理漂浮数据
    v.mod_stella = true                                                               -- 确定为模组料理便于本模组内进行调味处理，换个名也可
    v.cookbook_tex = (v.cookbook_tex or k) .. '.tex'                                  -- 烹饪指南tex名，不设置则为prefab名
    v.cookbook_atlas = v.cookbook_atlas or ("images/inventoryimages/" .. k .. ".xml") -- 烹饪指南图集
    -- v.cookbook_catogory = "mod" -- 料理在烹饪指南中所处的目录。后续定义中被确认为模组料理，写了大概率不生效
    v.imagename = v.imagename or k                                                    -- 用于prefab中设置贴图名
    v.atlasname = v.atlasname or ("images/inventoryimages/" .. k .. ".xml")           -- 用于指定库存贴图图集
    v.oneat_desc = v.oneat_desc or STRINGS.NAMES[string.upper(k)] or k                -- 添加描述

    v.stella_wine = v.stella_wine or false                                            -- 是否酒类料理

    v.lan = v.lan or {}
    v.lan.noedible = v.lan.noedible or false
    v.lan.nostackable = v.lan.nostackable or false
    v.lan.noperishable = v.lan.noperishable or false
    v.lan.nospiced = v.lan.nospiced or false
end

return dishes
