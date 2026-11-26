local Screen=require("widgets/screen")
local Image=require("widgets/image")
local ImageButton=require("widgets/imagebutton")
local Text=require("widgets/text")
local TextButton=require("widgets/textbutton")
local TEMPLATES=require("widgets/redux/templates")
local Layout=require("stella_house/layout")

local HouseScreen=Class(Screen,function(self,owner,panel)
    Screen._ctor(self,"StellaHouseNavigation")
    self.owner=owner;self.panel=panel
    self.root=self:AddChild(TEMPLATES.ScreenRoot("root"))
    self.shade=self.root:AddChild(Image("images/global.xml","square.tex"))
    self.shade:SetSize(3000,2000);self.shade:SetTint(.045,.025,.04,.72)
    self.background=self.root:AddChild(Image("images/stella_house/house_navigation_bg.xml","house_navigation_bg.tex"))
    self.background:SetSize(1104,680)
    self.title=self.root:AddChild(Text(UIFONT,32,"玫糖小屋"))
    self.title:SetColour(.34,.19,.20,1);self.title:SetPosition(0,280)
    self.subtitle=self.root:AddChild(Text(BODYTEXTFONT,20,"房间导览  /  选择一处，开启下一段时光"))
    self.subtitle:SetColour(.48,.33,.29,1);self.subtitle:SetPosition(0,199)
    self.cards={}
    for index=1,8 do
        local target=index==8 and 0 or index
        local key=target==0 and "exit" or Layout.ROOMS[target].key
        local name=target==0 and "返回屋外" or Layout.ROOMS[target].name
        local card=self.root:AddChild(ImageButton("images/stella_house/house_card_frame.xml","house_card_frame.tex"))
        card.scale_on_focus=false;card.move_on_click=false
        card:ForceImageSize(200,145)
        card:SetImageNormalColour(1,1,1,1);card:SetImageFocusColour(1,.86,.9,1)
        local picture=card:AddChild(Image("images/stella_house/room_"..key..".xml","room_"..key..".tex"))
        picture:SetSize(178,100);picture:SetPosition(0,11);picture:SetClickable(false);picture:MoveToBack()
        local label=card:AddChild(Text(BODYTEXTFONT,20,name))
        label:SetRegionSize(174,28);label:SetHAlign(ANCHOR_MIDDLE)
        label:SetPosition(0,-53);label:SetColour(.29,.14,.16,1);label:SetClickable(false)
        card:SetPosition(-315+((index-1)%4)*210,89-math.floor((index-1)/4)*178)
        card:SetOnClick(function()
            if self.panel and self.panel:IsValid() then
                SendModRPCToServer(GetModRPC("stella_house","select"),self.panel,target)
            end
            self:Close()
        end)
        self.cards[index]=card
    end
    self.closebutton=self.root:AddChild(TextButton())
    self.closebutton:SetTextSize(23);self.closebutton:SetText("关闭导览")
    self.closebutton:SetTextColour({.42,.24,.27,1});self.closebutton:SetTextFocusColour({.72,.31,.43,1})
    self.closebutton:SetPosition(280,-245);self.closebutton:SetOnClick(function() self:Close() end)
    self.hint=self.root:AddChild(Text(BODYTEXTFONT,18,"左键选择  ·  出门回到原入口  ·  Esc 关闭"))
    self.hint:SetPosition(-131,-245);self.hint:SetColour(.48,.33,.29,1)
    self.default_focus=self.cards[1]
    for i,card in ipairs(self.cards) do
        if i%4~=0 then card:SetFocusChangeDir(MOVE_RIGHT,self.cards[i+1]) end
        if i%4~=1 then card:SetFocusChangeDir(MOVE_LEFT,self.cards[i-1]) end
        if i<=4 then card:SetFocusChangeDir(MOVE_DOWN,self.cards[i+4])
        else card:SetFocusChangeDir(MOVE_UP,self.cards[i-4]) end
    end
    self:StartUpdating()
end)
function HouseScreen:OnUpdate()
    if not self.owner:IsValid() or not self.panel:IsValid() then self:Close();return end
    local x,_,z=self.owner.Transform:GetWorldPosition()
    local px,_,pz=self.panel.Transform:GetWorldPosition()
    for room in pairs(TheWorld and TheWorld._stella_house_rooms or {}) do
        if room:IsValid() then
            local cx,_,cz=room.Transform:GetWorldPosition()
            if Layout.Contains(cx,cz,x,z,0,room._stella_roomindex)
                and Layout.Contains(cx,cz,px,pz,0,room._stella_roomindex) then return end
        end
    end
    self:Close()
end
function HouseScreen:Close()
    if self.closed then return end
    self.closed=true
    if self.owner and self.owner.HUD then self.owner.HUD.stella_house_screen=nil end
    TheFrontEnd:PopScreen(self)
end
function HouseScreen:OnControl(control,down)
    if HouseScreen._base.OnControl(self,control,down) then return true end
    if not down and (control==CONTROL_CANCEL or control==CONTROL_PAUSE) then self:Close();return true end
end
return HouseScreen
