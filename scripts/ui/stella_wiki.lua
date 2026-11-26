---@diagnostic disable: undefined-global, inject-field, lowercase-global, undefined-field, unused-local, redundant-parameter
---============================================================================
--- 星璃图鉴 · HUD 挂载
---
--- 1. 给玩家 HUD 挂上 打开/关闭/切换/翻到某个物品 的方法
--- 2. 在星璃玩家的状态栏旁加一个书本按钮，点了就开图鉴
--- 3. 按住 U 右键物品/装备，直接翻到那个物品的图鉴页
---
--- 配置在这里读一次，再传给界面；按钮的位置/贴图也从配置里取。
---============================================================================

local ImageButton = require "widgets/imagebutton"

local StellaWikiScreen = require("widget/stella_wiki")

--- 拖拽能力（左键按住拖，位置存进存档）
local Dragable = _require('core_stella/api/dragable')

---@type table 图鉴配置（scripts/core_stella/data/wiki.lua）
local WIKI_DATA = _require('core_stella/data/wiki')
local SETTINGS = WIKI_DATA.settings or {}

---书本按钮在拖拽存档里的 id
local DRAG_ID = "wiki_btn"

local function IsWidgetValid(widget)
    return widget ~= nil and widget.inst ~= nil and widget.inst:IsValid()
end

local function ClearJournalHud(hud)
    if IsWidgetValid(hud.stella_journal_tracker) then hud.stella_journal_tracker:Kill() end
    local banner = hud.stella_journal_banner
    if IsWidgetValid(banner) then banner:Kill() end
    if hud._journal_player and hud._journal_player._stella_journal_banner == banner then
        hud._journal_player._stella_journal_banner = nil
    end
    hud.stella_journal_tracker, hud.stella_journal_banner, hud._journal_player = nil, nil, nil
end

local function AttachJournalHud(hud, player)
    if hud._journal_player ~= player then ClearJournalHud(hud) end
    if not player or not player:IsValid() or not player:HasTag("stella") then return end
    hud._journal_player = player
    if not IsWidgetValid(hud.stella_journal_tracker) then
        local Tracker = require("widget/stella_journal_tracker")
        hud.stella_journal_tracker = (hud.over_root or hud):AddChild(Tracker(player))
    end
    if not IsWidgetValid(hud.stella_journal_banner) and TheFrontEnd and TheFrontEnd.overlayroot then
        if IsWidgetValid(player._stella_journal_banner) then player._stella_journal_banner:Kill() end
        local Banner = require("widget/stella_journal_banner")
        hud.stella_journal_banner = TheFrontEnd.overlayroot:AddChild(Banner(player))
        player._stella_journal_banner = hud.stella_journal_banner
    end
end

---------------------------------------------------------------------------
-- 挂到玩家 HUD 上，并随玩家切换绑定手记控件
---------------------------------------------------------------------------
AddClassPostConstruct("screens/playerhud", function(self)
    -- 原版 HUD 构造函数没有 owner 参数；SetMainCharacter 才绑定玩家并创建 controls。
    local old_SetMainCharacter = self.SetMainCharacter
    self.SetMainCharacter = function(hud, player, ...)
        local result = old_SetMainCharacter(hud, player, ...)
        AttachJournalHud(hud, player)
        return result
    end
    self.inst:ListenForEvent("onremove", function() ClearJournalHud(self) end)
    AttachJournalHud(self, self.owner)

    self.ShowStellaWiki = function()
        AttachJournalHud(self, self.owner)
        local p = self.owner
        if p == nil or not p:IsValid() then return nil end
        local health = p.replica and p.replica.health or p.components and p.components.health
        if p:HasTag("playerghost") or (health and health:IsDead()) then return nil end
        -- 已经开着就直接复用
        if self.stella_wiki and self.stella_wiki.inst and self.stella_wiki.inst:IsValid() then
            return self.stella_wiki
        end
        self.stella_wiki = nil

        self.stella_wiki = StellaWikiScreen(p, WIKI_DATA)

        -- 界面被销毁时自动清引用，否则下次会以为还开着
        self.stella_wiki.inst:ListenForEvent("onremove", function()
            self.stella_wiki = nil
        end)

        TheFrontEnd:PushScreen(self.stella_wiki)
        return self.stella_wiki
    end

    ---打开图鉴并直接翻到某个物品那页（U+右键物品/装备走这里）。
    ---界面本来就开着就只跳页，不再开一个新的。
    ---@param prefab string
    ---@return boolean # 图鉴里有没有这个物品
    self.ShowStellaWikiAt = function(_, prefab)
        local screen = self:ShowStellaWiki()
        if screen == nil or screen.inst == nil or not screen.inst:IsValid() then return false end
        return screen:JumpToPrefab(prefab)
    end

    self.CloseStellaWiki = function()
        if self.stella_wiki and self.stella_wiki.inst and self.stella_wiki.inst:IsValid() then
            self.stella_wiki:Close()
        end
        self.stella_wiki = nil
    end

    self.ToggleStellaWiki = function()
        return self:ShowStellaWiki()
    end
end)

---------------------------------------------------------------------------
-- 状态栏旁的书本按钮（位置做法参考 stella_ability.lua 的 AddBnnButton）
---------------------------------------------------------------------------
local DEFAULT_BUTTON_ATLAS = "images/inventoryimages1.xml"
local DEFAULT_BUTTON_IMAGE = "cookbook.tex"   -- 原版烹饪指南物品，就是一本小书
local DEFAULT_BUTTON_OFFSET = { x = -200, y = 0 }

AddClassPostConstruct("widgets/statusdisplays", function(self)
    -- 只有星璃玩家才有这本书
    if self.owner == nil or not self.owner:HasTag("stella") then return end

    local offset = SETTINGS.button_offset or DEFAULT_BUTTON_OFFSET

    self.wikibutton = self:AddChild(ImageButton(
        SETTINGS.button_atlas or DEFAULT_BUTTON_ATLAS,
        SETTINGS.button_image or DEFAULT_BUTTON_IMAGE))
    require("widget/stella_journal_skin").StyleButton(self.wikibutton, "hud_book", 64, 64)
    self.wikibutton:SetScale(SETTINGS.button_scale or 1)

    -- 鼠标指上去给句提示，不然没人知道这书能拖（按下的那一下也算点击）
    self.wikibutton:SetTooltip(SETTINGS.button_hint
        or (STRINGS.STELLA_WIKI and STRINGS.STELLA_WIKI.BUTTON_HINT)
        or "左键拖动调整位置，点击打开星璃图鉴")

    -- 左键按住可以把书拖到任意位置，松手就存进存档，下次进游戏还在那儿；
    -- 按下后没怎么动（当点击）才会走下面的 SetOnClick，拖完松手不会顺手弹开图鉴。
    Dragable.Make(self.wikibutton, DRAG_ID)
    Dragable.Attach(self.wikibutton)

    -- 以胃部徽章为锚点定位；状态栏布局可能晚一拍才定下来，所以再补一次。
    -- 玩家自己拖过的话这套默认位置就不用了，一切以拖拽存档为准。
    local function Reposition()
        if self.stomach == nil or self.wikibutton == nil then return end
        if Dragable.HasPosition(DRAG_ID) then return end
        local x, y = self.stomach:GetPosition():Get()
        self.wikibutton:SetPosition(x + (offset.x or 0), y + (offset.y or 0), 0)
    end
    -- 先登记，拖拽存档读完后会把按钮挪到上次的位置（没拖过就不动）
    Dragable.Restore(self.wikibutton, DRAG_ID)
    Reposition()
    self.inst:DoTaskInTime(0, Reposition)

    self.wikibutton:SetOnClick(function()
        if self.owner ~= nil and self.owner.HUD ~= nil then
            self.owner.HUD:ToggleStellaWiki()
        end
    end)

    -- 幽灵状态隐藏按钮（同 stella_ability.lua:873-885）
    local old_SetGhostMode = self.SetGhostMode
    function self:SetGhostMode(ghostmode, ...)
        old_SetGhostMode(self, ghostmode, ...)
        if self.wikibutton ~= nil then
            if ghostmode then
                self.wikibutton:Hide()
            else
                self.wikibutton:Show()
            end
        end
    end
end)

---------------------------------------------------------------------------
-- 按住 U 右键物品/装备 → 直接翻到那个物品的图鉴页
--
-- 右键本来是"使用/吃掉"，所以在按下的那一下截住：
--   · 图鉴里有这个物品 → 开图鉴并翻过去，这次右键不再往下传
--   · 不认识这个物品   → 什么都不做，右键照常（该吃的吃、该用的用）
--
-- 挂的是 invslot / equipslot 类本身（同 managers/quick_announce.lua 的写法），
-- 所以主背包、背包容器、箱子、以及身上的各个装备格子都吃这套。
---------------------------------------------------------------------------

---图鉴里有没有这个物品。直接扫配置表：条目就这么多，按键这么低频，不值得再建索引。
---@param prefab string|nil
---@return boolean
local function IsInWiki(prefab)
    if type(prefab) ~= "string" then return false end
    for _, raw in ipairs(WIKI_DATA.items or {}) do
        if raw.prefab == prefab then return true end
    end
    return false
end

---这一下右键要不要换成翻图鉴。
---@param slot any   -- InvSlot / EquipSlot
---@return boolean # true = 已经翻过去了，这次右键别再往下传
local function TryOpenWikiAtSlot(slot)
    local item = slot.tile ~= nil and slot.tile.item or nil
    local prefab = item ~= nil and item.prefab or nil
    if not IsInWiki(prefab) then return false end

    local owner = slot.owner
    if owner == nil or owner.HUD == nil then return false end

    return owner.HUD:ShowStellaWikiAt(prefab)
end

-- 两个类各挂一遍。装备格子是另一条继承线（EquipSlot 直接继承 ItemSlot），
-- 光挂 invslot 管不到身上那几格。
for _, classname in ipairs({ "invslot", "equipslot" }) do
    local SlotClass = require("widgets/" .. classname)
    local SlotClass_OnControl = SlotClass.OnControl

    function SlotClass:OnControl(control, down, ...)
        if down and control == CONTROL_SECONDARY and require("core_stella/personal_settings").IsDown("wiki_lookup") then
            if TryOpenWikiAtSlot(self) then return true end
        end

        return SlotClass_OnControl(self, control, down, ...)
    end
end
