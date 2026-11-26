local DATA=require("core_stella/data/journal_affixes")
local Reforge=Class(function(self,journal)
    self.journal,self.current,self.locks,self.spent,self.sequence=journal,{},{},0,0
end)
function Reforge:Get(id)
    for _,a in ipairs(self.current) do if a[1]==id then return a[2] end end
    return 0
end
function Reforge:Cost()
    local cost=5
    for i=1,5 do if self.locks[i] then cost=cost+5 end end
    return cost
end
function Reforge:Lock(index)
    if not self.journal:IsAlive() then return false end
    index=tonumber(index)
    if self.pending or not index or index%1~=0 or index<1 or index>5 or not self.current[index] then return self.journal:Reply("当前无法锁定这个词条。") end
    if not self.locks[index] and self:Cost()>=25 then return self.journal:Reply("最多锁定四个词条。") end
    self.locks[index]=not self.locks[index]
    self.journal.message=""
    self.journal:Sync()
    return true
end
function Reforge:Roll()
    if not self.journal:IsAlive() then return false end
    if self.pending then return self.journal:Reply("请先选择保留或替换上次洗炼结果。") end
    local cost=self:Cost()
    if self.journal:GetLuck()<cost then return self.journal:Reply("幸运点数不足。") end
    local candidate=DATA.Roll(self.current,self.locks)
    self.journal.luck=self.journal.luck-cost
    self.spent,self.sequence=self.spent+cost,self.sequence+1
    self.pending={affixes=candidate,token=self.sequence,cost=cost}
    self.journal.message=""
    self.journal:Sync()
    return true
end
function Reforge:Choose(token,replace)
    if not self.journal:IsAlive() then return false end
    if not self.pending or tonumber(token)~=self.pending.token then return self.journal:Reply("这份洗炼结果已处理。") end
    if replace then
        local candidate=DATA.Copy(self.pending.affixes)
        for i=1,5 do if self.locks[i] then candidate[i]={self.current[i][1],self.current[i][2]} end end
        self.current=candidate
        self.journal:ApplyEffects()
    end
    self.pending=nil
    self.journal:Reply(replace and "新词条已装配。" or "已保留原词条。",true)
    return true
end
function Reforge:Snapshot()
    local locks={}
    for i=1,5 do locks[i]=self.locks[i]==true end
    return {current=DATA.Copy(self.current),locks=locks,cost=self:Cost(),pending=self.pending and
        {affixes=DATA.Copy(self.pending.affixes),token=self.pending.token,cost=self.pending.cost} or nil}
end
function Reforge:Save()
    local data=self:Snapshot();data.spent=self.spent;data.sequence=self.sequence
    return data
end
function Reforge:Load(data)
    if type(data)~="table" then return end
    local function integer(n) return type(n)=="number" and n==n and math.floor(math.max(0,math.min(1000000000,n))) or 0 end
    self.current=DATA.Valid(data.current) and DATA.Copy(data.current) or {}
    self.locks={}
    local locked=0
    for i=1,5 do
        if type(data.locks)=="table" and data.locks[i]==true and self.current[i] and locked<4 then self.locks[i]=true;locked=locked+1 end
    end
    self.spent,self.sequence=integer(data.spent),integer(data.sequence)
    local p=data.pending
    if type(p)=="table" and DATA.Valid(p.affixes) and integer(p.token)>0 then
        local valid=true
        for i=1,5 do if self.locks[i] and (p.affixes[i][1]~=self.current[i][1] or p.affixes[i][2]~=self.current[i][2]) then valid=false end end
        if valid then
            self.pending={affixes=DATA.Copy(p.affixes),token=integer(p.token),cost=integer(p.cost)}
            self.sequence=math.max(self.sequence,self.pending.token)
        end
    end
end
return Reforge
