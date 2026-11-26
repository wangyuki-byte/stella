TUNING.MOD_STELLA = {
    ---@type table<PrefabID,{type: 'finiteuses'|'armor'|'fueled', repair_percent: table<PrefabID,number>, cantequip_whennodurability: boolean|nil, autounequip_whennodurability: boolean|nil}>
    REPAIR_COMMON = { -- 官方的三个组件的修理, finiteuses armor fueled, 给一堆物品时, 尽可能多的消耗物品来修理
        -- spear = {
        --     type = 'finiteuses', -- 组件ID
        --     repair_percent = { -- 键为物品prefabID, 值为修理百分比
        --         flint = .2,
        --     },
        --     cantequip_whennodurability = false, -- 是否在耐久用尽时不允许装备,如果你得物品在耐久耗尽时,就直接被移除了,这个就不用填了,只有在耐久用尽,要保留物品时才填这个
        --     autounequip_whennodurability = false, -- 是否在耐久用尽时自动卸下到库存中
        -- },
    },
    ATK_SPEED_ALT = 1, -- alt写的加攻速模块所用的参数,默认1,更改这个参数,来改变攻速

    badge = {
        stella_corelia = {
            max = 300,
            consume = 1, --增加1点能量
            per = 10,    --每10秒
        }
    },

    --偷取目标和获得物品
    STELLA_STEAL_TARGETS = {
        --生物
        hound = { --猎犬
            loot = {
                {
                    prefab = "houndstooth",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        firehound = { --火猎犬
            loot = {
                {
                    prefab = "houndstooth",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "redgem",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        icehound = { --冰猎犬
            loot = {
                {
                    prefab = "houndstooth",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "bluegem",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        mutatedhound = { --恐怖猎犬
            loot = {
                {
                    prefab = "houndstooth",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "purebrilliance",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        spider = { --蜘蛛
            loot = {
                {
                    prefab = "silk",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
                {
                    prefab = "spidergland",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        spider_water = { --水蜘蛛
            loot = {
                {
                    prefab = "silk",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
            }
        },
        spider_hider = { --洞穴蜘蛛
            loot = {
                {
                    prefab = "silk",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
                {
                    prefab = "spidergland",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        spider_warrior = { --蜘蛛战士
            loot = {
                {
                    prefab = "silk",
                    num = { { amount = 1, chance = 0.5 }, { amount = 2, chance = 0.5 } },
                },
                {
                    prefab = "spidergland",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        spider_dropper = { --穴居悬蛛
            loot = {
                {
                    prefab = "silk",
                    num = { { amount = 1, chance = 0.5 }, { amount = 2, chance = 0.5 } },
                },
                {
                    prefab = "spidergland",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        spider_healer = { --护士蜘蛛
            loot = {
                {
                    prefab = "silk",
                    num = { { amount = 1, chance = 0.5 }, { amount = 2, chance = 0.5 } },
                },
                {
                    prefab = "spidergland",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        spider_moon = { --破碎蜘蛛
            loot = {
                {
                    prefab = "silk",
                    num = { { amount = 1, chance = 0.5 }, { amount = 2, chance = 0.5 } },
                },
            }
        },
        bat = { --蝙蝠
            loot = {
                {
                    prefab = "batwing",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        bunnyman = { --兔人
            loot = {
                {
                    prefab = "carrot",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
                {
                    prefab = "manrabbit_tail",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        pigman = { --猪人
            loot = {
                {
                    prefab = "meat",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
                {
                    prefab = "pigskin",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        butterfly = { --蝴蝶
            loot = {
                {
                    prefab = "butter",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },

            }
        },
        lightninggoat = { --电羊
            loot = {
                {
                    prefab = "goatmilk",
                    num = { { amount = 0, chance = 0.4 }, { amount = 1, chance = 0.5 }, { amount = 2, chance = 0.1 } },
                },
                {
                    prefab = "lightninggoathorn",
                    num = { { amount = 0, chance = 0.6 }, { amount = 1, chance = 0.4 } },
                },
            }
        },
        catcoon = { --猫
            loot = {
                {
                    prefab = "coontail",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
                {
                    prefab = "butterfly",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        -- beefalo = { --牛
        --     loot = {
        --         {
        --             prefab = "beefalowool",
        --             num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.15 }, { amount = 4, chance = 0.05 } },
        --         },
        --         {
        --             prefab = "horn",
        --             num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
        --         },
        --     }
        -- },
        mole = { --鼹鼠
            loot = {
                {
                    prefab = "rocks",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "nitre",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },
                {
                    prefab = "flint",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },
                {
                    prefab = "goldnugget",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },
                {
                    prefab = "redgem",
                    num = { { amount = 0, chance = 0.95 }, { amount = 1, chance = 0.05 } },
                },
                {
                    prefab = "bluegem",
                    num = { { amount = 0, chance = 0.95 }, { amount = 1, chance = 0.05 } },
                },
                {
                    prefab = "purplegem",
                    num = { { amount = 0, chance = 0.95 }, { amount = 1, chance = 0.05 } },
                },
                {
                    prefab = "orangegem",
                    num = { { amount = 0, chance = 0.99 }, { amount = 1, chance = 0.01 } },
                },
                {
                    prefab = "greengem",
                    num = { { amount = 0, chance = 0.99 }, { amount = 1, chance = 0.01 } },
                },
                {
                    prefab = "yellowgem",
                    num = { { amount = 0, chance = 0.99 }, { amount = 1, chance = 0.01 } },
                },
            }
        },

        merm = { --鱼人
            loot = {
                {
                    prefab = "pondfish",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
                {
                    prefab = "froglegs",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        tallbird = { --高脚鸟
            loot = {
                {
                    prefab = "tallbirdegg",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        koalefant_summer = { --夏季考拉
            loot = {
                {
                    prefab = "meat",
                    num = { { amount = 1, chance = 0.5 }, { amount = 2, chance = 0.5 } },
                },
                {
                    prefab = "trunk_summer",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        koalefant_winter = { --冬季考拉
            loot = {
                {
                    prefab = "meat",
                    num = { { amount = 1, chance = 0.5 }, { amount = 2, chance = 0.5 } },
                },
                {
                    prefab = "trunk_winter",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        bee = { --蜜蜂
            loot = {
                {
                    prefab = "honey",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "stinger",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        penguin = { --企鹅
            loot = {
                {
                    prefab = "bird_egg",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
                {
                    prefab = "drumstick",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        tentacle = { --触手
            loot = {
                {
                    prefab = "tentaclespike",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        bishop = { --主教
            loot = {
                {
                    prefab = "gears",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "purplegem",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        bishop_nightmare = { --损坏的主教
            loot = {
                {
                    prefab = "gears",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "purplegem",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
                {
                    prefab = "trinket_6",
                    num = { { amount = 1, chance = 1 } },
                }
            }
        },
        shadow_bishop = { --暗影主教
            loot = {
                {
                    prefab = "gears",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "purplegem",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
                {
                    prefab = "shadowheart",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                }
            }
        },
        rook = { --战车
            loot = {
                {
                    prefab = "gears",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        rook_nightmare = { --损坏的战车
            loot = {
                {
                    prefab = "gears",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "trinket_6",
                    num = { { amount = 1, chance = 1 } },
                }
            }
        },
        shadow_rook = { --暗影战车
            loot = {
                {
                    prefab = "gears",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "shadowheart",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                }
            }
        },
        knight = { --骑士
            loot = {
                {
                    prefab = "gears",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        knight_nightmare = { --损坏的骑士
            loot = {
                {
                    prefab = "gears",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "trinket_6",
                    num = { { amount = 1, chance = 1 } },
                }
            }
        },
        shadow_knight = { --暗影骑士
            loot = {
                {
                    prefab = "gears",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "shadowheart",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                }
            }
        },
        worm = { --蠕虫
            loot = {
                {
                    prefab = "wormlight",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        spat = { --钢羊
            loot = {
                {
                    prefab = "steelwool",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        lureplant = { --食人花
            loot = {
                {
                    prefab = "plantmeat",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        frog = { --青蛙
            loot = {
                {
                    prefab = "froglegs",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        glommer = { --格罗姆
            loot = {
                {
                    prefab = "glommerfuel",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        perd = { --火鸡
            loot = {
                {
                    prefab = "berries",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
                {
                    prefab = "drumstick",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        gnarwail = { --一角鲸
            loot = {
                {
                    prefab = "gnarwail_horn",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
                {
                    prefab = "fishmeat",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
            }
        },
        killerbee = { --杀人蜂
            loot = {
                {
                    prefab = "honey",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
                {
                    prefab = "stinger",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        pigguard = { --猪卫兵
            loot = {
                {
                    prefab = "pigskin",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
                {
                    prefab = "meat",
                    num = { { amount = 1, chance = 0.5 }, { amount = 2, chance = 0.5 } },
                },
            }
        },
        walrus = { --海象
            loot = {
                {
                    prefab = "walrus_tusk",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
                {
                    prefab = "walrushat",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        pigking = { --猪王
            loot = {
                {
                    prefab = "goldnugget",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "pigskin",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        rocky = { --石虾
            loot = {
                {
                    prefab = "rocks",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        archive_centipede = { --档案馆蜈蚣
            loot = {
                {
                    prefab = "halloweenpotion_moon",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        grassgator = { --草鳄鱼
            loot = {
                {
                    prefab = "cutgrass",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "plantmeat",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
            }
        },
        powder_monkey = { --火药猴
            loot = {
                {
                    prefab = "cave_banana",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "gunpowder",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
                {
                    prefab = "bananabush",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
                {
                    prefab = "cursed_monkey_token",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        monkey = { --猴子
            loot = {
                {
                    prefab = "cave_banana",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "nightmarefuel",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        monkeyqueen = { --猴子女王
            loot = {
                {
                    prefab = "cave_banana",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "bananabush",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
                {
                    prefab = "dock_kit",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        lunarthrall_plant = { --亮茄
            loot = {
                {
                    prefab = "lunarplant_husk",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "purebrilliance",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        shadowthrall_horns_allegiance = { --刮擦
            loot = {
                {
                    prefab = "voidcloth",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
                {
                    prefab = "horrorfuel",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        shadowthrall_hands_allegiance = { --躁动
            loot = {
                {
                    prefab = "voidcloth",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
                {
                    prefab = "horrorfuel",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        shadowthrall_wings_allegiance = { --尖叫
            loot = {
                {
                    prefab = "voidcloth",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
                {
                    prefab = "horrorfuel",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },


        --boss部分
        leif                 = { --树精
            loot = {
                {
                    prefab = "livinglog",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        bearger              = { --熊大
            loot = {
                {
                    prefab = "bearger_fur",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },
                {
                    prefab = "furtuft",
                    num = { { amount = 1, chance = 0.79 }, { amount = 1, chance = 0.1 }, { amount = 2, chance = 0.1 }, { amount = 5, chance = 0.01 } },
                },
            }
        },
        moose                = { --麋鹿鹅
            loot = {
                {
                    prefab = "goose_feather",
                    num = { { amount = 1, chance = 0.9 }, { amount = 2, chance = 0.05 }, { amount = 3, chance = 0.05 } },
                },
            }
        },
        antlion              = { --蚁狮
            loot = {
                {
                    prefab = "townportaltalisman",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
            }
        },
        deerclops            = { --巨鹿
            loot = {
                {
                    prefab = "deerclops_eyeball",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        klaus                = { --克劳斯
            loot = {
                {
                    prefab = "klaussackkey",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },
                {
                    prefab = "krampus_sack",
                    num = { { amount = 0, chance = 0.95 }, { amount = 1, chance = 0.05 } },
                },
            }
        },
        dragonfly            = { --龙蝇
            loot = {
                {
                    prefab = "dragon_scales",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
                {
                    prefab = "lavae_egg",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
                {
                    prefab = "greengem",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        crabking             = { --帝王蟹
            loot = {
                {
                    prefab = "boat_bumper_crabking_kit",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
                {
                    prefab = "messagebottleempty",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        beequeen             = { --蜂后
            loot = {
                {
                    prefab = "hivehat",
                    num = { { amount = 1, chance = 0.95 }, { amount = 2, chance = 0.05 } },
                },
                {
                    prefab = "royal_jelly",
                    num = { { amount = 0, chance = 0.7 }, { amount = 1, chance = 0.3 } },
                },
            }
        },
        minotaur             = { --远古守护者
            loot = {
                {
                    prefab = "minotaurhorn",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
                {
                    prefab = "minotaurchest",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },
            }
        },
        malbatross           = { --邪天翁
            loot = {
                {
                    prefab = "malbatross_feather",
                    num = { { amount = 1, chance = 0.5 }, { amount = 2, chance = 0.5 } },
                },
                {
                    prefab = "malbatross_beak",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        toadstool            = { --蟾蜍
            loot = {
                {
                    prefab = "shroom_skin",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        toadstool_dark       = { --悲惨蟾蜍
            loot = {
                {
                    prefab = "shroom_skin",
                    num = { { amount = 0, chance = 0.5 }, { amount = 1, chance = 0.5 } },
                },
            }
        },
        spiderqueen          = { --蜘蛛女王
            loot = {
                {
                    prefab = "spiderhat",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
                {
                    prefab = "silk",
                    num = { { amount = 1, chance = 0.5 }, { amount = 2, chance = 0.2 }, { amount = 3, chance = 0.2 }, { amount = 5, chance = 0.1 } },
                },
            }
        },
        alterguardian_phase1 = { --天体英雄第一阶段
            loot = {
                {
                    prefab = "alterguardianhatshard",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },
                {
                    prefab = "alterguardianhat",
                    num = { { amount = 0, chance = 0.99 }, { amount = 1, chance = 0.01 } },
                },
            }
        },
        alterguardian_phase2 = { --天体英雄第二阶段
            loot = {
                {
                    prefab = "alterguardianhatshard",
                    num = { { amount = 0, chance = 0.85 }, { amount = 1, chance = 0.15 } },
                },
                {
                    prefab = "alterguardianhat",
                    num = { { amount = 0, chance = 0.98 }, { amount = 1, chance = 0.02 } },
                },
            }
        },
        alterguardian_phase3 = { --天体英雄第三阶段
            loot = {
                {
                    prefab = "alterguardianhatshard",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
                {
                    prefab = "alterguardianhat",
                    num = { { amount = 0, chance = 0.95 }, { amount = 1, chance = 0.05 } },
                },
            }
        },
        daywalker            = { --梦魇疯猪
            loot = {
                {
                    prefab = "horrorfuel",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "dreadstone",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        daywalker2           = { --拾荒疯猪
            loot = {
                {
                    prefab = "wagpunk_bits",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "chestupgrade_stacksize",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        warg                 = { --座狼
            loot = {
                {
                    prefab = "houndstooth",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "meat",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        mutatedwarg          = { --附身座狼
            loot = {
                {
                    prefab = "purebrilliance",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "security_pulse_cage_full",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },
            }
        },
        mutateddeerclops     = { --晶体巨鹿
            loot = {
                {
                    prefab = "purebrilliance",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "security_pulse_cage_full",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },
                {
                    prefab = "deerclops_eyeball",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        mutatedbearger       = { --装甲熊大
            loot = {
                {
                    prefab = "purebrilliance",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "security_pulse_cage_full",
                    num = { { amount = 0, chance = 0.9 }, { amount = 1, chance = 0.1 } },
                },
                {
                    prefab = "bearger_fur",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "furtuft",
                    num = { { amount = 1, chance = 0.79 }, { amount = 1, chance = 0.1 }, { amount = 2, chance = 0.1 }, { amount = 5, chance = 0.01 } },
                },
                {
                    prefab = "beargerfur_sack",
                    num = { { amount = 0, chance = 0.95 }, { amount = 1, chance = 0.05 } },
                },
            }
        },
        sharkboi             = { --大霜鲨
            loot = {
                {
                    prefab = "bootleg",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
            }
        },
        stalker_atrium       = { --远古织影者
            loot = {
                {
                    prefab = "armorskeleton",
                    num = { { amount = 0, chance = 0.7 }, { amount = 1, chance = 0.3 } },
                },
                {
                    prefab = "thurible",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        eyeofterror          = { --恐惧之眼
            loot = {
                {
                    prefab = "milkywhites",
                    num = { { amount = 1, chance = 1 } },
                },
                {
                    prefab = "eyemaskhat",
                    num = { { amount = 0, chance = 0.8 }, { amount = 1, chance = 0.2 } },
                },
            }
        },
        worm_boss            = { --巨大蠕虫
            loot = {
                {
                    prefab = "wormlight",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        hermitcrab           = { --寄居蟹
            loot = {
                {
                    prefab = "messagebottle",
                    num = { { amount = 1, chance = 0.8 }, { amount = 2, chance = 0.2 } },
                },
            }
        },

        --人物部分
        zisesansejin         = { --三色堇
            loot = {
                {
                    prefab = "pansy",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wilson               = { --威尔逊
            loot = {
                {
                    prefab = "beardhair",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        willow               = { --威洛
            loot = {
                {
                    prefab = "lighter",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wolfgang             = { --沃尔夫冈
            loot = {
                {
                    prefab = "dumbbell_marble",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wx78                 = { --WX-78
            loot = {
                {
                    prefab = "gears",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wickerbottom         = { --威克斯顿
            loot = {
                {
                    prefab = "papyrus",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        woodie               = { --伍迪
            loot = {
                {
                    prefab = "multitool_axe_pickaxe",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wendy                = { --温蒂
            loot = {
                {
                    prefab = "ghostflower",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wes                  = { --韦斯
            loot = {
                {
                    prefab = "balloon",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        waxwell              = { --麦斯威尔
            loot = {
                {
                    prefab = "waxwelljournal",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wathgrithr           = { --女武神
            loot = {
                {
                    prefab = "wathgrithrhat",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        webber               = { --韦伯
            loot = {
                {
                    prefab = "silk",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        walter               = { --沃尔特
            loot = {
                {
                    prefab = "slingshot",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        warly                = { --沃利
            loot = {
                {
                    prefab = "spicepack",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        winona               = { --维诺娜
            loot = {
                {
                    prefab = "sewing_tape",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wortox               = { --沃托克斯
            loot = {
                {
                    prefab = "wortox_soul",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wormwood             = { --沃姆伍德
            loot = {
                {
                    prefab = "livinglog",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wurt                 = { --沃特
            loot = {
                {
                    prefab = "pondfish",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wanda                = { --旺达
            loot = {
                {
                    prefab = "pocketwatch_parts",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
        wonkey               = { --芜猴
            loot = {
                {
                    prefab = "cave_banana",
                    num = { { amount = 1, chance = 1 } },
                },
            }
        },
    },

    --扭曲药水变化
    TWIST_TARGETS = {
        evergreen = "leif",                -- 常青树变树精
        evergreen_sparse = "leif",         -- 稀疏常青树变树精
        twigs = "twiggytree",              -- 树枝变多枝树
        grass = "grassgekko",              -- 草变草蜥蜴
        berrybush = "berrybush_juicy",     -- 普通浆果丛变多汁浆果丛
        berrybush2 = "berrybush_juicy",    -- 枯萎浆果丛变多汁浆果丛
        berrybush_juicy = "berrybush",     -- 多汁浆果丛变普通浆果丛
        blue_mushroom = "mushtree_tall",   -- 蓝蘑菇变蓝蘑菇树
        red_mushroom = "mushtree_medium",  -- 红蘑菇变红蘑菇树
        green_mushroom = "mushtree_small", -- 绿蘑菇变绿蘑菇树
        moon_cap = "mushtree_moon",        -- 月亮蘑菇变月亮蘑菇树
        marblepillar = "marbletree",       -- 大理石柱变大理石树
        rock1 = "rock2",                   -- 普通石头变金块
        rock_flintless = "rock2",          -- 无燧石石头变金块
        bananabush = "cave_banana_tree",   -- 香蕉丛变香蕉树
        pigman = "moonpig",                -- 猪人变疯猪
        mole = "molebat",                  -- 鼹鼠变蝙蝠
        bee = "killerbee",                 -- 蜜蜂变杀人蜂
        butterfly = "moonbutterfly",       -- 蝴蝶变月蛾
        pond = "pond_mos",                 -- 池塘变蚊子池塘
        pond_mos = "pond_cave",            -- 蚊子池塘变洞穴池塘
        pond_cave = "pond",                -- 洞穴池塘变普通池塘
        sapling = "marsh_bush",            -- 小树苗变沼泽灌木
        marsh_bush = "sapling",            -- 沼泽灌木变小树苗
        mandrake = "carrot_planted",       -- 曼德拉草变胡萝卜
        carrot_planted = "mandrake",       -- 胡萝卜变曼德拉草
        skeleton = "houndbone",            -- 骨架变猎犬骨架
        houndbone = "skeleton",            -- 猎犬骨架变普通骨架
    },

    weapon = {
        stella_sword = {
            lvlup = { --升级
                ruins_bat = {
                    max = 10,
                    dmg = 5,
                },
                dragon_scales = {
                    max = 4,
                    dmg = 5,
                },
                shroom_skin = {
                    max = 4,
                    dmg = 5,
                },
                walrus_tusk = {
                    max = 7,
                    speed = 0.05,
                },
                alterguardianhatshard = {
                    max = 10,
                    dmg = 5,
                },
                purebrilliance = {
                    max = 25,
                    dmg = 1,
                },
                horrorfuel = {
                    max = 25,
                    dmg = 1,
                },
            },
        },
    },

    backpack = {
        lvlup = {
            bluegem = {
                max = 999, --
            },
            ruinshat = {
                max = 6,
            },
            moonrocknugget = {
                max = 9999999,
            },
        }
    },
    hat = {
        lvlup = {
            tentaclespots = {
                max = 20,
            },
            petals = {
                max = 800,
            },
            beefalowool = {
                max = 125,
            },
            cactus_flower = {
                max = 125,
            },
        }
    },
    stella_gezhixing_sword = {
        lvlup = {
            walrus_tusk = {
                max = 6,
                speed = 0.05,
            },
            alterguardianhatshard = {
                max = 9999999,
                dmg = 5,
            },
        },
    }
}

--配方
TUNING.MOD_STELLA.STELLA_LEARN_RECIPE_MAP = {
    opalpreciousgem = "stella_opalpreciousgem",
    moonrocknugget = "stella_moonrocknugget",
    redgem = "stella_redgem",
    bluegem = "stella_bluegem",
    yellowgem = "stella_yellowgem",
    orangegem = "stella_orangegem",
    greengem = "stella_greengem",
    messagebottleempty = "stella_bottle",
    nightmarefuel = "stella_nightmarefuel",
    gears = "stella_gears",
    livinglog = "stella_livinglog",
    mandrake = "stella_mandrake",
    thulecite = "stella_thulecite",
    fireflies = "stella_fireflies",
    marble = "stella_marble",
    moonglass = 'stella_moonglass',
    lunarplant_husk = "stella_lunarplant_husk",
    purebrilliance = 'stella_purebrilliance',
    voidcloth = "stella_voidcloth",
    dreadstone = "stella_dreadstone",
    horrorfuel = "stella_horrorfuel",
    alterguardianhatshard = "stella_alterguardianhatshard",
    alterguardianhat = "stella_alterguardianhat",
    armorskeleton = "stella_armorskeleton",
    shadowheart = "stella_shadowheart",
    butter = "stella_butter",
    wobster_sheller_land = "stella_wobster_sheller",
    dug_monkeytail = "stella_monkeytail",
    cactus_meat = "stella_cactus",
}
TUNING.MOD_STELLA.STELLA_ANCIENTALTAR_RECIPE = "stella_ancientaltar"

--抽卡
TUNING.MOD_STELLA.CARD_EVENTS = {
    -- 100种稀有物品，每种概率0.005
    { giveitem = "krampus_sack", chance = 0.005, msg = "坎普斯背包！" },
    { giveitem = "guardianhorn", chance = 0.005, msg = "守护者之角！" },
    { giveitem = "malbatross_beak", chance = 0.005, msg = "邪天翁喙！" },
    { giveitem = "beequeen_crown", chance = 0.005, msg = "蜂王冠！" },
    { giveitem = "royal_jelly", chance = 0.005, msg = "蜂王浆！" },
    { giveitem = "mandrake", chance = 0.005, msg = "曼德拉草！" },
    { giveitem = "opalpreciousgem", chance = 0.005, msg = "彩虹宝石！" },
    { giveitem = "moonrocknugget", chance = 0.005, msg = "月岩！" },
    { giveitem = "deerclops_eyeball", chance = 0.005, msg = "独眼巨鹿眼球！" },
    { giveitem = "walrus_tusk", chance = 0.005, msg = "海象牙！" },
    { giveitem = "gears", chance = 0.005, msg = "齿轮！" },
    { giveitem = "gnarwail_horn", chance = 0.005, msg = "一角鲸的角！" },
    { giveitem = "slurtle_shellpieces", chance = 0.005, msg = "外壳碎片！" },
    { giveitem = "thulecite", chance = 0.005, msg = "铥矿！" },
    { giveitem = "thulecite_pieces", chance = 0.005, msg = "铥矿碎片！" },
    { giveitem = "ruins_bat", chance = 0.005, msg = "铥矿棒！" },
    { giveitem = "ruins_hat", chance = 0.005, msg = "铥矿皇冠！" },
    { giveitem = "armorruins", chance = 0.005, msg = "铥矿甲！" },
    { giveitem = "orangeamulet", chance = 0.005, msg = "懒人护符！" },
    { giveitem = "greenamulet", chance = 0.005, msg = "建造护符！" },
    { giveitem = "yellowamulet", chance = 0.005, msg = "魔光护符！" },
    { giveitem = "blueamulet", chance = 0.005, msg = "寒冰护符！" },
    { giveitem = "amulet", chance = 0.005, msg = "重生护符！" },
    { giveitem = "purpleamulet", chance = 0.005, msg = "梦魇护符！" },
    { giveitem = "orangegem", chance = 0.005, msg = "橙宝石！" },
    { giveitem = "yellowgem", chance = 0.005, msg = "黄宝石！" },
    { giveitem = "opalstaff", chance = 0.005, msg = "唤月者魔杖！" },
    { giveitem = "greenstaff", chance = 0.005, msg = "拆解魔杖！" },
    { giveitem = "telestaff", chance = 0.005, msg = "传送魔杖！" },
    { giveitem = "icestaff", chance = 0.005, msg = "冰魔杖！" },
    { giveitem = "firestaff", chance = 0.005, msg = "火魔杖！" },
    { giveitem = "nightstick", chance = 0.005, msg = "晨星锤！" },
    { giveitem = "hambat", chance = 0.005, msg = "火腿棒！" },
    { giveitem = "darksword", chance = 0.005, msg = "暗夜剑！" },
    { giveitem = "nightarmor", chance = 0.005, msg = "暗夜甲！" },
    { giveitem = "batbat", chance = 0.005, msg = "蝙蝠棒！" },
    { giveitem = "panflute", chance = 0.005, msg = "排箫！" },
    { giveitem = "featherfan", chance = 0.005, msg = "羽毛扇！" },
    { giveitem = "eyebrellahat", chance = 0.005, msg = "眼球伞！" },
    { giveitem = "houndstooth", chance = 0.005, msg = "犬牙！" },
    { giveitem = "dragon_scales", chance = 0.005, msg = "鳞片！" },
    { giveitem = "dragonflychest", chance = 0.005, msg = "龙鳞宝箱！" },
    { giveitem = "dragonflyfurnace", chance = 0.005, msg = "龙鳞火炉！" },
    { giveitem = "lazyexplorer", chance = 0.005, msg = "懒人魔杖！" },
    { giveitem = "lazyforager", chance = 0.005, msg = "懒人护符！" },
    { giveitem = "lazyyellowstaff", chance = 0.005, msg = "唤星者魔杖！" },
    { giveitem = "bluegem", chance = 0.005, msg = "蓝宝石！" },
    { giveitem = "redgem", chance = 0.005, msg = "红宝石！" },
    { giveitem = "greengem", chance = 0.005, msg = "绿宝石！" },
    { giveitem = "purplegem", chance = 0.005, msg = "紫宝石！" },
    { giveitem = "moonbutterflywings", chance = 0.005, msg = "月蛾翅膀！" },
    { giveitem = "slurper_pelt", chance = 0.005, msg = "啜食者皮！" },
    { giveitem = "armorslurper", chance = 0.005, msg = "饥饿腰带！" },
    { giveitem = "armordragonfly", chance = 0.005, msg = "鳞甲！" },
    { giveitem = "armorsnurtleshell", chance = 0.005, msg = "蜗壳护甲！" },
    { giveitem = "armordreadstone", chance = 0.005, msg = "绝望石盔甲！" },
    { giveitem = "dreadstonehat", chance = 0.005, msg = "绝望石头盔！" },
    { giveitem = "brightshade_sword", chance = 0.005, msg = "亮茄剑！" },
    { giveitem = "brightshade_armor", chance = 0.005, msg = "亮茄盔甲！" },
    { giveitem = "brightshade_helm", chance = 0.005, msg = "亮茄头盔！" },
    { giveitem = "brightshade_bomb", chance = 0.005, msg = "亮茄炸弹！" },
    { giveitem = "brightshade_husk", chance = 0.005, msg = "亮茄外壳！" },
    { giveitem = "pickaxe_lunarplant", chance = 0.005, msg = "亮茄粉碎者！" },
    { giveitem = "sword_lunarplant", chance = 0.005, msg = "亮茄剑！" },
    { giveitem = "staff_lunarplant", chance = 0.005, msg = "亮茄魔杖！" },
    { giveitem = "shovel_lunarplant", chance = 0.005, msg = "亮茄锄铲！" },
    { giveitem = "voidcloth", chance = 0.005, msg = "暗影碎布！" },
    { giveitem = "voidclothhat", chance = 0.005, msg = "虚空风帽！" },
    { giveitem = "voidcloth_scythe", chance = 0.005, msg = "暗影收割者！" },
    { giveitem = "voidcloth_umbrella", chance = 0.005, msg = "暗影伞！" },
    { giveitem = "voidcloth_boomerang", chance = 0.005, msg = "阴郁回旋镖！" },
    { giveitem = "shieldofterror", chance = 0.005, msg = "恐怖盾牌！" },
    { giveitem = "trunk_winter", chance = 0.005, msg = "冬象鼻！" },
    { giveitem = "trunk_summer", chance = 0.005, msg = "象鼻！" },
    { giveitem = "trunkvest_winter", chance = 0.005, msg = "松软背心！" },
    { giveitem = "trunkvest_summer", chance = 0.005, msg = "透气背心！" },
    { giveitem = "beef_bell", chance = 0.005, msg = "皮弗娄牛铃！" },
    { giveitem = "icepack", chance = 0.005, msg = "保鲜背包！" },
    { giveitem = "desert_hat", chance = 0.005, msg = "沙漠护目镜！" },
    { giveitem = "raincoat", chance = 0.005, msg = "雨衣！" },
    { giveitem = "rainhat", chance = 0.005, msg = "雨帽！" },
    { giveitem = "featherhat", chance = 0.005, msg = "羽毛帽！" },
    { giveitem = "catcoonhat", chance = 0.005, msg = "猫帽！" },
    { giveitem = "molehat", chance = 0.005, msg = "鼹鼠帽！" },
    { giveitem = "minerhat", chance = 0.005, msg = "矿工帽！" },
    { giveitem = "lantern", chance = 0.005, msg = "提灯！" },
    { giveitem = "cane", chance = 0.005, msg = "步行手杖！" },
    { giveitem = "walking_stick", chance = 0.005, msg = "木手杖！" },
    { giveitem = "umbrella", chance = 0.005, msg = "雨伞！" },
    { giveitem = "watermelonhat", chance = 0.005, msg = "西瓜帽！" },
    { giveitem = "beehat", chance = 0.005, msg = "养蜂帽！" },
    { giveitem = "bushhat", chance = 0.005, msg = "灌木丛帽！" },
    { giveitem = "alterguardianhat", chance = 0.005, msg = "启迪之冠！" },
    { giveitem = "alterguardianhatshard", chance = 0.005, msg = "启迪碎片！" },
    { giveitem = "lunarplant_seed", chance = 0.005, msg = "天体宝珠！" },
    { giveitem = "jellybean", chance = 0.005, msg = "彩虹糖豆！" },
    { giveitem = "voltgoatjelly", chance = 0.005, msg = "伏特羊肉冻！" },
    { giveitem = "purebrilliance", chance = 0.005, msg = "纯粹辉煌！" },
    { giveitem = "horrorfuel", chance = 0.005, msg = "纯粹恐惧！" },
    { giveitem = "stella_hat2", chance = 0.005, msg = "帽子！" },

    -- 25种事件，每种概率0.02
    { fn = function(inst, doer) if doer.components.sanity then doer.components.sanity:DoDelta(100) end end, chance = 0.02, msg = "理智极大恢复！" },
    { fn = function(inst, doer) if doer.components.health then doer.components.health:DoDelta(100) end end, chance = 0.02, msg = "生命极大恢复！" },
    { fn = function(inst, doer) if doer.components.hunger then doer.components.hunger:DoDelta(100) end end, chance = 0.02, msg = "饱食度极大恢复！" },
    { fn = function(inst, doer) if doer.components.stella_corelia then doer.components.stella_corelia:DoDelta(50) end end, chance = 0.02, msg = "星源极大恢复！" },
    {
        fn = function(inst, doer)
            local enemy = SpawnPrefab("shadow_knight")
            if enemy then
                enemy.Transform:SetPosition(doer.Transform:GetWorldPosition())
                enemy.components.combat:SuggestTarget(doer)
            end
        end,
        chance = 0.02,
        msg = "暗影骑士袭击！"
    },
    {
        fn = function(inst, doer)
        end,
        chance = 0.02,
        msg = "无事发生！"
    },
    {
        fn = function(inst, doer)
            local friend = SpawnPrefab("abigail")
            if friend then
                friend.Transform:SetPosition(doer.Transform:GetWorldPosition())
                if friend.components.follower then friend.components.follower:SetLeader(doer) end
                friend:DoTaskInTime(0, function()
                    friend.base_max_health = 10000
                    if friend.components.health then
                        friend.components.health:SetMaxHealth(10000)
                        friend.components.health:SetCurrentHealth(10000)
                        friend.components.health.externalabsorbmodifiers:SetModifier("stella_card", 0.5)
                    end
                    if friend.components.combat then friend.components.combat:SetDefaultDamage(100) end
                end)
                friend:DoTaskInTime(200, function(inst) if inst and inst:IsValid() then inst:Remove() end end)
            end
        end,
        chance = 0.02,
        msg = "召唤阿比盖尔！"
    },
    {
        fn = function(inst, doer)
            local enemy = SpawnPrefab("hound")
            if enemy then
                enemy.Transform:SetPosition(doer.Transform:GetWorldPosition())
                enemy.components.combat:SuggestTarget(doer)
            end
        end,
        chance = 0.02,
        msg = "猎犬袭击！"
    },
    {
        fn = function(inst, doer)
            local enemy = SpawnPrefab("shadow_bishop")
            if enemy then
                enemy.Transform:SetPosition(doer.Transform:GetWorldPosition())
                enemy.components.combat:SuggestTarget(doer)
            end
        end,
        chance = 0.02,
        msg = "暗影主教袭击！"
    },
    { fn = function(inst, doer) TheWorld:PushEvent("ms_forceprecipitation", true) end, chance = 0.02, msg = "暴雨来袭！" },
    -- { fn = function(inst, doer) TheWorld:PushEvent("ms_setseason", "winter") end, chance = 0.02, msg = "进入严冬！" },
    -- { fn = function(inst, doer) TheWorld:PushEvent("ms_setseason", "summer") end, chance = 0.02, msg = "进入酷暑！" },
    {
        fn = function(inst, doer)
            local trap = SpawnPrefab("trap_teeth")
            if trap then trap.Transform:SetPosition(doer.Transform:GetWorldPosition()) end
        end,
        chance = 0.02,
        msg = "脚下出现陷阱！"
    },
    {
        fn = function(inst, doer)
            local lightning = SpawnPrefab("lightning")
            if lightning then lightning.Transform:SetPosition(doer.Transform:GetWorldPosition()) end
        end,
        chance = 0.02,
        msg = "天降雷击！"
    },
    { fn = function(inst, doer) if doer.components.sanity then doer.components.sanity:DoDelta(-80) end end, chance = 0.02, msg = "理智大幅下降！" },
    { fn = function(inst, doer) if doer.components.health then doer.components.health:DoDelta(-80) end end, chance = 0.02, msg = "生命大幅下降！" },
    { fn = function(inst, doer) if doer.components.hunger then doer.components.hunger:DoDelta(-80) end end, chance = 0.02, msg = "饱食度大幅下降！" },
    { fn = function(inst, doer) if doer.components.temperature then doer.components.temperature:SetTemperature(80) end end, chance = 0.02, msg = "极度炎热！" },
    { fn = function(inst, doer) if doer.components.temperature then doer.components.temperature:SetTemperature(-20) end end, chance = 0.02, msg = "体温骤降！" },
    {
        fn = function(inst, doer)
            for i = 1, 5 do
                local enemy = SpawnPrefab("hound")
                if enemy then
                    local x, y, z = doer.Transform:GetWorldPosition()
                    enemy.Transform:SetPosition(x + math.random() * 3 - 1.5, 0, z + math.random() * 3 - 1.5)
                    enemy.components.combat:SuggestTarget(doer)
                end
            end
        end,
        chance = 0.02,
        msg = "五只猎犬袭击！"
    },
    {
        fn = function(inst, doer)
            for i = 1, 4 do
                local enemy = SpawnPrefab("spider_warrior")
                if enemy then
                    local x, y, z = doer.Transform:GetWorldPosition()
                    enemy.Transform:SetPosition(x + math.random() * 3 - 1.5, 0, z + math.random() * 3 - 1.5)
                    enemy.components.combat:SuggestTarget(doer)
                end
            end
        end,
        chance = 0.02,
        msg = "四只蜘蛛战士袭击！"
    },
    {
        fn = function(inst, doer)
            for i = 1, 6 do
                local enemy = SpawnPrefab("bat")
                if enemy then
                    local x, y, z = doer.Transform:GetWorldPosition()
                    enemy.Transform:SetPosition(x + math.random() * 4 - 2, 0, z + math.random() * 4 - 2)
                    enemy.components.combat:SuggestTarget(doer)
                end
            end
        end,
        chance = 0.02,
        msg = "六只洞穴蝙蝠袭击！"
    },
    {
        fn = function(inst, doer)
            for i = 1, 3 do
                local enemy = SpawnPrefab("moonpig")
                if enemy then
                    local x, y, z = doer.Transform:GetWorldPosition()
                    enemy.Transform:SetPosition(x + math.random() * 2 - 1, 0, z + math.random() * 2 - 1)
                    enemy.components.combat:SuggestTarget(doer)
                end
            end
        end,
        chance = 0.02,
        msg = "三只疯猪袭击！"
    },
    {
        fn = function(inst, doer)
            for i = 1, 5 do
                local enemy = SpawnPrefab("killerbee")
                if enemy then
                    local x, y, z = doer.Transform:GetWorldPosition()
                    enemy.Transform:SetPosition(x + math.random() * 3 - 1.5, 0, z + math.random() * 3 - 1.5)
                    enemy.components.combat:SuggestTarget(doer)
                end
            end
        end,
        chance = 0.02,
        msg = "五只杀人蜂袭击！"
    },
    {
        fn = function(inst, doer)
            for i = 1, 3 do
                local enemy = SpawnPrefab("merm")
                if enemy then
                    local x, y, z = doer.Transform:GetWorldPosition()
                    enemy.Transform:SetPosition(x + math.random() * 2 - 1, 0, z + math.random() * 2 - 1)
                    enemy.components.combat:SuggestTarget(doer)
                end
            end
        end,
        chance = 0.02,
        msg = "三只鱼人袭击！"
    },

}

--宝箱
TUNING.MOD_STELLA.STELLA_BOX_LOOT = {
    { prefab = "alterguardianhat",  chance = 0.1 }, -- 启迪之冠
    { prefab = "opalpreciousgem",   chance = 0.1 }, -- 彩虹宝石
    { prefab = "hivehat",           chance = 0.1 }, -- 蜂王冠
    { prefab = "deerclops_eyeball", chance = 0.1 }, -- 独眼巨鹿眼球
    { prefab = "dragon_scales",     chance = 0.1 }, -- 龙鳞
    { prefab = "greenamulet",       chance = 0.1 }, -- 建造护符
    { prefab = "greenstaff",        chance = 0.1 }, -- 分解法杖
    { prefab = "orangestaff",       chance = 0.1 }, -- 懒人法杖
    { prefab = "sword_lunarplant",  chance = 0.1 }, -- 亮茄剑
    { prefab = "staff_lunarplant",  chance = 0.1 }, -- 亮茄法杖
}
