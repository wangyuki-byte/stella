local Widget=require("widgets/widget")
local Text=require("widgets/text")
local Image=require("widgets/image")
local Skin=require("widget/stella_journal_skin")
local TextLayout=require("widget/stella_journal_text")
local DATA=require("core_stella/data/personal_settings")
local Personal=require("core_stella/personal_settings")
local INK=Skin.ink
local MUTED={.42,.34,.27,1}
local ACCENT={.19,.40,.37,1}
local MODES={keybindings={kind="keys",title="按键配置",note="本机保存 · 随时改绑"},
    starting_items={kind="starting",title="出生行囊",note="本机保存 · 仅新角色发放"},
    character_config={kind="character",title="角色配置",note="个人生效 · 不改变他人"}}
local function label(parent,text,size,x,y,colour)
    local value=parent:AddChild(Text(HEADERFONT,size,text,colour or INK))
    value:SetPosition(x,y);value:SetClickable(false);return value
end
local function paragraph(parent,w,h,x,top,size)
    local value=label(parent,"",size,x,top-h/2,MUTED)
    value:SetRegionSize(w,h);value:SetHAlign(ANCHOR_LEFT);value:SetVAlign(ANCHOR_TOP)
    local measure=TextLayout.Measure(value,HEADERFONT,size)
    value.SetBody=function(self,text) self:SetString(TextLayout.Wrap(text,w,measure)) end
    return value
end
local Page=Class(Widget,function(self,screen,mode)
    Widget._ctor(self,"stella_settings_"..mode)
    self.screen,self.owner,self.mode=screen,screen.owner,mode
    self.definition=assert(MODES[mode]);self.kind=self.definition.kind
    self.entries={}
    for _,entry in ipairs(DATA[self.kind]) do
        if self.kind~="character" or entry.id~="steal" or DATA.CanConfigureSteal(self.owner) then
            self.entries[#self.entries+1]=entry
        end
    end
    self.page=1;self.selected=self.entries[1].id
    local saved=screen.page_memory and screen.page_memory[mode]
    if type(saved)=="table" then
        for _,entry in ipairs(self.entries) do
            if entry.id==saved.selected then self.selected=saved.selected;break end
        end
        if type(saved.page)=="number" and saved.page==saved.page then self.page=math.max(1,math.min(math.ceil(#self.entries/6),math.floor(saved.page))) end
    end
    label(self,self.definition.title,28,-230,239)
    label(self,self.definition.note,16,-230,201,ACCENT)
    Skin.Image(self,"divider",345,5,-230,184)
    self.rows={}
    for i=1,6 do
        local row=self:AddChild(Skin.Button("row_quest",nil,"",348,51))
        row:SetPosition(-230,146-(i-1)*58);row:SetTextSize(18)
        row.AllowOnControlWhenSelected=true
        row.number=label(row,"",14,-148,0,MUTED)
        row:SetOnClick(function()
            if row.entry then self:StopCapture();self.selected=row.entry.id;self:Refresh() end
        end)
        self.rows[i]=row
    end
    self.previous=self:AddChild(Skin.StandardButton(function() self:TurnPage(-1) end,"上一页",{90,30}))
    self.previous:SetPosition(-352,-218);self.previous:SetTextSize(16)
    self.next=self:AddChild(Skin.StandardButton(function() self:TurnPage(1) end,"下一页",{90,30}))
    self.next:SetPosition(-108,-218);self.next:SetTextSize(16)
    self.page_label=label(self,"",16,-230,-218,MUTED)
    Skin.Image(self,"title_plate",260,44,230,238)
    self.detail_title=label(self,"",23,230,240)
    self.detail=paragraph(self,326,58,230,202,17)
    self.preview_frame=Skin.Image(self,"slot_detail",116,116,230,83)
    self.preview=self:AddChild(Image(Skin.atlas,"empty_placeholder.tex"))
    self.preview:ScaleToSize(82,82);self.preview:SetPosition(230,83);self.preview:SetClickable(false)
    self.key_label=label(self,"",29,230,84,ACCENT)
    self.value=label(self,"",20,230,-1,ACCENT)
    self.back=self:AddChild(Skin.Button("arrow_left",function() self:Cycle(-1) end,"",34,34))
    self.back:SetPosition(75,-1)
    self.forward=self:AddChild(Skin.Button("arrow_right",function() self:Cycle(1) end,"",34,34))
    self.forward:SetPosition(385,-1)
    self.capture=self:AddChild(Skin.StandardButton(function() self:Capture() end,"点击后按下新按键",{225,38}))
    self.capture:SetPosition(230,-47);self.capture:SetTextSize(17)
    self.disable=self:AddChild(Skin.StandardButton(function() self:Bind("") end,"禁用此快捷键",{225,34}))
    self.disable:SetPosition(230,-91);self.disable:SetTextSize(17)
    self.resetone=self:AddChild(Skin.StandardButton(function() self:ResetOne() end,"恢复此项默认",{225,34}))
    self.resetone:SetPosition(230,-135);self.resetone:SetTextSize(17)
    self.help=paragraph(self,326,65,230,-163,16)
    self.resetall=self:AddChild(Skin.StandardButton(function() self:ResetAll() end,"本页全部恢复默认",{225,32}))
    self.resetall:SetPosition(230,-246);self.resetall:SetTextSize(16)
    self.status=label(self,"",15,-230,-247,ACCENT)
    self.default_focus=self.rows[1]
    for i,row in ipairs(self.rows) do
        row:SetFocusChangeDir(MOVE_DOWN,self.rows[i+1] or self.previous)
        row:SetFocusChangeDir(MOVE_UP,self.rows[i-1])
        row:SetFocusChangeDir(MOVE_RIGHT,self.kind=="keys" and self.capture or self.forward)
    end
    self.back:SetFocusChangeDir(MOVE_RIGHT,self.forward);self.forward:SetFocusChangeDir(MOVE_LEFT,self.back)
    self.capture:SetFocusChangeDir(MOVE_DOWN,self.disable);self.disable:SetFocusChangeDir(MOVE_UP,self.capture)
    self.disable:SetFocusChangeDir(MOVE_DOWN,self.resetone);self.resetone:SetFocusChangeDir(MOVE_DOWN,self.resetall)
    self.resetall:SetFocusChangeDir(MOVE_UP,self.resetone)
    local unwatch=Personal.Watch(function() if self.inst:IsValid() then self:Refresh() end end)
    self.inst:ListenForEvent("onremove",function() self:StopCapture();unwatch() end)
    Personal.Load();self:Refresh()
end)
function Page:GetMemory() return {page=self.page,selected=self.selected} end
function Page:StopCapture()
    if self.capturing then Personal.CancelCapture();self.capturing=nil end
end
function Page:Hide()
    self:StopCapture();Page._base.Hide(self)
end
function Page:TurnPage(delta)
    self:StopCapture()
    self.page=math.max(1,math.min(math.ceil(#self.entries/6),self.page+delta))
    self.selected=self.entries[(self.page-1)*6+1].id;self:Refresh()
end
function Page:Bind(token)
    self:StopCapture()
    local ok,message=Personal.SetKey(self.selected,token)
    self.message=message;self:Refresh();return ok
end
function Page:Capture()
    if not Personal.loaded then return end
    self.capturing=true;self.message="等待按键：Esc取消，退格禁用"
    Personal.BeginCapture(function(token)
        self.capturing=nil
        if token==nil then self.message="已取消改绑。";self:Refresh()
        else self:Bind(token) end
    end)
    self:Refresh()
end
function Page:Cycle(delta)
    if not Personal.loaded or self.kind=="keys" then return end
    local def=DATA[self.kind.."_by_id"][self.selected]
    local value=Personal.profile[self.kind][def.id];local index=1
    for i,option in ipairs(def.options) do if option.value==value then index=i;break end end
    index=(index-1+delta)%#def.options+1
    Personal.Set(self.kind,def.id,def.options[index].value)
    self.message=self.kind=="starting" and "已保存，下次新角色出生时使用。" or "已保存，个人配置正在同步。"
    self:Refresh()
end
function Page:ResetOne()
    self:StopCapture()
    local def=DATA[self.kind.."_by_id"][self.selected]
    if self.kind=="keys" then self:Bind(def.default)
    else Personal.Set(self.kind,def.id,def.default);self.message="此项已恢复默认。";self:Refresh() end
end
function Page:ResetAll()
    self:StopCapture()
    if self.kind=="keys" then Personal.ResetKeys() else Personal.Reset(self.kind) end
    self.message="本页设置已恢复默认。";self:Refresh()
end
function Page:Refresh()
    local ready=Personal.loaded==true
    for i,row in ipairs(self.rows) do
        local index=(self.page-1)*6+i;local def=self.entries[index];row.entry=def
        if def then
            row:Show();row:SetText(def.name);row.number:SetString(string.format("%02d",index))
            if self.selected==def.id then row:Select() else row:Unselect() end
        else row:Hide() end
    end
    self.page_label:SetString(self.page.." / "..math.ceil(#self.entries/6))
    if self.page>1 then self.previous:Enable() else self.previous:Disable() end
    if self.page*6<#self.entries then self.next:Enable() else self.next:Disable() end
    local def=DATA[self.kind.."_by_id"][self.selected]
    local value=Personal.profile[self.kind][def.id]
    self.detail_title:SetString(def.name);self.detail:SetBody(def.desc)
    if self.kind=="keys" then
        self.back:Hide();self.forward:Hide();self.capture:Show();self.disable:Show();self.preview:Hide();self.key_label:Show()
        local keytext=Personal.KeyLabel(value)
        self.key_label:SetSize(#keytext>7 and 18 or 29)
        self.key_label:SetString(keytext);self.value:SetString(self.capturing and "请按下新按键" or "当前按键")
        self.help:SetBody("Esc取消录键，退格清空绑定。\n绑定冲突会提示，不覆盖另一项。\n每个玩家使用自己的本机记录。")
    else
        self.back:Show();self.forward:Show();self.capture:Hide();self.disable:Hide();self.key_label:Hide();self.preview:Show()
        local text=""
        for _,option in ipairs(def.options) do if option.value==value then text=option.label;break end end
        self.value:SetString(text)
        local prefab=self.kind=="starting" and (type(value)=="string" and value or value==true and (def.id=="start_backpack" and "stella_backpack" or "stella_libao")) or nil
        if prefab then self.preview:SetTexture(GetInventoryItemAtlas(prefab..".tex"),prefab..".tex")
        else self.preview:SetTexture(Skin.atlas,self.kind=="starting" and "empty_placeholder.tex" or "category_equip.tex") end
        self.preview:ScaleToSize(82,82)
        self.help:SetBody(self.kind=="starting" and "新角色只领取一次，重连不补发。\n没有本机方案时，使用原默认物品。\n修改只影响此后创建的新角色。"
            or "左右箭头调整，修改后自动保存。\n仅改变自己，物品和世界选项不变。\n关闭配方权限不删除已学记录。")
    end
    for _,button in ipairs({self.back,self.forward,self.capture,self.disable,self.resetone,self.resetall}) do
        if ready then button:Enable() else button:Disable() end
    end
    self.status:SetString(not ready and "正在读取本机设置…" or self.message or "修改会自动保存。")
end
return Page
