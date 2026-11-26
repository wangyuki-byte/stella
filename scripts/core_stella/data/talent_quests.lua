-- 只追加任务，不改动旧任务 ID 或索引。配方先解锁，随后才要求制作。
local result = {}
local function quest(id, name, requires, facts, materials, reward, desc)
    local q = {id=id,name=name,category="side",issuer="星璃 · 群星研习",requires=requires,
        icon="stella_gem3",desc=desc,reward=reward or {luck=30}}
    q.reward.luck=q.reward.luck or 30
    if materials then
        q.kind,q.materials,q.target="turnin",materials,0
        for _,v in ipairs(materials) do q.target=q.target+v[2] end
    else q.kind,q.target,q.milestone="milestone",1,{facts=facts} end
    result[#result+1]=q
end
quest("ascend_begin","群星研习 · 让星光成为万物",nil,nil,{{"stella_jinghua",6}},
    {talents={"creation"}},"提交草木精华，掌握万象造物。万象星砂不再制作，只能完成每日随机选出的星契任务获得，每天3—5粒。")
quest("ascend_forge_3","星铸Ⅰ · 万物皆可重塑","ascend_begin",{["feat:star_craft"]=5},nil,nil,"实际使用星砂完成五次制作；星砂由每日星契任务获取。")
quest("ascend_forge_4","星铸Ⅱ · 不熄的工坊","ascend_forge_3",nil,{{"stella_kuorong",1},{"stella_nongsuo",1}},
    {talents={"workshop"}},"提交星源结晶与浓缩星源，掌握装备自修复、三倍制作与极速烹饪。")
quest("ascend_garden_1","丰饶Ⅰ · 将春天种下","ascend_begin",{["build:fx_stella_orange_seeds"]=1,["build:stella_coffee_ground"]=1},nil,nil,"亲手制作橙子种子与咖啡苗，建立星璃的专属种植园。")
quest("ascend_garden_2","丰饶Ⅱ · 草木回赠","ascend_garden_1",nil,{{"fx_stella_orange",6},{"stella_coffee_fruit",6},{"stella_jinghua",6}},
    {recipes={"stella_abundance_bell"}},"提交橙子、咖啡果与草木精华，解锁星铃的基础收获功能。")
quest("ascend_garden_3","丰饶Ⅲ · 摇响星铃","ascend_garden_2",{["build:stella_abundance_bell"]=1},nil,nil,"亲手制作丰饶星铃。试炼阶段可以收获附近已经成熟的植物。")
quest("ascend_garden_4","丰饶Ⅳ · 春天听我号令","ascend_garden_3",{["feat:star_harvest"]=1},nil,
    {talents={"abundance"}},"用星铃成功收获一次植物，解锁完整的催熟、增产与自动补种。")
quest("ascend_battle_1","歼星Ⅰ · 剑阵初鸣","ascend_begin",{["feat:star_sword"]=1},nil,
    {talents={"swords"}},"持星璃专属武器亲自击败一只蜘蛛战士，唤醒万星归剑。")
quest("ascend_battle_2","歼星Ⅱ · 凝住一场星雨","ascend_battle_1",nil,{{"stella_kuorong",1},{"stella_nongsuo",1}},
    {talents={"starfall"}},"提交专属星源材料，解锁人物技能轮盘中的天穹歼星。")
quest("ascend_battle_3","歼星Ⅲ · 天幕在我手中","ascend_battle_2",{["feat:starfall_hit"]=1},nil,nil,"通过人物技能轮盘释放天穹歼星，命中一次敌人。")
quest("ascend_battle_4","歼星Ⅳ · 星冕不灭","ascend_battle_3",{["kill:deerclops"]=1},nil,
    {talents={"crown"}},"击败独眼巨鹿，获得致命伤害前重生的星冕。已有个人击杀记录同样有效。")
quest("ascend_final","终章 · 群星听我号令",{"ascend_forge_4","ascend_garden_4","ascend_battle_4"},nil,
    {{"stella_kuorong",1},{"stella_universal_stardust",100}},{talents={"core"},luck=100},"完成三条专属路线，提交星源结晶与万象星砂，唤醒永恒星核。")
return result
