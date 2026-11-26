-- 星璃手记：客户端与服务端共用的委托、研习定义。ID 是存档键，不要随意改名。
local M = { initial_luck = 100, revision = 6 }
function M.CanDebug(player)
    local userid = player and player.Network and player.Network:GetUserID()
    return userid == "KU_8EfLGqnj" or userid == "OU_76561199236588655"
end

M.status = { locked = 0, available = 1, active = 2, ready = 3, claimed = 4, cooldown = 5 }
-- 保留旧快照的状态编号 1，但不再显示手动接取提示。
M.status_names = { [0] = "尚未发布", "进行中", "进行中", "可领奖", "已完成", "今日已完成" }
M.quests = require("core_stella/data/journal_quests")
local TALENTS = require("core_stella/data/talents")
-- 拷贝旧定义，避免重复 require/测试重载向缓存表重复追加。
local combined = {}
for _, q in ipairs(M.quests) do combined[#combined + 1] = q end
for _, q in ipairs(require("core_stella/data/talent_quests")) do combined[#combined + 1] = q end
M.quests = combined
-- 偏远地区的日常目标，在玩家亲历对应区域后才进入每日抽选池。
local daily_regions = {
    flower_cave = "cave",
    lightbulb = "cave",
    bat = "cave",
    rock_flintless = "cave",
    kelp = "ocean",
    saltrock = "ocean",
    moonglass =
    "ocean"
}
for _, q in ipairs(M.quests) do
    for _, variant in ipairs(q.variants or {}) do
        local prefab = variant.prefabs and variant.prefabs[1] or variant.materials and variant.materials[1][1]
        local region = daily_regions[prefab]
        if region then variant.condition = { facts = { ["visit:" .. region] = 1 } } end
    end
    if q.milestone and q.milestone.facts then
        q.objectives, q.target = {}, 0
        local keys = {}
        for key in pairs(q.milestone.facts) do keys[#keys + 1] = key end
        table.sort(keys)
        for _, key in ipairs(keys) do
            local count = q.milestone.facts[key]
            q.objectives[#q.objectives + 1] = { key, count }
            q.target = q.target + count
        end
    end
end
M.categories = {
    daily = { name = "日常", colour = { .13, .43, .26, 1 }, bright = { .48, .90, .60, 1 } },
    main = { name = "主线", colour = { .62, .33, .07, 1 }, bright = { 1, .79, .35, 1 } },
    side = { name = "支线", colour = { .44, .27, .61, 1 }, bright = { .79, .65, 1, 1 } },
    hidden = { name = "隐藏", colour = { .66, .22, .36, 1 }, bright = { 1, .58, .72, 1 } },
}
-- 快照第 3 项是变体编号；客户端不参与抽签。
function M.Resolve(q, variant, contract)
    local result = q
    if q.variants or contract and contract.id == q.id then
        result = {}
        for k, v in pairs(q) do result[k] = v end
    end
    if q.variants then
        local choice = q.variants[variant] or q.variants[1]
        for k, v in pairs(choice) do result[k] = v end
        result.label = M.TargetLabel(result)
        result.name = q.name .. " · " .. result.label
        result.desc = result.label .. " " .. choice.target .. (choice.kind == "turnin" and " 个。" or " 次。")
        if choice.kind == "chop" then
            result.desc = result.label .. " × " .. choice.target .. " 棵。"
            if #choice.prefabs > 1 then
                local names = {}
                for i = 2, #choice.prefabs do names[#names + 1] = M.ItemName(choice.prefabs[i]) end
                result.desc = result.desc .. table.concat(names, "、") .. "亦可。"
            end
            result.desc = result.desc .. "\n本人或自有鲨鱼砍倒计数，树桩不计。"
        end
    end
    if contract and contract.id == q.id then
        result.starcontract = true
        result.name = "星契 · " .. (result.label or result.name)
        result.desc = result.desc .. "\n每日仅一项星契，完成获得3—5粒万象星砂；星砂没有其他产出途径。"
        result.reward = {}
        for k, v in pairs(q.reward) do result.reward[k] = v end
        result.reward.items = {}
        for _, item in ipairs(q.reward.items or {}) do result.reward.items[#result.reward.items + 1] = item end
        result.reward.items[#result.reward.items + 1] = { "stella_universal_stardust", contract.amount }
    end
    return result
end

M.quest_by_id = {}
for i, q in ipairs(M.quests) do
    q.index = i; M.quest_by_id[q.id] = q
end
-- 这些原版变体共用名称键；所有显示名称仍从 STRINGS.NAMES 读取。
local NAME_KEYS = {
    flower_cave_double = "FLOWER_CAVE",
    flower_cave_triple = "FLOWER_CAVE",
    sapling_moon = "SAPLING",
    ruins_statue_head =
    "ANCIENT_STATUE",
    moose = "MOOSE1"
}
function M.ItemName(prefab)
    if type(prefab) ~= "string" or prefab == "" then return "未知目标" end
    if TALENTS.items[prefab] then return TALENTS.items[prefab].name end
    return STRINGS.NAMES[NAME_KEYS[prefab] or string.upper(prefab)] or "未知目标"
end

local ACTION_NAMES = {
    pick = "采摘",
    dig = "挖掘",
    mine = "开采",
    chop = "砍倒",
    build = "制作",
    kill = "击败",
    eat = "食用",
    turnin =
    "提交",
    equip = "穿戴"
}
local GOALS = {
    pick = "采摘植物",
    dig = "完成挖掘",
    mine = "开采矿物",
    chop = "砍倒树木",
    craft = "制作星璃物品",
    spider = "击杀蜘蛛",
    hound = "击杀猎犬",
    epic = "击败巨型首领",
    corelia = "消耗星源",
    sweet = "食用太妃糖或橙子蛋糕"
}
local VISITS = { cave = "到访洞穴", ocean = "登船远航", winter = "经历冬季", autumn = "经历秋季", spring = "经历春季", summer = "经历夏季" }
VISITS.low_sanity_night, VISITS.near_death = "低理智度过黑夜", "濒死时存活"
VISITS.fullmoon, VISITS.lunacy, VISITS.boat_storm = "亲历满月之夜", "进入启蒙状态", "雨中出海"
VISITS.moonsea, VISITS.revived = "满月之夜出海", "从幽灵状态复活"
local FEATS = {
    barehand_spider = "空手击败蜘蛛",
    laststand_warg = "濒危时击败座狼",
    insane_horror = "低理智击败爬行梦魇",
    dark_dinner = "低理智品尝怪物千层饼",
    cave_unagi = "洞穴中品尝鳗鱼料理",
    empty_star = "实际耗尽星源",
    four_seasons = "亲历四季"
}
for id, name in pairs(TALENTS.feats) do FEATS[id] = name end
function M.TargetLabel(q)
    -- 变体可以自带 label，用于区分共用名称的目标（如三种外观同为「岩石」的巨岩）。
    if q.label then return q.label end
    if q.prefabs then
        return (ACTION_NAMES[q.kind] or "完成") .. M.ItemName(q.prefabs[1]) .. (#q.prefabs > 1 and "等" or "")
    elseif q.materials then
        local names = {}
        for _, material in ipairs(q.materials) do names[#names + 1] = M.ItemName(material[1]) end
        return "提交" .. table.concat(names, "、")
    elseif q.kind == "sweet" then
        return "食用" .. M.ItemName("taffy") .. "或" .. M.ItemName("stella_orange_cake")
    elseif q.kind == "spider" or q.kind == "hound" then
        return "击杀" .. M.ItemName(q.kind)
    elseif q.milestone and q.milestone.anyfacts then
        local names, action = {}, nil
        for _, key in ipairs(q.milestone.anyfacts) do
            local kind, prefab = key:match("^(.-):(.*)$")
            action = ACTION_NAMES[kind]
            names[#names + 1] = M.ItemName(prefab)
        end
        return (action or "完成") .. table.concat(names, "或")
    end
    return GOALS[q.kind] or "达成目标"
end

function M.ObjectiveLines(q, entry)
    local lines = {}
    local done = entry[1] == M.status.claimed or entry[1] == M.status.cooldown
    for i, material in ipairs(q.materials or {}) do
        lines[#lines + 1] = M.ItemName(material[1]) ..
            " " .. (done and material[2] or entry[i + 3] or 0) .. "/" .. material[2]
    end
    for i, objective in ipairs(q.objectives or {}) do
        local kind, prefab = objective[1]:match("^(.-):(.*)$")
        local name = kind == "visit" and VISITS[prefab] or kind == "feat" and FEATS[prefab] or
            (ACTION_NAMES[kind] or "") .. M.ItemName(prefab)
        lines[#lines + 1] = (name or "亲历目标") ..
            " " .. (done and objective[2] or entry[i + 3] or 0) .. "/" .. objective[2]
    end
    if #lines > 0 then return lines end
    return { M.TargetLabel(q) .. " " .. entry[2] .. "/" .. q.target .. (q.kind == "chop" and " 棵" or "") }
end

function M.ObjectiveText(q, entry)
    return (q.kind == "turnin" and "提交：" or "") .. table.concat(M.ObjectiveLines(q, entry), " · ")
end

function M.RewardText(reward)
    local parts = {}
    for _, id in ipairs(reward.talents or {}) do table.insert(parts, "永久天赋：" .. TALENTS.by_id[id].name) end
    for _, id in ipairs(reward.recipes or {}) do table.insert(parts, "配方：" .. TALENTS.items[id].name) end
    if reward.luck then table.insert(parts, "幸运点数 ×" .. reward.luck) end
    if reward.corelia then table.insert(parts, "恢复星源 " .. reward.corelia) end
    for _, item in ipairs(reward.items or {}) do table.insert(parts, M.ItemName(item[1]) .. " ×" .. item[2]) end
    return table.concat(parts, "　")
end

return M
