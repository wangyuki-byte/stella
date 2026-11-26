---@diagnostic disable: lowercase-global, undefined-global, trailing-space, undefined-field, inject-field

---============================================================================
--- 可拖拽 HUD 控件 API
---
--- 用法（HUD 控件建好之后照着接上就行）：
---
---   local Dragable = _require('core_stella/api/dragable')
---
---   Dragable.Make(widget, "wiki_btn")        -- 加拖拽能力（默认左键按住拖）
---   Dragable.Attach(widget)                  -- 接管 OnControl，不然收不到拖拽
---   Dragable.Restore(widget, "wiki_btn")     -- 摆到上次拖到的位置（没拖过就不动）
---
--- 【左键拖动怎么和点击共存】
--- 左键既要点开界面、又要按住拖走，所以靠位移区分：
---   · 按下后位移不到 threshold 像素 → 算点击，控件自己的 OnClick 照常触发；
---     这期间控件一动不动，点一下不会把它蹭歪。
---   · 位移超过 threshold → 算拖动，之后跟着鼠标走，松手落位并存档；
---     这一次松手不再触发 OnClick（不然拖完顺手就弹出界面了）。
--- 想换成右键拖（或者别的键）就传 opts：
---
---   Dragable.Make(widget, "wiki_btn", { button = CONTROL_SECONDARY,
---                                       mousebutton = MOUSEBUTTON_RIGHT })
---
--- 【button 该写哪个】
--- 写的是「控件这一层看到的控制键」。左键别写 CONTROL_PRIMARY：
--- frontend.lua 在把事件往下发给控件之前，会把左键换掉——
---   self.screenstack[#self.screenstack]:OnControl(control == CONTROL_PRIMARY and CONTROL_ACCEPT or control, down)
--- 所以控件收到的左键是 CONTROL_ACCEPT（原版 Button.control 就是这个），
--- 写成 CONTROL_PRIMARY 一辈子等不到。这里做了归一：nil 和 CONTROL_PRIMARY 都当 CONTROL_ACCEPT。
---
--- 【位置怎么存的】
--- 存成存档字符串 drag_stella_hud_pos，里面是一张 { 拖拽id = {x,y,z} } 的表，
--- 所有用本模块的控件共用这一份，靠 id 区分。读档是异步的，所以：
---   · Restore 的时候有缓存就直接摆，没有就登记下来，等读完了再补摆一次；
---   · HasPosition 用来问「这个控件有没有玩家拖过的位置」，默认摆位前先问一句，
---     免得默认位置晚一步执行、把玩家拖好的位置又顶回去。
---============================================================================

local Dragable = {}

local PERSIST_KEY = "drag_stella_hud_pos"

---超出多少像素（屏幕坐标）才算拖动，不到就算点击。
---留一点余量：鼠标点一下总会抖个一两像素，定太小会把点击吞成拖动。
local DRAG_THRESHOLD = 6

---把「想绑的键」归一成「控件实际收得到的键」。
---左键在 frontend 那层被 CONTROL_PRIMARY → CONTROL_ACCEPT 换过一次（见文件头说明），
---所以写 CONTROL_PRIMARY 的按 CONTROL_ACCEPT 处理；其余原样。
---@param button number|nil
---@return number
local function ResolveButton(button)
    if button == nil or button == CONTROL_PRIMARY then
        return CONTROL_ACCEPT
    end
    return button
end

---@type table<string, Vector3>
local dragpos = {}
local load_requested = false

---登记过 Restore、但还没摆上位置的控件。
---读档完成时要顺着这个列表再摆一遍（读档前它们只能看到空表）。
local waiting = {}

local function ApplyAll()
    for i = #waiting, 1, -1 do
        local entry = waiting[i]
        local widget = entry.widget
        -- 控件可能在读档回来之前就被销毁了（比如换人、重载HUD），跳过
        if widget == nil or widget.inst == nil or not widget.inst:IsValid() then
            table.remove(waiting, i)
        else
            local pos = dragpos[entry.dragtype]
            if pos ~= nil then
                widget:SetPosition(pos)
                table.remove(waiting, i)
            end
        end
    end
end

local function Load()
    if load_requested then return end
    load_requested = true

    TheSim:GetPersistentString(PERSIST_KEY, function(load_success, data)
        if load_success and data ~= nil and data ~= "" then
            local success, allpos = RunInSandbox(data)
            if success and type(allpos) == "table" then
                for k, v in pairs(allpos) do
                    if dragpos[k] == nil and type(v) == "table" then
                        dragpos[k] = Vector3(v.x or 0, v.y or 0, v.z or 0)
                    end
                end
            end
        end
        ApplyAll()
        -- 读档之后才 Restore 的控件走的是缓存分支，不会再进 waiting；
        -- 所以能留到这会儿的，都是存档里本来就没有位置的，直接清掉，
        -- 免得每重开一局就攒一条。
        waiting = {}
    end)
end

local function Save()
    if next(dragpos) ~= nil then
        TheSim:SetPersistentString(PERSIST_KEY, DataDumper(dragpos, nil, true), false)
    end
end

---这个控件有没有玩家拖过的位置。
---读档没回来之前一律算「没有」，所以默认摆位该摆还是照摆。
---@param dragtype string
---@return boolean
function Dragable.HasPosition(dragtype)
    return dragpos[dragtype] ~= nil
end

---把控件摆到玩家上次拖到的位置。没拖过就什么都不做（保持默认位置）。
---@param widget any   -- Widget（HUD 控件）
---@param dragtype string
function Dragable.Restore(widget, dragtype)
    Load()

    local pos = dragpos[dragtype]
    if pos ~= nil then
        widget:SetPosition(pos)
    else
        -- 读档还没回来，先记着，读完 ApplyAll 会补摆
        table.insert(waiting, { widget = widget, dragtype = dragtype })
    end
end

---给控件加拖拽能力（按住拖动，松手落位并存档）。
---@param widget any   -- Widget（HUD 控件）
---@param dragtype string
---@param opts table|nil 可选：
---   button      number  触发拖拽的控制键，默认 CONTROL_ACCEPT（鼠标左键，
---                        写 CONTROL_PRIMARY 也行，这里会归一，见文件头）
---   mousebutton number  与之对应的鼠标键，默认 MOUSEBUTTON_LEFT，用来判断松手
---   threshold   number  位移超过多少像素才算拖动，默认 DRAG_THRESHOLD
---@return any
function Dragable.Make(widget, dragtype, opts)
    -- 已经加过就别再加一遍，否则 OnControl 会被套好几层
    if widget.candrag_drag then return widget end
    widget.candrag_drag = true

    opts = opts or {}
    local button = ResolveButton(opts.button)
    local mousebutton = opts.mousebutton or MOUSEBUTTON_LEFT
    local threshold = opts.threshold or DRAG_THRESHOLD

    -- 按钮按下时会把自己往下挪几像素（Button 的 move_on_click），
    -- 拖动期间这几像素的偏差一直挂在身上、每次拖都会再叠一次，所以一律关掉。
    if widget.move_on_click ~= nil then
        widget.move_on_click = false
    end

    -- 拖完松手的时候，按钮还会照常走一遍自己的 OnClick（ImageButton 松手时调 onclick），
    -- 拖完顺手弹出界面就不好了，这里包一层 SetOnClick 把它挡掉。
    -- 之所以包 SetOnClick 而不是直接改 onclick：调用方一般是先 Make 再挂点击，
    -- 直接改的话会被后面的 SetOnClick 覆盖掉。
    local old_SetOnClick = widget.SetOnClick
    if old_SetOnClick ~= nil then
        function widget:SetOnClick(fn, ...)
            if fn == nil then return old_SetOnClick(self, fn, ...) end
            return old_SetOnClick(self, function(...)
                if self.candrag_moved then return end -- 刚拖过，这一下不算点击
                return fn(...)
            end, ...)
        end
    end

    function widget:SetDragPosition(x, y, z)
        local pos
        if type(x) == "number" then
            pos = Vector3(x, y, z or 0)
        else
            pos = x
        end

        -- 鼠标坐标是屏幕空间的，控件坐标是父控件空间的，差一个累计缩放。
        -- 注意要用 GetScale（累计）而不是 GetLooseScale（自身），
        -- statusdisplays 这类父控件带缩放时，用后者拖起来会跟不上鼠标。
        local self_scale = self:GetScale()
        local newpos = self.p_startpos + (pos - self.m_startpos) / self_scale.x
        self:SetPosition(newpos)
    end

    function widget:StartDrag()
        if self.followhandler ~= nil then return end

        -- 这一轮按下还没拖起来，先当点击看
        self.candrag_moved = false

        local mousepos = TheInput:GetScreenPosition()
        self.m_startpos = mousepos
        self.p_startpos = self:GetPosition()
        self.followhandler = TheInput:AddMoveHandler(function(x, y)
            -- 按下后位移还不到阈值：一动不动，连 SetDragPosition 都不调，
            -- 这样点一下按钮不会蹭歪，手抖一两像素也不算拖动。
            if not self.candrag_moved then
                local dx, dy = x - self.m_startpos.x, y - self.m_startpos.y
                if dx * dx + dy * dy < threshold * threshold then
                    -- 还没拖起来也可能是在别处松的手，这里兜个底
                    if not Input:IsMouseDown(mousebutton) then
                        self:EndDrag()
                    end
                    return
                end

                -- 越过阈值，从现在起才算拖动。把基准挪到当前这一点，
                -- 控件不会「跳」过阈值那么多像素，手感是从这里开始跟手。
                self.candrag_moved = true
                self.m_startpos = Vector3(x, y, 0)
                self.p_startpos = self:GetPosition()
            end

            self:SetDragPosition(x, y, 0)
            -- 松手是在控件外面的话收不到 OnControl，这里兜个底
            if not Input:IsMouseDown(mousebutton) then
                self:EndDrag()
            end
        end)
    end

    function widget:EndDrag()
        if self.followhandler ~= nil then
            self.followhandler:Remove()
        end
        self.followhandler = nil
        self.m_startpos = nil
        self.p_startpos = nil

        -- 没拖起来（就是点了一下）：位置没变过，不用存盘
        if not self.candrag_moved then return end

        dragpos[dragtype] = self:GetPosition()
        Save()

        -- 松手那一下按钮还会自己收尾：Button:ResetPreClickPosition 会拿 o_pos
        -- 把位置顶回按下前（刚拖好的就白拖了），所以先把这个存档点清掉。
        self.o_pos = nil
    end

    function widget:Passive_OnControl(control, down)
        -- 万一哪天某个通道把左键原样（CONTROL_PRIMARY）送进来，也认
        if self.focus and (control == button or control == CONTROL_PRIMARY and button == CONTROL_ACCEPT) then
            if down then
                self:StartDrag()
            else
                self:EndDrag()
            end
        end
    end

    return widget
end

---接管控件的 OnControl，把事件转给拖拽。
---控件本来有自己的 OnControl 就包一层，原来的照常执行。
---@param widget any   -- Widget（HUD 控件）
---@return any
function Dragable.Attach(widget)
    local old_OnControl = widget.OnControl
    widget.OnControl = function(self, control, down)
        -- 任何一次按下都算新一轮：上一次拖动留下的「刚拖过」标记在这里清掉。
        -- 清在这里而不是只清在 StartDrag：手柄按 A 之类不走拖拽那条路，
        -- 不清的话它那一下点击会被上一次鼠标拖动连累着吞掉。
        if down then
            self.candrag_moved = false
        end
        if self.Passive_OnControl ~= nil then
            self:Passive_OnControl(control, down)
        end
        if old_OnControl ~= nil then
            return old_OnControl(self, control, down)
        end
    end
    return widget
end

return Dragable
