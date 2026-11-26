-- 天赋状态由服务端组件和所属玩家的手记快照提供。
local M = {}
M.order = { "creation", "workshop", "abundance", "swords", "starfall", "crown", "core" }
M.by_id = {
    creation = { name = "万象造物", quest = "ascend_begin", icon = "stella_gem3", desc = "万象星砂仅由每日星契任务产出，每天3—5粒；按1:1替代标准配方的实体材料，包括首领材料。人物消耗、科技和任务解锁仍生效。可选择优先星砂或只补缺料。" },
    workshop = { name = "星界工坊", quest = "ascend_forge_4", icon = "stella_hammer", desc = "随身及装备中的工具、护甲和燃料装备每秒恢复 10% 耐久。可堆叠材料与消耗品三倍制作产出，本人启动的烹饪锅 1 秒完成。" },
    abundance = { name = "丰饶星域", quest = "ascend_garden_4", icon = "stella_jinghua", desc = "星铃令周围 6 格地皮内的适配植物成熟、收获并汇聚产物。农田额外产出一份果实，有对应种子时自动补种。50 星源，冷却 8 秒。" },
    swords = { name = "万星归剑", quest = "ascend_battle_1", icon = "stella_sword", desc = "专属武器直接命中时召出 6 枚追踪星剑，每枚 150 普通＋50 位面伤害；优先分散，单敌集火。间隔 0.8 秒。" },
    starfall = { name = "天穹歼星", quest = "ascend_battle_2", icon = "stella_kuorong", desc = "12 颗陨星各造成 500 普通＋100 位面伤害，终结主星造成 3000 普通＋1000 位面伤害。100 星源，冷却 20 秒。通过人物技能轮盘指定落点。" },
    crown = { name = "不灭星冕", quest = "ascend_battle_4", icon = "stella_hat", desc = "致命伤害前补满生命、理智与星源，获得 8 秒无敌，并释放 3000 位面伤害冲击波。冷却 60 秒。" },
    core = { name = "永恒星核", quest = "ascend_final", icon = "stella_gem3", desc = "星源上限＋2000，每秒恢复 50 星源、20 生命、10 理智。累计消耗 300 星源进入 10 秒超新星：12 枚飞剑，下一次歼星免费。触发间隔 30 秒。" },
}
M.items = {
    stella_universal_stardust = { name = "万象星砂", asset = "stella_universal_stardust", desc = "仅由每日星契任务产出：每天随机一项日常委托成为星契，完成后获得3—5粒。人物天赋页可设置替材模式。" },
    stella_abundance_bell = { name = "丰饶星铃", asset = "stella_abundance_bell", desc = "背包右键释放星域。试炼阶段只收获已成熟植物；获得丰饶星域后同时催熟、增产和补种。" },
}
M.recipe_order = { "stella_abundance_bell" }
M.recipes = {
    stella_abundance_bell = { materials = { { "stella_universal_stardust", 20 }, { "stella_jinghua", 10 }, { "goldnugget", 2 } } },
}
M.cooldowns = { swords = .8, starfall = 20, crown = 60, abundance = 8, nova = 30 }
M.weapons = {
    stella_sword = true,
    stella_sword2 = true,
    stella_sword3 = true,
    stella_sword4 = true,
    stella_sword5 = true,
    stella_gezhixing_sword = true,
    stella_gezhixing_bow = true,
    stella_hammer = true,
    stella_knife = true,
    stella_fork = true,
    stella_gun = true,
    stella_staff = true
}
M.pickables = {
    grass = true,
    sapling = true,
    sapling_moon = true,
    reeds = true,
    berrybush = true,
    berrybush2 = true,
    berrybush_juicy = true,
    flower_cave = true,
    flower_cave_double = true,
    flower_cave_triple = true,
    cactus = true,
    oasis_cactus = true,
    rock_avocado_bush = true,
    stella_coffee = true,
    stella_rose = true
}
M.feats = {
    star_sword = "持专属武器击败蜘蛛战士",
    starfall_hit = "歼星命中敌人",
    star_harvest = "完成星铃范围收获",
    star_craft = "使用星砂完成制作"
}
local function State(inst)
    if not inst then return nil end
    local talents=inst.components and inst.components.stella_talents
    if talents then return talents end
    local journal=inst.replica and inst.replica.stella_journal
    local snapshot=journal and journal:GetSnapshot()
    return snapshot and snapshot.talents
end

function M.Has(inst,id)
    local state=State(inst)
    return state~=nil and state.unlocked[id]==true and state.locked[id]~=true
end

function M.HasRecipe(inst,id)
    local state=State(inst)
    return state~=nil and state.recipes[id]==true
end

function M.GetMode(inst)
    local state=State(inst)
    return state and state.mode or "missing"
end

return M
