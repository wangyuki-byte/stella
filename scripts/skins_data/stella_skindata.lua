---@type table<string, string[]> #需要判断是否有权限的皮肤
local list = {
    ['SKIN_CODE_MAP']         = {
        ["stella_hammer_skin_2"] = "01",
        ["stella_staff_skin_2"] = "02",
        ["stella_sword5_skin_1"] = "03",
        ["stella_chester_skin1"] = "04",
        ["stella_skin_fine_1"] = "05",
        ["stella_wisteria_skin1"] = "06",
        ["stella_cat_skin1"] = "07",
        ["stella_icebox_skin_4"] = "08",
        ["stella_skin_fine_2"] = "09",
        ["Allunlock"] = "99",
    },

    ['Allunlock']             = { --在这个表中的玩家会解锁全部的皮肤
        "KU_8EfLGqnj",            --小星
        "KU_1W5BDOLk",            --阿然
        "KU_XgLCsUxG",            --星弦
        "KU_7m9y4aww",            --团啊团
        "KU_2lLOYDtw",            --无期
        'KU_3RvV9XZp',            --热烈
        'KU_MAFS55Wr',            --钟离圭言
        'KU_ZWAIIxo5',            --夜的悲伤
        'KU_XgLCsUxG',            --星弦
        "KU_CjFIZiOZ",            --萤火虫
        "KU_zSiAm0Ko",            --飘渺
        'KU_ASjiAaWn',            --艺兴
        "KU_j_4u0gU3",            --蜜莉姆
    },
    --法杖
    ['stella_staff_skin1']    = {
        -- "KU_8EfLGqnj",
        "KU_0Siu9llT", --荧焰
        "KU_1W5BDOLk",
    },
    ['stella_staff_skin_2']   = {

    },
    --星之斧
    ['stella_hammer_skin_2']  = {

    },
    --吸血剑
    ['stella_sword5_skin_1']  = {
        'KU_MAFS6riE',
    },
    --星之剑
    ['stella_sword_skin2']    = {
        -- "KU_8EfLGqnj",
        "KU_0Siu9llT",
        "KU_1W5BDOLk",
        'KU_U2x-09ad',
    },
    ['stella_sword_skin3']    = {
        -- "KU_8EfLGqnj",
        "KU_0Siu9llT",
        "KU_1W5BDOLk",
        "KU_U2x-09ad",
    },
    --兔子宝箱
    ['stella_chester_skin1']  = {
        -- "KU_8EfLGqnj", --小星
        "KU_1W5BDOLk", --阿然
        "KU_fXPG_xgP",
        'KU_3RvV9XZp',
        'KU_DvYwUVhF',
        "KU_0Siu9llT",
        "KU_cZLtrHJr",
        "KU_LI3oE4cW",
        "KU_U2x-09ad",
    },
    --紫藤花树
    ['stella_wisteria_skin1'] = {
        -- "KU_8EfLGqnj", --小星
        "KU_1W5BDOLk", --阿然
        "KU_fXPG_xgP",
        'KU_3RvV9XZp',
        'KU_DvYwUVhF',
        "KU_0Siu9llT",
        "KU_cZLtrHJr",
        "KU_LI3oE4cW",
        "KU_U2x-09ad",
    },
    ['stella_cat_skin1']      = {
        "KU_j8Lyu7P3", --菜菜
        'KU_MAFS6riE', --小休
    },
    ['stella_cat_skin2']      = {
        "KU_j8Lyu7P3", --菜菜
    },
    --星璃梦幻之星皮肤
    ['stella_skin_fine_1']    = {
        -- "KU_8EfLGqnj", --小星
        "KU_1W5BDOLk", --阿然
        "KU_MAFS6B7w", --雾歌
        "KU_H72x7E_4", --若当华非似锦
        "KU_OdKe1J0Z", --惠依
        "KU_q7g66So4", --红心
        "KU_cOWH3KZ7", --逍遥
        "KU_UG9RPG4w", --焦糖
        "KU_GNdCpkw8", --Elaina
        "KU_MAFS6qqT", --the fool
        "KU_1Vapls28", --hz
        "KU_8AHplLZG", --ohh啦啦啦
        "KU_Vh4oBMWZ", --启明昕
        "KU_NIjIXT3h", --空白
        "KU_ZWAIIxo5", --RD
        "KU_j8Lyu7P3", --菜菜
        "KU_5RClhwXp", --saber
        "KU_UnXy3gk7", --蘑菇
        "KU_zSiAm0Ko", --飘渺
        'KU_MAFS6riE', --小休
        'KU_98gUIXFR', --社恐
        "KU_m6Sp-YM_",
        "KU_cobRvZxx",
        "KU_4JmL4Gko",
        "KU_DvYwUVhF",
        "KU_vCuBSvWE",
        "KU_dwt6dta5",
        "KU_SIyU7-AO",
        "KU_P22s_bZ4",
        "KU_3NiPQQSw",
        "KU_0Y5thBEk",
        "KU_U2x-09ad",
        "KU_SFlxUjvz",
        "KU_GNdCo1zw",
        "KU_FSLwP187",
        "KU_LI3oE4cW",
        "KU_z-2S5Mub",
        "KU_Ey7r-vZZ",
        "KU_0vPtVndd",
        "KU_kn6SeQT3",
        "KU_XgLCsUxG",
        "KU_zePBhJrI",
        "KU_sDe-VQ2y",
        "KU_q7g66TCo",
        "KU_J9MSP8TG",
        "KU_iJIpcnHh",
        "KU_J9MSQHaT",
        "KU_MAFS55Wr",
        "KU_xI2upji8",
        "KU_8EfLHVHH",
        "KU_B_MTK7oC",
        "KU_cuIT1aEu",
        "KU_HXTfuHQW",
        "KU_3NiPPvwJ",
        "KU_fFJpmDl9",
        "KU_TcD1E8Hi",
        "KU_QSyrnpJ1",
        "KU_gwdm4ufe",
        "KU_cZLtrHJr",
        "KU_0Siu9llT",
        "KU_Y8jIVkSw",

    },
    ['stella_skin_fine_2']    = {

    }
}

return list
