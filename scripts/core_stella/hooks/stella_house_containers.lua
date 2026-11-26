require("stella_house/storage")
local Image=require("widgets/image")
local Text=require("widgets/text")
AddClassPostConstruct("widgets/containerwidget",function(self)
    local oldopen,oldclose=self.Open,self.Close
    self.Open=function(widget,container,doer,...)
        oldopen(widget,container,doer,...)
        local data=container.replica.container:GetWidget()
        if not data.stella_house_storage then return end
        local width,height=data.stella_frame_width,data.stella_frame_height
        widget.bganim:Hide()
        widget.bgimage:SetSize(width,height)
        if not widget._stella_house_fill then
            widget._stella_house_fill=widget:AddChild(Image("images/global.xml","square.tex"))
            widget._stella_house_fill:SetTint(.97,.92,.84,1)
            widget._stella_house_fill:SetClickable(false)
            widget._stella_house_fill:MoveToBack()
            widget._stella_house_title=widget:AddChild(Text(BODYTEXTFONT,22))
            widget._stella_house_title:SetColour(.34,.16,.12,1)
            widget._stella_house_title:SetClickable(false)
            widget._stella_house_footer=widget:AddChild(Text(BODYTEXTFONT,18,"无限堆叠"))
            widget._stella_house_footer:SetColour(.42,.25,.15,1)
            widget._stella_house_footer:SetClickable(false)
        end
        widget._stella_house_fill:SetSize(width*.95,height*.84)
        widget._stella_house_fill:SetPosition(0,-height*.02)
        widget._stella_house_fill:Show()
        widget._stella_house_title:SetString(#data.slotpos.."格储物柜")
        widget._stella_house_title:SetPosition(0,height*.43)
        widget._stella_house_title:Show()
        widget._stella_house_footer:SetPosition(0,-height*.455)
        widget._stella_house_footer:Show()
        for _,slot in ipairs(widget.inv) do
            slot.bgimage:SetSize(60,60)
            slot.highlight_scale=1.06
        end
    end
    self.Close=function(widget,...)
        local result=oldclose(widget,...)
        if widget._stella_house_fill then
            widget._stella_house_fill:Hide()
            widget._stella_house_title:Hide()
            widget._stella_house_footer:Hide()
        end
        return result
    end
end)
