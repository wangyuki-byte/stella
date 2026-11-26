local Widget=require("widgets/widget")
local Text=require("widgets/text")
local Image=require("widgets/image")
local ImageButton=require("widgets/imagebutton")
local TEMPLATES=require("widgets/redux/templates")
local AFFIX=require("core_stella/data/journal_affixes")
local SKIN=require("widget/stella_journal_skin")
local INK=SKIN.ink
local GOLD={.68,.39,.08,1}
local LOCK_ATLAS=SKIN.atlas
local function label(parent,str,size,x,y,colour)
    local t=parent:AddChild(Text(HEADERFONT,size,str,colour or INK))
    t:SetPosition(x,y);t:SetClickable(false);return t
end
local function button(parent,text,w,x,y,fn)
    local b=parent:AddChild(SKIN.StandardButton(fn,text,{w,38}))
    b:SetPosition(x,y);b:SetTextSize(18);b:SetTextColour(INK);b:SetTextFocusColour(INK)
    return b
end
local Panel=Class(Widget,function(self,page)
    Widget._ctor(self,"stella_reforge")
    self.page=page
    SKIN.Image(self,"panel_reforge",350,470,0,-10)
    SKIN.Image(self,"decor_bear",140,110,-275,-172)
    SKIN.Image(self,"decor_rabbit",140,110,275,-172)
    label(self,"当前装配",23,0,192)
    self.rows={}
    for i=1,5 do
        local row=self:AddChild(Widget("affix_"..i));row:SetPosition(0,139-(i-1)*62)
        SKIN.Image(row,"row_affix",304,56)
        row.name=label(row,"空词条",20,-24,10)
        row.value=label(row,"",17,-24,-13,GOLD)
        row.lock=row:AddChild(SKIN.Button("lock_open",nil,"",32,32))
        row.lock:ForceImageSize(32,32)
        row.lock:SetPosition(110,0)
        row.lock:SetOnClick(function() page:Request("lock",tostring(i)) end)
        self.rows[i]=row
    end
    self.roll=button(self,"洗炼 · 5 幸运点",240,0,-208,function() page:Request("reroll","all") end)
    for i,row in ipairs(self.rows) do
        row.lock:SetFocusChangeDir(MOVE_UP,i>1 and self.rows[i-1].lock or page.screen.tabs[3])
        row.lock:SetFocusChangeDir(MOVE_DOWN,i<5 and self.rows[i+1].lock or self.roll)
    end
    self.roll:SetFocusChangeDir(MOVE_UP,self.rows[5].lock)
    self:BuildComparison()
    self.default_focus=self.roll
end)
function Panel:BuildComparison()
    local modal=self.page.screen.root:AddChild(Widget("reforge_comparison"))
    self.modal=modal
    local shade=modal:AddChild(ImageButton(SKIN.atlas,"solid.tex"))
    shade.image:ScaleToSize(930,545);shade.image:SetTint(0,0,0,.82);shade:SetPosition(0,-10)
    local paper=SKIN.Image(modal,"panel_comparison",850,510)
    paper:ScaleToSize(850,510);paper:SetClickable(false)
    label(modal,"词条洗炼结果",29,0,216)
    self.cost=label(modal,"",17,0,182,GOLD)
    label(modal,"原词条",23,-208,146)
    label(modal,"新词条",23,208,146)
    self.before,self.after={},{}
    for i=1,5 do
        self.before[i]=label(modal,"",18,-208,103-(i-1)*52)
        self.after[i]=label(modal,"",18,208,103-(i-1)*52)
    end
    self.keep=button(modal,"保留原词条",225,-208,-208,function() self:Choose(false) end)
    self.replace=button(modal,"替换为新词条",225,208,-208,function() self:Choose(true) end)
    self.keep:SetFocusChangeDir(MOVE_RIGHT,self.replace)
    self.replace:SetFocusChangeDir(MOVE_LEFT,self.keep)
    self.keep:SetFocusChangeDir(MOVE_UP,self.page.screen.close_button)
    self.replace:SetFocusChangeDir(MOVE_UP,self.page.screen.close_button)
    modal.focus_forward=self.keep
    modal:Hide()
end
function Panel:Choose(replace)
    local p=self.state and self.state.pending
    if p then self.page:Request(replace and "replace_affixes" or "keep_affixes",tostring(p.token)) end
end
function Panel:Refresh(snapshot)
    local s=snapshot.reforge
    if not s then return end
    self.state=s
    for i,row in ipairs(self.rows) do
        local a=s.current[i]
        row.name:SetString(a and AFFIX.by_id[a[1]].name or "空词条")
        row.value:SetString(a and AFFIX.Format(a):match("(%+.*)$") or "")
        local texture=s.locks[i] and "lock_closed" or "lock_open"
        SKIN.StyleButton(row.lock,texture,32,32)
        row.lock:SetTooltip(s.locks[i] and "解锁词条" or "锁定词条")
        if a and not s.pending and not self.page.pending and (s.cost<25 or s.locks[i]) then row.lock:Enable() else row.lock:Disable() end
    end
    self.roll:SetText("洗炼 · "..s.cost.." 幸运点")
    if not s.pending and not self.page.pending and snapshot.luck>=s.cost then self.roll:Enable() else self.roll:Disable() end
    if s.pending then
        self.modal:Show();self.modal:MoveToFront()
        self.cost:SetString("本次已消耗 "..s.pending.cost.." 幸运点数")
        for i=1,5 do
            local prefix=s.locks[i] and "[锁定] " or ""
            self.before[i]:SetTruncatedString(prefix..AFFIX.Format(s.current[i]),394)
            self.after[i]:SetTruncatedString(prefix..AFFIX.Format(s.pending.affixes[i]),394)
        end
        if self._token~=s.pending.token then self._token=s.pending.token;self.keep:SetFocus() end
        for _,b in ipairs({self.keep,self.replace}) do if self.page.pending then b:Disable() else b:Enable() end end
    else
        if self._token then self.roll:SetFocus() end
        self._token=nil;self.modal:Hide()
    end
end
function Panel:OnModalControl(control,down)
    if control==CONTROL_MENU_BACK or control==CONTROL_CANCEL then return true end
    self.modal:OnControl(control,down)
    return true
end
return Panel
