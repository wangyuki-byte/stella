---@type {main:table<PrefabID,data_trade_item[]>,map:table<PrefabID,table<PrefabID,data_trade_item_fixed>>}
local tradedata = {}

-- ★ 加攻击力的那几项不再自己算一个数直接写 weapon.damage，
-- 一律交给它统一合成，免得和"击杀怪物加攻击"(stella_sword_killbonus)互相覆盖。
local WeaponDamage = require('core_stella/utils/weapondamage')

---只填此表
tradedata.main = {
    --羽衣
    stella_cloth = {
        {
            prefab = 'moonrocknugget',
            str = '增加位面防御',
            fn = function(item, trader, doer, after_num)
                if trader.components.planardefense then
                    trader.components.planardefense.basedefense = trader.components.planardefense.basedefense + 1
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.planardefense then
                    trader.components.planardefense.basedefense = trader.components.planardefense.basedefense + total_num
                end
            end
        },
    },

    stella_hammer = {
        {
            prefab = "lunar_seed",
            str = '提升掉落概率',
            max = 10,
            fn = function(item, trader, doer, after_num)
                if trader.drop_num then
                    trader.drop_num = trader.drop_num + 0.2
                end
            end,
            fn_load = function(trader, total_num)
                if trader.drop_num then
                    trader.drop_num = trader.drop_num + 0.2 * total_num
                end
            end
        },
    },

    -- --咕咕帽
    stella_hat = {
        {
            prefab = 'tentaclespots',
            str = '增加防水值',
            fn = function(item, trader, doer, after_num)
                local var = trader.components.waterproofer:GetEffectiveness()
                trader.components.waterproofer:SetEffectiveness(var + 0.1)
            end,
            fn_load = function(trader, total_num)
                local var = trader.components.waterproofer:GetEffectiveness()
                trader.components.waterproofer:SetEffectiveness(var + 0.1 * total_num)
            end
        },
        {
            prefab = 'petals',
            str = '增加回san值',
            fn = function(item, trader, doer, after_num)
                local val = trader.components.equippable.dapperness
                trader.components.equippable.dapperness = val + 0.1 / 54
            end,
            fn_load = function(trader, total_num)
                local val = trader.components.equippable.dapperness
                trader.components.equippable.dapperness = val + (0.1 / 54) * total_num
            end
        },
        {
            prefab = 'beefalowool',
            str = '增加保暖值',
            fn = function(item, trader, doer, after_num)
                trader.winter_insulation = (trader.winter_insulation or 0) + 1
            end,
            fn_load = function(trader, total_num)
                trader.winter_insulation = (trader.winter_insulation or 0) + 1 * total_num
            end
        },
        {
            prefab = 'cactus_flower',
            str = '增加散热值',
            fn = function(item, trader, doer, after_num)
                trader.summer_insulation = (trader.summer_insulation or 0) + 1
            end,
            fn_load = function(trader, total_num)
                trader.summer_insulation = (trader.summer_insulation or 0) + 1 * total_num
            end
        },
    },

    --星之剑
    stella_sword = {
        {
            prefab = 'ruins_bat',
            str = '增加伤害',
            fn = function(item, trader, doer, after_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_ruins_bat', db.ruins_bat.dmg * after_num)
            end,
            fn_load = function(trader, total_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_ruins_bat', db.ruins_bat.dmg * total_num)
            end
        },
        {
            prefab = 'dragon_scales',
            str = '增加伤害',
            fn = function(item, trader, doer, after_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_dragon_scales', db.dragon_scales.dmg * after_num)
            end,
            fn_load = function(trader, total_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_dragon_scales', db.dragon_scales.dmg * total_num)
            end
        },
        {
            prefab = 'shroom_skin',
            str = '增加伤害',
            fn = function(item, trader, doer, after_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_shroom_skin', db.shroom_skin.dmg * after_num)
            end,
            fn_load = function(trader, total_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_shroom_skin', db.shroom_skin.dmg * total_num)
            end
        },
        {
            prefab = 'walrus_tusk',
            str = '增加移速',
            max = 20,
            fn = function(item, trader, doer, after_num)
                if trader.components.equippable then
                    local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                    local res = 1.15 + db.walrus_tusk.speed * after_num
                    if res > 0 then
                        trader.components.equippable.walkspeedmult = res
                    end
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.equippable then
                    local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                    local res = 1.15 + db.walrus_tusk.speed * total_num
                    if res > 0 then
                        trader.components.equippable.walkspeedmult = res
                    end
                end
            end
        },
        {
            prefab = 'alterguardianhatshard',
            str = '增加位面伤害',
            fn = function(item, trader, doer, after_num)
                if trader.components.planardamage then
                    local damage = trader.components.planardamage:GetBaseDamage()
                    local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                    local res = damage + db.alterguardianhatshard.dmg
                    if res > 0 then
                        trader.components.planardamage:SetBaseDamage(res)
                    end
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.planardamage then
                    local damage = trader.components.planardamage:GetBaseDamage()
                    local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                    local res = damage + db.alterguardianhatshard.dmg * total_num
                    if res > 0 then
                        trader.components.planardamage:SetBaseDamage(res)
                    end
                end
            end
        },
        {
            prefab = 'purebrilliance',
            str = '增加对暗影阵容增伤',
            fn = function(item, trader, doer, after_num)
                trader.shadow_buff = (trader.shadow_buff or 0) + 1
            end,
            fn_load = function(trader, total_num)
                trader.shadow_buff = (trader.shadow_buff or 0) + 1 * total_num
            end
        },
        {
            prefab = 'horrorfuel',
            str = '增加对月亮阵容增伤',
            fn = function(item, trader, doer, after_num)
                trader.moon_buff = (trader.moon_buff or 0) + 1
            end,
            fn_load = function(trader, total_num)
                trader.moon_buff = (trader.moon_buff or 0) + 1 * total_num
            end
        },
    },

    --佩罗洛背包
    stella_backpack = {
        {
            prefab = 'bluegem',
            str = '增加保鲜',
            fn = function(item, trader, doer, after_num)
                if trader.components.preserver then
                    local val = trader.components.preserver:GetPerishRateMultiplier(trader)
                    trader.components.preserver:SetPerishRateMultiplier(val - 0.1)
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.preserver then
                    local val = trader.components.preserver:GetPerishRateMultiplier(trader)
                    trader.components.preserver:SetPerishRateMultiplier(val - 0.1 * total_num)
                end
            end
        },
        {
            prefab = 'ruinshat',
            str = '增加护甲吸收值',
            max = 6,
            fn = function(item, trader, doer, after_num)
                if trader.components.armor then
                    local val = trader.components.armor:GetAbsorption()
                    trader.components.armor:SetAbsorption(val + 0.15)
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.armor then
                    local val = trader.components.armor:GetAbsorption()
                    trader.components.armor:SetAbsorption(val + 0.15 * total_num)
                end
            end
        },
        {
            prefab = 'moonrocknugget',
            str = '增加位面防御',
            fn = function(item, trader, doer, after_num)
                if trader.components.planardefense then
                    trader.components.planardefense.basedefense = trader.components.planardefense.basedefense + 1
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.planardefense then
                    trader.components.planardefense.basedefense = trader.components.planardefense.basedefense + total_num
                end
            end
        },
    },
    -- stella_staff
    stella_staff = {
        {
            prefab = 'walrus_tusk',
            str = '增加移速',
            max = 20,
            fn = function(item, trader, doer, after_num)
                if trader.components.equippable then
                    local res = 1.3 + 0.05 * after_num
                    if res > 0 then
                        trader.components.equippable.walkspeedmult = res
                    end
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.equippable then
                    local res = 1.3 + 0.05 * total_num
                    if res > 0 then
                        trader.components.equippable.walkspeedmult = res
                    end
                end
            end
        },
        {
            prefab = 'alterguardianhatshard',
            str = '增加位面伤害',
            fn = function(item, trader, doer, after_num)
                if trader.components.planardamage then
                    local damage = trader.components.planardamage:GetBaseDamage()
                    local res = damage + 5
                    if res > 0 then
                        trader.components.planardamage:SetBaseDamage(res)
                    end
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.planardamage then
                    local damage = trader.components.planardamage:GetBaseDamage()
                    local res = damage + 5 * total_num
                    if res > 0 then
                        trader.components.planardamage:SetBaseDamage(res)
                    end
                end
            end
        },
    },

    -- stella_gun
    stella_gun = {
        {
            prefab = 'walrus_tusk',
            str = '增加移速',
            max = 20,
            fn = function(item, trader, doer, after_num)
                if trader.components.equippable then
                    local res = 1.35 + 0.05 * after_num
                    if res > 0 then
                        trader.components.equippable.walkspeedmult = res
                    end
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.equippable then
                    local res = 1.35 + 0.05 * total_num
                    if res > 0 then
                        trader.components.equippable.walkspeedmult = res
                    end
                end
            end
        },
        {
            prefab = 'alterguardianhatshard',
            str = '增加位面伤害',
            fn = function(item, trader, doer, after_num)
                if trader.components.planardamage then
                    local damage = trader.components.planardamage:GetBaseDamage()
                    local res = damage + 5
                    if res > 0 then
                        trader.components.planardamage:SetBaseDamage(res)
                    end
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.planardamage then
                    local damage = trader.components.planardamage:GetBaseDamage()
                    local res = damage + 5 * total_num
                    if res > 0 then
                        trader.components.planardamage:SetBaseDamage(res)
                    end
                end
            end
        },
        {
            prefab = 'ruins_bat',
            str = '增加伤害',
            fn = function(item, trader, doer, after_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_ruins_bat', db.ruins_bat.dmg * after_num)
            end,
            fn_load = function(trader, total_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_ruins_bat', db.ruins_bat.dmg * total_num)
            end
        },
        {
            prefab = 'dragon_scales',
            str = '增加伤害',
            fn = function(item, trader, doer, after_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_dragon_scales', db.dragon_scales.dmg * after_num)
            end,
            fn_load = function(trader, total_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_dragon_scales', db.dragon_scales.dmg * total_num)
            end
        },
        {
            prefab = 'shroom_skin',
            str = '增加伤害',
            fn = function(item, trader, doer, after_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_shroom_skin', db.shroom_skin.dmg * after_num)
            end,
            fn_load = function(trader, total_num)
                local db = TUNING.MOD_STELLA.weapon.stella_sword.lvlup
                WeaponDamage.SetBonus(trader, 'trade_shroom_skin', db.shroom_skin.dmg * total_num)
            end
        },
    },

    -- stella_gezhixing_sword
    stella_gezhixing_sword = {
        {
            prefab = 'walrus_tusk',
            str = '增加移速',
            max = 20,
            fn = function(item, trader, doer, after_num)
                if trader.components.equippable then
                    local res = 1 + 0.05 * after_num
                    if res > 0 then
                        trader.components.equippable.walkspeedmult = res
                    end
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.equippable then
                    local res = 1 + 0.05 * total_num
                    if res > 0 then
                        trader.components.equippable.walkspeedmult = res
                    end
                end
            end
        },
        {
            prefab = 'alterguardianhatshard',
            str = '增加位面伤害',
            fn = function(item, trader, doer, after_num)
                if trader.components.planardamage then
                    local damage = trader.components.planardamage:GetBaseDamage()
                    local res = damage + 5
                    if res > 0 then
                        trader.components.planardamage:SetBaseDamage(res)
                    end
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.planardamage then
                    local damage = trader.components.planardamage:GetBaseDamage()
                    local res = damage + 5 * total_num
                    if res > 0 then
                        trader.components.planardamage:SetBaseDamage(res)
                    end
                end
            end
        },
    },

    -- stella_gezhixing_bow
    stella_gezhixing_bow = {
        {
            prefab = 'walrus_tusk',
            str = '增加移速',
            max = 20,
            fn = function(item, trader, doer, after_num)
                if trader.components.equippable then
                    local res = 1 + 0.05 * after_num
                    if res > 0 then
                        trader.components.equippable.walkspeedmult = res
                    end
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.equippable then
                    local res = 1 + 0.05 * total_num
                    if res > 0 then
                        trader.components.equippable.walkspeedmult = res
                    end
                end
            end
        },
        {
            prefab = 'alterguardianhatshard',
            str = '增加位面伤害',
            fn = function(item, trader, doer, after_num)
                if trader.components.planardamage then
                    local damage = trader.components.planardamage:GetBaseDamage()
                    local res = damage + 5
                    if res > 0 then
                        trader.components.planardamage:SetBaseDamage(res)
                    end
                end
            end,
            fn_load = function(trader, total_num)
                if trader.components.planardamage then
                    local damage = trader.components.planardamage:GetBaseDamage()
                    local res = damage + 5 * total_num
                    if res > 0 then
                        trader.components.planardamage:SetBaseDamage(res)
                    end
                end
            end
        },
    },
}

tradedata.map = {}
for target, tbl in pairs(tradedata.main) do
    tradedata.map[target] = {}
    ---@cast tbl data_trade_item_fixed
    for i, v in ipairs(tbl) do
        tradedata.map[target][v.prefab] = v
        v.index = i
    end
end

return tradedata
