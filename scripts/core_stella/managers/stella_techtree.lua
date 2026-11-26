local TechTree = require("techtree")
-- -- 注册新科技字段
table.insert(TechTree.AVAILABLE_TECH, "STELLA_FLOWER_HOUSE")

local Create_old = TechTree.Create
TechTree.Create = function(t, ...)
    local newt = Create_old(t, ...)
    newt["STELLA_FLOWER_HOUSE"] = newt["STELLA_FLOWER_HOUSE"] or 0
    return newt
end

-- AddPrototyperDef(prototyper_prefab, prototyper_def)
-- prototyper_prefab 是用于原型机的 prefab 名，prototyper_def 是一个包含以下属性的表：
-- icon_atlas
-- icon_image 256大小
-- action_str (string): 「建造」按钮显示的字符串
-- is_crafting_station (bool): 是否是制作站，也就是是否只能在停留附近时才能制作对应物品
-- filter_text (string): 在过滤器上的名称
AddPrototyperDef("stella_flower_house", {
    icon_atlas = "images/techtree/stella_flower_house.xml",
    icon_image = "stella_flower_house.tex",
    action_str = "花之屋",
    is_crafting_station = true,
    filter_text = "花之屋",
})

-- 定义等级
TECH.NONE.STELLA_FLOWER_HOUSE = 0
TECH.STELLA_FLOWER_HOUSE_1 = { STELLA_FLOWER_HOUSE = 1 }

-- 给所有原有科技树补充字段，防止报错
for _, v in pairs(TUNING.PROTOTYPER_TREES) do
    v.STELLA_FLOWER_HOUSE = 0
end

-- 定义原型机科技树
TUNING.PROTOTYPER_TREES.STELLA_FLOWER_HOUSE_1 = TechTree.Create({ STELLA_FLOWER_HOUSE = 1 })
for _, v in pairs(AllRecipes) do
    if v.level.STELLA_FLOWER_HOUSE == nil then
        v.level.STELLA_FLOWER_HOUSE = 0
    end
end
