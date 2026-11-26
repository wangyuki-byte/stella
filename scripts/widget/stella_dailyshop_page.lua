local Widget=require("widgets/widget")
local Text=require("widgets/text")
local Image=require("widgets/image")
local SKIN=require("widget/stella_journal_skin")
local DATA=require("core_stella/data/daily_shop")
local BookRPC=require("core_stella/book_rpc")
local json=require("json")
local INK=SKIN.ink
local MUTED={.43,.36,.29,1}
local TEAL={.18,.43,.37,1}
local function Label(parent,str,size,x,y,colour)
    local label=parent:AddChild(Text(HEADERFONT,size,str,colour or INK))
    label:SetPosition(x,y);label:SetClickable(false)
    return label
end
local function Button(parent,str,w,h,x,y,fn)
    local button=parent:AddChild(SKIN.StandardButton(fn,str,{w,h}))
    button:SetTextSize(16);button:SetPosition(x,y)
    return button
end
local function Fit(label,str,width)
    label:ResetRegionSize();label:SetTruncatedString(str,width,nil,true)
end
local Page=Class(Widget,function(self,screen)
    Widget._ctor(self,"stella_dailyshop_page")
    self.screen,self.owner=screen,screen.owner
    self.quantities={};self.cards={}
    self.title=Label(self,"星旅集市",28,-301,239)
    self.balance=Label(self,"",20,275,239,TEAL)
    self.daylabel=Label(self,"每日甄选 · 十二件好物",16,-271,210,MUTED)
    self.dayhint=Label(self,"你的货架与库存独立保存",15,258,210,MUTED)
    for slot=1,12 do
        local x=-312+((slot-1)%4)*208
        local y=145-math.floor((slot-1)/4)*111
        local card=self:AddChild(Widget("shop_offer_"..slot))
        card:SetPosition(x,y)
        card.background=SKIN.Image(card,"solid",196,102)
        card.background:SetTint(.51,.43,.31,.85)
        card.paper=SKIN.Image(card,"solid",193,99)
        card.paper:SetTint(.93,.88,.76,.88)
        card.accent=card:AddChild(Image("images/global.xml","square.tex"))
        card.accent:ScaleToSize(3,78);card.accent:SetPosition(-91,0);card.accent:SetClickable(false)
        card.icon=card:AddChild(Image(SKIN.atlas,"empty_placeholder.tex"))
        card.icon:ScaleToSize(41,41);card.icon:SetPosition(-64,19);card.icon:SetClickable(false)
        card.name=Label(card,"",16,22,32)
        card.price=Label(card,"",15,14,9,TEAL)
        card.rarity=Label(card,"",13,-63,-14)
        card.stock=Label(card,"",13,28,-13,MUTED)
        card.minus=Button(card,"−",30,24,-33,-36,function()self:Adjust(slot,-1)end)
        card.quantity=Label(card,"0",16,8,-36)
        card.plus=Button(card,"+",30,24,48,-36,function()self:Adjust(slot,1)end)
        self.cards[slot]=card
    end
    self.offer=Label(self,"",17,0,-151,TEAL)
    self.totals=Label(self,"",18,0,-182)
    self.clear=Button(self,"清空选择",112,32,-282,-223,function()
        self.quantities={};self:Refresh()
    end)
    self.checkout=Button(self,"组合结算",204,34,260,-223,function()self:Checkout()end)
    self.tip=Label(self,"满额优惠仅限同一笔订单，不累计昨日购买。",13,-17,-225,MUTED)
    self.message=Label(self,"",14,0,-262,MUTED)
    for i,card in ipairs(self.cards)do
        card.minus:SetFocusChangeDir(MOVE_RIGHT,card.plus)
        card.plus:SetFocusChangeDir(MOVE_LEFT,card.minus)
        if i%4~=0 then card.plus:SetFocusChangeDir(MOVE_RIGHT,self.cards[i+1].minus)end
        if i%4~=1 then card.minus:SetFocusChangeDir(MOVE_LEFT,self.cards[i-1].plus)end
        card.minus:SetFocusChangeDir(MOVE_UP,i>4 and self.cards[i-4].minus or screen.tabs[1])
        card.plus:SetFocusChangeDir(MOVE_UP,i>4 and self.cards[i-4].plus or screen.tabs[1])
        card.minus:SetFocusChangeDir(MOVE_DOWN,i<=8 and self.cards[i+4].minus or self.clear)
        card.plus:SetFocusChangeDir(MOVE_DOWN,i<=8 and self.cards[i+4].plus or self.checkout)
    end
    self.clear:SetFocusChangeDir(MOVE_RIGHT,self.checkout);self.checkout:SetFocusChangeDir(MOVE_LEFT,self.clear)
    self.clear:SetFocusChangeDir(MOVE_UP,self.cards[9].minus);self.checkout:SetFocusChangeDir(MOVE_UP,self.cards[12].plus)
    self.default_focus=self.cards[1].plus
    self:Refresh()
end)
function Page:GetMemory()return{}end
function Page:State()
    local replica=self.owner.replica and self.owner.replica.stella_journal
    return replica and replica:GetSnapshot()or nil
end
function Page:Adjust(slot,delta)
    if not self.state or self.pending then return end
    local offer=self.state.offers[slot]
    self.quantities[slot]=math.max(0,math.min(offer[2],(self.quantities[slot]or 0)+delta))
    self:Refresh()
end
function Page:Checkout()
    if self.pending or not self.state or not self.total or self.count==0 or self.total>self.luck then return end
    local cart={}
    for slot=1,12 do
        local quantity=self.quantities[slot]or 0
        if quantity>0 then cart[#cart+1]={slot=slot,quantity=quantity}end
    end
    local encoded=json.encode({day=self.state.day,revision=self.state.revision,cart=cart})
    self.pending=true;self:Refresh()
    BookRPC.Send("stella_dailyshop","buy",encoded)
    self.inst:DoStaticTaskInTime(.8,function()
        if self.inst:IsValid()then self.pending=false;self:Refresh()end
    end)
end
function Page:Refresh()
    local snapshot=self:State()
    local state=snapshot and snapshot.shop
    if state and (state.day~=self.day or state.revision~=self.revision)then
        self.quantities={};self.pending=false;self.day=state.day;self.revision=state.revision
    end
    self.state=state;self.luck=snapshot and snapshot.luck or 0
    self.balance:SetString("幸运点  "..tostring(self.luck))
    self.daylabel:SetString(state and "第 "..(state.day+1).." 天 · 十二件精选"or"正在整理今日货架…")
    local count,subtotal=0,0
    for slot,card in ipairs(self.cards)do
        local offer=state and state.offers[slot]
        local item=offer and DATA.by_prefab[offer[1]]
        local quantity=self.quantities[slot]or 0
        if item then
            local rarity=DATA.rarities[item.rarity]
            card.accent:SetTint(unpack(rarity.colour))
            if card.prefab~=item.prefab then
                card.prefab=item.prefab
                local tex=item.prefab..".tex";local atlas=GetInventoryItemAtlas(tex)
                card.icon:SetTexture(atlas or SKIN.atlas,atlas and tex or"empty_placeholder.tex")
                card.icon:ScaleToSize(41,41)
                local name=STRINGS.NAMES[string.upper(item.prefab)]or item.prefab
                Fit(card.name,name,128)
                card:SetTooltip(name.."\n"..rarity.name.." · "..item.price.." 幸运点 / 件")
            end
            card.price:SetString(item.price.." 幸运点")
            card.rarity:SetString(item.special and "特别上架"or rarity.name);card.rarity:SetColour(unpack(rarity.colour))
            card.stock:SetString("余 "..offer[2].." 件")
            quantity=math.min(quantity,offer[2]);self.quantities[slot]=quantity
            count=count+quantity;subtotal=subtotal+quantity*item.price
        else
            card.name:SetString("待上架");card.price:SetString("");card.rarity:SetString("");card.stock:SetString("")
        end
        card.quantity:SetString(tostring(quantity))
        if not self.pending and item and quantity>0 then card.minus:Enable()else card.minus:Disable()end
        if not self.pending and item and quantity<offer[2]then card.plus:Enable()else card.plus:Disable()end
    end
    local rate=state and count>=state.target and state.discount or 100
    self.count=count;self.total=math.ceil(subtotal*rate/100)
    self.offer:SetString(state and string.format("今日约定  同一笔选购 %d 件享 %.1f 折",state.target,state.discount/10)or"")
    self.totals:SetString(string.format("已选 %d 件  ·  合计 %d 幸运点%s",count,self.total,rate<100 and "  ·  已省 "..(subtotal-self.total)or""))
    self.checkout:SetText(self.pending and "正在结算…"or"组合结算")
    if state and count>0 and self.total<=self.luck and not self.pending then self.checkout:Enable()else self.checkout:Disable()end
    if count>0 and not self.pending then self.clear:Enable()else self.clear:Disable()end
    local message=self.total>self.luck and "幸运点不足，请调整购买数量。"or state and state.message
    Fit(self.message,message and message~=""and message or"每天有30%机会特别上架1至3张任务跳过卡；珍藏品每日只售1件。",790)
end
return Page
