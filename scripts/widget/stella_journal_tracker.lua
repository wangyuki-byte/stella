-- 默认右上角的任务追踪；整条可拖动，分类可完全收起，子条目缩进显示。
local Widget = require("widgets/widget")
local Text = require("widgets/text")
local ImageButton = require("widgets/imagebutton")
local TEMPLATES = require("widgets/redux/templates")
local DATA = require("core_stella/data/journal")
local Dragable = require("core_stella/api/dragable")
local SKIN = require("widget/stella_journal_skin")
local SETTINGS = require("core_stella/journal_hud_settings")
local GOLD = SKIN.ink
local GROUPS = { { "main", "主线任务" }, { "side", "支线任务" }, { "daily", "日常任务" } }
local WIDTH, ROW_HEIGHT, VISIBLE_ROWS = 350, 46, 8
local CHILD_WIDTH = 310
local DRAG_ID = "journal_tracker_v3"

local function SetRowText(text, value, y, width)
    text:ResetRegionSize()
    text:SetTruncatedString(value, width, nil, true)
    local textwidth, height = text:GetRegionSize()
    text:SetRegionSize(textwidth, height)
    text:SetPosition(-width / 2 + textwidth / 2, y)
end

local Tracker = Class(Widget, function(self, owner)
    Widget._ctor(self, "stella_journal_tracker")
    self.owner, self.expanded, self.entries = owner, { main = true, side = true, daily = true }, {}
    self:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self:SetHAnchor(ANCHOR_RIGHT)
    self:SetVAnchor(ANCHOR_TOP)
    -- 从右上角向内留 24；新位置记忆避免沿用旧的左侧锚点坐标。
    self:SetPosition(-WIDTH / 2 - 24, -ROW_HEIGHT * VISIBLE_ROWS / 2 - 24)
    Dragable.Make(self, DRAG_ID)
    -- 按实际缩放跟随鼠标，不限制在固定比例画布内。
    -- GetScale 累计父控件缩放；GetWorldScale 调用的底层 UITransform 方法不可用。
    self.SetDragPosition = function(tracker, x, y)
        local scale = tracker:GetScale()
        tracker:SetPosition(tracker.p_startpos.x + (x - tracker.m_startpos.x) / scale.x,
            tracker.p_startpos.y + (y - tracker.m_startpos.y) / scale.y)
    end
    Dragable.Restore(self, DRAG_ID)
    self.inst:ListenForEvent("onremove", function()
        if self.followhandler then self.followhandler:Remove(); self.followhandler = nil end
    end)
    self.grid = self:AddChild(TEMPLATES.ScrollingGrid({}, {
        scroll_context = {}, widget_width = WIDTH, widget_height = ROW_HEIGHT,
        num_visible_rows = VISIBLE_ROWS, num_columns = 1, peek_height = 0, force_peek = true,
        -- 无底部预览区时需滚满整行，默认的 0.75 会裁掉最后一项目标。
        end_offset = 1,
        scrollbar_offset = 5, scrollbar_height_offset = -18, scroll_per_click = 1,
        item_ctor_fn = function(_, index) return self:MakeRow(index) end,
        apply_fn = function(_, row, entry) self:ApplyRow(row, entry) end,
    }))
    self.grid.scroll_bar_line:Hide()
    self.grid.position_marker:Hide()
    self.grid.up_button:Hide()
    self.grid.down_button:Hide()
    -- 原生列表底板覆盖整个八行区域；空白处应将鼠标交还游戏。
    self.grid.bg:SetClickable(false)
    -- 原生 OnControl 依赖透明 scroll_bar 的可见性；仅取消它的鼠标点击区域。
    self.grid.scroll_bar.image:SetClickable(false)
    self.focus_forward = self.grid
    self.inst:ListenForEvent("stella_journal_dirty", function() self:Refresh() end, owner)
    local unwatch = SETTINGS.Watch(function() self:Refresh() end)
    self.inst:ListenForEvent("onremove", unwatch)
end)

function Tracker:OnUpdate()
    if self.followhandler and not Input:IsMouseDown(MOUSEBUTTON_LEFT) then self:EndDrag() end
    if not self.followhandler then self:StopUpdating() end
end

function Tracker:MakeRow(index)
    local row = Widget("tracked_quest_" .. index)
    row.paper = SKIN.Image(row, "tracker_row", WIDTH, ROW_HEIGHT)
    row.button = row:AddChild(ImageButton(SKIN.atlas, "blank.tex"))
    row.button.image:SetClickable(true)
    row.button.text:SetClickable(false)
    row.button.scale_on_focus = false
    row.button:SetFont(HEADERFONT)
    row.button:SetTextColour(GOLD)
    row.button:SetTextFocusColour(GOLD)
    row.button:SetOnClick(function()
        if self.candrag_moved then return end
        if row.entry and row.entry.group then self:Toggle(row.entry.group) end
    end)
    -- 整块纸条都接收左键拖动，滚轮仍交给列表。
    row.button.move_on_click = false
    local function begin_drag()
        if not self.followhandler then self:StartDrag(); self:StartUpdating() end
    end
    -- 原始鼠标事件中的 down 是可靠的；不依赖控件事件触发时鼠标状态已更新。
    local onmousebutton = row.button.OnMouseButton
    row.button.OnMouseButton = function(button, mousebutton, down, x, y)
        if mousebutton == MOUSEBUTTON_LEFT then
            if down then begin_drag()
            elseif self.followhandler then self:EndDrag() end
        end
        return onmousebutton(button, mousebutton, down, x, y)
    end
    local oncontrol = row.button.OnControl
    row.button.OnControl = function(button, control, down)
        if control == CONTROL_ACCEPT or control == CONTROL_PRIMARY then
            if down then
                if TheFrontEnd.isprimary or control == CONTROL_PRIMARY or Input:IsMouseDown(MOUSEBUTTON_LEFT) then
                    begin_drag()
                elseif not self.followhandler then self.candrag_moved = false end
            elseif self.followhandler then self:EndDrag() end
        end
        return oncontrol(button, control, down)
    end
    row.button.ongainfocusfn = function() if self.grid then self.grid:OnWidgetFocus(row) end end
    -- 标题、目标和纸条留白共用覆盖整条的按钮命中区域。
    row.goal = row.button:AddChild(Text(HEADERFONT, 14, "", GOLD))
    row.goal:SetHAlign(ANCHOR_LEFT)
    row.goal:SetClickable(false)
    row.focus_forward = row.button
    return row
end

function Tracker:ApplyRow(row, entry)
    row.entry = entry
    if not entry then row:Hide(); row:Disable(); return end
    row:Show(); row:Enable()
    local width = entry.group and WIDTH or CHILD_WIDTH
    row.paper:SetTexture(SKIN.atlas, entry.group and "tracker_header.tex" or "tracker_row.tex")
    row.paper:ScaleToSize(width, ROW_HEIGHT)
    row.button:SetTextSize(entry.group and 18 or 15)
    row.button:SetText(entry.title)
    row.button.text:SetHAlign(ANCHOR_LEFT)
    SetRowText(row.button.text, entry.title, entry.group and 0 or 10, width - 52)
    row.button:ForceImageSize(width, ROW_HEIGHT)
    if entry.group then
        row.goal:Hide()
        row.button:SetTooltip(nil)
    else
        row.goal:Show()
        SetRowText(row.goal, entry.goal, -11, width - 52)
        row.button:SetTooltip(entry.title .. "\n" .. entry.goal)
    end
end

function Tracker:Toggle(group)
    self.expanded[group] = not self.expanded[group]
    self:Refresh(true)
end

function Tracker:Refresh(force)
    if not SETTINGS.IsTrackerVisible() then
        if self.followhandler then self:EndDrag() end
        self:StopUpdating()
        self:Hide()
        return
    end
    local replica = self.owner.replica and self.owner.replica.stella_journal
    local state = replica and replica:GetSnapshot()
    if not state then self:Hide(); return end
    self:Show()
    local groups = { main = {}, side = {}, daily = {} }
    for _, base in ipairs(DATA.quests) do
        local entry = state.quests[base.index]
        if entry and (entry[1] == DATA.status.active or entry[1] == DATA.status.ready) then
            local group = base.category == "main" and "main" or base.category == "daily" and "daily" or "side"
            local q = DATA.Resolve(base, entry[3], state.starcontract)
            groups[group][#groups[group] + 1] = {
                id = q.id, title = q.name, goal = DATA.ObjectiveText(q, entry),
                order = state.accepted_order and state.accepted_order[q.index] or 0, index = q.index,
            }
        end
    end
    local entries, signature = {}, {}
    for _, definition in ipairs(GROUPS) do
        local id, name = definition[1], definition[2]
        local tasks = groups[id]
        table.sort(tasks, function(a, b) return a.order == b.order and a.index > b.index or a.order > b.order end)
        entries[#entries + 1] = { group = id, title = (self.expanded[id] and "− " or "+ ") .. name .. "（" .. #tasks .. "）" }
        for i = 1, (self.expanded[id] and #tasks or 0) do entries[#entries + 1] = tasks[i] end
    end
    for _, entry in ipairs(entries) do signature[#signature + 1] = entry.title .. (entry.goal or "") end
    local key = table.concat(signature, "\n")
    self.groups, self.entries = groups, entries
    if force or self._signature ~= key then
        self._signature = key
        self.grid:SetItemsData(entries)
        if force then self.grid:ScrollToDataIndex(1) end
    end
end

return Tracker
