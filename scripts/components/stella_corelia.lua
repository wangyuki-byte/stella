local db = TUNING.MOD_STELLA.badge.stella_corelia

---@class components
---@field stella_corelia component_stella_corelia

local function on_val(self, value)
    self.inst.replica.stella_corelia:SetVal(value)
end

local function on_max(self, value)
    if self.inst.replica.stella_corelia then
        self.inst.replica.stella_corelia:SetMax(value)
    end
end

local function on_per(self, value)
    if self.inst.replica.stella_corelia then
        self.inst.replica.stella_corelia:SetPer(value)
    end
end


---@class component_stella_corelia
---@field inst ent
---@field val number # 当前值
---@field max number # 最大值
---@field per number # 恢复间隔
---@field no_consume boolean # 是否不消耗星源值
local stella_corelia = Class(
---@param self component_stella_corelia
---@param inst ent
    function(self, inst)
        self.inst = inst
        self.val = 0
        self.max = db.max
        self.per = db.per
        self.no_consume = false
        self.inst:DoTaskInTime(0, function()
            self:StartRegenTask()
        end)
    end,
    nil,
    {
        val = on_val,
        max = on_max,
        per = on_per
    })


function stella_corelia:OnSave()
    return {
        val = self.val,
        max = self.max,
        per = self.per
    }
end

function stella_corelia:OnLoad(data)
    if type(data) ~= "table" then return end
    -- 存档 max 已扣除手记和天赋加成，旧的运行时标记不能继续参与差额计算。
    self._journal_max_bonus = nil
    self._talent_max_bonus = nil
    self.val = data.val or 0
    local maximum = data.max
    -- 旧迁移错误可能留下负数或保护值 1；只能恢复默认基础值，无法推算已丢失的扩容。
    if type(maximum) ~= "number" or maximum ~= maximum or maximum == math.huge or maximum <= 1 then
        maximum = db.max
    end
    self.max = maximum
    self.per = data.per or db.per
    if self.inst.replica.stella_corelia then
        self.inst.replica.stella_corelia:SetMax(self.max)
    end
    if self._loadtask then self._loadtask:Cancel() end
    -- 同一帧的任务执行顺序不固定，再等一帧，确保两套加成都已恢复再裁剪当前值。
    self._loadtask = self.inst:DoTaskInTime(0, function()
        self._loadtask = self.inst:DoTaskInTime(0, function()
            self._loadtask = nil
            self.val = math.clamp(self.val, 0, self.max)
        end)
    end)
end

---星源值发生变化
--- @param delta number 变化值
function stella_corelia:DoDelta(delta)
    if self.no_consume then return end
    local val = self.val + delta
    self.val = math.clamp(val, 0, self.max)
end

---设置当前星源值
--- @param num number 当前值
function stella_corelia:SetVal(num)
    if self.no_consume then return end
    self.val = num
    if self.inst.replica.stella_corelia then
        self.inst.replica.stella_corelia:SetVal(num)
    end
end

---星源是否回满
--- @return boolean
--- @nodiscard
function stella_corelia:IsMax()
    return self.val >= self.max
end

---获取当前星源值
--- @return number
--- @nodiscard
function stella_corelia:GetVal()
    return self.val
end

---设置星源最大值
--- @param num number
function stella_corelia:SetMax(num)
    self.max = num
    if self.inst.replica.stella_corelia then
        self.inst.replica.stella_corelia:SetMax(num)
    end
end

---获取当前星源值
--- @return number
--- @nodiscard
function stella_corelia:GetMax()
    return self.max
end

---设置星源恢复间隔
--- @param num number
function stella_corelia:SetPer(num)
    self.per = num
    if self.inst.replica.stella_corelia then
        self.inst.replica.stella_corelia:SetPer(num)
    end
    self:StartRegenTask()
end

---获取当前星源恢复间隔
--- @return number
--- @nodiscard
function stella_corelia:GetPer()
    return self.per
end

---开始星源恢复任务
function stella_corelia:StartRegenTask()
    --SetPer 在每次读档(技能树恢复)时都会调用, 不先取消旧任务会叠加出多份恢复循环;
    --读档越多回得越快, 且旧任务还按旧间隔生效。
    if self._regen_task then
        self._regen_task:Cancel()
        self._regen_task = nil
    end
    self._regen_task = self.inst:DoPeriodicTask(self.per, function()
        if not self.no_consume then
            self:DoDelta(db.consume)
        end
    end)
    if self.inst:HasTag('stella_skin_fine') and (self._regen_particle == nil or not self._regen_particle:IsValid()) then
        local fx = SpawnPrefab("stella_corelia_particle")
        fx.entity:SetParent(self.inst.entity)
        self._regen_particle = fx
    end
end

function stella_corelia:SetNoConsume(val)
    self.no_consume = val and true or false
end

function stella_corelia:GetNoConsume()
    return self.no_consume
end

return stella_corelia
