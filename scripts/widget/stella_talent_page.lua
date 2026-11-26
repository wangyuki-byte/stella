local Widget=require("widgets/widget")
local Text=require("widgets/text")
local SKIN=require("widget/stella_journal_skin")
local TEXT=require("widget/stella_journal_text")
local DATA=require("core_stella/data/talents")
local QUESTS=require("core_stella/data/journal")
local BookRPC=require("core_stella/book_rpc")
local function label(parent,str,size,x,y)
    local t=parent:AddChild(Text(HEADERFONT,size,str,SKIN.ink))
    t:SetPosition(x,y);t:SetClickable(false);return t
end
local function button(parent,str,w,x,y,fn)
    local b=parent:AddChild(SKIN.StandardButton(fn,str,{w,32}))
    b:SetPosition(x,y);b:SetTextSize(16);return b
end
local Page=Class(Widget,function(self,screen)
    Widget._ctor(self,"stella_talent_page")
    self.screen,self.owner=screen,screen.owner
    self.selected="creation"
    local memory=screen.page_memory and screen.page_memory.talents
    if memory and DATA.by_id[memory.selected] then self.selected=memory.selected end
    label(self,"群星天赋",28,-260,239)
    self.unlock=button(self,"测试：解锁全部天赋",170,-102,239,function()
        if QUESTS.CanDebug(self.owner) then BookRPC.Send("stella_talents","unlock_all") end
    end)
    self.unlock:SetTextSize(15)
    self.unlock:SetTooltip("测试专用：永久解锁本角色全部7个天赋及丰饶星铃配方，保留锁定选择；星砂仅由每日星契产出。")
    self.summary=label(self,"",18,215,239)
    self.rows={}
    for i,id in ipairs(DATA.order) do
        local row=button(self,DATA.by_id[id].name,325,-223,178-(i-1)*49,function()
            self.selected=id;self:Refresh()
        end)
        row.AllowOnControlWhenSelected=true
        self.rows[i]=row
    end
    self.name=label(self,"",25,210,186)
    self.status=label(self,"",16,210,148)
    self.body=label(self,"",20,210,25)
    self.body:SetRegionSize(350,198);self.body:SetHAlign(ANCHOR_LEFT);self.body:SetVAlign(ANCHOR_TOP)
    self.measure=TEXT.Measure(self.body,HEADERFONT,20)
    self.quest=button(self,"查看解锁任务",235,210,-111,function()
        screen:SelectTab("quests")
        local page=screen.system_pages.quests
        page.selected=DATA.by_id[self.selected].quest;page.category_filter="all";page.page=1;page:Refresh()
    end)
    self.mode=button(self,"替材：只补缺料",250,-220,-195,function() self:Configure("mode") end)
    self.lock=self:AddChild(SKIN.Button("lock_open",function()
        if self.state and self.state.unlocked and self.state.unlocked[self.selected] then
            BookRPC.Send("stella_talents","set_locked",self.selected,
                self.state.locked and self.state.locked[self.selected] and 0 or 1)
        end
    end,"",32,32))
    self.lock:SetPosition(210,-162)
    label(self,"锁定的天赋不会生效，选择会随角色保存。",16,210,-210)
    for i,row in ipairs(self.rows) do
        row:SetFocusChangeDir(MOVE_UP,self.rows[i-1] or screen.tabs[4])
        row:SetFocusChangeDir(MOVE_DOWN,self.rows[i+1] or self.mode)
        row:SetFocusChangeDir(MOVE_RIGHT,self.quest)
    end
    self.unlock:SetFocusChangeDir(MOVE_UP,screen.tabs[4])
    self.unlock:SetFocusChangeDir(MOVE_DOWN,self.rows[1])
    self.quest:SetFocusChangeDir(MOVE_LEFT,self.rows[1]);self.quest:SetFocusChangeDir(MOVE_DOWN,self.lock)
    self.mode:SetFocusChangeDir(MOVE_UP,self.rows[7]);self.mode:SetFocusChangeDir(MOVE_RIGHT,self.lock)
    self.lock:SetFocusChangeDir(MOVE_LEFT,self.mode);self.lock:SetFocusChangeDir(MOVE_UP,self.quest)
    self.default_focus=self.rows[1]
    self:Refresh()
end)
function Page:GetMemory() return {selected=self.selected} end
function Page:Configure(key)
    BookRPC.Send("stella_talents","configure",key)
end
function Page:Refresh()
    local replica=self.owner.replica and self.owner.replica.stella_journal
    local snapshot=replica and replica:GetSnapshot()
    local state=snapshot and snapshot.talents or {}
    self.state=state
    local unlocked=state.unlocked or {}
    local locked=state.locked or {}
    local can_debug=QUESTS.CanDebug(self.owner)
    if can_debug then self.unlock:Show() else self.unlock:Hide() end
    self.rows[1]:SetFocusChangeDir(MOVE_UP,can_debug and self.unlock or self.screen.tabs[4])
    local n,active=0,0
    for i,id in ipairs(DATA.order) do
        if unlocked[id] then n=n+1 end
        if unlocked[id] and not locked[id] then active=active+1 end
        self.rows[i]:SetText((not unlocked[id] and "未解锁 · " or locked[id] and "已锁定 · " or "生效中 · ")..DATA.by_id[id].name)
        if id==self.selected then self.rows[i]:Select() else self.rows[i]:Unselect() end
    end
    local all_unlocked=n==#DATA.order
    for _,id in ipairs(DATA.recipe_order) do
        if not (state.recipes and state.recipes[id]) then all_unlocked=false end
    end
    self.unlock:SetText(all_unlocked and "全部天赋已解锁" or "测试：解锁全部天赋")
    if all_unlocked or not can_debug then self.unlock:Disable() else self.unlock:Enable() end
    self.summary:SetString("已解锁 "..n.." / 7 · 生效 "..active..((state.nova or 0)>0 and " · 超新星 "..state.nova.."秒" or ""))
    local def=DATA.by_id[self.selected]
    self.name:SetString(def.name)
    local cd=state.cooldowns and state.cooldowns[self.selected] or 0
    self.status:SetString(not unlocked[self.selected] and "完成专属任务后永久解锁" or
        locked[self.selected] and "已锁定 · 不生效" or (cd>0 and "冷却剩余 "..cd.." 秒" or "永久天赋 · 生效中"))
    SKIN.StyleButton(self.lock,locked[self.selected] and "lock_closed" or "lock_open",32,32)
    self.lock:SetTooltip(not unlocked[self.selected] and "完成任务解锁天赋后，可切换锁定状态。" or
        locked[self.selected] and "解除锁定 · 启用天赋" or "锁定天赋 · 暂停生效，保留天赋与冷却")
    if unlocked[self.selected] then self.lock:Enable() else self.lock:Disable() end
    self.body:SetString(TEXT.Wrap(def.desc,350,self.measure))
    self.quest:SetTooltip(QUESTS.quest_by_id[def.quest].name)
    self.mode:SetText("替材："..(state.mode=="first" and "优先使用星砂" or "只补缺少材料"))
    if unlocked.creation and not locked.creation then self.mode:Enable() else self.mode:Disable() end
end
return Page
