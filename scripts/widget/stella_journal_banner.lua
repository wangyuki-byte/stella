local Widget = require("widgets/widget")
local Image = require("widgets/image")
local Text = require("widgets/text")
local SKIN = require("widget/stella_journal_skin")
local DATA = require("core_stella/data/journal")
local SUFFIX = { completed = "已完成", ready = "目标已达成" }
local DEBUG_TEXT = {debug="所有任务已解锁",reset="所有任务已重置",daily="每日任务已刷新"}

local Banner = Class(Widget, function(self, owner)
    Widget._ctor(self, "stella_journal_banner")
    self.owner, self.queue, self.age = owner, {}, 0
    self:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self:SetHAnchor(ANCHOR_MIDDLE)
    self:SetVAnchor(ANCHOR_TOP)
    self:SetPosition(0, -115)
    self:SetClickable(false)
    self.panel = self:AddChild(Widget("notice_panel"))
    self.panel:SetClickable(false)
    self.background = SKIN.Image(self.panel, "notice", 480, 76)
    self.background:ScaleToSize(480, 76)
    self.background:SetClickable(false)
    self.edge = SKIN.Image(self.panel, "status_available", 30, 30, -205, 0)
    self.edge:SetClickable(false)
    self.category = self.panel:AddChild(Text(HEADERFONT, 15, ""))
    self.category:SetPosition(12, 11)
    self.category:SetClickable(false)
    self.message = self.panel:AddChild(Text(HEADERFONT, 20, ""))
    self.message:SetPosition(12, -10)
    self.message:SetClickable(false)
    self.panel:Hide()
    self.inst:ListenForEvent("onremove", function() self:Kill() end, owner)
    self:StartUpdating()
end)

function Banner:Enqueue(notice)
    if notice[3] == "accepted" or notice[3] == "available" then return end
    self.queue[#self.queue + 1] = notice
end

function Banner:Begin(notice)
    local base = DATA.quests[notice[2]]
    local contract = base and (notice[5] or 0) > 0 and { id = base.id, amount = notice[5] } or nil
    local q = base and DATA.Resolve(base, notice[4], contract)
    local category = q and DATA.categories[q.category]
    self.colour = category and category.colour or SKIN.ink
    local symbol = notice[3] == "completed" and "status_complete" or notice[3] == "ready" and "status_ready" or "status_available"
    self.edge:SetTexture(SKIN.atlas, symbol .. ".tex")
    self.category:SetString(q and q.starcontract and "【每日星契】" or category and ("【" .. category.name .. "任务】") or "【任务测试】")
    self.message:SetTruncatedString(q and (q.name .. " " .. (SUFFIX[notice[3]] or "")) or (DEBUG_TEXT[notice[3]] or "任务已更新"), 375)
    self.current, self.age = notice, 0
    self.panel:SetPosition(540, 0)
    self.panel:Show()
end

function Banner:OnUpdate(dt)
    if not self.owner:IsValid() then self:Kill(); return end
    local replica = self.owner.replica and self.owner.replica.stella_journal
    if replica then
        for _, notice in ipairs(replica:CollectNotices()) do self:Enqueue(notice) end
    end
    -- 菜单期间暂停展示；打开手记时仍在全局 overlayroot 上可见。
    local active = TheFrontEnd:GetActiveScreen()
    local hud = self.owner.HUD
    if active ~= hud and (not hud or active ~= hud.stella_wiki) then self.panel:Hide(); return end
    if not self.current then
        local nextnotice = table.remove(self.queue, 1)
        if not nextnotice then return end
        self:Begin(nextnotice)
    end
    self.panel:Show()
    self.age = self.age + dt
    local t, x, alpha = self.age, 12, 1
    if t < .4 then
        local p = t / .4
        x, alpha = 540 - 528 * (1 - (1 - p) ^ 3), p
    elseif t < 3.1 then
        x = 12 - 24 * (t - .4) / 2.7
    elseif t < 3.6 then
        local p = (t - 3.1) / .5
        x, alpha = -12 - 140 * p, 1 - p
    else
        self.current = nil
        self.panel:Hide()
        return
    end
    self.panel:SetPosition(x, 0)
    self.background:SetTint(1, 1, 1, alpha)
    self.edge:SetTint(1, 1, 1, alpha)
    self.category:SetColour(self.colour[1], self.colour[2], self.colour[3], alpha)
    self.message:SetColour(SKIN.ink[1], SKIN.ink[2], SKIN.ink[3], alpha)
end

return Banner
