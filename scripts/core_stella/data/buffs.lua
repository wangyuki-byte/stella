---@type data_buff[]
local data = {
    --料理
    {
        id = 'stella_juice',
        onattachedfn = function(inst, target, id)
            if target and target:HasTag('player') and target.components.locomotor then
                target.components.locomotor:SetExternalSpeedMultiplier(inst, "stella_juice_speed", 1.25)
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target and target.components.locomotor then
                target.components.locomotor:RemoveExternalSpeedMultiplier(inst, "stella_juice_speed")
            end
        end,
        duration = 300, -- 持续60秒
        buff_string = "速度提升",
        attached_string = "充满活力！",
        detached_string = "果汁的效果消失了。",
    },
    {
        id = 'stella_chocolate',
        onattachedfn = function(inst, target, id)
            if target and target:HasTag('player') and target.components.sanity then
                target.components.sanity.externalmodifiers:SetModifier(inst, 1.5, "stella_chocolate") -- 精神回复加快
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target and target.components.sanity then
                target.components.sanity.externalmodifiers:RemoveModifier(inst, "stella_chocolate")
            end
        end,
        duration = 300,
        buff_string = "精神恢复提升",
        attached_string = "心情愉快！",
        detached_string = "巧克力的甜蜜感消失了。",
    },
    {
        id = 'stella_cupcake',
        onattachedfn = function(inst, target, id)
            if target and target:HasTag('player') and target.components.combat then
                target.components.combat.externaldamagetakenmultipliers:SetModifier(inst, 0.7, "stella_cupcake") -- 受到伤害减少30%
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target and target.components.combat then
                target.components.combat.externaldamagetakenmultipliers:RemoveModifier(inst, "stella_cupcake")
            end
        end,
        duration = 300,
        buff_string = "防御力提升",
        attached_string = "坚不可摧！",
        detached_string = "蛋糕的守护消失了。",
    },
    {
        id = 'stella_nuggets',
        onattachedfn = function(inst, target, id)
            if target and target:HasTag('player') and target.components.combat then
                target.components.combat.externaldamagemultipliers:SetModifier(inst, 1.3, "stella_nuggets") -- 攻击力提升
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target and target.components.combat then
                target.components.combat.externaldamagemultipliers:RemoveModifier(inst, "stella_nuggets")
            end
        end,
        duration = 300,
        buff_string = "攻击力提升",
        attached_string = "力量充沛！",
        detached_string = "炸鸡块的劲头消失了。",
    },


    {
        id = 'stella_cc_coffee',
        onattachedfn = function(inst, target, id)
            if target and target:HasTag('player') then
                if target.components.combat then
                    target.components.combat.externaldamagemultipliers:SetModifier(inst, 3.0, "stella_cc_coffee") -- 攻击力提升3倍
                end
                if target.components.locomotor then
                    target.components.locomotor:SetExternalSpeedMultiplier(inst, "stella_cc_coffee_speed", 2.0)
                end
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target and target.components.combat then
                target.components.combat.externaldamagemultipliers:RemoveModifier(inst, "stella_cc_coffee")
            end
            if target and target.components.locomotor then
                target.components.locomotor:RemoveExternalSpeedMultiplier(inst, "stella_cc_coffee_speed")
            end
        end,
        duration = 300,
        buff_string = "攻击力与速度大幅提升",
        attached_string = "咖啡让你精力充沛！",
        detached_string = "咖啡的劲头消失了。",
    },

    -------------------------------------药水----------------------------------------

    --速度药水
    {
        id = 'stella_speed',
        onattachedfn = function(inst, target, id)
            if target and target.components.locomotor then
                target.components.locomotor:SetExternalSpeedMultiplier(inst, "stella_speed", 1.5)
            end
            if target.components.talker then
                target.components.talker:Say("感觉速度变快了！")
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target and target.components.locomotor then
                target.components.locomotor:RemoveExternalSpeedMultiplier(inst, "stella_speed")
            end
            if target.components.talker then
                target.components.talker:Say("速度恢复正常。")
            end
        end,
        duration = 300,
        buff_string = "速度提升",
        attached_string = "感觉速度变快了！",
        detached_string = "速度恢复正常。",
    },
    --力量药水
    {
        id = 'stella_power',
        onattachedfn = function(inst, target, id)
            if target and target.components.combat then
                target.components.combat.externaldamagemultipliers:SetModifier(inst, 2, "stella_power")
                target.components.combat.externaldamagetakenmultipliers:SetModifier(inst, 0.5, "stella_power")
            end
            if target.components.talker then
                target.components.talker:Say("我感觉力大无穷！")
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target and target.components.combat then
                target.components.combat.externaldamagemultipliers:RemoveModifier(inst, "stella_power")
                target.components.combat.externaldamagetakenmultipliers:RemoveModifier(inst, "stella_power")
            end
            if target.components.talker then
                target.components.talker:Say("力量恢复正常。")
            end
        end,
        duration = 300,
        buff_string = "力量提升",
        attached_string = "我感觉力大无穷！",
        detached_string = "力量恢复正常。",
    },
    --浮空药水
    {
        id = 'stella_float',
        onattachedfn = function(inst, target, id)
            if not target.components.drownable then
                target:AddComponent("drownable")
            end
            target.components.drownable.enabled = false
            if target.Physics then
                target.Physics:ClearCollidesWith(COLLISION.BOAT_LIMITS)       --船
                target.Physics:ClearCollidesWith(COLLISION.LAND_OCEAN_LIMITS) --陆地海洋之间的限制
                -- target.Physics:ClearCollidesWith(COLLISION.GROUND) --地面
                target.Physics:ClearCollidesWith(COLLISION.OBSTACLES)         --所有物体碰撞
                target.Physics:ClearCollidesWith(COLLISION.SMALLOBSTACLES)    --小物体碰撞
            end
            -- 水花特效
            inst.stella_float_fx_task = inst:DoPeriodicTask(0.3, function()
                if target.components.drownable and target.components.drownable:IsOverWater() then
                    if target.sg ~= nil and target.sg:HasStateTag("moving") then
                        local waterfx = SpawnPrefab("weregoose_splash_med1")
                        local waterfx2 = SpawnPrefab("weregoose_splash_less1")
                        waterfx.entity:SetParent(target.entity)
                        waterfx2.entity:SetParent(target.entity)
                    end
                end
            end)
            if target.components.talker then
                target.components.talker:Say("我可以踏水而行了！")
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target.components.drownable then
                target.components.drownable.enabled = true
            end
            if target.Physics then
                target.Physics:CollidesWith(COLLISION.BOAT_LIMITS)
                target.Physics:CollidesWith(COLLISION.LAND_OCEAN_LIMITS)
                -- target.Physics:CollidesWith(COLLISION.GROUND)
                target.Physics:CollidesWith(COLLISION.OBSTACLES)
                target.Physics:CollidesWith(COLLISION.SMALLOBSTACLES)
            end
            -- 清理水花特效任务
            if inst.stella_float_fx_task then
                inst.stella_float_fx_task:Cancel()
                inst.stella_float_fx_task = nil
            end
            if target.components.talker then
                target.components.talker:Say("踏水效果消失了。")
            end
        end,
        duration = 150,
        buff_string = "踏水",
        attached_string = "我可以踏水而行了！",
        detached_string = "踏水效果消失了。",
    },
    --隐身药水
    {
        id = 'stella_invisible',
        onattachedfn = function(inst, target, id)
            target:AddTag("stella_alt")
            if target.components.talker then
                target.components.talker:Say("我隐身了！")
            end
        end,
        ondetachedfn = function(inst, target, id)
            target:RemoveTag("stella_alt")
            if target.components.talker then
                target.components.talker:Say("隐身效果消失了。")
            end
        end,
        duration = 300,
        buff_string = "隐身",
        attached_string = "我隐身了！",
        detached_string = "隐身效果消失了。",
    },
    -- 饱腹药水
    {
        id = 'stella_hunger',
        onattachedfn = function(inst, target, id)
            if target and target.components.hunger then
                target.components.hunger:DoDelta(100)
                target.components.hunger:SetRate(0)
            end
            if target.components.talker then
                target.components.talker:Say("我感觉不饿了！")
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target.components.hunger then
                target.components.hunger:SetRate(TUNING.WILSON_HUNGER_RATE)
            end
        end,
        duration = 480,
        buff_string = "饱腹",
        attached_string = "我感觉不饿了！",
        detached_string = "饱腹药水效果结束。",
    },
    -- 星辉药水
    {
        id = 'stella_starlight',
        onattachedfn = function(inst, target, id)
            if target and not target.Light then
                target.entity:AddLight()
            end
            if target.Light then
                target.Light:SetIntensity(0.8)
                target.Light:SetRadius(30)
                target.Light:SetFalloff(0.7)
                target.Light:SetColour(180 / 255, 195 / 255, 255 / 255)
                target.Light:Enable(true)
            end
            if target.components.talker then
                target.components.talker:Say("星光照亮了黑夜！")
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target.Light then
                target.Light:Enable(false)
            end
            if target.components.talker then
                target.components.talker:Say("星光消散了。")
            end
        end,
        duration = 300,
        buff_string = "星辉",
        attached_string = "星光照亮了黑夜！",
        detached_string = "星光消散了。",
    },

    -- 雷霆药水
    {
        id = 'stella_thunder',
        onattachedfn = function(inst, target, id)
            target:AddTag("stella_thunderpower")
            if not target.stella_thunderattackfn then
                target.stella_thunderattackfn = function(doer, data)
                    if data and data.target and data.target ~= doer and doer:HasTag("stella_thunderpower") then
                        local weapon = doer.components.combat and doer.components.combat:GetWeapon() or nil
                        if weapon and weapon.components.weapon and not weapon.components.weapon.electric then
                            weapon.components.weapon:SetElectric()
                            weapon:DoTaskInTime(2, function(w)
                                if w and w.components.weapon then
                                    w.components.weapon.electric = nil
                                end
                            end)
                        end
                    end
                end
                target:ListenForEvent("onattackother", target.stella_thunderattackfn)
            end
            if target.components.talker then
                target.components.talker:Say("我的攻击带上了雷电之力！")
            end
        end,
        ondetachedfn = function(inst, target, id)
            target:RemoveTag("stella_thunderpower")
            if target.stella_thunderattackfn then
                target:RemoveEventCallback("onattackother", target.stella_thunderattackfn)
                target.stella_thunderattackfn = nil
            end
            if target.components.talker then
                target.components.talker:Say("雷电之力消散了。")
            end
        end,
        duration = 300,
        buff_string = "雷霆之力",
        attached_string = "我的攻击带上了雷电之力！",
        detached_string = "雷电之力消散了。",
    },

    -- 幸运药水
    {
        id = 'stella_lucky',
        onattachedfn = function(inst, target, id)
            if target and target.components.luckuser then
                target.components.luckuser:SetLuckSource(99, "stella_potion_lucky")
            end
        end,
        ondetachedfn = function(inst, target, id)
            if target and target.components.luckuser then
                target.components.luckuser:RemoveLuckSource("stella_potion_lucky")
            end
        end,
        duration = 480,
        buff_string = "幸运",
        attached_string = "幸运值大幅提升！",
        detached_string = "幸运药水效果结束。",
    },
}


return data
