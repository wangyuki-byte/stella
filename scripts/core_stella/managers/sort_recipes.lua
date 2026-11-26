-- 功能(需要填写): 给配方排序


---键为过滤器ID,值为配方顺序表
---@type table<recipe.filter,string[]>
local RECIPES_ORDER = {
    STELLA = {
        "stella_spring",         -- 春
        "stella_summer",         -- 夏
        "stella_autumn",         -- 秋
        "stella_winter",         -- 冬
        "stella_fullmoon",       -- 满月
        "stella_newmoon",        -- 新月
        "stella_grass",          -- 草
        "stella_twigs",          -- 树枝
        "stella_berrybush",      -- 浆果丛
        "stella_pitmagic",       -- 土坑
        -- "stella_buildmagic",     -- 建造
        "stella_rain",           -- 下雨
        "stella_temperature",    -- 控温
        "stella_recovery",       -- 治疗
        "stella_fertilizer",     -- 催熟
        "stella_summonmagic",    -- 召唤猪人
        "stella_rockice",        -- 召唤龙蝇
        "stella_staffcoldlight", -- 极光（极光法杖）
        "stella_stafflight",     -- 矮星（矮星法杖）
    },
    CHARACTER = {
        "stella_opalpreciousgem", -- 1.彩虹宝石
        "stella_moonrocknugget",  -- 2.月岩
        "stella_redgem",          -- 3.红宝石
        "stella_bluegem",         -- 3.蓝宝石
        "stella_yellowgem",       -- 4.黄宝石
        "stella_orangegem",       -- 4.橙宝石
        "stella_greengem",        -- 4.绿宝石
        "stella_bottle",          -- 5.瓶子
        "stella_nightmarefuel",   -- 6.噩梦燃料
        "stella_gears",           -- 7.齿轮
        "stella_livinglog",       -- 8.活木
        "stella_mandrake",        -- 9.曼德拉草
        "stella_ancientaltar",    -- 10.远古科技塔
    },
}

local function SortRecipe(a, b, filter_name, offset)
    local filter = CRAFTING_FILTERS[filter_name]
    if filter and filter.recipes then
        for sortvalue, product in ipairs(filter.recipes) do
            if product == a then
                table.remove(filter.recipes, sortvalue)
                break
            end
        end

        local target_position = #filter.recipes + 1
        for sortvalue, product in ipairs(filter.recipes) do
            if product == b then
                target_position = sortvalue + offset
                break
            end
        end
        table.insert(filter.recipes, target_position, a)
    end
end

local function sortAfter(a, b, filter_name) SortRecipe(a, b, filter_name, 1) end

for k,v in pairs(RECIPES_ORDER) do
    if #v >= 2 then
        for i=1,#v-1 do
            sortAfter(v[i+1], v[i], k)
        end
    end
end