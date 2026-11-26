local Widget = require "widgets/widget"
local HUD_SETTINGS = require "core_stella/journal_hud_settings"
local BookRPC = require "core_stella/book_rpc"
local Image = require "widgets/image"
local ImageButton = require "widgets/imagebutton"
local Text = require "widgets/text"
local TEMPLATES = require "widgets/redux/templates"
local DATA = require "core_stella/data/journal"
local ReforgePanel = require "widget/stella_journal_reforge"
local TEXT_LAYOUT = require "widget/stella_journal_text"
local SKIN = require "widget/stella_journal_skin"
local ATLAS = SKIN.atlas
local INK = SKIN.ink
local MUTED = { .42, .34, .27, 1 }
local TEAL = { .16, .44, .40, 1 }
local COMPLETE = { .55, .32, .04, 1 }

local function label(parent, text, size, x, y, colour)
    local t = parent:AddChild(Text(HEADERFONT, size, text, colour or INK))
    t:SetPosition(x, y)
    t:SetClickable(false)
    return t
end

local function paragraph(parent, width, height, size, x, top)
    local t = label(parent, "", size, x, top - height / 2)
    t:SetRegionSize(width, height)
    t:SetHAlign(ANCHOR_LEFT)
    t:SetVAlign(ANCHOR_TOP)
    local measure = TEXT_LAYOUT.Measure(t, HEADERFONT, size)
    t.SetBody = function(self, str)
        str = str or ""
        if self._body == str then return end
        self._body = str
        self:SetString(TEXT_LAYOUT.Wrap(str, width, measure))
    end
    return t
end

local function icon(parent, prefab, size, x, y)
    local tex = prefab .. ".tex"
    local atlas = GetInventoryItemAtlas(tex)
    local img = parent:AddChild(Image(atlas or ATLAS, atlas and tex or "empty_placeholder.tex"))
    img:ScaleToSize(size, size)
    img:SetPosition(x, y)
    img:SetClickable(false)
    return img
end

local function card(parent, width, height, x, y)
    local button = parent:AddChild(SKIN.Button("row_quest", nil, "", width, height))
    button:SetPosition(x, y)
    button.AllowOnControlWhenSelected = true
    return button
end

local function line(parent, x, y, width)
    local img = parent:AddChild(Image(ATLAS, "divider.tex"))
    img:ScaleToSize(width, 5)
    img:SetPosition(x, y)
    img:SetClickable(false)
end

local function meter(parent, x, y, width, height)
    local track = SKIN.Image(parent, height <= 3 and "progress_thin" or "quest_track", width, height, x, y)
    if height <= 3 then track:SetTint(.58, .53, .46, 1) end
    local clip = parent:AddChild(Widget("progress_clip"))
    clip:SetPosition(x, y)
    local fill = SKIN.Image(clip, "progress_fill", width - 4, math.max(2, height - 4))
    return function(percent)
        local w = (width - 4) * math.max(0, math.min(1, percent))
        if w <= 0 then
            fill:Hide()
        else
            fill:Show()
            clip:SetScissor(-(width - 4) / 2, -height / 2, w, height)
        end
    end
end

local Page = Class(Widget, function(self, screen, mode)
    Widget._ctor(self, "stella_journal_" .. mode)
    self.screen, self.owner, self.mode = screen, screen.owner, mode
    self.selected, self.category_filter, self.page = nil, "all", 1
    self.header = label(self, mode == "quests" and "旅途委托" or "词条洗炼", 28, -260, 239)
    self.summary = label(self, "", 18, 215, 239, TEAL)
    self.footer = label(self, "", 15, 0, -264, INK)
    if mode == "quests" then self:BuildQuests() else self:BuildSkills() end
    local saved = screen.page_memory and screen.page_memory[mode]
    if type(saved) == "table" then
        if saved.category_filter == "all" or DATA.categories[saved.category_filter] then
            self.category_filter = saved
                .category_filter == "hidden" and "side" or saved.category_filter
        end
        if type(saved.page) == "number" and saved.page == saved.page then
            self.page = math.max(1,
                math.min(100, math.floor(saved.page)))
        end
        local entries = mode == "quests" and DATA.quest_by_id or {}
        if type(saved.selected) == "string" and entries[saved.selected] then self.selected = saved.selected end
    end
    self:Refresh()
    if self.tracker_toggle then
        local unwatch = HUD_SETTINGS.Watch(function(visible)
            self.tracker_toggle:SetText(visible and "外部任务栏：显示" or "外部任务栏：隐藏")
        end)
        self.inst:ListenForEvent("onremove", unwatch)
    end
end)

function Page:GetMemory()
    return { selected = self.selected, category_filter = self.category_filter, page = self.page }
end

function Page:GetState()
    local replica = self.owner.replica and self.owner.replica.stella_journal
    return replica and replica:GetSnapshot() or nil
end

function Page:Request(action, id)
    if self.pending then return end
    self.pending = true
    BookRPC.Send("stella_journal", "action", action, id)
    self:Refresh()
    self.inst:DoStaticTaskInTime(.4, function()
        self.pending = false; self:Refresh()
    end)
end

function Page:BuildQuests()
    self.header:SetPosition(-322, 239)
    self.summary:SetPosition(-139, 239)
    self.summary:SetSize(15)
    self.footer:SetPosition(205, -264)
    self.tracker_toggle = self:AddChild(SKIN.StandardButton(function()
        HUD_SETTINGS.SetTrackerVisible(not HUD_SETTINGS.IsTrackerVisible())
    end, "外部任务栏：显示", { 185, 28 }))
    self.tracker_toggle:SetPosition(-230, -264)
    self.tracker_toggle:SetTextSize(16)
    self.tracker_toggle:SetTooltip("显示或隐藏游戏画面上的任务追踪栏。")
    self.unlock = self:AddChild(SKIN.StandardButton(function() self:Request("unlock_all", "all") end, "解锁所有任务",
        { 116, 28 }))
    self.unlock:SetTooltip("解锁本角色的全部任务（含隐藏任务）。")
    self.reset = self:AddChild(SKIN.StandardButton(function() self:Request("reset_tasks", "all") end, "重置所有任务",
        { 116, 28 }))
    self.refresh_daily = self:AddChild(SKIN.StandardButton(function() self:Request("refresh_daily", "all") end, "刷新每日任务",
        { 116, 28 }))
    for i, button in ipairs({ self.unlock, self.reset, self.refresh_daily }) do
        button:SetPosition(102 + (i - 1) * 124, 239)
        button:SetTextSize(15)
        button:SetTextColour(INK)
        button:SetTextFocusColour(INK)
        if not DATA.CanDebug(self.owner) then button:Hide() end
    end
    self.category_buttons = {}
    for i, id in ipairs({ "all", "main", "side", "daily" }) do
        local category = DATA.categories[id]
        local button = self:AddChild(SKIN.StandardButton(function()
            self.category_filter, self.page, self.selected = id, 1, nil
            self:Refresh()
        end, category and category.name or "全部", { 77, 28 }))
        button:SetPosition(-362 + (i - 1) * 88, 190)
        button:SetTextSize(15)
        local colour = category and category.colour or INK
        button:SetTextColour(colour)
        button:SetTextFocusColour(colour)
        button:SetTextSelectedColour(colour)
        button._category = id
        self.category_buttons[i] = button
    end
    self.rows = {}
    for i = 1, 6 do
        local row = card(self, 348, 51, -230, 130 - (i - 1) * 58)
        row.highlight = row:AddChild(Image(ATLAS, "solid.tex"))
        row.highlight:ScaleToSize(340, 47)
        row.highlight:SetClickable(false)
        row.highlight:Hide()
        row.edge = row:AddChild(Image(ATLAS, "solid.tex"))
        row.edge:ScaleToSize(4, 43)
        row.edge:SetPosition(-169, 0)
        row.edge:SetClickable(false)
        row.edge:Hide()
        row.icon = SKIN.Image(row, "quest_main", 36, 36, -142, 0)
        row.title = label(row, "", 18, 25, 6)
        row.category = label(row, "", 13, -88, -12)
        row.status = label(row, "", 13, 58, -12, MUTED)
        row.meter = meter(row, 20, -22, 260, 3)
        row:SetOnClick(function()
            if row.entry then
                self.selected = row.entry.id; self:Refresh()
            end
        end)
        self.rows[i] = row
    end
    self.previous = self:AddChild(SKIN.StandardButton(function()
        self.page = self.page - 1; self:Refresh()
    end, "上一页", { 90, 30 }))
    self.previous:SetPosition(-355, -224); self.previous:SetTextSize(16)
    self.next = self:AddChild(SKIN.StandardButton(function()
        self.page = self.page + 1; self:Refresh()
    end, "下一页", { 90, 30 }))
    self.next:SetPosition(-102, -224); self.next:SetTextSize(16)
    self.page_text = label(self, "", 17, -230, -224)
    self.empty = label(self, "暂无此类委托", 21, -230, 0, MUTED)

    local details = self:AddChild(Widget("quest_details"))
    details:SetPosition(205, 0)
    self.details = details
    self.quest_name = label(details, "", 25, 0, 170)
    self.quest_category = label(details, "", 16, 0, 198)
    self.issuer = label(details, "", 16, 0, 143, MUTED)
    line(details, 0, 127, 362)
    self.description = paragraph(details, 355, 98, 18, 0, 115)
    self.progress = label(details, "", 18, 0, 9, TEAL)
    self.progress_meter = meter(details, 0, -13, 350, 8)
    self.materials = paragraph(details, 355, 62, 17, 0, -32)
    label(details, "委托报酬", 19, -125, -106)
    self.rewards = paragraph(details, 355, 55, 17, 0, -126)
    self.requirement = label(details, "", 15, 0, -188, MUTED)
    self.action = details:AddChild(SKIN.StandardButton(function()
        local q = DATA.quest_by_id[self.selected]
        if q and self.state and self.state.quests[q.index][1] == DATA.status.ready then
            self:Request("claim", q.id)
        end
    end, "领取奖励", { 166, 38 }))
    self.action:SetPosition(-91, -222); self.action:SetTextSize(18)
    self.skip = details:AddChild(SKIN.StandardButton(function()
        if self.selected then self:Request("skip", self.selected) end
    end, "跳过完成 ×1", { 174, 38 }))
    self.skip:SetPosition(91, -222); self.skip:SetTextSize(17)
    self.skip:SetTooltip("消耗一张任务跳过卡，无条件完成当前任务；无需提交材料，未发布任务也可完成。")
    self.action:SetFocusChangeDir(MOVE_RIGHT, self.skip)
    self.skip:SetFocusChangeDir(MOVE_LEFT, self.action)
    self.skip:SetFocusChangeDir(MOVE_UP, self.screen.tabs[2])
    for _, button in ipairs({ self.previous, self.next, self.action, self.skip }) do
        button:SetTextColour(INK)
        button:SetTextFocusColour(INK)
    end
    self.default_focus = self.category_buttons[1]
    for i, button in ipairs(self.category_buttons) do
        button:SetFocusChangeDir(MOVE_LEFT, self.category_buttons[i - 1])
        button:SetFocusChangeDir(MOVE_RIGHT, self.category_buttons[i + 1])
        button:SetFocusChangeDir(MOVE_UP, self.screen.tabs[2])
        button:SetFocusChangeDir(MOVE_DOWN, self.rows[1])
    end
    if DATA.CanDebug(self.owner) then self.skip:SetFocusChangeDir(MOVE_RIGHT, self.unlock) end
    local debug_buttons = { self.unlock, self.reset, self.refresh_daily }
    for i, button in ipairs(debug_buttons) do
        button:SetFocusChangeDir(MOVE_LEFT, debug_buttons[i - 1] or self.category_buttons[4])
        button:SetFocusChangeDir(MOVE_RIGHT, debug_buttons[i + 1])
        button:SetFocusChangeDir(MOVE_UP, self.screen.tabs[2])
        button:SetFocusChangeDir(MOVE_DOWN, self.action)
    end
    if DATA.CanDebug(self.owner) then self.category_buttons[4]:SetFocusChangeDir(MOVE_RIGHT, self.unlock) end
    for i, row in ipairs(self.rows) do
        row:SetFocusChangeDir(MOVE_UP, self.rows[i - 1] or self.category_buttons[1])
        row:SetFocusChangeDir(MOVE_DOWN, self.rows[i + 1] or self.previous)
        row:SetFocusChangeDir(MOVE_RIGHT, self.action)
    end
    self.previous:SetFocusChangeDir(MOVE_RIGHT, self.next)
    self.next:SetFocusChangeDir(MOVE_LEFT, self.previous)
    self.previous:SetFocusChangeDir(MOVE_UP, self.rows[6])
    self.next:SetFocusChangeDir(MOVE_UP, self.rows[6])
    self.previous:SetFocusChangeDir(MOVE_DOWN, self.tracker_toggle)
    self.next:SetFocusChangeDir(MOVE_DOWN, self.tracker_toggle)
    self.tracker_toggle:SetFocusChangeDir(MOVE_UP, self.previous)
    self.tracker_toggle:SetFocusChangeDir(MOVE_RIGHT, self.action)
    self.action:SetFocusChangeDir(MOVE_LEFT, self.rows[1])
    self.action:SetFocusChangeDir(MOVE_UP, self.screen.tabs[2])
end

function Page:RefreshQuests()
    local entries, completed, ready, total = {}, 0, 0, 0
    for _, q in ipairs(DATA.quests) do
        local status = self.state.quests[q.index][1]
        if not q.repeatable then total = total + 1 end
        if status == DATA.status.claimed then completed = completed + 1 end
        if status == DATA.status.ready then ready = ready + 1 end
        -- 领奖后仅保留完成记录，不再列出；日常等次日刷新后重新出现。
        if (status ~= DATA.status.locked or (self.state.skip_cards or 0) > 0)
            and status ~= DATA.status.claimed and status ~= DATA.status.cooldown
            and (self.category_filter == "all" or self.category_filter == q.category or self.category_filter == "side" and q.category == "hidden") then
            table.insert(entries, DATA.Resolve(q, self.state.quests[q.index][3], self.state.starcontract))
        end
    end
    table.sort(entries, function(a, b)
        local a_ready = self.state.quests[a.index][1] == DATA.status.ready
        local b_ready = self.state.quests[b.index][1] == DATA.status.ready
        if a_ready ~= b_ready then return a_ready end
        return a.index < b.index
    end)
    self.visible_entries = entries
    self.summary:SetString("已完成 " .. completed .. "/" .. total .. "　可领奖 " .. ready)
    for _, b in ipairs({ self.reset, self.refresh_daily }) do if self.pending then b:Disable() else b:Enable() end end
    self.unlock:SetText(self.state.debug_unlocked and "全部已解锁" or "解锁所有任务")
    if self.state.debug_unlocked or self.pending then self.unlock:Disable() else self.unlock:Enable() end
    for _, button in ipairs(self.category_buttons) do
        if button._category == self.category_filter then button:Select() else button:Unselect() end
    end
    local pages = math.max(1, math.ceil(#entries / 6))
    self.page = math.max(1, math.min(self.page, pages))
    self.page_text:SetString(self.page .. " / " .. pages)
    if self.page > 1 then self.previous:Enable() else self.previous:Disable() end
    if self.page < pages then self.next:Enable() else self.next:Disable() end
    local selection_visible = false
    for i = 1, 6 do
        local q = entries[(self.page - 1) * 6 + i]
        if q and q.id == self.selected then selection_visible = true end
    end
    if not selection_visible then
        local first = entries[(self.page - 1) * 6 + 1]
        self.selected = first and first.id or nil
    end
    for i, row in ipairs(self.rows) do
        local q = entries[(self.page - 1) * 6 + i]
        row.entry = q
        if q then
            row:Show()
            local state = self.state.quests[q.index]
            local accent = (state[1] == DATA.status.claimed or state[1] == DATA.status.cooldown) and COMPLETE or nil
            row.title:SetColour(unpack(accent or INK))
            row.status:SetColour(unpack(accent or MUTED))
            if accent then
                row.highlight:SetTint(accent[1], accent[2], accent[3], .16)
                row.edge:SetTint(unpack(accent))
                row.highlight:Show(); row.edge:Show()
            else
                row.highlight:Hide(); row.edge:Hide()
            end
            local category = DATA.categories[q.category]
            row.category:SetString(q.starcontract and "【星契】" or "【" .. category.name .. "】")
            row.category:SetColour(unpack(category.colour))
            row.title:SetTruncatedString(q.name, 265)
            row.status:SetString(DATA.status_names[state[1]] .. "  ·  " .. state[2] .. "/" .. q.target)
            local topic = q.category == "main" and "quest_main" or q.category == "daily" and "quest_daily" or
                q.category == "hidden" and "status_active" or "quest_side"
            row.icon:SetTexture(ATLAS, topic .. ".tex")
            row.icon:ScaleToSize(40, 40)
            row.meter(state[2] / q.target)
            if q.id == self.selected then row:Select() else row:Unselect() end
        else
            row:Hide()
        end
    end
    if not self.selected then
        self.details:Hide(); self.empty:Show(); return
    end
    self.details:Show(); self.empty:Hide()
    local base = DATA.quest_by_id[self.selected]
    local q = DATA.Resolve(base, self.state.quests[base.index][3], self.state.starcontract)
    local state = self.state.quests[q.index]
    local status = state[1]
    local accent = (status == DATA.status.claimed or status == DATA.status.cooldown) and COMPLETE or INK
    self.quest_name:SetColour(unpack(accent))
    self.progress:SetColour(unpack(accent))
    self.quest_name:SetTruncatedString(q.name, 372)
    local category = DATA.categories[q.category]
    self.quest_category:SetString(q.starcontract and "【每日星契】" or "【" .. category.name .. "任务】")
    self.quest_category:SetColour(unpack(category.colour))
    self.issuer:SetString(q.issuer)
    self.description:SetBody(q.desc)
    self.progress:SetString(DATA.status_names[status] .. "　" .. state[2] .. "/" .. q.target)
    self.progress_meter(state[2] / q.target)
    local material_lines = {}
    if q.materials or q.objectives then material_lines = DATA.ObjectiveLines(q, state) end
    self.materials:SetBody(table.concat(material_lines, "\n"))
    self.rewards:SetBody(DATA.RewardText(q.reward))
    self.requirement:SetString("跳过卡：" .. (self.state.skip_cards or 0) .. " 张 · 跳过无需提交材料")
    local actionable = status == DATA.status.ready
    self.action:SetText(status == DATA.status.cooldown and "次日刷新" or status == DATA.status.claimed and "已完成" or "领取奖励")
    self.action:SetTooltip(nil)
    if actionable and not self.pending then self.action:Enable() else self.action:Disable() end
    if status ~= DATA.status.claimed and status ~= DATA.status.cooldown
        and (self.state.skip_cards or 0) > 0 and not self.pending then self.skip:Enable() else self.skip:Disable() end
end

function Page:BuildSkills()
    SKIN.Image(self, "luck_plate", 190, 40, 215, 239):MoveToBack()
    SKIN.Image(self, "luck", 25, 25, 136, 239)
    self.reforge = self:AddChild(ReforgePanel(self))
    self.default_focus = self.reforge.default_focus
end

function Page:RefreshSkills()
    self.summary:SetString("幸运点数 " .. (self.state.luck or 0))
    self.reforge:Refresh(self.state)
end

function Page:Refresh()
    self.state = self:GetState()
    if self.unlock then
        for _, button in ipairs({ self.unlock, self.reset, self.refresh_daily }) do
            if DATA.CanDebug(self.owner) then button:Show() else button:Hide() end
        end
    end
    local message = self.state and (self.state.message or "") or (self.owner:HasTag("stella") and "正在读取手记……" or "仅星璃可以使用委托与洗炼。")
    if self.mode == "quests" then self.footer:SetTruncatedString(message, 405)
    else self.footer:SetString(message) end
    if not self.state then
        if self.action then self.action:Disable() end
        if self.skip then self.skip:Disable() end
        if self.learn then self.learn:Disable() end
        return
    end
    if self.mode == "quests" then self:RefreshQuests() else self:RefreshSkills() end
end

return Page
