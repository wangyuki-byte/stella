local net_smallbyte = GLOBAL.net_smallbyte

AddPrefabPostInit("stella_sword5", function(inst)
    -- 主从都加tag
    inst:AddTag("show_bleed_layer_ui")

    -- net变量同步层数
    if not inst._stella_bleed_layer_net then
        inst._stella_bleed_layer_net = net_smallbyte(inst.GUID, "stella_bleed_layer", "stella_bleed_layer_dirty")
    end

    if not TheWorld.ismastersim then
        return
    end

    inst._stella_bleed_layer = 0

    inst.components.weapon:SetOnAttack(function(inst, attacker, target)
        -- 先同步层数到武器
        inst._stella_bleed_layer = target._stella_bleed_layer or 0
        if inst._stella_bleed_layer_net then
            inst._stella_bleed_layer_net:set(inst._stella_bleed_layer or 0)
        end

        if target and target.components and target.components.health and not target:HasTag("player") then
            -- 50%概率叠加流血
            if math.random() < 0.5 then
                target._stella_bleed_layer = math.min((target._stella_bleed_layer or 0) + 1, 5)
                -- 刷新流血计时
                if target._stella_bleed_task then
                    target._stella_bleed_task:Cancel()
                    target._stella_bleed_task = nil
                end
                local duration = 5
                local tick = 1
                local function tickfn()
                    if not (target.components.health and not target.components.health:IsDead()) then
                        if target._stella_bleed_task then target._stella_bleed_task:Cancel() end
                        target._stella_bleed_task = nil
                        target._stella_bleed_layer = nil
                        return
                    end
                    local layer = target._stella_bleed_layer or 0
                    if layer > 0 then
                        local maxhp = target.components.health.maxhealth or 1
                        local dmg = maxhp * 0.002 * layer
                        target.components.health:DoDelta(-dmg, nil, "stella_bleed")
                    end
                end
                tickfn()
                target._stella_bleed_task = target:DoPeriodicTask(tick, tickfn)
                if target._stella_bleed_endtask then target._stella_bleed_endtask:Cancel() end
                target._stella_bleed_endtask = target:DoTaskInTime(duration, function()
                    if target._stella_bleed_task then target._stella_bleed_task:Cancel() end
                    target._stella_bleed_task = nil
                    target._stella_bleed_layer = nil
                end)
            end
            -- 吸血
            local layer = target._stella_bleed_layer or 0
            if layer > 0 and attacker and attacker.components and attacker.components.health then
                attacker.components.health:DoDelta(layer, nil, "stella_sword5_bleed")
            end
        end

        -- 攻击后再次同步层数到武器
        inst._stella_bleed_layer = target._stella_bleed_layer or 0
        if inst._stella_bleed_layer_net then
            inst._stella_bleed_layer_net:set(inst._stella_bleed_layer or 0)
        end
    end)
end)

-- 临渊：潮湿倍率伤害与加速
AddPrefabPostInit("stella_sword2", function(inst)
    if not TheWorld.ismastersim then return end

    local base_damage = inst.components.weapon.damage or 68

    local function UpdateSword2Damage(owner)
        local mult = 1
        if owner and owner.components and owner.components.moisture then
            local moisture = owner.components.moisture:GetMoisturePercent()
            if moisture > 0.8 then
                mult = 2
            elseif moisture > 0.5 then
                mult = 1.5
            elseif moisture > 0.2 then
                mult = 1.25
            end
        end
        inst.components.weapon:SetDamage(base_damage * mult)
    end

    -- 攻击时加速
    local function OnHitOther(attacker, data)
        if not (data and data.weapon and data.weapon.prefab == "stella_sword2") then return end
        local mult = 1
        if attacker and attacker.components and attacker.components.moisture then
            local moisture = attacker.components.moisture:GetMoisturePercent()
            if moisture > 0.8 then
                mult = 2
            elseif moisture > 0.5 then
                mult = 1.5
            elseif moisture > 0.2 then
                mult = 1.25
            end
        end
        if attacker and attacker.components.locomotor and mult > 1 then
            attacker.components.locomotor:SetExternalSpeedMultiplier(attacker, "stella_sword2_attack", 1.5)
            if attacker._stella_sword2_speedtask then
                attacker._stella_sword2_speedtask:Cancel()
            end
            attacker._stella_sword2_speedtask = attacker:DoTaskInTime(3, function()
                if attacker.components.locomotor then
                    attacker.components.locomotor:RemoveExternalSpeedMultiplier(attacker, "stella_sword2_attack")
                end
                attacker._stella_sword2_speedtask = nil
            end)
        end
    end

    inst:ListenForEvent("equipped", function(inst, data)
        if data and data.owner then
            UpdateSword2Damage(data.owner)
            if data.owner.stella_sword2_moisturetask then
                data.owner.stella_sword2_moisturetask:Cancel()
            end
            data.owner.stella_sword2_moisturetask = data.owner:DoPeriodicTask(0.2, function(owner)
                UpdateSword2Damage(owner)
            end)
            data.owner:ListenForEvent("onhitother", OnHitOther)
        end
    end)

    inst:ListenForEvent("unequipped", function(inst, data)
        if data and data.owner then
            if data.owner.stella_sword2_moisturetask then
                data.owner.stella_sword2_moisturetask:Cancel()
                data.owner.stella_sword2_moisturetask = nil
            end
            data.owner:RemoveEventCallback("onhitother", OnHitOther)
        end
        inst.components.weapon:SetDamage(base_damage)
    end)
end)

-- 灼炎神刃：体温倍率伤害+攻击提升体温
AddPrefabPostInit("stella_sword3", function(inst)
    if not TheWorld.ismastersim then return end

    local base_damage = inst.components.weapon.damage or 80

    local function UpdateSword3Damage(owner)
        local mult = 1
        local temp = owner and owner.components.temperature and owner.components.temperature:GetCurrent() or 37
        if temp > 70 then
            mult = 3
        elseif temp > 20 then
            mult = 1 + 2 * ((temp - 20) / 50)
        end
        inst.components.weapon:SetDamage(base_damage * mult)
    end

    -- 攻击时提升体温
    local function OnHitOther(attacker, data)
        if not (data and data.weapon and data.weapon.prefab == "stella_sword3") then return end
        if attacker and attacker.components.temperature then
            local temp = attacker.components.temperature:GetCurrent() or 37
            local add = 5 - 1.5 * math.min((temp - 20) / 50, 1)
            attacker.components.temperature:DoDelta(add)
        end
    end

    inst:ListenForEvent("equipped", function(inst, data)
        if data and data.owner then
            UpdateSword3Damage(data.owner)
            if data.owner.stella_sword3_temptask then
                data.owner.stella_sword3_temptask:Cancel()
            end
            data.owner.stella_sword3_temptask = data.owner:DoPeriodicTask(0.2, function(owner)
                UpdateSword3Damage(owner)
            end)
            data.owner:ListenForEvent("onhitother", OnHitOther)
        end
    end)

    inst:ListenForEvent("unequipped", function(inst, data)
        if data and data.owner then
            if data.owner.stella_sword3_temptask then
                data.owner.stella_sword3_temptask:Cancel()
                data.owner.stella_sword3_temptask = nil
            end
            data.owner:RemoveEventCallback("onhitother", OnHitOther)
        end
        inst.components.weapon:SetDamage(base_damage)
    end)
end)
