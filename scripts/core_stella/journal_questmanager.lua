-- 服务器任务管理器。管理发布、自动接取、前置、亲历记录、随机目标、提交与通知顺序。
local DATA = require("core_stella/data/journal")
local STATUS = DATA.status
local function integer(value, maximum)
    return type(value) == "number" and value == value and math.floor(math.max(0, math.min(maximum or 1000000, value))) or 0
end
local function contains(values, value)
    for _, v in ipairs(values or {}) do if v == value then return true end end
    return false
end

local function WorldDay()
    return integer(TheWorld.state and TheWorld.state.cycles, 1000000000)
end

-- 只持久化任务用到的事件，避免把所有模组物品名写入玩家存档。
local tracked = {}
for _, q in ipairs(DATA.quests) do
    for _, condition in pairs({ q.condition or {}, q.milestone or {} }) do
        for key in pairs(condition.facts or {}) do tracked[key] = true end
        for _, key in ipairs(condition.anyfacts or {}) do tracked[key] = true end
    end
end

local Manager = Class(function(self, journal)
    self.journal, self.inst = journal, journal.inst
    self.quests, self.published, self.facts = {}, {}, {}
    -- Separate, bounded copper-reward receipts; never reset existing journal/talents.
    self.economy_claims = {}
    self.notifications, self.sequence = {}, 0
    self.elapsed, self.debug_unlocked, self.accepted_sequence = 0, false, 0
    self.daily_day = WorldDay()
    for _, q in ipairs(DATA.quests) do
        self.quests[q.id] = { progress = 0, variant = q.variants and self:ChooseVariant(q) or 0, completions = 0, accepted_order = 0 }
    end
    self:EnsureStarContract()
end)

function Manager:ChooseVariant(q, previous)
    local choices = {}
    for i, variant in ipairs(q.variants) do
        if i ~= previous and self:Meets(variant.condition) then choices[#choices+1] = i end
    end
    if #choices == 0 then return previous or 1 end
    return choices[math.random(#choices)]
end

function Manager:EnsureStarContract()
    local day = math.max(WorldDay(), self.daily_day)
    if self.starcontract and day <= self.starcontract.day then return end
    local choices, remaining = {}, {}
    for _, q in ipairs(DATA.quests) do
        if q.repeatable and q.category == "daily" then
            choices[#choices + 1] = q.id
            if not self.quests[q.id].claimed then remaining[#remaining + 1] = q.id end
        end
    end
    local pool = #remaining > 0 and remaining or choices
    local id = pool[math.random(#pool)]
    self.starcontract = { day = day, id = id, amount = math.random(3, 5), claimed = self.quests[id].claimed == true }
end

function Manager:PreserveStarClaim()
    local contract = self.starcontract
    if contract and contract.claimed then
        local state = self.quests[contract.id]
        state.accepted, state.claimed, state.ready_notified = false, true, true
        state.progress = self:Definition(contract.id).target
    end
end

function Manager:RefreshDailies(silent,force)
    local day = WorldDay()
    if not force and day <= self.daily_day then return end
    self.daily_day = math.max(day, self.daily_day)
    for _, q in ipairs(DATA.quests) do
        if q.repeatable then
            local state = self.quests[q.id]
            state.variant = self:ChooseVariant(q, state.variant)
            state.progress, state.accepted, state.claimed, state.ready_notified = 0, false, false, false
            state.accepted_order = 0
        end
    end
    self:EnsureStarContract()
    self:PreserveStarClaim()
    self:PublishQuests(silent)
    self.journal:QueueSync()
end

function Manager:ResetAll()
    self.quests,self.published,self.facts={},{},{}
    self.notifications={}
    self.elapsed,self.accepted_sequence,self.debug_unlocked,self.daily_day=0,0,false,WorldDay()
    for _,q in ipairs(DATA.quests) do
        self.quests[q.id]={progress=0,variant=q.variants and self:ChooseVariant(q) or 0,completions=0,accepted_order=0}
    end
    self.journal.quests,self.journal.published=self.quests,self.published
    self:EnsureStarContract()
    self:PreserveStarClaim()
    self:PublishQuests(true)
    self:Notify(nil,"reset")
    self.journal:Reply("所有任务已重置。",true)
    return true
end

function Manager:RefreshDailyNow()
    self:RefreshDailies(true,true)
    self:Notify(nil,"daily")
    self.journal:Reply("每日任务已刷新。",true)
    return true
end

function Manager:Definition(q)
    if type(q) == "string" then q = DATA.quest_by_id[q] end
    if type(q) ~= "table" or not self.quests[q.id] then return nil end
    return DATA.Resolve(DATA.quest_by_id[q.id], self.quests[q.id].variant, self.starcontract)
end

function Manager:Meets(condition)
    if not condition then return true end
    if condition.day then
        local age = self.inst.components.age
        local days = age and age.GetAgeInDays and age:GetAgeInDays() or self.elapsed / (TUNING.TOTAL_DAY_TIME or 480)
        if days + 1 < condition.day then return false end
    end
    for key, count in pairs(condition.facts or {}) do
        if (self.facts[key] or 0) < count then return false end
    end
    if condition.anyfacts then
        local found = false
        for _, key in ipairs(condition.anyfacts) do if (self.facts[key] or 0) > 0 then found = true; break end end
        if not found then return false end
    end
    return true
end

function Manager:CanPublish(q)
    if self.debug_unlocked or self.starcontract and self.starcontract.id == q.id then return true end
    local prerequisites = type(q.requires) == "table" and q.requires or (q.requires and { q.requires } or {})
    for _, id in ipairs(prerequisites) do
        if not self.quests[id] or not self.quests[id].claimed then return false end
    end
    return self:Meets(q.condition)
end

function Manager:IsPublished(q)
    return self.published[q.id] == true
end

function Manager:Notify(q, kind)
    self.sequence = self.sequence + 1
    -- 只同步编号与变体。名称由客户端同版本配置解析，单批最多 12 条。
    self.notifications[#self.notifications + 1] = { self.sequence, q and q.index or 0, kind,
        q and self.quests[q.id].variant or 0,
        q and self.starcontract and self.starcontract.id == q.id and self.starcontract.amount or 0 }
    self.journal:QueueSync()
end

function Manager:AckNotices(sequence)
    if type(sequence) ~= "number" or sequence ~= sequence or sequence > self.sequence then return end
    while self.notifications[1] and self.notifications[1][1] <= sequence do table.remove(self.notifications, 1) end
    self.journal:QueueSync()
end

function Manager:PublishQuests(silent)
    local count, accepted = 0, 0
    for _, q in ipairs(DATA.quests) do
        local newly_published = not self.published[q.id] and self:CanPublish(q)
        if newly_published then
            self.published[q.id] = true
            count = count + 1
        end
        -- 旧存档的已发布未接任务、次日刷新的日常也在这里静默接取。
        if self:AutoAccept(q) then accepted = accepted + 1 end
        if newly_published then
            self.inst:PushEvent("stella_journal_published", { id = q.id })
        end
    end
    if accepted > 0 then self:CheckReady(silent) end
    if count > 0 or accepted > 0 then self.journal:QueueSync() end
    return count
end

function Manager:AutoAccept(q)
    local state = self.quests[q.id]
    if not self:IsPublished(q) or state.accepted or state.claimed then return false end
    -- 保留旧存档进度；日常计数由刷新逻辑负责重置。
    state.accepted, state.ready_notified = true, false
    self.accepted_sequence = self.accepted_sequence + 1
    state.accepted_order = self.accepted_sequence
    return true
end

function Manager:GetProgress(q)
    q = self:Definition(q)
    local state = self.quests[q.id]
    if state.claimed then return q.target end
    if q.objectives then
        local total = 0
        for _, objective in ipairs(q.objectives) do total = total + math.min(objective[2], self.facts[objective[1]] or 0) end
        return total
    end
    if q.kind == "milestone" then return self:Meets(q.milestone) and q.target or 0 end
    if q.kind ~= "turnin" then return state.progress end
    local total = 0
    for _, material in ipairs(q.materials or {}) do
        local _, count = self.inst.components.inventory:Has(material[1], material[2])
        total = total + math.min(material[2], count or 0)
    end
    return total
end

function Manager:GetStatus(q)
    q = self:Definition(q)
    local state = self.quests[q.id]
    if not self:IsPublished(q) then return STATUS.locked end
    if state.claimed then return q.repeatable and STATUS.cooldown or STATUS.claimed end
    if not state.accepted then return STATUS.available end
    return self:GetProgress(q) >= q.target and STATUS.ready or STATUS.active
end

function Manager:CheckReady(silent)
    for _, q in ipairs(DATA.quests) do
        local state = self.quests[q.id]
        if state.accepted and not state.ready_notified and self:GetStatus(q) == STATUS.ready then
            state.ready_notified = true
            if not silent then self:Notify(q, "ready") end
        end
    end
end

function Manager:Remember(key, amount)
    if tracked[key] then self.facts[key] = math.min(1000000, (self.facts[key] or 0) + amount) end
end

function Manager:Record(kind, amount, prefab)
    self:RefreshDailies()
    if not self.journal:IsAlive() then return end
    amount = type(amount) == "number" and amount == amount and amount > 0 and math.min(amount, 1000000) or 1
    self:Remember(kind, amount)
    if prefab then self:Remember(kind .. ":" .. prefab, amount) end
    self:PublishQuests()
    for _, base in ipairs(DATA.quests) do
        local q = self:Definition(base)
        if q.kind == kind and (not q.prefabs or contains(q.prefabs, prefab)) and self:GetStatus(q) == STATUS.active then
            local state = self.quests[q.id]
            state.progress = math.min(q.target, state.progress + amount)
        end
    end
    self:CheckReady()
    self.journal:QueueSync()
end

function Manager:Observe()
    if not self.journal:IsAlive() then return end
    local world = TheWorld
    local state = world.state or {}
    local cave = world.HasTag and world:HasTag("cave")
    if cave then self:Remember("visit:cave", 1)
    elseif state.season then self:Remember("visit:" .. state.season, 1) end
    local platform = self.inst.GetCurrentPlatform and self.inst:GetCurrentPlatform()
    if platform and platform:HasTag("boat") then self:Remember("visit:ocean", 1) end
    local onboat = platform and platform:HasTag("boat")
    if not cave and state.isnight and state.moonphase == "full" then
        self:Remember("visit:fullmoon",1)
        if onboat then self:Remember("visit:moonsea",1) end
    end
    if not cave and onboat and state.israining then self:Remember("visit:boat_storm",1) end
    local health, sanity = self.inst.components.health, self.inst.components.sanity
    if sanity and sanity.IsLunacyMode and sanity:IsLunacyMode() then self:Remember("visit:lunacy",1) end
    if self:Meets({facts={ ["visit:autumn"]=1,["visit:winter"]=1,["visit:spring"]=1,["visit:summer"]=1 }}) then
        self:Remember("feat:four_seasons",1)
    end
    if health and health.currenthealth > 0 and health.currenthealth <= 10 then self:Remember("visit:near_death", 1) end
    if state.isnight and sanity and sanity.GetPercent and sanity:GetPercent() <= .15 then
        self:Remember("visit:low_sanity_night", 1)
    end
end

function Manager:Tick()
    self:RefreshDailies()
    if self.journal:IsAlive() then
        self.elapsed = self.elapsed + 1
        self:Observe()
        self:PublishQuests()
        self:CheckReady()
    end
end

function Manager:Complete(id, skip)
    if self._claiming then return false end
    self:RefreshDailies()
    local q = self:Definition(id)
    local state = q and self.quests[q.id]
    if not self.journal:IsAlive() or not q or state.claimed
        or not skip and self:GetStatus(q) ~= STATUS.ready then
        return self.journal:Reply("条件未满足，或奖励已经领取。")
    end
    local inventory = self.inst.components.inventory
    if skip and not inventory:Has("stella_task_skip_card", 1) then
        return self.journal:Reply("需要一张任务跳过卡。")
    end
    self._claiming = true
    local items = {}
    local contract = self.starcontract
    local grant_sand = contract and contract.id == id and not contract.claimed and contract.day == self.daily_day
    for _, item in ipairs(q.reward.items or {}) do
        if item[1] ~= "stella_universal_stardust" or grant_sand then items[#items + 1] = item end
    end
    local rewards = self.journal:PrepareItems(items)
    if not rewards then
        self._claiming = nil
        return self.journal:Reply("奖励物品暂不可用，进度、材料与跳过卡已保留。")
    end
    if skip and not inventory:Has("stella_task_skip_card", 1) then
        for _, item in ipairs(rewards) do item:Remove() end
        self._claiming = nil
        return self.journal:Reply("任务跳过卡已不在背包中。")
    end
    state.accepted, state.claimed, state.progress = false, true, q.target
    state.completions = state.completions + 1
    self.published[id] = true
    if grant_sand then contract.claimed = true end
    if skip then
        inventory:ConsumeByName("stella_task_skip_card", 1)
    else
        for _, material in ipairs(q.materials or {}) do inventory:ConsumeByName(material[1], material[2]) end
    end
    self:Notify(q, "completed")
    self.journal:GiveItems(rewards)
    self.journal.luck = math.min(1000000000, self.journal.luck + (q.reward.luck or 0))
    self.journal:RestoreCorelia(q.reward.corelia or 0)
    if self.inst.components.stella_talents then self.inst.components.stella_talents:Grant(q.reward) end
    self:PublishQuests()
    self._claiming = nil
    self.journal:Reply("已完成：" .. q.name .. (q.repeatable and "；次日刷新。" or "。"),true)
    return true
end

function Manager:Claim(id)
    return self:Complete(id, false)
end

function Manager:Skip(id)
    return self:Complete(id, true)
end

function Manager:UnlockAll()
    if not self.journal:IsAlive() or self.debug_unlocked then return false end
    self.debug_unlocked = true
    self:PublishQuests(true)
    -- 测试按钮只显示汇总通知。
    self:Notify(nil, "debug")
    self.journal:Reply("所有任务已解锁。",true)
    return true
end

function Manager:FillSnapshot(result)
    self:RefreshDailies()
    result.daily_day = self.daily_day
    local contract = self.starcontract
    result.starcontract = { id = contract.id, day = contract.day, amount = contract.amount, claimed = contract.claimed }
    local _, cards = self.inst.components.inventory:Has("stella_task_skip_card", 1000000)
    result.skip_cards = integer(cards)
    result.quests, result.notices, result.accepted_order, result.debug_unlocked = {}, {}, {}, self.debug_unlocked
    for i, base in ipairs(DATA.quests) do
        local q, state = self:Definition(base), self.quests[base.id]
        local entry = { self:GetStatus(q), math.floor(self:GetProgress(q)), state.variant }
        for _, material in ipairs(q.materials or {}) do
            local _, count = self.inst.components.inventory:Has(material[1], material[2])
            entry[#entry + 1] = math.min(count or 0, material[2])
        end
        for _, objective in ipairs(q.objectives or {}) do
            entry[#entry + 1] = math.min(objective[2], self.facts[objective[1]] or 0)
        end
        result.quests[i] = entry
        result.accepted_order[i] = state.accepted_order
    end
    for i = 1, math.min(12, #self.notifications) do result.notices[i] = self.notifications[i] end
end

function Manager:OnSave()
    local contract = self.starcontract
    local data = { quests = {}, facts = {}, elapsed = self.elapsed, debug_unlocked = self.debug_unlocked, daily_day = self.daily_day,
        starcontract = { day = contract.day, id = contract.id, amount = contract.amount, claimed = contract.claimed },
        economy_claims = {} }
    for id, state in pairs(self.quests) do
        data.quests[id] = { progress = state.progress, accepted = state.accepted, claimed = state.claimed,
            variant = state.variant, completions = state.completions, ready_notified = state.ready_notified,
            published = self.published[id] == true, accepted_order = state.accepted_order }
    end
    for key, value in pairs(self.facts) do data.facts[key] = value end
    for id, stamp in pairs(self.economy_claims) do data.economy_claims[id] = stamp end
    return data
end

function Manager:OnLoad(data)
    local savedquests = type(data.quests) == "table" and data.quests or {}
    self.debug_unlocked, self.elapsed = data.debug_unlocked == true, integer(data.elapsed, 1000000000)
    self.daily_day = type(data.daily_day)=="number" and integer(data.daily_day,1000000000) or WorldDay()
    for key, value in pairs(type(data.facts) == "table" and data.facts or {}) do
        if tracked[key] then self.facts[key] = integer(value) end
    end
    self.economy_claims = {}
    local copper = type(data.economy_claims) == "table" and data.economy_claims or {}
    for _, q in ipairs(DATA.quests) do
        local saved = type(savedquests[q.id]) == "table" and savedquests[q.id] or {}
        local stamp = copper[q.id]
        if not q.repeatable then
            -- Legacy claimed quests are deliberately NOT back-paid, including
            -- after a debug task reset. Other journal state is untouched.
            if stamp == true or saved.claimed == true then self.economy_claims[q.id] = true end
        elseif type(stamp) == "number" and stamp == math.floor(stamp) and stamp >= 0 and stamp <= self.daily_day then
            self.economy_claims[q.id] = stamp
        elseif saved.claimed == true then
            self.economy_claims[q.id] = self.daily_day
        end
        local state = self.quests[q.id]
        if q.variants and integer(saved.variant, #q.variants) > 0 then state.variant = integer(saved.variant, #q.variants) end
        state.progress = integer(saved.progress, self:Definition(q).target)
        state.accepted, state.claimed = saved.accepted == true, saved.claimed == true
        state.completions = integer(saved.completions)
        state.ready_notified = saved.ready_notified == true
        state.accepted_order = integer(saved.accepted_order, 1000000000)
        self.accepted_sequence = math.max(self.accepted_sequence, state.accepted_order)
        self.published[q.id] = saved.published == true or state.accepted or state.claimed
        -- v1 常驻任务没有目标变体：改为一轮全新的随机委托，不沿用不匹配的旧计数。
        if q.repeatable and integer(data.version, 10000) < 2 then
            state.progress, state.accepted, state.ready_notified = 0, false, false
        end
    end
    self.starcontract = nil
    local contract = data.starcontract
    local definition = type(contract) == "table" and DATA.quest_by_id[contract.id]
    if definition and definition.repeatable and definition.category == "daily"
        and contract.day == self.daily_day and type(contract.amount) == "number"
        and contract.amount == math.floor(contract.amount) and contract.amount >= 3 and contract.amount <= 5 then
        self.starcontract = { day = contract.day, id = contract.id, amount = contract.amount,
            claimed = contract.claimed == true or self.quests[contract.id].claimed }
    end
    self:RefreshDailies(true)
    self:EnsureStarContract()
    self:PreserveStarClaim()
end

return Manager
