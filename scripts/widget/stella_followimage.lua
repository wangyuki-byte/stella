---@type widget_widget
local Widget = require 'widgets/widget'
---@type widget_image
local Image = require 'widgets/image'
---@type widget_button
local Button = require "widgets/button"
---@type widget_imagebutton
local ImageButton = require 'widgets/imagebutton'
---@type widget_text
local Text = require 'widgets/text'
---@type widget_textedit
local TextEdit = require "widgets/textedit"
---@type widget_uianim
local UIAnim = require "widgets/uianim"

---@class widget_stella_followimage : widget_widget
---@overload fun(target:ent,xml:string,tex:string,offset:Vector3|nil,screen_offset:Vector3|nil,scale:number|nil,time:number|nil,fn_ontimesup:function|nil): widget_stella_followimage
---@field img widget_image
---@field target ent
---@field offset Vector3
---@field screen_offset Vector3
---@field symbol string|nil
local stella_followimage = Class(Widget,
    ---@param self widget_stella_followimage
    ---@param target ent
    ---@param xml string
    ---@param tex string
    ---@param offset Vector3|nil
    ---@param screen_offset Vector3|nil
    ---@param scale number|nil
    ---@param time number|nil
    function(self, target, xml, tex, offset, screen_offset, scale, time, fn_ontimesup)
        Widget._ctor(self, 'stella_followimage')

        self.img = self:AddChild(Image(xml, tex, tex))
        self.img:SetHRegPoint(ANCHOR_MIDDLE)
        self.img:SetVRegPoint(ANCHOR_BOTTOM)
        self.img:SetClickable(false)
        if scale then
            self.img:SetScale(scale, scale)
        end

        self.offset = offset or Vector3(0, 0, 0)
        self.screen_offset = screen_offset or Vector3(0, 0, 0)

        self.target = target
        if time and ThePlayer then
            ThePlayer:DoTaskInTime(time, function()
                if ThePlayer then
                    if fn_ontimesup ~= nil then fn_ontimesup() end
                    self:Kill()
                end
            end)
        end
        self:OnUpdate()
        self:StartUpdating()
    end)

function stella_followimage:OnUpdate(dt)
    if self.target ~= nil and self.target:IsValid() then
        local x, y
        if self.target.AnimState ~= nil then
            x, y = TheSim:GetScreenPos(self.target.AnimState:GetSymbolPosition(self.symbol or "", self.offset.x,
                self.offset.y, self.offset.z))
        else
            x, y = TheSim:GetScreenPos(self.target:GetPosition():Get())
        end
        self:SetPosition(x + self.screen_offset.x, y + self.screen_offset.y, 0)
    end
end

return stella_followimage
