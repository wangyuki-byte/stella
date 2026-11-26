---@diagnostic disable: lowercase-global, undefined-global, trailing-space
local data = {

    {
        namespace = "stella",
        skillid = "forcefield",
        hotkey = "forcefield",
        type = "down",
        skill_template_type = 'normal_with_CD',
        skill_template_normal_with_CD = {
            cd = 0,
        },
        avatar = { "stella" },
        fn = function(inst)
            if not (inst and inst.prefab == "stella") then
                return
            end
            -- 开关护盾
            if not inst.stella_forcefield then
                if not inst.components.stella_corelia or inst.components.stella_corelia:GetVal() < 5 then
                    if inst.components.talker then
                        inst.components.talker:Say("星源不足，无法开启护盾！")
                    end
                    return
                end
                inst.components.stella_corelia:DoDelta(-5)
                inst.stella_forcefield = true
                -- 免疫伤害（官方推荐写法）
                -- if inst.components.combat then
                --     inst.components.combat.externaldamagetakenmultipliers:SetModifier("stella_forcefield", 0)
                -- end
                -- 特效
                if inst.stella_forcefield_fx and inst.stella_forcefield_fx:IsValid() then
                    inst.stella_forcefield_fx:Remove()
                end
                inst.stella_forcefield_fx = SpawnPrefab("stella_xingyuan_armor")
                if inst.stella_forcefield_fx then
                    inst.stella_forcefield_fx.entity:SetParent(inst.entity)
                    inst.stella_forcefield_fx.Transform:SetPosition(0, 0.2, 0)
                end
                -- 持续消耗星源，星源为0自动关闭
                if inst.stella_forcefield_task then
                    inst.stella_forcefield_task:Cancel()
                end
                inst.stella_forcefield_task = inst:DoPeriodicTask(1, function()
                    if inst.components.stella_corelia then
                        inst.components.stella_corelia:DoDelta(-1)
                        if inst.components.stella_corelia:GetVal() <= 0 then
                            if inst.stella_forcefield_fx then
                                inst.stella_forcefield_fx:Remove()
                                inst.stella_forcefield_fx = nil
                            end
                            if inst.stella_forcefield_task then
                                inst.stella_forcefield_task:Cancel()
                                inst.stella_forcefield_task = nil
                            end
                            inst.stella_forcefield = nil
                            if inst.components.combat then
                                inst.components.combat.externaldamagetakenmultipliers:RemoveModifier("stella_forcefield")
                            end
                            if inst.components.talker then
                                inst.components.talker:Say("护盾消失！")
                            end
                        end
                    end
                end)
                if inst.components.talker then
                    inst.components.talker:Say("护盾开启！")
                end
            else
                -- 主动关闭
                if inst.stella_forcefield_fx then
                    inst.stella_forcefield_fx:Remove()
                    inst.stella_forcefield_fx = nil
                end
                if inst.stella_forcefield_task then
                    inst.stella_forcefield_task:Cancel()
                    inst.stella_forcefield_task = nil
                end
                inst.stella_forcefield = nil
                if inst.components.combat then
                    inst.components.combat.externaldamagetakenmultipliers:RemoveModifier("stella_forcefield")
                end
                if inst.components.talker then
                    inst.components.talker:Say("护盾关闭！")
                end
            end
        end,
    },

    -- {
    --     namespace = "stella",
    --     skillid = "lunar_fire",
    --     type = "down",
    --     skill_template_type = 'normal_with_CD',
    --     skill_template_normal_with_CD = {
    --         cd = 30, -- 30秒冷却
    --     },
    --     avatar = { "stella" },
    --     fn = function(inst)
    --         if not (inst and inst:HasTag("player") and inst.prefab == "stella") then
    --             return
    --         end
    --         -- 必须装备法杖
    --         local staff = inst.components.inventory and inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    --         if not (staff and staff.prefab == "stella_staff") then
    --             return
    --         end
    --         -- 冷却判定
    --         if inst._stella_lunarfire_cd and GetTime() < inst._stella_lunarfire_cd then
    --             if inst.components.talker then
    --                 inst.components.talker:Say("技能冷却中！")
    --             end
    --             return
    --         end
    --         -- 星源判定
    --         if not inst.components.stella_corelia or inst.components.stella_corelia:GetVal() < 30 then
    --             if inst.components.talker then
    --                 inst.components.talker:Say("星源不足！")
    --             end
    --             return
    --         end

    --         -- 消耗星源
    --         inst.components.stella_corelia:DoDelta(-30)
    --         -- 设置冷却
    --         inst._stella_lunarfire_cd = GetTime() + 0

    --         -- 释放月焰技能
    --         if TheWorld.ismastersim then
    --             if inst.components.channelcaster and not inst.components.channelcaster:IsChanneling() then
    --                 local fx = SpawnPrefab("flamethrower_fx")
    --                 -- local fx = SpawnPrefab("stella_flamethrower_fx")
    --                 fx.entity:SetParent(inst.entity)
    --                 fx:SetFlamethrowerAttacker(inst)
    --                 local time = 5
    --                 local endtask = fx:DoTaskInTime(time, function()
    --                     if inst.components.channelcaster then
    --                         inst.components.channelcaster:StopChanneling()
    --                     end
    --                 end)

    --                 fx:ListenForEvent("stopchannelcast", function()
    --                     if fx then
    --                         endtask:Cancel()
    --                         fx:KillFX()
    --                     end
    --                 end, inst)

    --                 inst.components.channelcaster:StartChanneling()
    --             end
    --         end
    --     end,
    -- },
    {
        namespace = "stella",
        skillid = "cat_huishou",
        hotkey = "cat_huishou",
        type = "down",
        skill_template_type = 'none',
        fn = function(inst)
            if inst and not inst:HasTag("stella_cat_huishou") then
                inst:AddTag("stella_cat_huishou")
                inst:DoTaskInTime(2, function()
                    if inst and inst:HasTag("stella_cat_huishou") then
                        inst:RemoveTag("stella_cat_huishou")
                    end
                end)
            end
        end,
    },

}


return data
