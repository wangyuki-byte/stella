local Scale = 1

local function CheckAndConsumeCorelia(inst, cost)
    if inst.components.stella_corelia and inst.components.stella_corelia:GetVal() >= cost then
        inst.components.stella_corelia:DoDelta(-cost)
        return true
    end
    inst:DoTaskInTime(1, function()
        if inst.components.talker then
            inst.components.talker:Say("星源值不足")
        end
    end)
    return false
end

local function StartAOETargeting(inst) -- 显示施法范围
    local playercontroller = ThePlayer.components.playercontroller
    if playercontroller ~= nil then
        playercontroller:StartAOETargetingUsing(inst)
    end
end

--星火
local function line_reticule_target_function(inst)
    if ThePlayer and ThePlayer.components.playercontroller ~= nil and ThePlayer.components.playercontroller.isclientcontrollerattached then
        return Vector3(ThePlayer.entity:LocalToWorldSpace(5, 0, 0))
    end
end

local function line_reticule_mouse_target_function(inst, mousepos)
    if mousepos ~= nil then
        local x, y, z = inst.Transform:GetWorldPosition()
        local dx = mousepos.x - x
        local dz = mousepos.z - z
        local l = dx * dx + dz * dz
        if l <= 0 then
            return inst.components.reticule.targetpos
        end
        l = 6.5 / math.sqrt(l)
        return Vector3(x + dx * l, 0, z + dz * l)
    end
end

local function line_reticule_update_position_function(inst, pos, reticule, ease, smoothing, dt)
    reticule.Transform:SetPosition(ThePlayer.Transform:GetWorldPosition())
    local rot1 = reticule:GetAngleToPoint(inst.components.reticule.targetpos)
    if ease and dt then
        local rot = reticule.Transform:GetRotation()
        local drot = ReduceAngle(rot1 - rot)
        rot1 = Lerp(rot, rot + drot, dt * smoothing)
    end
    reticule.Transform:SetRotation(rot1)
end

local function EndLunarFire(fx, doer)
    if doer.components.channelcaster then
        doer.components.channelcaster:StopChanneling()
    end
end

local function LunarFireSpellFn(inst, doer, pos)
    if not CheckAndConsumeCorelia(doer, 100) then
        return
    end
    if doer.components.channelcaster and not doer.components.channelcaster:IsChanneling() then
        local fxname = math.random() < 0.5 and "stella_flamethrower_fx" or "stella_flamethrower_fx_2"
        local fx = SpawnPrefab(fxname)
        fx.components.weapon:SetDamage(100)
        fx.components.planardamage:SetBaseDamage(50)
        fx.entity:SetParent(doer.entity)
        fx:SetFlamethrowerAttacker(doer)
        local endtask = fx:DoTaskInTime(10, EndLunarFire, doer)
        fx:ListenForEvent("stopchannelcast", function()
            if fx then
                endtask:Cancel()
                fx:KillFX()
                fx = nil
            end
        end, doer)
        if doer.components.channelcaster:StartChanneling() then
            return true
        end
        fx:Remove()
    end
end

local function ShouldRepratCast(inst, doer)
    if doer.replica.stella_corelia then
        return doer.replica.stella_corelia:GetVal() >= 10
    end
    return false
end

local function STELLA_MAGICROCK(inst, doer, pos)
    local cost = 10
    if not CheckAndConsumeCorelia(doer, cost) then
        return
    end
    -- 根据人物面向角度发射魔法飞弹
    local px, py, pz = doer.Transform:GetWorldPosition()
    local angle = doer.Transform:GetRotation()
    local fx = SpawnPrefab("stella_magic_stone")
    fx.Transform:SetPosition(px, py, pz)
    fx.Transform:SetRotation(angle)
    fx.Physics:SetMotorVel(16, 0, 0)
    return true
end

local function SummonMeteorSpellFn(inst, doer, pos)
    if not CheckAndConsumeCorelia(doer, 200) then
        return false
    end
    local num = math.random(15, 28)
    local x, y, z = pos:Get()
    for i = 1, num do
        inst:DoTaskInTime(0.2 * (i - 1), function()
            local angle = math.random() * 2 * math.pi
            local radius = math.random() * 3 + 1 -- 1~4格半径
            local dx = math.cos(angle) * radius
            local dz = math.sin(angle) * radius
            local meteor = SpawnPrefab("stella_shadowmeteor")
            if meteor then
                meteor.Transform:SetPosition(x + dx, 0, z + dz)
                meteor:SetSize("large")
                meteor.size = 3
            end
        end)
    end
    return true
end

local function ShouldRepeatCastMeteor(inst, doer)
    return doer.replica.stella_corelia and doer.replica.stella_corelia:GetVal() >= 100
end

local SPELLS = {
    ["stella_fenjian"] = {
        label = "飞剑",
        onselect = function(inst)
        end,
        execute = function(inst)
            SendModRPCToServer(MOD_RPC["stella"]["stella_feijian"])
        end,
        widget_scale = Scale,
        bank = "stella_magic_spell",
        build = "stella_magic_spell",
        anims =
        {
            open = { anim = "stella_fenjian" },
            close = { anim = "stella_fenjian_cooldown" },
        },
        checkopen = function(user)
            return user and user.replica.stella_wheel and user.replica.stella_wheel:GetMagic_1()
        end,
    },

    ["stella_fly"] = {
        label = "踏空",
        onselect = function(inst)
        end,
        execute = function(inst)
            SendModRPCToServer(MOD_RPC["stella"]["stella_fly"])
        end,
        widget_scale = Scale,
        bank = "stella_magic_spell",
        build = "stella_magic_spell",
        anims =
        {
            open = { anim = "stella_fly" },
            close = { anim = "stella_fly_cooldown" },
        },
        checkopen = function(user)
            return user and user.replica.stella_wheel and user.replica.stella_wheel:GetMagic_2()
        end,
    },

    ["stella_tigershark"] = {
        label = "虎鲨",
        onselect = function(inst)
        end,
        execute = function(inst)
            SendModRPCToServer(MOD_RPC["stella"]["stella_tigershark"])
        end,
        widget_scale = Scale,
        bank = "stella_magic_spell",
        build = "stella_magic_spell",
        anims =
        {
            open = { anim = "stella_tigershark" },
            close = { anim = "stella_tigershark_cooldown" },
        },
        checkopen = function(user)
            return user and user.replica.stella_wheel and user.replica.stella_wheel:GetMagic_3()
        end,
    },

    ["stella_star_flame"] = {
        label = "星火",
        onselect = function(inst)
            inst.components.spellbook:SetSpellName("星火")
            inst.components.spellbook:SetSpellAction(nil)
            inst.components.aoetargeting:SetDeployRadius(0)                                                 -- 部署所需范围
            inst.components.aoetargeting:SetShouldRepeatCastFn(nil)                                         -- 是否可以施法检测 不可重复施法
            inst.components.aoetargeting.reticule.reticuleprefab = "reticuleline"                           -- 施法范围特效预制体
            inst.components.aoetargeting.reticule.pingprefab = "reticulelineping"                           -- 施法后特效预制体

            inst.components.aoetargeting.reticule.mousetargetfn = line_reticule_mouse_target_function       -- 设置鼠标目标函数
            inst.components.aoetargeting.reticule.targetfn = line_reticule_target_function                  -- 设置目标选择函数
            inst.components.aoetargeting.reticule.updatepositionfn = line_reticule_update_position_function -- 设置更新位置函数

            if TheWorld.ismastersim then
                inst.components.aoetargeting:SetTargetFX(nil)
                inst.components.aoespell:SetSpellFn(LunarFireSpellFn)
                inst.components.spellbook:SetSpellFn(nil)
            end
        end,
        execute = StartAOETargeting,
        atlas = "images/wheel/stella_star_flame.xml",
        normal = "stella_star_flame.tex",
        widget_scale = Scale,
        checkenabled = function(user)
            --骑牛时候不能释放
            local rider = user and user.replica.rider
            return not (rider and rider:IsRiding())
        end,
    },
    ["stella_magicrock"] = {
        label = "魔法飞弹",
        onselect = function(inst)
            inst.components.spellbook:SetSpellName("魔法飞弹")
            inst.components.aoetargeting:SetDeployRadius(0)
            inst.components.aoetargeting:SetShouldRepeatCastFn(ShouldRepratCast)
            inst.components.aoetargeting.reticule.reticuleprefab = "reticuleline"
            inst.components.aoetargeting.reticule.pingprefab = "reticulelineping"
            inst.components.aoetargeting.reticule.mousetargetfn = line_reticule_mouse_target_function       -- 设置鼠标目标函数
            inst.components.aoetargeting.reticule.targetfn = line_reticule_target_function                  -- 设置目标选择函数
            inst.components.aoetargeting.reticule.updatepositionfn = line_reticule_update_position_function -- 设置更新位置函数
            if TheWorld.ismastersim then
                inst.components.aoetargeting:SetTargetFX(nil)
                inst.components.aoespell:SetSpellFn(STELLA_MAGICROCK)
                inst.components.spellbook:SetSpellFn(nil)
            end
        end,
        execute = StartAOETargeting,
        atlas = "images/wheel/stella_magicrock.xml",
        normal = "stella_magicrock.tex",
        widget_scale = Scale,
    },

    ["stella_meteor"] = {
        label = "天星",
        onselect = function(inst)
            inst.components.spellbook:SetSpellName("天星")
            inst.components.aoetargeting:SetDeployRadius(0)
            inst.components.aoetargeting:SetShouldRepeatCastFn(ShouldRepeatCastMeteor)
            inst.components.aoetargeting.reticule.reticuleprefab = "reticuleaoesmall"
            inst.components.aoetargeting.reticule.pingprefab = "reticuleaoesmallping"
            inst.components.aoetargeting.reticule.mousetargetfn = nil
            inst.components.aoetargeting.reticule.targetfn = nil
            inst.components.aoetargeting.reticule.updatepositionfn = nil
            if TheWorld.ismastersim then
                inst.components.aoetargeting:SetTargetFX(nil)
                inst.components.aoespell:SetSpellFn(SummonMeteorSpellFn)
                inst.components.spellbook:SetSpellFn(nil)
            end
        end,
        execute = StartAOETargeting,
        atlas = "images/wheel/stella_meteor.xml",
        normal = "stella_meteor.tex",
        widget_scale = Scale,
    }
}

local TALENT_SPELLS = require("core_stella/talent_spells")
for _, spell in pairs(SPELLS) do
    local onselect = spell.onselect
    spell.onselect = function(inst)
        TALENT_SPELLS.RestoreTargeting(inst)
        if onselect then return onselect(inst) end
    end
end
SPELLS.stella_talent_starfall = TALENT_SPELLS.Starfall()
return SPELLS
