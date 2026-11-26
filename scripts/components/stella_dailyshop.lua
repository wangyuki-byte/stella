local DATA=require("core_stella/data/daily_shop")
local MAX_REVISION=2147483647
local function Integer(n,lo,hi)
    return type(n)=="number" and n==math.floor(n) and n>=lo and n<=hi
end
local function Day()
    return math.max(0,math.floor(TheWorld.state.cycles or 0))
end
local Shop=Class(function(self,inst)
    self.inst=inst
    self.day=-1;self.revision=0;self.offers={};self.target=0;self.discount=100;self.message=""
    self.oncycles=function()self:Refresh(true)end
    inst:WatchWorldState("cycles",self.oncycles)
    self.inittask=inst:DoTaskInTime(0,function()self.inittask=nil;self:Refresh(true)end)
end)
function Shop:Notify()
    local journal=self.inst.components.stella_journal
    if journal then journal:QueueSync()end
end
function Shop:Fail(message)
    self.message=message;self:Notify();return false,message
end
function Shop:Refresh(notify)
    local day=Day()
    if day<=self.day and #self.offers==12 then return false end
    local pool={}
    for i,item in ipairs(DATA.regular)do pool[i]=item end
    local offers={}
    for slot=1,12 do
        local pick=math.random(slot,#pool);pool[slot],pool[pick]=pool[pick],pool[slot]
        local item=pool[slot]
        offers[slot]={item.prefab,math.random(item.stock_min,item.stock_max)}
    end
    if math.random()<.30 then offers[math.random(12)]={DATA.skip_card,math.random(1,3)}end
    local available=0
    for _,offer in ipairs(offers)do available=available+offer[2]end
    self.day=day;self.revision=self.revision%MAX_REVISION+1;self.offers=offers
    self.target=math.min(available,math.random(6,16));self.discount=math.random(60,90)
    self.message=""
    if notify then self:Notify()end
    return true
end
function Shop:Snapshot()
    self:Refresh(false)
    local offers={}
    for i,offer in ipairs(self.offers)do offers[i]={offer[1],offer[2]}end
    return {day=self.day,revision=self.revision,target=self.target,discount=self.discount,offers=offers,message=self.message}
end
function Shop:Quote(request)
    if type(request)~="table" or request.day~=self.day or request.revision~=self.revision then
        return nil,"商品或库存已更新，请重新确认购物篮。"
    end
    local cart=request.cart
    if type(cart)~="table" or #cart<1 or #cart>12 then return nil,"请选择至少一件商品。"end
    local keys=0
    for key in pairs(cart)do
        if not Integer(key,1,#cart)then return nil,"购物篮格式无效。"end
        keys=keys+1
    end
    if keys~=#cart then return nil,"购物篮格式无效。"end
    local seen,lines={},{}
    local count,subtotal=0,0
    for _,entry in ipairs(cart)do
        if type(entry)~="table" or not Integer(entry.slot,1,12) or not Integer(entry.quantity,1,20) or seen[entry.slot]then
            return nil,"购买数量或商品编号无效。"
        end
        seen[entry.slot]=true
        local offer=self.offers[entry.slot]
        local item=offer and DATA.by_prefab[offer[1]]
        if not item or entry.quantity>offer[2]then return nil,"所选商品库存不足。"end
        count=count+entry.quantity;subtotal=subtotal+item.price*entry.quantity
        lines[#lines+1]={slot=entry.slot,prefab=item.prefab,quantity=entry.quantity}
    end
    local rate=count>=self.target and self.discount or 100
    return {lines=lines,count=count,subtotal=subtotal,total=math.ceil(subtotal*rate/100),rate=rate}
end
function Shop:Prepare(lines)
    local batch={}
    local function discard()
        for _,item in ipairs(batch)do if item:IsValid()then item:Remove()end end
    end
    local ok=pcall(function()
        for _,line in ipairs(lines)do
            local remaining=line.quantity
            while remaining>0 do
                local item=assert(SpawnPrefab(line.prefab))
                batch[#batch+1]=item
                assert(item:IsValid() and item.components.inventoryitem)
                local size=1
                if item.components.stackable then
                    size=math.min(remaining,item.components.stackable.maxsize)
                    assert(Integer(size,1,remaining))
                    item.components.stackable:SetStackSize(size)
                end
                remaining=remaining-size
            end
        end
    end)
    if not ok then discard();return nil end
    return batch
end
function Shop:Buy(request)
    local journal=self.inst.components.stella_journal
    if not journal or not journal:IsAlive() or not self.inst.components.inventory then return false end
    if self._buying then return false,"正在处理上一笔购买。"end
    self:Refresh(false)
    local quote,message=self:Quote(request)
    if not quote then return self:Fail(message)end
    if journal:GetLuck()<quote.total then return self:Fail("幸运点数不足。")end
    self._buying=true
    local batch=self:Prepare(quote.lines)
    if not batch then self._buying=nil;return self:Fail("商品暂时无法生成，本次没有扣款。")end
    -- All goods exist before the single authoritative balance/stock commit.
    journal.luck=journal:GetLuck()-quote.total
    for _,line in ipairs(quote.lines)do self.offers[line.slot][2]=self.offers[line.slot][2]-line.quantity end
    self.revision=self.revision%MAX_REVISION+1
    self.message=string.format("已购入 %d 件，花费 %d 幸运点%s。",quote.count,quote.total,quote.rate<100 and "（已享每日折扣）"or"")
    self._buying=nil
    journal:GiveItems(batch)
    self:Notify()
    return true
end
function Shop:OnSave()
    local state=self:Snapshot()
    state.version=1;state.message=nil
    return state
end
function Shop:OnLoad(data)
    if type(data)~="table" or data.version~=1 or not Integer(data.day,0,1000000000)
        or not Integer(data.revision,1,MAX_REVISION) or not Integer(data.target,1,240)
        or not Integer(data.discount,60,90) or type(data.offers)~="table" or #data.offers~=12 then return end
    local offers,seen={},{}
    for i,offer in ipairs(data.offers)do
        if type(offer)~="table" or type(offer[1])~="string" then return end
        local item=DATA.by_prefab[offer[1]]
        if not item or seen[item.prefab] or not Integer(offer[2],0,item.stock_max)then return end
        seen[item.prefab]=true;offers[i]={item.prefab,offer[2]}
    end
    self.day=data.day;self.revision=data.revision;self.target=data.target;self.discount=data.discount;self.offers=offers
end
function Shop:OnRemoveFromEntity()
    if self.inittask then self.inittask:Cancel();self.inittask=nil end
    self.inst:StopWatchingWorldState("cycles",self.oncycles)
end
return Shop
