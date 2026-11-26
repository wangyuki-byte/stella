local ORDERS =
{
    { "troch",       { -214 + 18, 176 + 30 } }, --人物能力
    { "althemy",     { -62, 176 + 30 } },       --物品转换能力
    { "ability",     { 66 + 18, 176 + 30 } },   --其他能力
    { "allegiances", { 204, 176 + 30 } },       --暗影/月亮亲和
}

-- 构建技能树数据
local function BuildSkillsData(SkillTreeFns)
    local skills = {

        stella_ability_1 = {
            title = '步履生风',
            desc = '星璃的移动速度提高10%',
            icon = "stella_ability_1",
            pos = { -210, 90 },
            group = "ability",
            tags = { "ability" },
            onactivate = function(inst, fromload)
                if inst.components.locomotor then
                    inst.components.locomotor:SetExternalSpeedMultiplier(inst, "stella_ability_1", 1.1)
                end
            end,
            ondeactivate = function(inst)
                if inst.components.locomotor then
                    inst.components.locomotor:RemoveExternalSpeedMultiplier(inst, "stella_ability_1")
                end
            end,
            root = true,
            connects = {
                "stella_ability_2"
            },
        },

        stella_ability_2 = {
            title = '星辉庇佑',
            desc = '免疫夜晚和怪物的理智流失。',
            icon = "stella_ability_2",
            pos = { -210, 30 },
            group = "ability",
            tags = { "ability" },
            onactivate = function(inst, fromload)
                if inst.components.sanity then
                    inst.components.sanity.night_drain_mult = 0
                    inst.components.sanity.neg_aura_mult = 0
                end
            end,
            ondeactivate = function(inst)
                if inst.components.sanity then
                    inst.components.sanity.night_drain_mult = 1
                    inst.components.sanity.neg_aura_mult = 1
                end
            end,
            root = false,
        },

        stella_ability_3 = {
            title = '永恒工艺',
            desc = '星璃不会遗忘制作过的配方',
            icon = "stella_ability_3",
            pos = { -140, 90 },
            group = "ability",
            tags = { "ability" },
            onactivate = function(inst, fromload)

            end,
            ondeactivate = function(inst)

            end,
            root = true,
            connects = {
                "stella_ability_4"
            },
        },

        stella_ability_4 = {
            title = '星辰解析',
            desc = '星璃能够制作矮星和极光',
            icon = "stella_ability_4",
            pos = { -140, 30 },
            group = "ability",
            tags = { "ability" },
            onactivate = function(inst, fromload)
                if inst.components.builder then
                    inst.components.builder:UnlockRecipe("stella_stafflight")
                    inst.components.builder:UnlockRecipe("stella_staffcoldlight")
                end
            end,
            ondeactivate = function(inst)
                if inst.components.builder then
                    inst.components.builder:RemoveRecipe("stella_stafflight")
                    inst.components.builder:RemoveRecipe("stella_staffcoldlight")
                end
            end,
            root = false,
        },

        stella_troch_1 = {
            title = '疾风收获',
            desc = '迅捷地收获锅、晾肉架和农田中的成果。',
            icon = "stella_troch_1",
            pos = { -220, 221 },
            group = "troch",
            tags = { "troch" },
            onactivate = function(inst, fromload)
                inst:AddTag('stella_harvest')
            end,
            ondeactivate = function(inst)
                inst:RemoveTag('stella_harvest')
            end,
            root = true,
            connects = {
                "stella_troch_2"
            },
        },

        stella_troch_2 = {
            title = '灵巧采撷',
            desc = '更加高效地采集草、树枝等资源',
            icon = "stella_troch_2",
            pos = { -216, 176 },
            group = "troch",
            tags = { "troch" },
            onactivate = function(inst, fromload)
                inst:AddTag('fastpicker')
            end,
            ondeactivate = function(inst)
                inst:RemoveTag('fastpicker')
            end,
            root = false,
            connects = {
                "stella_troch_3"
            },
        },

        stella_troch_3 = {
            title = '匠心速造',
            desc = '加速物品的制造过程',
            icon = "stella_troch_3",
            pos = { -212, 126 },
            group = "troch",
            tags = { "troch" },
            onactivate = function(inst, fromload)
                inst:AddTag('stella_build')
            end,
            ondeactivate = function(inst)
                inst:RemoveTag('stella_build')
            end,
            root = false,
        },

        stella_troch_4 = {
            title = '星源过载',
            desc = '当星源>50%时,攻击倍率提升至1.25',
            icon = "stella_troch_4",
            pos = { -156, 221 },
            group = "troch",
            tags = { "troch" },
            onactivate = function(inst, fromload)
                -- 监听星源变化
                if inst._stella_corelia_overload_fn == nil then
                    inst._stella_corelia_overload_fn = function(inst)
                        local val = inst.components.stella_corelia and inst.components.stella_corelia:GetVal() or 0
                        local max = inst.components.stella_corelia and inst.components.stella_corelia.max or 0
                        if max > 0 and val / max > 0.5 then
                            if inst.components.combat then
                                inst.components.combat.externaldamagemultipliers:SetModifier("stella_troch_4", 1.25)
                            end
                        else
                            if inst.components.combat then
                                inst.components.combat.externaldamagemultipliers:RemoveModifier("stella_troch_4")
                            end
                        end
                    end
                    inst:ListenForEvent("stella_corelia_val_change", inst._stella_corelia_overload_fn)
                end
                -- 立即刷新一次
                if inst._stella_corelia_overload_fn then
                    inst._stella_corelia_overload_fn(inst)
                end
            end,
            ondeactivate = function(inst)
                -- 移除监听和加成
                if inst._stella_corelia_overload_fn then
                    inst:RemoveEventCallback("stella_corelia_val_change", inst._stella_corelia_overload_fn)
                    inst._stella_corelia_overload_fn = nil
                end
                if inst.components.combat then
                    inst.components.combat.externaldamagemultipliers:RemoveModifier("stella_troch_4")
                end
            end,
            root = true,
            connects = {
                "stella_troch_5"
            },
        },

        stella_troch_5 = {
            title = '星之祝福',
            desc = '星源值满时，会缓慢恢复生命与精神',
            icon = "stella_troch_5",
            pos = { -152, 176 },
            group = "troch",
            tags = { "troch" },
            onactivate = function(inst)
                if inst._stella_corelia_bless_task == nil then
                    inst._stella_corelia_bless_task = inst:DoPeriodicTask(10, function()
                        local corelia = inst.components.stella_corelia
                        if corelia and corelia:IsMax() then
                            if inst.components.health and not inst.components.health:IsDead() then
                                inst.components.health:DoDelta(1, true)
                            end
                            if inst.components.sanity and not inst.components.sanity:IsInsane() then
                                inst.components.sanity:DoDelta(1, true)
                            end
                        end
                    end)
                end
            end,
            ondeactivate = function(inst)
                if inst._stella_corelia_bless_task then
                    inst._stella_corelia_bless_task:Cancel()
                    inst._stella_corelia_bless_task = nil
                end
            end,
            root = false,
            connects = {
                "stella_troch_6"
            },
        },

        stella_troch_6 = {
            title = '星源涌动',
            desc = ' 加速星源恢复,每5秒自然回复1点。',
            icon = "stella_troch_6",
            pos = { -148, 125 },
            group = "troch",
            tags = { "troch" },
            onactivate = function(inst, fromload)
                inst.components.stella_corelia:SetPer(5)
            end,
            ondeactivate = function(inst)
                inst.components.stella_corelia:SetPer(10)
            end,
            root = false,
        },

        stella_troch_7 = {
            title = '植物亲和',
            desc = '收获蜂蜜不会被蜜蜂仇恨，食人花和亮茄不会攻击星璃',
            icon = "stella_troch_7",
            pos = { -100, 221 },
            group = "troch",
            tags = { "troch" },
            onactivate = function(inst, fromload)
                inst:AddTag('stella_plantfriend')
            end,
            ondeactivate = function(inst)
                inst:RemoveTag('stella_plantfriend')
            end,
            root = true,
            connects = {
                "stella_troch_8"
            },
        },

        stella_troch_8 = {
            title = '大地播种',
            desc = '无需耕地，即可将种子直接播撒入大地',
            icon = "stella_troch_8",
            pos = { -95, 176 },
            group = "troch",
            tags = { "troch" },
            onactivate = function(inst, fromload)
                inst:AddTag('stella_plantfriend2')
            end,
            ondeactivate = function(inst)
                inst:RemoveTag('stella_plantfriend2')
            end,
            root = false,
            connects = {
                "stella_troch_9"
            },
        },

        stella_troch_9 = {
            title = '自然之友',
            desc = '不会惊吓小动物，并能捡起兔子和鸟',
            icon = "stella_troch_9",
            pos = { -85, 125 },
            group = "troch",
            tags = { "troch" },
            onactivate = function(inst, fromload)
                inst:AddTag('stella_friend')
            end,
            ondeactivate = function(inst)
                inst:RemoveTag('stella_friend')
            end,
            root = false,
        },

        stella_althemy_1 = {
            title = '月淬琉璃',
            desc = '将两枚月岩的精粹凝炼成一片纯净的月亮碎片',
            icon = "stella_althemy_1",
            pos = { 125, 230 },
            group = "althemy",
            tags = { "althemy", "althemy1" },
            onactivate = function(inst)
                if inst.components.builder then
                    inst.components.builder:UnlockRecipe("stella_moonglass")
                end
            end,
            ondeactivate = function(inst)
                if inst.components.builder then
                    inst.components.builder:RemoveRecipe("stella_moonglass")
                end
            end,
            root = true,
            connects = {
                "stella_althemy_2"
            },
        },

        stella_althemy_2 = {
            title = '叶肉凝甲',
            desc = '融合三份叶肉的生命精华，塑造出坚韧的亮茄壳',
            icon = "stella_althemy_2",
            pos = { 115, 185 },
            group = "althemy",
            tags = { "althemy", "althemy1" },
            onactivate = function(inst, fromload)
                if inst.components.builder then
                    inst.components.builder:UnlockRecipe("stella_lunarplant_husk")
                end
            end,
            ondeactivate = function(inst)
                if inst.components.builder then
                    inst.components.builder:RemoveRecipe("stella_lunarplant_husk")
                end
            end,
            root = false,
            connects = {
                "stella_althemy_3"
            },
        },

        stella_althemy_3 = {
            title = '辉光熔铸',
            desc = '汇聚三片玻璃碎片的纯粹光辉，熔铸成纯粹辉煌',
            icon = "stella_althemy_3",
            pos = { 118, 140 },
            group = "althemy",
            tags = { "althemy", "althemy1" },
            onactivate = function(inst, fromload)
                if inst.components.builder then
                    inst.components.builder:UnlockRecipe("stella_purebrilliance")
                end
            end,
            ondeactivate = function(inst)
                if inst.components.builder then
                    inst.components.builder:RemoveRecipe("stella_purebrilliance")
                end
            end,
            root = false,
        },

        stella_althemy_4 = {
            title = '暗沼织影',
            desc = '消耗两株芦苇的精华，编织出一片蕴含暗影之力的碎布',
            icon = "stella_althemy_4",
            pos = { 200, 230 },
            group = "althemy",
            tags = { "althemy", "althemy2" },
            onactivate = function(inst, fromload)
                if inst.components.builder then
                    inst.components.builder:UnlockRecipe("stella_voidcloth")
                end
            end,
            ondeactivate = function(inst)
                if inst.components.builder then
                    inst.components.builder:RemoveRecipe("stella_voidcloth")
                end
            end,
            root = true,
            connects = {
                "stella_althemy_5"
            },
        },

        stella_althemy_5 = {
            title = '绝望锻石',
            desc = '将三片暗影碎布的绝望之力锻造成坚硬的绝望石',
            icon = "stella_althemy_5",
            pos = { 200, 185 },
            group = "althemy",
            tags = { "althemy", "althemy2" },
            onactivate = function(inst, fromload)
                if inst.components.builder then
                    inst.components.builder:UnlockRecipe("stella_dreadstone")
                end
            end,
            ondeactivate = function(inst)
                if inst.components.builder then
                    inst.components.builder:RemoveRecipe("stella_dreadstone")
                end
            end,
            root = false,
            connects = {
                "stella_althemy_6"
            },
        },

        stella_althemy_6 = {
            title = '梦魇凝惧',
            desc = '凝聚三份噩梦燃料的恐惧本源，提炼出纯粹恐惧',
            icon = "stella_althemy_6",
            pos = { 200, 140 },
            group = "althemy",
            tags = { "althemy", "althemy2" },
            onactivate = function(inst, fromload)
                if inst.components.builder then
                    inst.components.builder:UnlockRecipe("stella_horrorfuel")
                end
            end,
            ondeactivate = function(inst)
                if inst.components.builder then
                    inst.components.builder:RemoveRecipe("stella_horrorfuel")
                end
            end,
            root = false,
        },


        stella_althemy_lock_1 = {
            desc = '学习月亮转化以开启',
            pos = { 130, 100 },
            group = "althemy",
            tags = { "althemy", "look" },
            root = true,
            lock_open = function(prefabname, activatedskills, readonly)
                return SkillTreeFns.CountTags(prefabname, "althemy1", activatedskills) > 2
            end,
            connects = {
                "stella_althemy_7"
            },
        },

        stella_althemy_lock_2 = {
            desc = '学习暗影转化以开启',
            pos = { 215, 100 },
            group = "althemy",
            tags = { "althemy", "look" },
            root = true,
            lock_open = function(prefabname, activatedskills, readonly)
                return SkillTreeFns.CountTags(prefabname, "althemy2", activatedskills) > 2
            end,
            connects = {
                "stella_althemy_8"
            },
        },

        stella_althemy_7 = {
            title = '辉冕熔铸',
            desc = '学会制作启迪碎片和启迪之冠',
            icon = "stella_althemy_7",
            pos = { 125, 50 },
            group = "althemy",
            tags = { "althemy" },
            onactivate = function(inst, fromload)
                if inst.components.builder then
                    inst.components.builder:UnlockRecipe("stella_alterguardianhatshard")
                    inst.components.builder:UnlockRecipe("stella_alterguardianhat")
                end
            end,
            ondeactivate = function(inst)
                if inst.components.builder then
                    inst.components.builder:RemoveRecipe("stella_alterguardianhatshard")
                    inst.components.builder:RemoveRecipe("stella_alterguardianhat")
                end
            end,
        },

        stella_althemy_8 = {
            title = '骸骨重塑',
            desc = '学会制作骨头盔甲和暗影心房',
            icon = "stella_althemy_8",
            pos = { 210, 50 },
            group = "althemy",
            tags = { "althemy" },
            onactivate = function(inst, fromload)
                if inst.components.builder then
                    inst.components.builder:UnlockRecipe("stella_armorskeleton")
                    inst.components.builder:UnlockRecipe("stella_shadowheart")
                end
            end,
            ondeactivate = function(inst)
                if inst.components.builder then
                    inst.components.builder:RemoveRecipe("stella_armorskeleton")
                    inst.components.builder:RemoveRecipe("stella_shadowheart")
                end
            end,
        },

        stella_allegiances_lock_1 = {
            desc = '学习12个技能后开启',
            pos = { 0, 180 },
            group = "allegiances",
            tags = { "allegiances", "look" },
            root = true,
            lock_open = function(prefabname, activatedskills, readonly)
                if SkillTreeFns.CountSkills(prefabname, activatedskills) >= 12
                    and SkillTreeFns.CountTags(prefabname, "lunar_favor", activatedskills) == 0 then
                    return true
                end
                return nil
            end,
            connects = {
                "stella_allegiances_1",
            },
        },
        stella_allegiances_1 = {
            title = '暗影亲和',
            desc = '对月亮生物造成伤害增加20%，对暗影生物受到伤害减少20%',
            icon = "stella_allegiances_1",
            pos = { 0, 130 },
            group = "allegiances",
            tags = { "allegiances", 'shadow_favor' },
            onactivate = function(inst, fromload)
                inst:AddTag("player_shadow_aligned")
                local damagetyperesist = inst.components.damagetyperesist
                if damagetyperesist then
                    damagetyperesist:AddResist("shadow_aligned", inst, 0.8)
                end
                local damagetypebonus = inst.components.damagetypebonus
                if damagetypebonus then
                    damagetypebonus:AddBonus("lunar_aligned", inst, 1.2)
                end
            end,
            ondeactivate = function(inst, fromload)
                inst:RemoveTag("player_shadow_aligned")
                local damagetyperesist = inst.components.damagetyperesist
                if damagetyperesist then
                    damagetyperesist:RemoveResist("shadow_aligned", inst)
                end
                local damagetypebonus = inst.components.damagetypebonus
                if damagetypebonus then
                    damagetypebonus:RemoveBonus("lunar_aligned", inst)
                end
            end,
        },

        stella_allegiances_lock_2 = {
            desc = '学习12个技能后开启',
            pos = { 0, 80 },
            group = "allegiances",
            tags = { "allegiances", "look" },
            root = true,
            lock_open = function(prefabname, activatedskills, readonly)
                if SkillTreeFns.CountSkills(prefabname, activatedskills) >= 12
                    and SkillTreeFns.CountTags(prefabname, "shadow_favor", activatedskills) == 0 then
                    return true
                end
                return nil
            end,
            connects = {
                "stella_allegiances_2"
            },
        },

        stella_allegiances_2 = {
            title = '月亮亲和',
            desc = '对暗影生物造成伤害增加20%，对月亮生物受到伤害减少20%',
            icon = "stella_allegiances_2",
            pos = { 0, 40 },
            group = "allegiances",
            tags = { "allegiances", 'lunar_favor' },
            onactivate = function(inst, fromload)
                inst:AddTag("player_lunar_aligned")
                local damagetyperesist = inst.components.damagetyperesist
                if damagetyperesist then
                    damagetyperesist:AddResist("lunar_aligned", inst, 0.8)
                end
                local damagetypebonus = inst.components.damagetypebonus
                if damagetypebonus then
                    damagetypebonus:AddBonus("shadow_aligned", inst, 1.2)
                end
            end,
            ondeactivate = function(inst, fromload)
                inst:RemoveTag("player_lunar_aligned")
                local damagetyperesist = inst.components.damagetyperesist
                if damagetyperesist then
                    damagetyperesist:RemoveResist("lunar_aligned", inst)
                end
                local damagetypebonus = inst.components.damagetypebonus
                if damagetypebonus then
                    damagetypebonus:RemoveBonus("shadow_aligned", inst)
                end
            end,
        },
    }

    return {
        SKILLS = skills,
        ORDERS = ORDERS,
    }
end

return BuildSkillsData
