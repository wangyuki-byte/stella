---@type widget_widget
local Widget = require 'widgets/widget'
---@type widget_image
local Image = require 'widgets/image'
---@type widget_button
local Button = require "widgets/button"
---@type widget_imagebutton
local ImageButton = require 'widgets/imagebutton'
---@type widget_textedit
local TextEdit = require "widgets/textedit"
---@type widget_uianim
local UIAnim = require "widgets/uianim"

---@type widget_text
local Text = require('core_avemujica/widgets/av_txt')
---@type widget_av_scrollablelist
local av_scrollablelist = require('core_avemujica/widgets/av_scrollablelist')


local SendRPC = require('core_avemujica/managers/rpc_send')


---------------------------------------------------------------------------------------------------------------------------






---------------------------------------------------------------------------------------------------------------------------


---scrollbar一行的内容 只能容纳5个
---@class widget_stampinline : widget_widget
---@overload fun(items: {[1]:av_stamp_member,[2]:integer}[],fn_hint:fun(bank,build,playanim,rep_xml,rep_tex),fn_unhint:fun(),fn_click:fun(index:integer)):widget_stampinline
---@field root widget_widget
local stampinline = Class(Widget,
---@param self widget_stampinline
---@param items {[1]:av_stamp_member,[2]:integer}[]
---@param fn_hint fun(bank,build,playanim,rep_xml,rep_tex)
---@param fn_unhint fun()
---@param fn_click fun(index:integer)
function(self,items,fn_hint,fn_unhint,fn_click)
    Widget._ctor(self, 'stampinline')

    self.root = self:AddChild(Widget('root'))

    for i,item in ipairs(items) do
        local xml,tex = item[1].btn_xml,item[1].btn_tex
        local bank,build,anim,rep_xml,rep_tex = item[1].bank,item[1].build,item[1].anim,item[1].rep_xml,item[1].rep_tex
        local hint = item[1].btn_hint
        local index = item[2]
        local btn = self.root:AddChild(ImageButton(xml,tex,tex,tex,tex,tex))
        btn:SetPosition(66*(i-1),0)
        btn:SetTooltip(hint)
        btn:SetOnGainFocus(function ()
            fn_hint(bank,build,anim,rep_xml,rep_tex)
        end)
        btn:SetOnLoseFocus(function ()
            fn_unhint()
        end)
        btn:SetOnClick(function ()
            fn_click(index)
        end)
    end

end)



---主页面
---@class widget_av_stamp : widget_widget
---@overload fun(data:table<string,av_stamp_page>):widget_av_stamp
---@field data table<string,av_stamp_page>
---@field root widget_widget
---@field bg widget_image
---@field scroll widget_av_scrollablelist # 滚动条
---@field btn_page widget_imagebutton[] # stamp page 按钮
---@field btn_left widget_imagebutton # 底边栏 左按钮
---@field btn_right widget_imagebutton # 底边栏 右按钮
---@field _downside_page_history integer # 底边栏 历史页数
---@field _downside_page_total integer # 底边栏 总页数
---@field _page_total integer # stamp总页数
---@field map_pagenumber_to_pageid table<integer,string> # 记录pagenumber与pageid的映射
---@field hint_for_stamp_uianim widget_uianim # 显示当前stamp的动画
---@field hint_for_stamp_tex widget_image # 显示当前stamp的贴图
local av_stamp = Class(Widget,
---@param self widget_av_stamp
---@param data table<string,av_stamp_page>
function(self,data)
    Widget._ctor(self, 'av_stamp')

    self:SetHAnchor(ANCHOR_MIDDLE)
    self:SetVAnchor(ANCHOR_MIDDLE)

    self.data = data

    self.root = self:AddChild(Widget('root'))

    self.bg = self.root:AddChild(Image('images/ui/av_stamp_bg.xml','av_stamp_bg.tex','av_stamp_bg.tex'))

    -- 底边栏翻页按钮
    self.btn_left = self.root:AddChild(ImageButton('images/ui/av_stamp_btns.xml','left.tex','left_select.tex','left.tex','left.tex','left.tex',{1,1}))
    self.btn_right = self.root:AddChild(ImageButton('images/ui/av_stamp_btns.xml','right.tex','right_select.tex','right.tex','right.tex','right.tex',{1,1}))

    self.btn_left.scale_on_focus = false
    self.btn_left.move_on_click = false
    self.btn_right.scale_on_focus = false
    self.btn_right.move_on_click = false

    self.btn_left:SetPosition(137,-111)
    self.btn_right:SetPosition(165,-111)

    self.btn_left:SetOnClick(function()
        self:ChangePage(true)
    end)
    self.btn_right:SetOnClick(function()
        self:ChangePage(false)
    end)
    -- 每7个icon一行
    local max_icon_nums = 7
    self.btn_page = {}
    self.map_pagenumber_to_pageid = {}
    local i = 0
    self._page_total = 0
    for id,page in pairs(data) do
        i = i%max_icon_nums + 1
        self._page_total = self._page_total + 1
        local btn = self.root:AddChild(ImageButton(page.xml,page.tex,page.tex,page.tex,page.tex,page.tex))
        btn:SetPosition(40*(i-1)-153,-110)
        btn:SetScale(.55,.55)
        local current_page_index = self._page_total
        btn:SetOnClick(function ()
            self:CreatePage(current_page_index)
        end)
        btn:SetTooltip(page.page_hint)
        table.insert(self.btn_page,btn)
        if self._page_total > max_icon_nums then
            btn:Hide()
        end
        if i == 1 then
            self._downside_page_total = (self._downside_page_total or 0) + 1
        end
        self.map_pagenumber_to_pageid[self._page_total] = id
    end
    self._downside_page_history = 1

    -- hint UIAnim
    self.hint_for_stamp_uianim = self.root:AddChild(UIAnim())
    self.hint_for_stamp_uianim:SetClickable(false)
    self.hint_for_stamp_uianim:Hide()
    self.hint_for_stamp_uianim:SetPosition(270,0)
    self.hint_for_stamp_uianim:MoveToFront()

    -- hint tex
    self.hint_for_stamp_tex = self.root:AddChild(Image("images/global.xml", "square.tex", "square.tex"))
    self.hint_for_stamp_tex:SetClickable(false)
    self.hint_for_stamp_tex:Hide()
    self.hint_for_stamp_tex:SetPosition(270,0)
    self.hint_for_stamp_tex:MoveToFront()
end)

---底边栏 翻页
---@param left_or_right boolean
function av_stamp:ChangePage(left_or_right)
    self._downside_page_history = self._downside_page_history + (left_or_right and -1 or 1)
    self._downside_page_history = (self._downside_page_history < 1 and self._downside_page_total) or (self._downside_page_history > self._downside_page_total and 1) or self._downside_page_history
    self:_UpdateDownSidePageButtons()
end

---更新底边栏按钮
---@private
function av_stamp:_UpdateDownSidePageButtons()
    local start_index = (self._downside_page_history - 1) * 7 + 1
    local end_index = math.min(start_index + 6, self._page_total)

    -- 隐藏所有按钮
    for i, btn in ipairs(self.btn_page) do
        btn:Hide()
    end

    -- 显示当前页的按钮
    for i = start_index, end_index do
        if self.btn_page[i] then
            self.btn_page[i]:Show()
        end
    end
end

---comment
---@param which_page integer
function av_stamp:CreatePage(which_page)
    local id = self.map_pagenumber_to_pageid[which_page]
    local data = self.data[id]

    if self.scroll then
        self.scroll:Kill()
        self.scroll = nil
    end

    local focus = 0
    local items = {}
    local count = #data.members
    local stamp_index_in_page = 0
    for i = 1, count, 5 do
        local row_items = {}
        for j = i, math.min(i + 4, count) do
            stamp_index_in_page = stamp_index_in_page + 1
            table.insert(row_items, {data.members[j],stamp_index_in_page}) -- 记录每个stamp在page中的索引
        end
        local inline = stampinline(row_items,function (bank,build,playanim,rep_xml,rep_tex)
            focus = focus + 1
            if bank then
                self.hint_for_stamp_tex:Hide()
                self.hint_for_stamp_uianim:Show()
                local getanim = self.hint_for_stamp_uianim:GetAnimState()
                getanim:SetBank(bank)
                getanim:SetBuild(build)
                getanim:PlayAnimation(playanim,true)
            else
                self.hint_for_stamp_tex:Show()
                self.hint_for_stamp_uianim:Hide()
                self.hint_for_stamp_tex:SetTexture(rep_xml,rep_tex,rep_tex)
            end
        end,function ()
            focus = focus - 1
            if focus <= 0 then
                self.hint_for_stamp_uianim:Hide()
                self.hint_for_stamp_tex:Hide()
            end
        end,function (index)
            SendRPC:ClientToServer_SendStamp(id,index)
        end)
        table.insert(items, inline)
    end

    self.scroll = self.root:AddChild(av_scrollablelist(items, (64+2)*5, (64+2)*3, 64, 2, nil, nil, 20, nil, nil, -35, nil, nil,'av_newstyle'))
    self.scroll:SetPosition(10,45)
    self.scroll:ShowOnlyMark()

end


return av_stamp