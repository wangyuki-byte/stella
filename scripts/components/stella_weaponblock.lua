local SpDamageUtil = require("components/spdamageutil") -- sp伤害组件 位面伤害还是？
--local Combat = require("components/combat")

local function oncanatk(self)
    if self.canatk then
        self.inst:AddTag("stella_can_weaponblock") -- 用于是否显示 格挡字样
    else
        self.inst:RemoveTag("stella_can_weaponblock")
    end
end

local function DoShieldSound(doer, sound)
    if sound then
        doer.SoundEmitter:PlaySound(sound, nil, doer.hurtsoundvolume) -- volume 响度
    end
end

local function ComputSpDamage(self, doer, spdamage) -- 计算Sp伤害
    local resdamage = 0
    for sptype, dmg in pairs(spdamage) do
        local def = SpDamageUtil.GetSpDefenseForType(doer, sptype)    --如果 doer 有对应的防御能力
        if def <= 0 then
            def = SpDamageUtil.GetSpDefenseForType(self.inst, sptype) -- 如果该盾有对应的防御能力
        end
        if def > 0 then
            resdamage = resdamage + dmg
            spdamage[sptype] = nil -- 挡下时，清除这个伤害
        end
    end
    return resdamage
end

local Stella_WeaponBlock = Class(function(self, inst)
        self.inst = inst
        self.canatk = true
        self.issuccess = false

        self.fxdata = {
            prefab = "wolfgang_mighty_fx", -- 默认振刀成功特效 这里是大力士变成强壮的那个
            symbol = "lantern_overlay",    -- 灯笼 部位
            offsetx = 10,
            offsety = 0
        }

        self.time = nil            -- 执行动作开始时的时间
        self.delta = 8 * FRAMES    -- FRAMES为0.033秒。并且举盾sg动画总时长为 13*FRAMES，最好小于这个值
        self.armormult_success = 1 -- 盾反成功时的损害系数

        -- self.time_charge = nil --举盾的冷却时间
        -- self.startfn = nil
        -- self.atkfn = nil
        -- self.atkstayingfn = nil
        -- self.atkfailfn = nil
        -- self.armortakedmgfn = nil
    end,
    nil,
    {
        canatk = oncanatk -- 当canatk发生改变时会调用oncanatk
    })

function Stella_WeaponBlock:CanAttack(doer) -- 只能在sg里用，不能用于平常的判断
    return self.canatk and self.time == nil and not self.inst:HasTag("broken")
end

function Stella_WeaponBlock:StartAttack(doer)
    self.issuccess = false
    doer.shield_l_success = nil
    self.time = GetTime()
    if self.startfn ~= nil then
        self.startfn(self.inst, doer)
    end
end

function Stella_WeaponBlock:SetFollowedFx(target, data) -- 设置特效
    if data == nil then
        return
    end
    local fx = SpawnPrefab(data.prefab)
    fx.entity:SetParent(target.entity)
    fx.entity:AddFollower()
    fx.Follower:FollowSymbol(target.GUID, data.symbol, data.offsetx or 0, data.offsety or 0, 0)
    return fx
end

function Stella_WeaponBlock:Counterattack(doer, attacker, data, radius, dmgmult) -- 反击 dmgmult反击倍率
    if attacker == nil or not attacker:IsValid() or attacker.components.combat == nil or
        attacker.components.health == nil or attacker.components.health:IsDead() or
        doer:GetDistanceSqToPoint(attacker.Transform:GetWorldPosition()) > radius * radius
    then
        return false
    end

    -- 反击的伤害根据自身
    local dmg, spdmg = attacker.components.combat:CalcDamage(doer, self.inst, 1)
    dmg = dmg * (dmgmult or 1)
    --local spdmg = SpDamageUtil.CollectSpDamage(attacker, spdmg)
    --self.inst.components.planardamage and self.inst.components.planardamage:GetBaseDamage() or 0
    local stimuli = nil
    attacker.components.combat:GetAttacked(doer, dmg, self.inst, stimuli, spdmg)

    return true
end

function Stella_WeaponBlock:ArmorTakeDamage(doer, attacker, data)
    if self.armortakedmgfn ~= nil then
        self.armortakedmgfn(self.inst, doer, attacker, data)
    end
    if self.inst.components.armor ~= nil then
        local value = data.damage + data.otherdamage
        if value > 0 then
            if data.issuccess then
                value = value * self.armormult_success
            end
            self.inst.components.armor:TakeDamage(value)
        end
    end
end

function Stella_WeaponBlock:GetAttacked(doer, attacker, damage, weapon, spdamage, stimuli) -- 遭到攻击
    if self.inst:HasTag("broken") then
        return false
    end

    local data = {
        damage = damage, --最终伤害
        otherdamage = 0, --挡下的特殊伤害总和
        spdamage = spdamage,
        weapon = weapon,
        stimuli = stimuli,
        israngedweapon = false,
        issuccess = false, --本次盾反是否成功
        isstay = false     --是否为后续盾反
    }

    if self.issuccess then                        --一次sg的时间，盾反成功后完全无敌
        if doer.sg:HasStateTag("atk_shield") then --重新检查是否有效
            data.issuccess = true
            data.isstay = true
        else --如果因为数据问题进入这里，就校正数据
            self:FinishAttack(doer)
        end
    elseif self.canatk and self.time ~= nil then
        if GetTime() - self.time < self.delta then --达成盾反条件
            data.issuccess = true
        else
            self:FinishAttack(doer)
        end
    end

    if --远程武器分为两类，一类是有projectile组件、一类是weapon组件中有projectile属性
        weapon ~= nil and (
            weapon.components.projectile ~= nil or
            weapon:HasTag("rangedweapon") or
            (weapon.components.weapon ~= nil and weapon.components.weapon.projectile ~= nil)
        )
    then
        data.israngedweapon = true
    end

    if data.issuccess then
        if spdamage ~= nil then
            data.otherdamage = ComputSpDamage(self, doer, spdamage)
        end
        if data.isstay then
            if self.atkstayingfn ~= nil and doer ~= attacker then --不能自己盾反自己
                self.atkstayingfn(self.inst, doer, attacker, data)
            end
        else
            if doer.sg:HasStateTag("atk_shield") then
                doer.sg:AddStateTag("nointerrupt")         --防打断！这样本次sg后续被攻击不会进入被攻击sg
                doer.sg:AddStateTag("nosleep")             --防催眠！
                doer.sg:AddStateTag("nofreeze")            --防冻！
            end
            if self.atkfn ~= nil and doer ~= attacker then --不能自己盾反自己
                self.atkfn(self.inst, doer, attacker, data)
            end
            self.issuccess = true
            doer.shield_l_success = true --让玩家实体也能直接识别是否处于盾反成功中
        end
        if self._catkfxfn ~= nil then
            self._catkfxfn(self, doer)
        else
            self:SetFollowedFx(doer, self.fxdata) --盾保特效
        end
        DoShieldSound(doer, self.inst.hurtsoundoverride)
        self:ArmorTakeDamage(doer, attacker, data)
        return true
        --[[elseif data.israngedweapon then -- 完全抵御远程攻击 但我们不需要
        if spdamage ~= nil then
            data.otherdamage = ComputSpDamage(self, doer, spdamage)
        end
        DoShieldSound(doer, self.inst.hurtsoundoverride)
        self:ArmorTakeDamage(doer, attacker, data)
        return true]]
    else
        if self.atkfailfn ~= nil then
            self.atkfailfn(self.inst, doer, attacker, data)
        end
        return false
    end

    return false
end

function Stella_WeaponBlock:FinishAttack(doer, issgend)
    if self.time ~= nil then
        self.time = nil
    end
    self.issuccess = false
    doer.shield_l_success = nil
end

return Stella_WeaponBlock
