--兼容小木牌
if KnownModIndex:IsModEnabled("workshop-1595631294") then
    local function draw(inst)
        if not GLOBAL.TheWorld.ismastersim then
            return inst
        end
        inst:AddComponent("smart_minisign")
    end
    AddPrefabPostInit("stella_chester", draw)
    AddPrefabPostInit("stella_icebox", draw)
    -- AddPrefabPostInit("stella_cat_entity", draw)
    -- AddPrefabPostInit("stella_cat_entity_2", draw)
end

--棱镜
if KnownModIndex:IsModEnabled("workshop-1392778117") and TUNING.MOD_STELLA.legion then
    TUNING.MOD_STELLA.is_legion_enabled = true
end


--兼容show me
TUNING.MONITOR_CHESTS = TUNING.MONITOR_CHESTS or {}
TUNING.MONITOR_CHESTS.stella_chester = true

local stella_rongqi = {
    'stella_chester',
    'stella_icebox',
    'stella_cat_entity',
    'stella_cat_entity_2',
}
for k, m in pairs(ModManager.mods) do
    if m and _G.rawget(m, "SHOWME_STRINGS") then
        if m.postinitfns and m.postinitfns.PrefabPostInit and m.postinitfns.PrefabPostInit.treasurechest then
            for _, v in ipairs(stella_rongqi) do
                m.postinitfns.PrefabPostInit[v] = m.postinitfns.PrefabPostInit.treasurechest
            end
        end
        break
    end
end

--兼容智能能锅
COOKINGPOTS = COOKINGPOTS or {}
COOKINGPOTS["stella_cookpot"] = true
COOKINGPOTS["stella_cookpot_2"] = true


local function MakeBadgeDragableUI(self, dragtype, dragdata)
    self.candrag_drag = true
    local dragpos_badge = {}

    -- 加载拖拽坐标
    local function loadDragPos_badge()
        TheSim:GetPersistentString("drag_badge_pos", function(load_success, data)
            if load_success and data ~= nil then
                local success, allpos = RunInSandbox(data)
                if success and allpos then
                    for k, v in pairs(allpos) do
                        if dragpos_badge[k] == nil then
                            dragpos_badge[k] = Vector3(v.x or 0, v.y or 0, v.z or 0)
                        end
                    end
                end
            end
        end)
    end

    -- 存储拖拽坐标
    local function saveDragPos_badge()
        if next(dragpos_badge) then
            local str = DataDumper(dragpos_badge, nil, true)
            TheSim:SetPersistentString("drag_badge_pos", str, false)
        end
    end

    function GetBadgeDragPos(dragtype)
        if dragpos_badge[dragtype] == nil then
            loadDragPos_badge()
        end
        return dragpos_badge[dragtype]
    end

    function self:Passive_OnControl(control, down)
        if self.focus and control == CONTROL_SECONDARY then
            if down then
                self:StartDrag()
            else
                self:EndDrag()
            end
        end
    end

    function self:SetDragPosition(x, y, z)
        local pos
        if type(x) == "number" then
            pos = Vector3(x, y, z)
        else
            pos = x
        end
        local self_scale = self:GetScale()
        local offset = dragdata and dragdata.drag_offset or 1
        local newpos = self.p_startpos + (pos - self.m_startpos) / (self_scale.x / offset)
        self:SetPosition(newpos)
    end

    function self:StartDrag()
        if not self.followhandler then
            local mousepos = TheInput:GetScreenPosition()
            self.m_startpos = mousepos
            self.p_startpos = self:GetPosition()
            self.followhandler = TheInput:AddMoveHandler(function(x, y)
                self:SetDragPosition(x, y, 0)
                if not Input:IsMouseDown(MOUSEBUTTON_RIGHT) then
                    self:EndDrag()
                end
            end)
            self:SetDragPosition(mousepos)
        end
    end

    function self:EndDrag()
        if self.followhandler then
            self.followhandler:Remove()
        end
        self.followhandler = nil
        self.m_startpos = nil
        self.p_startpos = nil
        local newpos = self:GetPosition()
        if dragtype then
            dragpos_badge[dragtype] = newpos
        end
        saveDragPos_badge()
    end

    -- 打开时设置坐标
    local newpos = GetBadgeDragPos(dragtype) or (dragdata and dragdata.pos)
    if newpos then
        self:SetPosition(newpos)
    end
end

-- 在 badge UI 初始化时调用
AddClassPostConstruct("widgets/badge", function(self)
    MakeBadgeDragableUI(self, self.badgeid or "custom_badge", { drag_offset = 1 })
    local oldOnControl = self.OnControl
    self.OnControl = function(self, control, down)
        if self.Passive_OnControl then
            self:Passive_OnControl(control, down)
        end
        if oldOnControl then
            return oldOnControl(self, control, down)
        end
    end
end)


-- [喵喵喵]: Stella角色星源值宣告兼容 (2026-01-23)

if KnownModIndex:IsModEnabled("workshop-2785634357") then
    -- Hook statusdisplays确保badge可交互
    AddClassPostConstruct("widgets/statusdisplays", function(self)
        self.inst:DoTaskInTime(0.3, function()
            if self.owner and self.owner.prefab == "stella" then
                local badge = self.stella_corelia or self.stella_corelia_skin
                if badge then
                    badge:SetClickable(true)
                    badge.focus = false

                    local _OnGainFocus = badge.OnGainFocus
                    badge.OnGainFocus = function(self)
                        if _OnGainFocus then _OnGainFocus(self) end
                        self.focus = true
                    end

                    local _OnLoseFocus = badge.OnLoseFocus
                    badge.OnLoseFocus = function(self)
                        if _OnLoseFocus then _OnLoseFocus(self) end
                        self.focus = false
                    end
                end
            end
        end)
    end)

    -- Hook PlayerHud注册星源值
    local PlayerHud = require("screens/playerhud")
    local PlayerHud_SetMainCharacter_Original = PlayerHud.SetMainCharacter

    function PlayerHud:SetMainCharacter(maincharacter, ...)
        PlayerHud_SetMainCharacter_Original(self, maincharacter, ...)

        self.inst:DoTaskInTime(0.4, function()
            if not self._StatusAnnouncer then return end
            if not maincharacter or maincharacter.prefab ~= "stella" then return end

            -- 在这里设置字符串表，确保Status Announcements已加载
            if STRINGS._STATUS_ANNOUNCEMENTS then
                if not STRINGS._STATUS_ANNOUNCEMENTS.STELLA then
                    STRINGS._STATUS_ANNOUNCEMENTS.STELLA = {}
                end

                STRINGS._STATUS_ANNOUNCEMENTS.STELLA.STELLACORELIA = {
                    EMPTY = "我的星源值快耗尽了...",
                    LOW = "我的星源值有点低。",
                    MID = "我的星源值还算充足。",
                    HIGH = "我的星源值很充足！",
                    FULL = "我的星源值已经满了！",
                }

                if not STRINGS._STATUS_ANNOUNCEMENTS._.STAT_NAMES then
                    STRINGS._STATUS_ANNOUNCEMENTS._.STAT_NAMES = {}
                end
                STRINGS._STATUS_ANNOUNCEMENTS._.STAT_NAMES.StellaCorelia = "星源值"
            end

            local status = self.controls.status
            local badge = status.stella_corelia or status.stella_corelia_skin

            if badge and self._StatusAnnouncer.RegisterStat then
                self._StatusAnnouncer:RegisterStat(
                    "StellaCorelia",
                    badge,
                    nil,
                    { .25, .5, .75 },
                    { "EMPTY", "LOW", "MID", "HIGH", "FULL" },
                    function(ThePlayer)
                        if ThePlayer and ThePlayer.replica and ThePlayer.replica.stella_corelia then
                            return ThePlayer.replica.stella_corelia:GetVal() or 0,
                                ThePlayer.replica.stella_corelia:GetMax() or 150
                        end
                        return 0, 150
                    end,
                    nil
                )
            end
        end)
    end
end



-- local STELLA_FILTER_NAMES =
-- {
--     STELLA = true,
-- }

-- local function IsSTELLAOwner(owner)
--     return owner ~= nil and owner.HasTag ~= nil and owner:HasTag("stella")
-- end

-- AddClassPostConstruct("widgets/redux/craftingmenu_widget", function(self)
--     local _SelectFilter = self.SelectFilter
--     function self:SelectFilter(filter_name, ...)
--         if STELLA_FILTER_NAMES[filter_name] and not IsSTELLAOwner(self.owner) then
--             filter_name = CRAFTING_FILTERS.TOOLS.name
--         end
--         return _SelectFilter(self, filter_name, ...)
--     end

--     local _UpdateFilterButtons = self.UpdateFilterButtons
--     function self:UpdateFilterButtons(...)
--         _UpdateFilterButtons(self, ...)
--         local allow_STELLA = IsSTELLAOwner(self.owner)
--         for filter_name in pairs(STELLA_FILTER_NAMES) do
--             local button = self.filter_buttons and self.filter_buttons[filter_name]
--             if button ~= nil then
--                 if allow_STELLA then
--                     if button.Show ~= nil then button:Show() end
--                     if button.Enable ~= nil then button:Enable() end
--                 else
--                     if button.Hide ~= nil then button:Hide() end
--                     if button.Disable ~= nil then button:Disable() end
--                 end
--             end
--         end
--     end
-- end)
