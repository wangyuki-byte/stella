local DATA = require("core_stella/data/talents")
local JOURNAL_DATA = require("core_stella/data/journal")
local GARDEN = require("core_stella/talent_garden")
local EXCLUDE = { "INLIMBO", "playerghost", "FX", "DECOR", "NOCLICK" }
local function valid(ent) return ent ~= nil and ent:IsValid() end
local function number(n, max)
    return type(n)=="number" and n==n and math.max(0,math.min(max,n)) or 0
end

local Talents = Class(function(self, inst)
    self.inst=inst
    self.unlocked,self.recipes,self.cooldowns,self.locked={},{},{},{}
    self.epochs,self.effects={},{}
    self.mode="missing"
    self.spent,self.nova_until,self.guard_until=0,0,0
    self.nova_free=false
    self.tasks,self.listeners={},{}
    local function listen(event, fn)
        local handler=function(_,data) fn(self,data or {}) end
        self.listeners[event]=handler;inst:ListenForEvent(event,handler)
    end
    listen("onattackother", self.OnAttack)
    listen("killed", self.OnKill)
    listen("stella_journal_corelia_spent", self.OnSpent)
    listen("builditem", self.OnBuild)
    listen("ms_becameghost",self.StopEffects)
    listen("death",self.StopEffects)
    self.ticktask=inst:DoPeriodicTask(1,function() self:Tick() end)
    self:Later(0,function() self:ApplyUnlocks(); self:RefreshGuardFX(); self:Sync() end)
end)

function Talents:Alive()
    return valid(self.inst) and not self.inst:HasTag("playerghost") and
        self.inst.components.health and not self.inst.components.health:IsDead()
end
function Talents:Has(id) return self.unlocked[id]==true and self.locked[id]~=true end
function Talents:Current(id,epoch) return self:Alive() and self:Has(id) and self.epochs[id]==epoch end
function Talents:Remaining(id) return math.max(0,(self.cooldowns[id] or 0)-GetTime()) end
function Talents:Nova() return self:Has("core") and GetTime()<self.nova_until end
function Talents:Guarded() return self:Alive() and self:Has("crown") and GetTime()<self.guard_until end
function Talents:Later(delay,fn)
    local task
    task=self.inst:DoTaskInTime(delay,function()
        self.tasks[task]=nil
        if valid(self.inst) then fn() end
    end)
    self.tasks[task]=true
    return task
end
function Talents:Record(id,amount)
    local j=self.inst.components.stella_journal
    if j then j:Record("feat",amount or 1,id) end
end
function Talents:Say(text)
    if self.inst.components.talker then self.inst.components.talker:Say(text) end
    return false
end
function Talents:Sync()
    local j=self.inst.components.stella_journal
    if j then j:QueueSync() end
end
function Talents:Give(prefab,count)
    local left=count
    while left>0 do
        local item=SpawnPrefab(prefab)
        if not item then return false end
        local stack=item.components.stackable
        local n=stack and math.min(left,stack.maxsize) or 1
        if stack then stack:SetStackSize(n) end
        self.inst.components.inventory:GiveItem(item,nil,self.inst:GetPosition())
        left=left-n
    end
    return true
end
function Talents:ApplyUnlocks()
    for _,id in ipairs(DATA.order) do
        self.inst:RemoveTag("stella_talent_"..id)
    end
    for _,id in ipairs({"stella_universal_stardust","stella_star_vault","stella_annihilation_prism"}) do
        self.inst:RemoveTag("stella_ascend_"..id)
    end
    self.inst:RemoveTag("stella_stardust_first")
    for _,id in ipairs(DATA.recipe_order) do self.inst:RemoveTag("stella_ascend_"..id) end
    local builder=self.inst.components.builder
    for id in pairs(self.recipes) do
        -- 同时补学旧存档配方；检查永久记录，避免免费建造模式跳过学习。
        if builder and not table.contains(builder.recipes,id) then
            builder:UnlockRecipe(id,true)
        end
    end
    local c=self.inst.components.stella_corelia
    if c then
        local bonus=self:Has("core") and 2000 or 0
        c:SetMax(math.max(1,c:GetMax()-(c._talent_max_bonus or 0)+bonus))
        c._talent_max_bonus=bonus
        if not c._loadtask and c:GetVal()>c:GetMax() then c:SetVal(c:GetMax()) end
    end
    self.inst:PushEvent("refreshcrafting")
end
function Talents:Grant(reward)
    for _,id in ipairs(reward.talents or {}) do if DATA.by_id[id] then self.unlocked[id]=true end end
    for _,id in ipairs(reward.recipes or {}) do if DATA.recipes[id] then self.recipes[id]=true end end
    self:ApplyUnlocks();self:Sync()
end
function Talents:UnlockAll()
    if not self:Alive() or not self.inst:HasTag("stella") or not JOURNAL_DATA.CanDebug(self.inst) then return false end
    -- 只授予天赋与配方；不改动玩家的锁定选择，不推进任务或发放任务奖励。
    self:Grant({talents=DATA.order,recipes=DATA.recipe_order})
    self:Say("已解锁全部人物天赋与专属配方。")
    return true
end
function Talents:SetLocked(id,locked)
    if not self:Alive() or not DATA.by_id[id] or not self.unlocked[id] or type(locked)~="boolean" then return false end
    if (self.locked[id]==true)==locked then return true end
    self.locked[id]=locked or nil
    if locked then
        -- 即使立即解锁，也不允许此前排队的攻击或制作奖励重新生效。
        self.epochs[id]=(self.epochs[id] or 0)+1
        for fx in pairs(self.effects[id] or {}) do if valid(fx) then fx:Remove() end end
        if id=="core" then
            self.spent,self.nova_until,self.nova_free=0,0,false
            if valid(self.corefx) then self.corefx:Remove() end
            self.corefx=nil
        elseif id=="crown" then
            self.guard_until=0
            if valid(self.guardfx) then self.guardfx:Remove() end
            self.guardfx=nil
        end
    end
    self:ApplyUnlocks();self:Sync()
    return true
end
function Talents:Configure(key)
    if key=="mode" and self:Has("creation") then
        self.mode=self.mode=="first" and "missing" or "first"
        self:ApplyUnlocks()
    else return false end
    self:Sync();return true
end

function Talents:IsEnemy(target,primary)
    if not valid(target) or target==self.inst or target:HasTag("player") or target:HasTag("wall") then return false end
    local c,h=target.components.combat,target.components.health
    if not c or not h or h:IsDead() then return false end
    local follower=target.components.follower
    if follower and valid(follower.leader) and follower.leader:HasTag("player") then return false end
    local combat=self.inst.components.combat
    if combat and combat:IsAlly(target) then return false end
    return target==primary or c.target==self.inst or
        (c.target and c.target:HasTag("player")) or target:HasTag("hostile") or target:HasTag("monster")
end
function Talents:Enemies(pos,radius,primary)
    local result={}
    for _,ent in ipairs(TheSim:FindEntities(pos.x,pos.y,pos.z,radius,{"_combat"},EXCLUDE)) do
        if self:IsEnemy(ent,primary) then result[#result+1]=ent end
    end
    table.sort(result,function(a,b) return a:GetDistanceSqToPoint(pos)<b:GetDistanceSqToPoint(pos) end)
    return result
end
function Talents:Damage(target,damage,planar)
    if not self:Alive() or not valid(target) or not target.components.combat then return false end
    local previous=self._dealing
    self._dealing=true
    local ok,result=pcall(target.components.combat.GetAttacked,target.components.combat,
        self.inst,damage,nil,"stella_talent",{planar=planar})
    self._dealing=previous
    if not ok then error(result) end
    return result~=false
end
function Talents:Ring(pos,scale,life)
    local fx=SpawnPrefab("stella_talent_ring")
    if fx then fx.Transform:SetPosition(pos:Get());fx:SetScale(scale or 1,life or 1) end
    return fx
end
function Talents:TrackEffect(id,fx)
    if not fx then return end
    local effects=self.effects[id] or {}
    self.effects[id]=effects;effects[fx]=true
    fx:ListenForEvent("onremove",function() effects[fx]=nil end)
end
function Talents:Blast(pos,radius,damage,planar,primary)
    self:Ring(pos,radius/3,1)
    local hit=0
    for _,ent in ipairs(self:Enemies(pos,radius,primary)) do
        if self:Damage(ent,damage,planar) then hit=hit+1 end
    end
    return hit
end
function Talents:OnAttack(data)
    if self._dealing or not self:Alive() or not self:Has("swords") or self:Remaining("swords")>0 then return end
    if data.stimuli=="stella_talent" then return end
    local weapon=data.weapon or self.inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    if not weapon or not DATA.weapons[weapon.prefab] or not valid(data.target) then return end
    -- 原生远程攻击在发射和命中时各发一次事件，只以弹体命中为准。
    local wc=weapon.components or {}
    if data.projectile==nil and (wc.projectile or
        (wc.complexprojectile and not wc.complexprojectile.ismeleeweapon) or
        (wc.weapon and wc.weapon:CanRangedAttack())) then return end
    if not self:IsEnemy(data.target,data.target) then return end
    self.cooldowns.swords=GetTime()+DATA.cooldowns.swords
    local pos=self.inst:GetPosition()
    self:TrackEffect("swords",self:Ring(pos,.8,.5))
    local targets=self:Enemies(data.target:GetPosition(),16,data.target)
    if #targets==0 then return end
    local total=self:Nova() and 12 or 6
    local epoch=self.epochs.swords
    for i=1,total do
        local target=targets[(i-1)%#targets+1]
        self:Later((i-1)*.045,function()
            if self:Current("swords",epoch) and self:IsEnemy(target,target) then
                local fx=SpawnPrefab("stella_talent_blade")
                self:TrackEffect("swords",fx)
                if fx then fx:Launch(self.inst,target,i,function(v)
                    if self:Current("swords",epoch) then self:Damage(v,150,50) end
                end) end
            end
        end)
    end
end
function Talents:OnKill(data)
    if data.victim and data.victim.prefab=="spider_warrior" and not self._dealing then
        local weapon=self.inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if weapon and DATA.weapons[weapon.prefab] then self:Record("star_sword") end
    end
end
function Talents:OnSpent(data)
    if not self:Has("core") or not self:Alive() then return end
    self.spent=math.min(300,self.spent+number(data.amount,100000))
    if self.spent>=300 and self:Remaining("nova")<=0 then
        self.spent=0;self.nova_until=GetTime()+10;self.nova_free=true
        self.cooldowns.nova=GetTime()+30
        self:Ring(self.inst:GetPosition(),3,2)
        self:Say("超新星——群星听我号令！")
    end
    self:Sync()
end
function Talents:Spend(cost)
    local c=self.inst.components.stella_corelia
    if not c or c:GetVal()<cost then return self:Say("星源不足，需要 "..cost.." 点星源。") end
    c:DoDelta(-cost);return true
end
function Talents:CastStarfall(pos)
    if not self:Alive() or not self:Has("starfall") then return self:Say("请先解锁并启用天穹歼星天赋。") end
    if not pos or type(pos.x)~="number" or type(pos.z)~="number" or pos.x~=pos.x or pos.z~=pos.z
        or self.inst:GetDistanceSqToPoint(pos)>40*40 then return false end
    if self:Remaining("starfall")>0 then return self:Say("歼星冷却："..math.ceil(self:Remaining("starfall")).." 秒") end
    local free=self:Has("core") and self.nova_free
    if not free and not self:Spend(100) then return false end
    if free then self.nova_free=false end
    self.cooldowns.starfall=GetTime()+20
    self:TrackEffect("starfall",self:Ring(pos,5,4))
    local primary=self.inst.components.combat and self.inst.components.combat.target
    local epoch=self.epochs.starfall
    for i=1,12 do
        self:Later((i-1)*.18,function()
            if not self:Current("starfall",epoch) then return end
            local targets=self:Enemies(pos,16,primary)
            local target=targets[(i-1)%math.max(1,#targets)+1]
            local angle=i*2.39996
            local pt=target and target:GetPosition() or Vector3(pos.x+math.cos(angle)*9,0,pos.z+math.sin(angle)*9)
            local meteor=SpawnPrefab("stella_talent_meteor")
            self:TrackEffect("starfall",meteor)
            if meteor then meteor:Fall(pt,1,function()
                if not self:Current("starfall",epoch) then return end
                if self:Blast(pt,5,500,100,primary)>0 then self:Record("starfall_hit") end
            end) end
        end)
    end
    self:Later(3,function()
        if not self:Current("starfall",epoch) then return end
        local meteor=SpawnPrefab("stella_talent_meteor")
        self:TrackEffect("starfall",meteor)
        if meteor then meteor:Fall(pos,3,function()
            if not self:Current("starfall",epoch) then return end
            if self:Blast(pos,18,3000,1000,primary)>0 then self:Record("starfall_hit") end
        end) end
    end)
    self:Sync();return true
end
function Talents:PreventDeath(val)
    local h=self.inst.components.health
    if val>0 or not self:Alive() or not self:Has("crown") or self:Remaining("crown")>0 then return nil end
    self.cooldowns.crown=GetTime()+60;self.guard_until=GetTime()+8
    local s,c=self.inst.components.sanity,self.inst.components.stella_corelia
    if s then s:DoDelta(s.max) end
    if c then c:DoDelta(c:GetMax()) end
    local epoch=self.epochs.crown
    self:Later(0,function()
        if self:Current("crown",epoch) then
            self:RefreshGuardFX()
            self:Blast(self.inst:GetPosition(),16,0,3000);self:Say("星冕不灭。")
        end
    end)
    self:Sync()
    return h:GetMaxWithPenalty()
end
function Talents:RefreshGuardFX()
    if not self:Guarded() or valid(self.guardfx) then return end
    self.guardfx=SpawnPrefab("stella_talent_crownfx")
    if self.guardfx then
        self.guardfx.entity:SetParent(self.inst.entity)
        self.guardfx.Transform:SetPosition(0,1.8,0)
        local fx=self.guardfx
        self:Later(math.max(0,self.guard_until-GetTime()),function()
            if valid(fx) then fx:Remove() end
            if self.guardfx==fx then self.guardfx=nil end
        end)
    end
end
function Talents:CastGarden()
    if not self:Alive() or not self.recipes.stella_abundance_bell then return self:Say("先完成丰饶Ⅱ，解锁星铃。") end
    if self.locked.abundance then return self:Say("丰饶星域已锁定，请在人物天赋页启用。") end
    if self:Remaining("abundance")>0 then return self:Say("星铃冷却："..math.ceil(self:Remaining("abundance")).." 秒") end
    if not self:Spend(50) then return false end
    self.cooldowns.abundance=GetTime()+8
    local pos=self.inst:GetPosition()
    self:TrackEffect("abundance",self:Ring(pos,8,2))
    local plants={}
    for _,ent in ipairs(TheSim:FindEntities(pos.x,0,pos.z,24,nil,EXCLUDE)) do
        if GARDEN.IsPlant(ent) then plants[#plants+1]=ent end
    end
    -- 分帧处理大农田，避免同帧产生大量网络实体和掉落。
    local epoch=self.epochs.abundance
    for i,plant in ipairs(plants) do
        self:Later(math.floor((i-1)/8)*.05,function()
            if self:Alive() and not self.locked.abundance and self.epochs.abundance==epoch
                and valid(plant) and GARDEN.Harvest(self.inst,plant,self:Has("abundance"),
                function(prefab,n) self:Give(prefab,n) end) then
                self:Record("star_harvest")
            end
        end)
    end
    if #plants==0 then self:Say("星光散开了，附近没有可收获的植物。") end
    self:Sync();return true
end
function Talents:OnBuild(data)
    local item,recipe=data.item,data.recipe
    if not self:Has("workshop") or not self:Alive() or not item or not recipe then return end
    if not item.components.stackable or item.components.equippable or item.components.weapon or item.components.armor then return end
    local count=recipe.override_numtogive_fn and recipe.override_numtogive_fn(recipe,self.inst) or recipe.numtogive or 1
    local prefab=item.prefab
    local epoch=self.epochs.workshop
    self:Later(0,function() if self:Current("workshop",epoch) then self:Give(prefab,count*2) end end)
end
function Talents:Repair(item)
    if not valid(item) then return end
    local c=item.components
    if c.finiteuses then c.finiteuses:SetUses(math.min(c.finiteuses.total,c.finiteuses:GetUses()+c.finiteuses.total*.1)) end
    if c.armor then c.armor:Repair(c.armor.maxcondition*.1) end
    if c.fueled and c.equippable and c.fueled.maxfuel>0 then c.fueled:DoDelta(c.fueled.maxfuel*.1) end
end
function Talents:Tick()
    if not self:Alive() then return end
    if self:Has("core") then
        local c,h,s=self.inst.components.stella_corelia,self.inst.components.health,self.inst.components.sanity
        if c then c:DoDelta(50) end
        if h and h:GetPercent()<1 then h:DoDelta(20,true,"stella_talent_core") end
        if s then s:DoDelta(10) end
        if not valid(self.corefx) then
            self.corefx=SpawnPrefab("stella_talent_corefx")
            if self.corefx then self.corefx.entity:SetParent(self.inst.entity);self.corefx.Transform:SetPosition(0,1.7,0) end
        end
        if valid(self.corefx) then self.corefx.Transform:SetScale(self:Nova() and 1.6 or .6,self:Nova() and 1.6 or .6,.6) end
    end
    if self:Has("workshop") then
        local inv=self.inst.components.inventory
        inv:ForEachItem(function(item) self:Repair(item) end)
    end
    self:Sync()
end
function Talents:StopEffects()
    for _,effects in pairs(self.effects) do
        for fx in pairs(effects) do if valid(fx) then fx:Remove() end end
    end
    for task in pairs(self.tasks) do task:Cancel() end
    self.tasks={}
    if valid(self.corefx) then self.corefx:Remove() end
    if valid(self.guardfx) then self.guardfx:Remove() end
    self.guardfx=nil
    self.corefx=nil;self.nova_until=0;self.nova_free=false;self.guard_until=0
end
function Talents:Snapshot()
    local cds={}
    for id in pairs(DATA.cooldowns) do cds[id]=math.ceil(self:Remaining(id)) end
    return {unlocked=self.unlocked,recipes=self.recipes,mode=self.mode,locked=self.locked,
        cooldowns=cds,nova=math.ceil(math.max(0,self.nova_until-GetTime())),spent=self.spent}
end
function Talents:OnSave()
    local data=self:Snapshot()
    data.cooldowns={}
    for id in pairs(DATA.cooldowns) do data.cooldowns[id]=self:Remaining(id) end
    data.guard=math.max(0,self.guard_until-GetTime());data.nova_free=self.nova_free
    data.nova=math.max(0,self.nova_until-GetTime())
    return data
end
function Talents:OnLoad(data)
    if type(data)~="table" then return end
    for id,v in pairs(type(data.unlocked)=="table" and data.unlocked or {}) do if v==true and DATA.by_id[id] then self.unlocked[id]=true end end
    for id,v in pairs(type(data.recipes)=="table" and data.recipes or {}) do if v==true and DATA.recipes[id] then self.recipes[id]=true end end
    for id,max in pairs(DATA.cooldowns) do self.cooldowns[id]=GetTime()+number(data.cooldowns and data.cooldowns[id],max) end
    self.mode=data.mode=="first" and "first" or "missing"
    for id,v in pairs(type(data.locked)=="table" and data.locked or {}) do
        if v==true and DATA.by_id[id] and self.unlocked[id] then self.locked[id]=true end
    end
    self.spent=number(data.spent,300);self.nova_until=GetTime()+number(data.nova,10)
    self.guard_until=GetTime()+number(data.guard,8);self.nova_free=data.nova_free==true
    if not self:Has("core") then self.spent,self.nova_until,self.nova_free=0,0,false end
    if not self:Has("crown") then self.guard_until=0 end
end
function Talents:OnRemoveFromEntity()
    self:StopEffects()
    if self.ticktask then self.ticktask:Cancel() end
    for event,fn in pairs(self.listeners) do self.inst:RemoveEventCallback(event,fn) end
    local c=self.inst.components.stella_corelia
    if c then c:SetMax(math.max(1,c:GetMax()-(c._talent_max_bonus or 0)));c._talent_max_bonus=nil end
end
return Talents
