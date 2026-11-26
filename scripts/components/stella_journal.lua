local DATA = require("core_stella/data/journal")
local QuestManager = require("core_stella/journal_questmanager")
local Reforge = require("core_stella/journal_reforge")
local SOURCE = "stella_journal"
-- 原版 player_classified 使用 net_ushortint 同步三维，写入前就会检查范围。
local MAX_PLAYER_VITAL = 65535

local function integer(value, maximum)
    return type(value) == "number" and value == value and math.floor(math.max(0, math.min(maximum, value))) or 0
end

local Journal = Class(function(self, inst)
    self.inst = inst
    self.quests, self.listeners = {}, {}
    self.legacy_points = 0
    self.luck = DATA.initial_luck
    self.message = ""
    self.questmanager = QuestManager(self)
    self.quests, self.published = self.questmanager.quests, self.questmanager.published
    self.reforge = Reforge(self)

    local function listen(event, fn)
        self.listeners[event] = function(_, data) fn(self, data or {}) end
        inst:ListenForEvent(event, self.listeners[event])
    end
    listen("picksomething", self.OnPick)
    listen("finishedwork", self.OnWork)
    listen("killed", self.OnKill)
    listen("oneat", self.OnEat)
    listen("builditem", self.OnBuild)
    listen("buildstructure", self.OnBuild)
    for _, event in ipairs({ "healthdelta", "sanitydelta" }) do
        listen(event, function(j)
            j.questmanager:Observe()
            j:PublishQuests()
            j:QueueSync()
        end)
    end
    listen("stella_journal_corelia_spent", function(j, d)
        j:Record("corelia", d.amount)
        if d.amount and d.amount > 0 and j.inst.components.stella_corelia:GetVal() <= 0 then j:Record("feat",1,"empty_star") end
    end)
    for _, event in ipairs({ "itemget", "itemlose", "stacksizechange" }) do
        listen(event, self.QueueSync)
    end
    for _, event in ipairs({ "equip", "unequip", "ms_respawnedfromghost", "ms_becameghost" }) do
        listen(event, function(j,d)
            if event == "equip" and d.item then j:Record("equip",1,d.item.prefab) end
            if event == "ms_respawnedfromghost" then j:Record("visit",1,"revived") end
            j:ApplyEffects(); j:QueueSync()
        end)
    end
    self.ticktask = inst:DoPeriodicTask(1, function() self:Tick() end)
    -- 所有组件完成 OnLoad 后再应用，避免覆盖星源存档或重复叠加上限。
    self.inittask = inst:DoTaskInTime(0, function()
        self.inittask = nil
        self:ApplyEffects()
        self:RestoreSavedVitals()
        self:PublishQuests(true)
        self.questmanager:Observe()
        self:PublishQuests()
        self:Sync()
    end)
end)

function Journal:IsAlive()
    return not self.inst:HasTag("playerghost") and self.inst.components.health ~= nil
        and not self.inst.components.health:IsDead()
end

function Journal:GetLuck()
    return self.luck
end
function Journal:ResetTasks() return self.questmanager:ResetAll() end
function Journal:RefreshDailies() return self.questmanager:RefreshDailyNow() end
function Journal:LockAffix(id) return self.reforge:Lock(id) end
function Journal:Reroll() return self.reforge:Roll() end
function Journal:KeepAffixes(id) return self.reforge:Choose(id,false) end
function Journal:ReplaceAffixes(id) return self.reforge:Choose(id,true) end
function Journal:ModifyDamage(damage)
    if not self:IsAlive() or type(damage)~="number" or damage<=0 then return damage end
    damage=damage*(1+self.reforge:Get("damage"))
    if math.random()<self.reforge:Get("critical_rate") then damage=damage*(1+self.reforge:Get("critical_damage")) end
    return damage
end

function Journal:IsPublished(...)
    return self.questmanager:IsPublished(...)
end

function Journal:PublishQuests(...)
    return self.questmanager:PublishQuests(...)
end

function Journal:GetProgress(...)
    return self.questmanager:GetProgress(...)
end

function Journal:GetStatus(...)
    return self.questmanager:GetStatus(...)
end

function Journal:Record(...)
    return self.questmanager:Record(...)
end

-- 先创建整批奖励，任何 prefab 缺失时撤销这批临时物品，不扣材料、不标记领奖。
function Journal:PrepareItems(items)
    local prepared = {}
    for _, reward in ipairs(items or {}) do
        for _ = 1, reward[2] do
            local item = SpawnPrefab(reward[1])
            if not item then
                for _, spawned in ipairs(prepared) do spawned:Remove() end
                return nil
            end
            table.insert(prepared, item)
        end
    end
    return prepared
end

function Journal:GiveItems(items)
    local pos = self.inst:GetPosition()
    for _, item in ipairs(items) do
        -- GiveItem 背包满时会把物品放到玩家脚边。
        self.inst.components.inventory:GiveItem(item, nil, pos)
    end
end

function Journal:RestoreCorelia(amount)
    local corelia = self.inst.components.stella_corelia
    if corelia and amount > 0 then corelia:DoDelta(amount) end
end

function Journal:Claim(...)
    return self.questmanager:Claim(...)
end

function Journal:SkipQuest(id)
    return self.questmanager:Skip(id)
end

function Journal:OnPick(data)
    if data.object == nil or not self:IsAlive() then return end
    local prefab = data.object.prefab
    self:Record("pick", 1, prefab)
    if prefab == "flower_cave_double" or prefab == "flower_cave_triple" then
        self.questmanager:Remember("pick:flower_cave", 1)
        self.questmanager:CheckReady()
    end
end

function Journal:OnWork(data)
    local prefab = data.target and data.target.prefab
    if prefab and prefab:match("^ruins_statue_") then prefab = "ruins_statue_head" end
    if data.action == ACTIONS.CHOP then self:Record("chop", 1, prefab)
    elseif data.action == ACTIONS.MINE then self:Record("mine", 1, prefab)
    elseif data.action == ACTIONS.DIG then self:Record("dig", 1, prefab) end
end

function Journal:OnBuild(data)
    if data.item and data.item.prefab then self:Record("build", 1, data.item.prefab) end
    if data.item and data.item.prefab and data.item.prefab:sub(1, 7) == "stella_" then self:Record("craft") end
end

function Journal:OnKill(data)
    local victim = data.victim
    if not victim or victim:HasTag("player") or not self:IsAlive() then return end
    -- 宠物、自有随从不作为试炼目标，也不回星源。
    if victim.components.follower and victim.components.follower.leader then return end
    local health, sanity = self.inst.components.health, self.inst.components.sanity
    local insane = sanity and sanity.GetPercent and sanity:GetPercent() <= .15
    if victim.prefab == "spider" and not self.inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS) then self:Record("feat",1,"barehand_spider") end
    if victim.prefab == "warg" and health.currenthealth <= 20 then self:Record("feat",1,"laststand_warg") end
    if victim.prefab == "crawlinghorror" and insane then self:Record("feat",1,"insane_horror") end
    self:Record("kill", 1, victim.prefab)
    if victim:HasTag("spider") then self:Record("spider") end
    if victim:HasTag("hound") then self:Record("hound") end
    if victim:HasTag("epic") then self:Record("epic") end
end

function Journal:OnEat(data)
    local food = data.food
    if not food or not self:IsAlive() then return end
    local name = food.prefab:gsub("_spice_%w+$", "")
    local sanity = self.inst.components.sanity
    if name == "monsterlasagna" and sanity and sanity.GetPercent and sanity:GetPercent() <= .15 then self:Record("feat",1,"dark_dinner") end
    if name == "unagi" and TheWorld:HasTag("cave") then self:Record("feat",1,"cave_unagi") end
    self:Record("eat", 1, name)
    if name == "taffy" or name == "stella_orange_cake" then self:Record("sweet") end
end

-- 只修改本系统贡献的上限差额，不在换装/重复刷新时补满三维。
local function ApplyMaximum(component,field,current,multiplier)
    if not component then return end
    local before=component[field]
    local base=math.max(1,before-(component._journal_max_bonus or 0))
    local maximum=math.min(MAX_PLAYER_VITAL,base+base*multiplier)
    -- 只记录实际生效的加成，保证封顶后的刷新、移除和存档仍能还原基础值。
    component._journal_max_bonus=maximum-base
    if before~=maximum then
        component[field]=maximum
        component[current]=math.min(component[current],maximum*(1-(component.penalty or 0)))
        if component.ForceUpdateHUD then component:ForceUpdateHUD(true)
        elseif component.DoDelta then component:DoDelta(0) end
    end
end
function Journal:ApplyEffects(removing)
    -- inventory:OnLoad 会触发 equip；此时星源组件可能尚未读档，不能提前写入加成标记。
    if self.inittask and not removing then return end
    local inst=self.inst
    local function value(id) return not removing and self.reforge:Get(id) or 0 end
    local corelia=inst.components.stella_corelia
    if corelia then
        local bonus=value("corelia")
        corelia:SetMax(math.max(1,corelia:GetMax()-(corelia._journal_max_bonus or 0)+bonus))
        corelia._journal_max_bonus=bonus
        if not corelia._loadtask and corelia:GetVal()>corelia:GetMax() then corelia.val=corelia:GetMax() end
    end
    ApplyMaximum(inst.components.health,"maxhealth","currenthealth",value("health"))
    ApplyMaximum(inst.components.hunger,"max","current",value("hunger"))
    ApplyMaximum(inst.components.sanity,"max","current",value("sanity"))
    local active=not removing and self:IsAlive()
    if inst.components.combat then
        inst.components.combat.externaldamagetakenmultipliers:SetModifier(inst,active and 1-value("defense") or 1,SOURCE)
    end
    if inst.components.locomotor then
        inst.components.locomotor:SetExternalSpeedMultiplier(inst,SOURCE,1+(active and value("speed") or 0))
    end
end
function Journal:RestoreSavedVitals()
    local v=self.saved_vitals
    self.saved_vitals=nil
    if not v then return end
    for _,def in ipairs({{"health","currenthealth","maxhealth"},{"hunger","current","max"},{"sanity","current","max"}}) do
        local c=self.inst.components[def[1]]
        local n=v[def[1]]
        if c and type(n)=="number" and n==n then
            c[def[2]]=math.max(0,math.min(n,c[def[3]]*(1-(c.penalty or 0))))
            if c.ForceUpdateHUD then c:ForceUpdateHUD(true) elseif c.DoDelta then c:DoDelta(0) end
        end
    end
end

function Journal:Tick()
    self.questmanager:Tick()
    self:ApplyEffects()
    -- 背包内堆叠变化不总会向玩家转发事件，每秒复核提交条件。
    self:Sync()
end

function Journal:UnlockAll()
    return self.questmanager:UnlockAll()
end

function Journal:GetSnapshot()
    local result={luck=self:GetLuck(),reforge=self.reforge:Snapshot(),message=self.message,version=DATA.revision}
    if self.inst.components.stella_talents then result.talents=self.inst.components.stella_talents:Snapshot() end
    if self.inst.components.stella_dailyshop then result.shop=self.inst.components.stella_dailyshop:Snapshot() end
    self.questmanager:FillSnapshot(result)
    return result
end

function Journal:Sync()
    if self.inst.replica.stella_journal then self.inst.replica.stella_journal:SetSnapshot(self:GetSnapshot()) end
end

function Journal:QueueSync()
    if not self.synctask then
        self.synctask = self.inst:DoStaticTaskInTime(.2, function() self.synctask = nil; self:Sync() end)
    end
end

function Journal:Reply(message,success)
    self.message = success and "" or message
    self:Sync()
    return false
end

function Journal:OnSave()
    local data=self.questmanager:OnSave()
    data.version,data.reforge,data.legacy_points=DATA.revision,self.reforge:Save(),self.legacy_points
    data.luck=self.luck
    data.affix_vitals={health=self.inst.components.health.currenthealth,
        hunger=self.inst.components.hunger and self.inst.components.hunger.current,
        sanity=self.inst.components.sanity and self.inst.components.sanity.current}
    return data
end

function Journal:OnLoad(data)
    if type(data) ~= "table" then return end
    self.legacy_points = 0
    self.questmanager:OnLoad(data)
    -- 旧研习点转入幸运点；不复制已经移除的任务或技能。
    if integer(data.version,10000) < 3 then
        local legacy = {supplies=2,gather=2,spiders=2,forest=2,quarry=2,sweets=2,garden=2,channel=3,craft=2,hounds=2,giant=4}
        for id,points in pairs(legacy) do
            local saved = type(data.quests)=="table" and data.quests[id]
            if type(saved)=="table" and saved.claimed == true then self.legacy_points = self.legacy_points + points end
        end
    else
        self.legacy_points = integer(data.legacy_points,25)
    end
    self.reforge:Load(data.reforge)
    if integer(data.version,10000)>=4 and type(data.luck)=="number" then
        self.luck=integer(data.luck,1000000000)
    else
        -- 旧研习不再扣点，原有投入一起退回到新的幸运点余额。
        self.luck=DATA.initial_luck+self.legacy_points
        for _,q in ipairs(DATA.quests) do
            if not q.repeatable and self.quests[q.id].claimed then self.luck=self.luck+(q.reward.luck or 0) end
        end
    end
    if integer(data.version,10000)>=4 and type(data.affix_vitals)=="table" then self.saved_vitals=data.affix_vitals end
    self:QueueSync()
end

function Journal:OnRemoveFromEntity()
    for event, fn in pairs(self.listeners) do self.inst:RemoveEventCallback(event, fn) end
    for _, name in ipairs({ "inittask", "synctask", "ticktask", "regentask" }) do
        if self[name] then self[name]:Cancel(); self[name] = nil end
    end
    self:ApplyEffects(true)
end

return Journal
