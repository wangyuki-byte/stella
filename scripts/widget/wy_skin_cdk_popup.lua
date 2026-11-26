-- [喵喵喵]: 私有皮肤 CDK 兑换弹窗 (2026-03-22)

local Screen = require "widgets/screen"
local Widget = require "widgets/widget"
local Image = require "widgets/image"
local Text = require "widgets/text"
local TextEdit = require "widgets/textedit"
local TEMPLATES = require "widgets/redux/templates"

local VALID_TEXT_CHARS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz- "

local STATUS_COLORS = {
    hint = { 0.85, 0.82, 0.76, 1 },
    ok = { 0.35, 1, 0.35, 1 },
    warn = { 1, 0.9, 0.35, 1 },
    bad = { 1, 0.35, 0.35, 1 },
}

local function GetCurrentUserid()
    return (ThePlayer and ThePlayer.userid) or (TheNet and TheNet.GetUserID and TheNet:GetUserID()) or ""
end

---@class WySkinCDKPopup : Screen
local WySkinCDKPopup = Class(Screen, function(self, submit_fn)
    Screen._ctor(self, "WySkinCDKPopup")
    self.submit_fn = submit_fn
    self.userid = GetCurrentUserid()

    self.black = self:AddChild(Image("images/global.xml", "square.tex"))
    self.black:SetVRegPoint(ANCHOR_MIDDLE)
    self.black:SetHRegPoint(ANCHOR_MIDDLE)
    self.black:SetVAnchor(ANCHOR_MIDDLE)
    self.black:SetHAnchor(ANCHOR_MIDDLE)
    self.black:SetScaleMode(SCALEMODE_FILLSCREEN)
    self.black:SetTint(0, 0, 0, 0.7)

    self.root = self:AddChild(Widget("ROOT"))
    self.root:SetVAnchor(ANCHOR_MIDDLE)
    self.root:SetHAnchor(ANCHOR_MIDDLE)
    self.root:SetScaleMode(SCALEMODE_PROPORTIONAL)

    local buttons = {
        {
            text = "兑换",
            cb = function()
                self:Redeem()
            end,
        },
        {
            text = "关闭",
            cb = function()
                self:Close()
            end,
        },
    }

    self.bg = self.root:AddChild(TEMPLATES.CurlyWindow(700, 420, "皮肤 CDK 兑换", buttons, 270))

    self.hint = self.root:AddChild(Text(CHATFONT, 28,
        "输入与当前玩家 ID 绑定的皮肤 CDK\n，按回车可直接兑换"))
    self.hint:SetPosition(0, 92)
    self.hint:SetColour(1, 0.95, 0.82, 1)
    self.hint:SetRegionSize(620, 70)
    self.hint:SetHAlign(ANCHOR_MIDDLE)
    self.hint:SetVAlign(ANCHOR_MIDDLE)

    self.userid_label = self.root:AddChild(Text(CHATFONT, 24, "当前玩家 ID"))
    self.userid_label:SetPosition(0, 26)
    self.userid_label:SetColour(1, 0.95, 0.82, 1)
    self.userid_label:SetHAlign(ANCHOR_MIDDLE)

    self.userid_bg = self.root:AddChild(Image("images/global_redux.xml", "textbox3_gold_normal.tex"))
    self.userid_bg:ScaleToSize(560, 42)
    self.userid_bg:SetPosition(0, -10, 0)

    self.userid_text = self.root:AddChild(Text(CHATFONT, 22, self.userid ~= "" and self.userid or "未获取到玩家 ID"))
    self.userid_text:SetPosition(0, -10)
    self.userid_text:SetColour(0, 0, 0, 1)
    self.userid_text:SetRegionSize(520, 36)
    self.userid_text:SetHAlign(ANCHOR_MIDDLE)
    self.userid_text:SetVAlign(ANCHOR_MIDDLE)

    self.cdk_label = self.root:AddChild(Text(CHATFONT, 24, "输入 CDK"))
    self.cdk_label:SetPosition(0, -62)
    self.cdk_label:SetColour(1, 0.95, 0.82, 1)
    self.cdk_label:SetHAlign(ANCHOR_MIDDLE)

    self.edit_text_bg = self.root:AddChild(Image("images/global_redux.xml", "textbox3_gold_normal.tex"))
    self.edit_text_bg:ScaleToSize(560, 42)
    self.edit_text_bg:SetPosition(0, -98, 0)

    self.edit_text = self.root:AddChild(TextEdit(CHATFONT, 24, "", { 0, 0, 0, 1 }))
    self.edit_text:SetForceEdit(true)
    self.edit_text:SetForceUpperCase(true)
    self.edit_text:SetTextLengthLimit(64)
    self.edit_text:SetCharacterFilter(VALID_TEXT_CHARS)
    self.edit_text:SetRegionSize(520, 40)
    self.edit_text:EnableRegionSizeLimit(true)
    self.edit_text:SetPosition(0, -98, 0)
    self.edit_text:SetHAlign(ANCHOR_LEFT)
    self.edit_text:SetFocusedImage(
        self.edit_text_bg,
        "images/global_redux.xml",
        "textbox3_gold_normal.tex",
        "textbox3_gold_hover.tex",
        "textbox3_gold_focus.tex"
    )
    self.edit_text.OnTextEntered = function()
        self:Redeem()
    end

    self.status = self.root:AddChild(Text(CHATFONT, 22, ""))
    self.status:SetPosition(0, -146)
    self.status:SetRegionSize(620, 56)
    self.status:SetHAlign(ANCHOR_MIDDLE)
    self.status:SetVAlign(ANCHOR_MIDDLE)
    self:SetStatus("输入 CDK 后按回车或点击下方兑换", STATUS_COLORS.hint)

    if self.bg.actions ~= nil then
        self.bg.actions:SetFocusChangeDir(MOVE_UP, self.edit_text)
        self.edit_text:SetFocusChangeDir(MOVE_DOWN, self.bg.actions)
    end

    self.default_focus = self.edit_text

    self.inst:DoTaskInTime(0, function()
        if self.edit_text ~= nil then
            self.edit_text:SetEditing(true)
        end
    end)
end)

function WySkinCDKPopup:SetStatus(text, color)
    self.status:SetString(text or "")
    self.status:SetColour(unpack(color or STATUS_COLORS.hint))
end

function WySkinCDKPopup:GetInputText()
    return self.edit_text ~= nil and self.edit_text:GetLineEditString() or ""
end

function WySkinCDKPopup:Redeem()
    local cdk = self:GetInputText()
    if cdk:match("^%s*$") then
        self:SetStatus("请输入要兑换的 CDK", STATUS_COLORS.bad)
        self.edit_text:SetEditing(true)
        return
    end

    if self.submit_fn == nil then
        self:SetStatus("CDK 兑换功能未初始化", STATUS_COLORS.bad)
        self.edit_text:SetEditing(true)
        return
    end

    local success, message, opened_reward = self.submit_fn(cdk)
    if success then
        self:SetStatus(message or "兑换成功", STATUS_COLORS.ok)
        self.edit_text:SetString("")

        if opened_reward and TheFrontEnd ~= nil then
            TheFrontEnd:PopScreen(self)
        end
        return
    end

    if message == "你已经拥有这款皮肤了" or message == "这个 CDK 已经兑换过了" then
        self:SetStatus(message, STATUS_COLORS.warn)
    else
        self:SetStatus(message or "兑换失败", STATUS_COLORS.bad)
    end
    self.edit_text:SetEditing(true)
end

function WySkinCDKPopup:Close()
    if TheFrontEnd ~= nil then
        TheFrontEnd:PopScreen(self)
    end
end

function WySkinCDKPopup:OnControl(control, down)
    if WySkinCDKPopup._base.OnControl(self, control, down) then
        return true
    end

    if not down and control == CONTROL_CANCEL then
        self:Close()
        return true
    end

    if self.edit_text ~= nil and self.edit_text.editing then
        return self.edit_text:OnControl(control, down)
    end

    return false
end

return WySkinCDKPopup
