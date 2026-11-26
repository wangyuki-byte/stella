---@class weapon_form_control
local weapon_form_control = Class(
    function(self, inst)
        self.inst = inst
        -- 默认皮肤
        -- self.default_skin = nil
        -- 目标皮肤
        self.target_skin = nil
        -- 最大等级
        self.max_level = 1000
        -- 当前等级
        self.current_level = 0
        -- 目标预制件
        self.target_prefab = nil
        -- 自定义的额外操作函数
        self.onlevelupfn = nil
        -- 默认武器形态
        self.default_form = true
    end,
    nil,
    {
    })
--- 武器形态的属性配置表
---@type table<boolean, {name:string, damage:{base:number, mult:number}, planar:{base:number, mult:number}, speed:{base:number, mult:number, max:number}, punish:{damage:number, planar:number, speed:number}}>
local FORM_STATS = {
    -- [true] 代表默认形态 (幻柳)
    [true] = {
        name   = "幻柳",
        damage = { base = 25, mult = 0.3 },
        planar = { base = -10, mult = 0.3 },
        speed  = { base = 1.25, mult = 0.001, max = 2.25 },
        punish = { damage = 5, planar = 0, speed = 1.1 },
    },
    -- [false] 代表切换形态 (幻锋)
    [false] = {
        name   = "幻锋",
        damage = { base = 95, mult = 0.6 },
        planar = { base = 20, mult = 0.5 },
        speed  = { base = 0.95, mult = 0.00085, max = 1.8 },
        punish = { damage = 25, planar = 5, speed = 0.95 },
    },
}

---提升武器等级
---@param item table 用于升级的物品实体
---@return boolean 是否成功升级
function weapon_form_control:LevelUp(item)
    local count = item.components.stackable and item.components.stackable:StackSize() or 1
    local lv = math.min(self.max_level - self.current_level, count)
    if lv == 0 then
        return false
    end
    if count > 1 then
        item.components.stackable:Get(lv):Remove()
    else
        item:Remove()
    end
    self.current_level = self.current_level + lv
    -- 更新武器属性
    self:UpdateWeaponAttributes()
    return true
end

---修复武器耐久
---@param item table 用于修复的物品实体
---@return boolean 是否成功修复
function weapon_form_control:RepairAndDurable(item)
    -- 计算需要数量
    local count = item.components.stackable and item.components.stackable:StackSize() or 1
    local required = math.ceil((1 - self.inst.components.fueled:GetPercent()) / .05)
    local use = required > 0 and math.min(count, required) or 0
    if use ~= 0 then
        item.components.stackable:Get(use):Remove()
        self.inst.components.fueled:DoDelta(self.inst.components.fueled.maxfuel * use * 0.05)
        self:UpdateWeaponAttributes()
        return true
    end
    return false
end

-- 获取等级
function weapon_form_control:GetLevel()
    return self.current_level
end

-- 设置自定义函数
function weapon_form_control:SetOnLevelUpFn(fn)
    self.onlevelupfn = fn
end

--- 根据当前等级和形态更新武器的所有属性和名称
function weapon_form_control:UpdateWeaponAttributes()
    local stats = FORM_STATS[self.default_form]

    self.inst.components.weapon:SetDamage(stats.damage.base + self.current_level * stats.damage.mult)
    self.inst.components.planardamage:SetBaseDamage(math.max(0,
        stats.planar.base + self.current_level * stats.planar.mult))

    local walkspeed = math.min(stats.speed.max, stats.speed.base + self.current_level * stats.speed.mult)
    walkspeed = math.floor(walkspeed * 100 + 0.5) / 100
    self.inst.components.equippable.walkspeedmult = walkspeed

    self.inst.components.named:SetName(stats.name .. " lv." .. self.current_level .. "/" .. self.max_level)

    if self.inst.components.fueled and self.inst.components.fueled:IsEmpty() then
        self:DurablePunishment()
    end
    if self.onlevelupfn and type(self.onlevelupfn) == "function" then
        self.onlevelupfn(self.inst, self.current_level)
    end
end

--- 当武器耐久耗尽时，应用惩罚属性
function weapon_form_control:DurablePunishment()
    local form_stats = FORM_STATS[self.default_form]
    local punish_stats = form_stats.punish

    self.inst.components.weapon:SetDamage(punish_stats.damage)
    self.inst.components.planardamage:SetBaseDamage(punish_stats.planar)
    self.inst.components.equippable.walkspeedmult = punish_stats.speed

    self.inst.components.named:SetName(form_stats.name .. " lv." .. self.current_level .. "/" .. self.max_level .. " (损)")
end

--- 切换武器形态
function weapon_form_control:SwitchWeaponForm()
    local default_skin = self.inst:GetSkinName()
    -- print("当前皮肤名称" .. (default_skin or "NONE"))
    local item = SpawnPrefab(self.target_prefab, self.target_skin or nil)
    if item.components.fueled then
        item.components.fueled:SetPercent(self.inst.components.fueled:GetPercent())
    end
    if item.components.weapon_form_control then
        item.components.weapon_form_control:UpdateLevel(self.current_level)
        item.components.weapon_form_control.target_skin = default_skin
    end
    local owner = self.inst.components.inventoryitem:GetGrandOwner()
    if owner and owner.components.inventory then
        owner.components.inventory:Equip(item)
        self.inst:Remove()
    end
end

--- 从外部直接更新武器等级 (例如，形态切换后同步等级)
---@param lv number 新的等级
function weapon_form_control:UpdateLevel(lv)
    if lv and lv <= self.max_level then
        self.current_level = lv
        self:UpdateWeaponAttributes()
    end
end

--- 保存组件数据
function weapon_form_control:OnSave()
    return {
        current_level = self.current_level,
        target_skin = self.target_skin,
    }
end

--- 加载组件数据
---@param data table 保存的数据
function weapon_form_control:OnLoad(data)
    if data then
        self.current_level = data.current_level or 0
        self.target_skin = data.target_skin
    end
    self:UpdateWeaponAttributes()
end

return weapon_form_control
