---@diagnostic disable: undefined-global, lowercase-global, inject-field
-- 武器攻击力加成登记处
--
-- 这个 mod 里有两套给武器加攻击力的系统：
--   1) 喂食升级：components/stella_trader + core_stella/data/trade.lua
--      把 ruins_bat / dragon_scales / shroom_skin 喂给武器，
--      直接 weapon:SetDamage(当前伤害 + 增量)
--   2) 击杀奖励：components/stella_sword_killbonus.lua
--      打死 boss 攒加成，weapon:SetDamage(首次击杀时的伤害 + 累计加成) —— 写的是绝对值
--
-- 两边都是自己算一个数然后直接盖上去，于是：
--   * 先喂食、后击杀 -> 击杀那一下把喂食加的伤害整个抹掉
--   * 先击杀、后喂食 -> 读档时两边 OnLoad 的执行顺序不定（components 是 pairs 遍历的），
--                       同一个加成可能被加两遍，也可能被覆盖掉
--
-- 现在两边都不再自己写 weapon.damage，只往这里登记"我加了多少"，
-- 由这里统一算一次：最终伤害 = 原始伤害 + 所有加成之和。
-- 谁先谁后、读档顺序如何，结果都一样，两边自然就叠起来了。

local WeaponDamage = {}

---@param weapon ent
---@return {base:number, bonuses:table<string,number>}
local function GetData(weapon)
    local data = weapon._stella_weapon_damage
    if data == nil then
        local weapon_comp = weapon.components ~= nil and weapon.components.weapon or nil
        if weapon_comp == nil then
            -- 武器组件还没加上（正常流程不会出现）。先返回个临时的，
            -- 千万别把 base=0 缓存下来，否则以后整个武器的伤害就只剩加成了
            return { base = 0, bonuses = {} }
        end
        data = {
            -- 原始伤害：武器 prefab 里一开始 SetDamage 填的那个值，第一次用到时记下来。
            -- 必须在这时候记：等到读档时再记，拿到的就是"原始+各种加成"了
            base = weapon_comp.damage or 0,
            bonuses = {},
        }
        weapon._stella_weapon_damage = data
    end
    return data
end

---武器脚本里一开始 SetDamage 的那个值（默认自动取，一般不用手动设）
---@param weapon ent
---@param base number
function WeaponDamage.SetBase(weapon, base)
    GetData(weapon).base = base
end

---@param weapon ent
---@return number
function WeaponDamage.GetBase(weapon)
    return GetData(weapon).base
end

---登记某一套系统加的攻击力。
---key 用系统自己的名字（"kill" / "trade_ruins_bat" ...），
---同一个 key 反复调用是覆盖而不是累加，所以读档时重放也不会算重。
---@param weapon ent
---@param key string
---@param amount number
function WeaponDamage.SetBonus(weapon, key, amount)
    GetData(weapon).bonuses[key] = amount or 0
    WeaponDamage.Apply(weapon)
end

---@param weapon ent
---@param key string
---@return number
function WeaponDamage.GetBonus(weapon, key)
    return GetData(weapon).bonuses[key] or 0
end

---把原始伤害和所有加成合起来写回 weapon
---@param weapon ent
function WeaponDamage.Apply(weapon)
    local weapon_comp = weapon.components ~= nil and weapon.components.weapon or nil
    if weapon_comp == nil then
        return
    end
    local data = GetData(weapon)
    local total = data.base
    for _, v in pairs(data.bonuses) do
        total = total + v
    end
    if total > 0 then
        weapon_comp:SetDamage(total)
    end
end

return WeaponDamage
