local WeaponDamage = require('core_stella/utils/weapondamage')

local KILL_TARGETS = {
    spider_warrior = { need = 10, bonus = 5, key = "spider_warrior_kill" },
    deerclops = { need = 1, bonus = 10, key = "deerclops_kill" },
    minotaur = { need = 1, bonus = 15, key = "minotaur_kill" },
    -- daywalker = { need = 1, bonus = 20, key = "daywalker_kill" },
    stalker_atrium = { need = 1, bonus = 30, key = "stalker_atrium_kill" },
    alterguardian_phase3 = { need = 1, bonus = 30, key = "alterguardian_phase3_kill" },
    dragonfly = { need = 1, bonus = 20, key = "dragonfly_kill" },
    spider_dropper = { need = 10, bonus = 5, key = "spider_dropper_kill" },
    bearger = { need = 1, bonus = 15, key = "bearger_kill" },
    beequeen = { need = 1, bonus = 20, key = "beequeen_kill" },
    klaus = { need = 1, bonus = 20, key = "klaus_kill" },
}

local stella_sword_killbonus = Class(function(self, inst)
    self.inst = inst
    self.kill_data = {}
    for _, v in pairs(KILL_TARGETS) do
        self.kill_data[v.key] = 0
    end
    self.total_bonus = 0   --通过杀怪累计得到的攻击力加成
end)

function stella_sword_killbonus:OnSave()
    return {
        kill_data = self.kill_data,
        total_bonus = self.total_bonus,
    }
end

function stella_sword_killbonus:OnLoad(data)
    if not data then return end
    self.kill_data = data.kill_data or self.kill_data
    self.total_bonus = data.total_bonus or 0
    -- 上线/读档：只登记"击杀加了多少"，最终攻击力由 WeaponDamage 合成 ——
    -- 这样就不会再把喂食升级加的那部分覆盖掉。
    -- 老存档里的 data.base_damage 不再需要：武器原始伤害由 WeaponDamage 认，
    -- 喂食加的伤害由 stella_trader 自己的存档恢复，两边各管各的。
    WeaponDamage.SetBonus(self.inst, "kill", self.total_bonus)
end

function stella_sword_killbonus:OnParticipateKill(victim)
    for prefab, cfg in pairs(KILL_TARGETS) do
        if victim.prefab == prefab then
            local key = cfg.key
            if cfg.need > 1 then
                self.kill_data[key] = (self.kill_data[key] or 0) + 1
                if self.kill_data[key] == cfg.need then
                    self:Apply(cfg.bonus)
                    self.kill_data[key] = 0 --归零
                end
            else
                self:Apply(cfg.bonus)
            end
        end
    end
end

function stella_sword_killbonus:Apply(num)
    if self.inst == nil or self.inst.components.weapon == nil then return end
    self.total_bonus = (self.total_bonus or 0) + num
    -- 不直接写 weapon.damage：只登记自己这份加成，
    -- 由 WeaponDamage 把"原始伤害 + 喂食加成 + 击杀加成"合成后统一写进去
    WeaponDamage.SetBonus(self.inst, "kill", self.total_bonus)
end

return stella_sword_killbonus
