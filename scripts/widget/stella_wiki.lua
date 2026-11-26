---@diagnostic disable: undefined-global, inject-field, lowercase-global, undefined-field, unused-local
---============================================================================
--- 星璃图鉴 · 界面
---
--- 外观/交互参考原版烹饪指南 (Cookbook):
---   scripts/screens/cookbookpopupscreen.lua   -- 半透明遮罩 + 居中弹窗
---   scripts/widgets/redux/cookbookwidget.lua  -- 顶部页签
---   scripts/widgets/redux/cookbookpage_crockpot.lua -- 左侧网格 + 右侧详情
--- 美术来自 images/journal，由独立图集和显式按钮状态构成。
---
--- 数据来自 scripts/core_stella/data/wiki.lua，由 scripts/ui/stella_wiki.lua 传入。
--- 条目字段没填的走默认值，规则见 wiki.lua 头部注释。
---============================================================================

local Screen                   = require "widgets/screen"
local Widget                   = require "widgets/widget"
local Image                    = require "widgets/image"
local ImageButton              = require "widgets/imagebutton"
local Text                     = require "widgets/text"

local TEMPLATES                = require "widgets/redux/templates"
local JournalPages            = require "widget/stella_journal_pages"
local TEXT_LAYOUT             = require "widget/stella_journal_text"
local BOOK_MEMORY             = require "core_stella/journal_ui_memory"
local BOOK_RPC                = require "core_stella/book_rpc"

-- 语言表（scripts/core_stella/languages/*.lua 里定义的 STRINGS.STELLA_WIKI）。
-- 物品名和介绍不在这里，那些在 scripts/core_stella/data/wiki.lua 里配。
local S                        = STRINGS.STELLA_WIKI or {}

---------------------------------------------------------------------------
-- 熊兔手记图集
---------------------------------------------------------------------------
local SKIN                     = require "widget/stella_journal_skin"
local ATLAS                    = SKIN.atlas

local TEX_LINE                 = "divider.tex"
local TEX_LINE_BREAK           = "divider.tex"

local FALLBACK_ATLAS           = ATLAS
local FALLBACK_IMAGE           = "empty_placeholder.tex"

---------------------------------------------------------------------------
-- 布局参数（数值取自原版烹饪指南，保持同一套比例）
---------------------------------------------------------------------------
local BOOK_Y                   = -25      -- 面板垂直位置

local GRID_ROOT_X, GRID_ROOT_Y = -180, -35
local GRID_OFFSET_X            = -15

local CELL_SIZE                = 73  -- 格子尺寸
local ROW_SPACING              = 5
local NUM_ROWS                 = 5
local NUM_COLS                 = 5
local ICON_SIZE                = 53

local TAB_Y                    = 282
local TAB_GROUPS = { { id = "journal", name = "旅途手记" }, { id = "personal", name = "个人设置" } }
local TAB_DEFS = {
    { "wiki", "星璃图鉴", "icon_wiki", "journal" },
    { "quests", "旅途委托", "icon_quest", "journal" },
    { "skills", "词条洗炼", "icon_reforge", "journal" },
    { "talents", "人物天赋", "luck", "journal" },
    { "shop", "每日商店", "category_item", "journal" },
    { "keybindings", "按键配置", "pin", "personal" },
    { "starting_items", "出生物品", "category_equip", "personal" },
    { "character_config", "角色配置", "icon_wiki", "personal" },
}
local TAB_BY_ID = {}
for _, def in ipairs(TAB_DEFS) do TAB_BY_ID[def[1]] = def end

local TITLE_X, TITLE_Y         = -195, 240 -- 标题落在网格列正上方

local PANEL_WIDTH              = 350       -- 右侧详情可用宽度
local PANEL_HEIGHT             = 500
local DETAILS_ROOT_X           = 215       -- 右栏x的兜底值（正常由网格宽度算出）

local NAME_FONT_SIZE           = 34
local PREFAB_FONT_SIZE         = 14
local TAG_FONT_SIZE            = 16
local TAG_GAP                  = 20  -- 标签和值之间的固定间距
local DESC_FONT_SIZE           = 16
local DESC_MAX_WIDTH           = PANEL_WIDTH - 40 -- 正文宽度，左右各留 20 的边距

local DETAIL_ICON_SIZE         = 110 -- 右栏图标外框边长
local DETAIL_ICON_INSET        = 24  -- 贴图比外框小一圈，别贴着框边
local DETAIL_ICON_X            = 120 -- 图标离右栏左边缘的距离（沿用原版的位置）

-- 右下角文字区的滚轮滚动（只有名字/图标下面的文字会滚，上面的图标钉子户不动）：
-- 一格滚轮滑动这么多，定得比一行字高一点，滚起来才有"一段一段"的手感。
local DETAILS_SCROLL_STEP      = 60
local TEXT_VIEW_MARGIN         = 28  -- 文字区底边离面板下边缘留的空
local TEXT_VIEW_MIN_HEIGHT     = 80  -- 钉住的部分再高也得给文字留出这么多

-- 皮肤切换使用新手绘箭头。
local SKIN_ARROW_GAP           = 30  -- 箭头中心离图标外框边的距离

---------------------------------------------------------------------------
-- 默认值解析
---------------------------------------------------------------------------

---把模组皮肤注册表里这个物品的皮肤全捞出来。
---
--- 全走 DST 自己的全局表，不碰模组内部数据：
---   PREFAB_SKINS[prefab]      MakeItemSkin 注册进来的皮肤名列表，顺序就是注册顺序
---   STRINGS.SKIN_NAMES[皮肤]  皮肤显示名
---   GetSkinInvIconName(皮肤)  贴图名（模组把它 hook 成了 itemskins[皮肤].image）
---   GetInventoryItemAtlas()   图集（MakeItemSkin 里 RegisterInventoryItemAtlas 过）
---
--- 捞不到图集的皮肤直接跳过：宁可少一套，也别在图鉴里挂一张空白图。
---@param prefab string
---@return table
local function CollectModSkins(prefab)
    local skins = {}
    local seen = {}

    local list = PREFAB_SKINS ~= nil and PREFAB_SKINS[prefab] or nil
    if type(list) ~= "table" then return skins end

    for _, skinname in ipairs(list) do
        local image = (GetSkinInvIconName ~= nil and GetSkinInvIconName(skinname)) or skinname
        if type(image) == "string" and image ~= "" then
            if image:sub(-4) ~= ".tex" then
                image = image .. ".tex"
            end

            -- 同一个 base 底下可能有几条皮肤共用一张图（模组里 stella_cat 那种），
            -- 图一样的只留一条，否则切换时会出现两张完全相同的页
            local atlas = GetInventoryItemAtlas ~= nil and GetInventoryItemAtlas(image) or nil
            if atlas ~= nil and not seen[image] then
                seen[image] = true
                local skin_name = STRINGS.SKIN_NAMES ~= nil and STRINGS.SKIN_NAMES[skinname] or nil
                table.insert(skins, {
                    name  = skin_name or skinname,
                    atlas = atlas,
                    image = image,
                })
            end
        end
    end

    return skins
end

---把一条里的 skins 整理成 { { name=, atlas=, image= }, ... }
---
--- 第一页「本体」不在这里，由界面自己补（见 PopulateDetailPanel），
--- 所以这里整理出来的顺序就是皮肤之间的切换顺序。
---@param raw table
---@param atlas string|nil 本体用的图集，皮肤自己找不到图集时兜底用这个
---@param name string 本体的显示名（已经走完默认值），皮肤没写名字时跟着用这个
---@return table
local function ResolveSkins(raw, atlas, name)
    local skins = {}
    local list = raw.skins
    if type(list) ~= "table" then return skins end

    for i, skin in ipairs(list) do
        if type(skin) ~= "table" or type(skin.image) ~= "string" or skin.image == "" then
            print("[stella_wiki] " .. tostring(raw.prefab) .. " 的第 " .. i .. " 个皮肤没填 image，已跳过。")
        else
            -- 贴图名允许不写 .tex，跟物品条目一个待遇
            local image = skin.image
            if image:sub(-4) ~= ".tex" then
                image = image .. ".tex"
            end

            -- 图集：自己写的 → 按贴图名自动找 → 跟本体共用。
            -- 模组的皮肤图集都在 MakeItemSkin 里 RegisterInventoryItemAtlas 过，
            -- 所以皮肤那栏通常只写 name + image 就够了。
            local skin_atlas = skin.atlas
            if skin_atlas == nil and GetInventoryItemAtlas ~= nil then
                skin_atlas = GetInventoryItemAtlas(image)
            end

            table.insert(skins, {
                -- 没写名字就沿用物品自己的显示名，总比空着强
                name  = skin.name or name,
                atlas = skin_atlas or atlas,
                image = image,
            })
        end
    end

    return skins
end

---@param raw table 配置文件里的一条
---@param settings table
---@return table|nil
local function ResolveItem(raw, settings)
    local prefab = raw.prefab
    if type(prefab) ~= "string" or prefab == "" then
        print("[stella_wiki] 有物品条目没有填 prefab，已跳过。")
        return nil
    end

    local upper = string.upper(prefab)

    -- 显示名：自己写的 → STRINGS.NAMES → prefab 本身
    local name = raw.name
        or (STRINGS.NAMES ~= nil and STRINGS.NAMES[upper])
        or prefab

    -- 图片：自己写的 → GetInventoryItemAtlas 自动找 → 占位图
    local atlas, image = raw.atlas, raw.image
    if atlas == nil or image == nil then
        local found
        if GetInventoryItemAtlas ~= nil then
            found = GetInventoryItemAtlas(prefab .. ".tex")
        end
        if found ~= nil then
            atlas = atlas or found
            image = image or (prefab .. ".tex")
        else
            atlas = atlas or settings.fallback_atlas or FALLBACK_ATLAS
            image = image or settings.fallback_image or FALLBACK_IMAGE
        end
    end

    -- 介绍：自己写的 → RECIPE_DESC → GENERIC.DESCRIBE → 占位文案
    local desc = raw.desc
    if desc == nil then
        desc = STRINGS.RECIPE_DESC ~= nil and STRINGS.RECIPE_DESC[upper]
        if desc == nil and STRINGS.CHARACTERS ~= nil and STRINGS.CHARACTERS.GENERIC ~= nil then
            local generic_describe = STRINGS.CHARACTERS.GENERIC.DESCRIBE
            if generic_describe ~= nil then
                desc = generic_describe[upper]
            end
        end
    end
    if desc == nil or desc == "" then
        desc = settings.no_desc_text or S.NO_DESC or ""
    end

    -- 皮肤：先自动从模组皮肤注册表里捞，再把手写的追加在后面。
    -- 手写的跟自动捞到的重了（贴图同名）就跳过，免得图鉴里冒出两套一模一样的。
    -- 想只用配置里写的、不要自动捞的，条目里加 auto_skins = false。
    local skins = {}
    if settings.auto_skins ~= false and raw.auto_skins ~= false then
        skins = CollectModSkins(prefab)
    end
    for _, skin in ipairs(ResolveSkins(raw, atlas, name)) do
        local duplicate = false
        for _, got in ipairs(skins) do
            if got.image == skin.image then
                duplicate = true
                break
            end
        end
        if not duplicate then
            table.insert(skins, skin)
        end
    end

    return {
        prefab   = prefab,
        name     = name,
        atlas    = atlas,
        image    = image,
        -- 皮肤没单独写 atlas/名字时跟着本体的走，所以这里传的是算完默认值之后的 atlas 和 name
        skins    = skins,
        desc     = desc,
        tags     = raw.tags,
        category = raw.category or "other",
    }
end

---把配置整理成 分类顺序 + 每类物品列表
---@return string[] category_order
---@return table<string, string> category_names
---@return table<string, table[]> items_by_category
local function BuildCatalog(data)
    local settings = data.settings or {}

    local category_names = {}
    local category_order = {}
    for _, cat in ipairs(data.categories or {}) do
        if cat.id ~= nil and category_names[cat.id] == nil then
            category_names[cat.id] = cat.name or cat.id
            table.insert(category_order, cat.id)
        end
    end
    -- 'other' 是兜底分类。这里先不放进 category_order——配置里全都有正经分类时
    -- 它就是个永远空着的页签，很难看。等下面分完类，确实有东西落进来再补上。
    local has_other_tab = category_names.other ~= nil
    if not has_other_tab then
        category_names.other = S.OTHER or "其他"
    end

    local items_by_category = { other = {} }
    for _, cid in ipairs(category_order) do
        items_by_category[cid] = {}
    end

    for _, raw in ipairs(data.items or {}) do
        if not raw.hidden then
            local item = ResolveItem(raw, settings)
            if item ~= nil then
                if items_by_category[item.category] == nil then
                    -- 写了个没在 categories 里定义的分类：收进兜底分类并提示
                    print("[stella_wiki] 物品 " .. item.prefab .. " 的分类 '"
                        .. tostring(item.category) .. "' 未定义，已归入 other。")
                    item.category = "other"
                end
                table.insert(items_by_category[item.category], item)
            end
        end
    end

    if not has_other_tab and #items_by_category.other > 0 then
        table.insert(category_order, "other")
    end

    return category_order, category_names, items_by_category
end

---------------------------------------------------------------------------
-- 小工具
---------------------------------------------------------------------------
local function MakeDetailsLine(parent, x, y, scale, image_override)
    local line = parent:AddChild(Image(ATLAS, image_override or TEX_LINE))
    line:ScaleToSize(360 * scale, 5)
    line:SetClickable(false)
    line:SetPosition(x, y)
    return line
end

---@class StellaWikiScreen : Screen
---@field owner ent
---@field data table
---@field settings table
local StellaWikiScreen = Class(Screen, function(self, owner, wiki_data)
    Screen._ctor(self, "StellaWikiScreen")

    self.owner = owner
    self.data = wiki_data or {}
    self.settings = self.data.settings or {}
    self.page_memory = {}
    self._initializing = true

    self.category_order, self.category_names, self.items_by_category = BuildCatalog(self.data)

    -- 半透明遮罩，点空白处关闭。直接挂在 Screen 上并铺满屏幕，
    -- 不要再套一层缩放的 root，否则遮罩盖不满。
    -- (同原版 cookbookpopupscreen.lua:11-19)
    self.black = self:AddChild(ImageButton(ATLAS, "solid.tex"))
    self.black.image:SetVRegPoint(ANCHOR_MIDDLE)
    self.black.image:SetHRegPoint(ANCHOR_MIDDLE)
    self.black.image:SetVAnchor(ANCHOR_MIDDLE)
    self.black.image:SetHAnchor(ANCHOR_MIDDLE)
    self.black.image:SetScaleMode(SCALEMODE_FILLSCREEN)
    self.black.image:SetTint(0, 0, 0, .5)
    self.black:SetOnClick(function() self:Close() end)
    self.black:SetHelpTextMessage("")

    -- 书本体：按比例缩放并居中，同原版 cookbookpopupscreen.lua:22-27
    self.root = self:AddChild(Widget("stella_wiki_root"))
    self.root:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self.root:SetHAnchor(ANCHOR_MIDDLE)
    self.root:SetVAnchor(ANCHOR_MIDDLE)
    self.root:SetPosition(0, BOOK_Y)

    self.backdrop = SKIN.Image(self.root, "book_base", 1024, 640)
    -- 书页空白也参与命中，避免点击正文或页内空白落到外部关闭遮罩。
    self.backdrop:SetClickable(true)

    self.tab_root = self.root:AddChild(Widget("stella_wiki_tab_root"))
    self.tabs = {}
    self.close_button = self.tab_root:AddChild(SKIN.Button("close", function() self:Close() end, "", 30, 30))
    self.close_button:SetPosition(423, TAB_Y)
    self.close_button:SetTooltip("关闭手记")

    self.wiki_root = self.root:AddChild(Widget("stella_wiki_page"))
    self.filter_root = self.wiki_root:AddChild(Widget("stella_wiki_filters"))
    self.filters = {}
    self.system_pages = {}
    -- 默认打开第一个分类。
    -- current_category 要留给 SelectCategory 去设，否则它的"分类没变就跳过"
    -- 判断会把首次建面板也一起跳掉。
    self:BuildTabs()
    self:BuildFilters()
    self:SelectCategory(self.category_order[1])
    self:SelectTab("wiki")

    self.default_focus = self.tabs[1]
    self.autopaused = false
    self._book_requests = {}
    for _, event in ipairs({ "stella_journal_dirty", "stella_book_action", "stella_personalsettings_dirty" }) do
        self.inst:ListenForEvent(event, function()
            for _, page in pairs(self.system_pages) do page:Refresh() end
        end, owner)
    end
    self.inst:ListenForEvent("onremove", function()
        self._closed = true
        self:ReleaseBookPause()
        BOOK_RPC.Detach(self)
    end)
    self._ondeath = function() self:Close() end
    self._onhealthdelta = function(_, data)
        if data and data.newpercent and data.newpercent <= 0 then self:Close() end
    end
    self.inst:ListenForEvent("death", self._ondeath, owner)
    self.inst:ListenForEvent("healthdelta", self._onhealthdelta, owner)
    -- death 是服务端事件；远端客户端还需接收原生幽灵状态同步。
    self._classified = owner.player_classified
    if self._classified then
        self._onghostmode = function()
            if self._classified.isghostmode:value() then self:Close() end
        end
        self.inst:ListenForEvent("isghostmodedirty", self._onghostmode, self._classified)
    end
    self._initializing = false
    BOOK_MEMORY.Load(function(saved)
        if self._closed or not self.inst:IsValid() then return end
        self._memory_loaded = true
        self.page_memory = type(saved.pages) == "table" and saved.pages or {}
        if not self._memory_interacted then self:RestoreMemory(saved) end
    end)
    self:UpdateBookPause()
end)

function StellaWikiScreen:MarkNavigation()
    if not self._initializing and not self._restoring then self._memory_interacted = true end
end

local function SavedNumber(value, fallback, maximum)
    return type(value) == "number" and value == value and math.max(0, math.min(maximum, value)) or fallback
end

function StellaWikiScreen:RestoreMemory(saved)
    self._restoring = true
    local wiki = type(saved.wiki) == "table" and saved.wiki or {}
    if type(wiki.category) == "string" and self.items_by_category[wiki.category] then
        self:SelectCategory(wiki.category)
    end
    for _, item in ipairs(self.items_by_category[self.current_category] or {}) do
        if item.prefab == wiki.prefab then self:SelectItem(item); break end
    end
    if self.grid then
        self.grid:ScrollToScrollPos(math.max(1, SavedNumber(wiki.grid_scroll, 1, self.grid.end_pos or 1)))
    end
    self.desc_scroll = SavedNumber(wiki.desc_scroll, 0, self.desc_scroll_max or 0)
    if self.details_content and self.details_content.scroll_content then
        self.details_content.scroll_content:SetPosition(0, self.desc_scroll)
    end
    self:ShowSkinPage(math.max(1, math.floor(SavedNumber(wiki.skin_index, 1, #(self.skin_pages or {})))))
    self:SelectTab(TAB_BY_ID[saved.tab] and saved.tab or "wiki")
    self._restoring = false
end

function StellaWikiScreen:SaveMemory()
    for id, page in pairs(self.system_pages) do self.page_memory[id] = page:GetMemory() end
    BOOK_MEMORY.Save({
        tab = self.active_tab,
        pages = self.page_memory,
        wiki = {
            category = self.current_category, prefab = self.selected_item and self.selected_item.prefab,
            grid_scroll = self.grid and self.grid.current_scroll_pos,
            desc_scroll = self.desc_scroll, skin_index = self.skin_index,
        },
    })
end

---------------------------------------------------------------------------
-- 顶部页签（同原版 cookbookwidget.lua:44-105）
---------------------------------------------------------------------------
function StellaWikiScreen:BuildTabs()
    self.group_buttons, self.group_tabs, self.group_memory = {}, { journal = {}, personal = {} }, {}
    for i, group in ipairs(TAB_GROUPS) do
        local button = self.tab_root:AddChild(SKIN.StandardButton(function()
            self:SelectTab(self.group_memory[group.id] or (group.id == "journal" and "wiki" or "keybindings"))
        end, group.name, { 138, 30 }))
        button:SetPosition(-302 + (i - 1) * 152, 328)
        button:SetTextSize(17)
        button.AllowOnControlWhenSelected = true
        button._group_id = group.id
        self.group_buttons[i] = button
    end
    self.pause_hint = self.tab_root:AddChild(Text(HEADERFONT, 15, "", { .88, .82, .68, 1 }))
    self.pause_hint:SetPosition(208, 328)
    self.pause_hint:SetClickable(false)
    for i, def in ipairs(TAB_DEFS) do
        local id, group = def[1], def[4]
        local tab = self.tab_root:AddChild(SKIN.Button("tab", nil, def[2], group == "journal" and 138 or 182, 46))
        SKIN.Image(tab, def[3], 22, 22, group == "journal" and -48 or -65, 0)
        tab:SetTextSize(18)
        tab.text:SetPosition(12, -2)
        tab.AllowOnControlWhenSelected = true
        tab._page_id, tab._page_group = id, group
        local row = self.group_tabs[group]
        row[#row + 1] = tab
        tab:SetPosition(group == "journal" and (#row - 3) * 148 or (#row - 2) * 196, TAB_Y)
        tab:SetOnClick(function() self:SelectTab(id) end)
        self.tabs[i] = tab
    end
    self.group_buttons[1]:SetFocusChangeDir(MOVE_RIGHT, self.group_buttons[2])
    self.group_buttons[2]:SetFocusChangeDir(MOVE_LEFT, self.group_buttons[1])
    for group, tabs in pairs(self.group_tabs) do
        local button = group == "journal" and self.group_buttons[1] or self.group_buttons[2]
        for i, tab in ipairs(tabs) do
            tab:SetFocusChangeDir(MOVE_LEFT, tabs[i - 1] or button)
            tab:SetFocusChangeDir(MOVE_RIGHT, tabs[i + 1] or self.close_button)
            tab:SetFocusChangeDir(MOVE_UP, button)
        end
    end
end

function StellaWikiScreen:SelectTab(id)
    local def = TAB_BY_ID[id]
    if not def then return false end
    self:MarkNavigation()
    self.active_tab = id
    self.group_memory[def[4]] = id
    for _, tab in ipairs(self.tabs) do
        if tab._page_group == def[4] then tab:Show() else tab:Hide() end
        if tab._page_id == id then tab:Select(); tab:MoveToFront() else tab:Unselect() end
    end
    for _, button in ipairs(self.group_buttons) do
        if button._group_id == def[4] then button:Select() else button:Unselect() end
        button:SetFocusChangeDir(MOVE_DOWN, self.group_tabs[def[4]][1])
    end
    local group_tabs = self.group_tabs[def[4]]
    self.close_button:SetFocusChangeDir(MOVE_LEFT, group_tabs[#group_tabs])
    self.close_button:SetFocusChangeDir(MOVE_UP, self.group_buttons[2])
    if id == "wiki" then self.wiki_root:Show() else self.wiki_root:Hide() end
    for _, page in pairs(self.system_pages) do page:Hide() end
    if id ~= "wiki" then
        if not self.system_pages[id] then
            local PageClass = JournalPages
            if id == "talents" then PageClass = require("widget/stella_talent_page")
            elseif id == "shop" then PageClass = require("widget/stella_dailyshop_page")
            elseif def[4] == "personal" then PageClass = require("widget/stella_settings_page") end
            self.system_pages[id] = self.root:AddChild(PageClass(self, id))
        end
        self.system_pages[id]:Show()
        self.system_pages[id]:Refresh()
    end
    for _, tab in ipairs(group_tabs) do
        if tab._page_id == id then
            self.default_focus = tab
            tab:SetFocusChangeDir(MOVE_DOWN, id == "wiki" and self.filters[1] or self.system_pages[id].default_focus)
        end
    end
    self.tab_root:MoveToFront()
    return true
end

function StellaWikiScreen:BuildFilters()
    local definitions = {}
    for _, def in ipairs(self.data.categories or {}) do definitions[def.id] = def end
    local n = #self.category_order
    local spacing = math.min(65, 355 / math.max(1, n - 1))
    for i, id in ipairs(self.category_order) do
        local def = definitions[id] or {}
        local button = self.filter_root:AddChild(SKIN.Button("button_icon", nil, "", 50, 50))
        button:SetPosition(TITLE_X + (i - (n + 1) / 2) * spacing, 195)
        local tex = "category_" .. id
        if not ({equip=true,item=true,build=true,food=true,turf=true,other=true})[id] then tex="category_other" end
        SKIN.Image(button, tex, 40, 40)
        button:SetTooltip(self.category_names[id])
        button.AllowOnControlWhenSelected = true
        button._category_id = id
        button:SetOnClick(function() self:SelectCategory(id) end)
        self.filters[i] = button
    end
    for i, button in ipairs(self.filters) do
        button:SetFocusChangeDir(MOVE_LEFT, self.filters[i - 1])
        button:SetFocusChangeDir(MOVE_RIGHT, self.filters[i + 1])
        button:SetFocusChangeDir(MOVE_UP, self.tabs[1])
    end
end

function StellaWikiScreen:SelectCategory(category_id)
    self:MarkNavigation()
    if self.current_category == category_id then return end
    self.current_category = category_id

    for _, tab in ipairs(self.filters) do
        if tab._category_id == category_id then
            tab:Select()
            tab:MoveToFront()
        else
            tab:Unselect()
        end
    end

    if self.panel ~= nil then
        self.panel:Kill()
        self.panel = nil
    end
    self:BuildPanel()
end

---------------------------------------------------------------------------
-- 分类内容区：标题 + 左侧网格 + 右侧详情
---------------------------------------------------------------------------
function StellaWikiScreen:BuildPanel()
    local panel = self.wiki_root:AddChild(Widget("stella_wiki_panel"))
    self.panel = panel
    self.grid = nil
    self.details_root = nil
    self.details_content = nil
    self.selected_item = nil

    -- 标题：落在网格列正上方，避开右栏
    local title = panel:AddChild(Text(HEADERFONT, 25, (self.settings.title or S.TITLE or "星璃图鉴") .. " · " .. (self.category_names[self.current_category] or ""), UICOLOURS.BROWN_DARK))
    title:SetHAlign(ANCHOR_MIDDLE)
    title:SetPosition(TITLE_X, TITLE_Y)

    local items = self.items_by_category[self.current_category] or {}

    -- 默认选中第一个物品。必须在建网格之前赋值：网格构造时就会刷一遍
    -- 可见格子，选中态是从 self.selected_item 判定的。
    self.selected_item = items[1]

    ---------------------------------------------
    -- 左：物品网格
    ---------------------------------------------
    local gridroot = panel:AddChild(Widget("stella_wiki_grid_root"))
    gridroot:SetPosition(GRID_ROOT_X, GRID_ROOT_Y)

    -- 右栏的x由网格实际宽度推出来（同 cookbookpage_crockpot.lua:90）
    local details_x = DETAILS_ROOT_X

    if #items > 0 then
        local grid = self:BuildGrid(items)
        grid:SetPosition(GRID_OFFSET_X, 0)
        gridroot:AddChild(grid)
        self.grid = grid

        local grid_w, grid_h = grid:GetScrollRegionSize()
        details_x = grid_w / 2 + 30

        -- 网格上下两条装饰线
        local boarder = gridroot:AddChild(Image(ATLAS, TEX_LINE))
        boarder:ScaleToSize(390, 3)
        boarder:SetClickable(false)
        boarder:SetPosition(-3, grid_h / 2 + 1)
        boarder = gridroot:AddChild(Image(ATLAS, TEX_LINE))
        boarder:ScaleToSize(390, 3)
        boarder:SetClickable(false)
        boarder:SetPosition(-3, -grid_h / 2)
    else
        local empty = gridroot:AddChild(Text(HEADERFONT, 20, S.EMPTY, UICOLOURS.BROWN_DARK))
        empty:SetPosition(0, 0)
    end

    ---------------------------------------------
    -- 右：详情
    ---------------------------------------------
    local details_root = panel:AddChild(Widget("stella_wiki_details_root"))
    details_root:SetPosition(details_x, 0)
    details_root.panel_width = PANEL_WIDTH
    details_root.panel_height = PANEL_HEIGHT
    self.details_root = details_root

    -- 默认选中该分类的第一个物品。
    -- 详情直接排在书页底图上，切换物品时只重建内容。
    self.details_content = details_root:AddChild(self:PopulateDetailPanel(items[1]))
    self:ResetDetailScroll()
    for _, filter in ipairs(self.filters) do filter:SetFocusChangeDir(MOVE_DOWN, self.grid) end
end

---------------------------------------------------------------------------
-- 左侧网格
---------------------------------------------------------------------------
function StellaWikiScreen:BuildGrid(items)
    local row_w = CELL_SIZE
    local row_h = CELL_SIZE

    local function ScrollWidgetsCtor(context, index)
        local w = Widget("stella-wiki-cell-" .. index)

        w.cell_root = w:AddChild(SKIN.Button("slot_item", nil, "", CELL_SIZE, CELL_SIZE))
        w.cell_root.AllowOnControlWhenSelected = true

        w.focus_forward = w.cell_root

        w.item_img = w.cell_root:AddChild(Image(ATLAS, FALLBACK_IMAGE))
        w.item_img:ScaleToSize(ICON_SIZE, ICON_SIZE)

        w.cell_root:SetOnClick(function()
            if w.item ~= nil then
                self:SelectItem(w.item)
            end
        end)

        return w
    end

    -- 格子是循环复用的，所以选中态每次绑数据时重新判定，
    -- 这样滚动/回收之后高亮也不会丢。
    local function ScrollWidgetSetData(context, widget, data, index)
        widget.item = data
        if data ~= nil then
            widget.cell_root:Show()
            widget.item_img:SetTexture(data.atlas, data.image)
            widget.item_img:ScaleToSize(ICON_SIZE, ICON_SIZE)

            if data == self.selected_item then
                widget.cell_root:Select()
            else
                widget.cell_root:Unselect()
            end

            widget:Enable()
        else
            widget:Disable()
            widget.cell_root:Hide()
        end
    end

    local grid = TEMPLATES.ScrollingGrid(
        items,
        {
            context                 = {},
            widget_width            = row_w + ROW_SPACING,
            widget_height           = row_h + ROW_SPACING,
            force_peek              = true,
            num_visible_rows        = NUM_ROWS,
            num_columns             = NUM_COLS,
            item_ctor_fn            = ScrollWidgetsCtor,
            apply_fn                = ScrollWidgetSetData,
            scrollbar_offset        = 20,
            scrollbar_height_offset = -60,
        })

    SKIN.Scrollbar(grid)

    return grid
end

---------------------------------------------------------------------------
-- 选中某个物品
---------------------------------------------------------------------------
function StellaWikiScreen:SelectItem(item)
    self:MarkNavigation()
    if item == nil then return end

    self.selected_item = item

    if self.details_root ~= nil then
        -- 只重建当前物品的详情内容。
        if self.details_content ~= nil then
            self.details_content:Kill()
            self.details_content = nil
        end
        self.details_content = self.details_root:AddChild(self:PopulateDetailPanel(item))
        self:ResetDetailScroll()
    end

    -- 让网格按新的 selected_item 重刷一遍可见格子，高亮跟着走
    if self.grid ~= nil then
        self.grid:RefreshView()
    end
end

---------------------------------------------------------------------------
-- 从外面直接翻到某个物品那一页
---------------------------------------------------------------------------
---按住 U 右键物品/装备走的就是这条路：不用自己找分类、找条目。
---@param prefab string
---@return boolean # 图鉴里有没有这个物品（没有就什么都不动，界面保持原样）
function StellaWikiScreen:JumpToPrefab(prefab)
    if type(prefab) ~= "string" then return false end

    for _, category_id in ipairs(self.category_order) do
        local items = self.items_by_category[category_id] or {}
        for i, item in ipairs(items) do
            if item.prefab == prefab then
                self:SelectTab("wiki")
                -- 分类不一样时 SelectCategory 会把面板（连同右栏）整个重建，
                -- 一样的话它自己会跳过，面板留着直接换条目就行
                self:SelectCategory(category_id)
                self:SelectItem(item)

                -- 条目可能排在可视范围外（比如第 30 个），滚过去让它露脸。
                -- 得放在 SelectItem 之后：滚动会重刷格子，选中态是刷的时候判定的。
                if self.grid ~= nil then
                    self.grid:ScrollToDataIndex(i)
                end
                return true
            end
        end
    end

    return false
end

---------------------------------------------------------------------------
-- 右侧详情（对照 cookbookpage_crockpot.lua:217-393）
---------------------------------------------------------------------------
function StellaWikiScreen:PopulateDetailPanel(item)
    local details_root = Widget("stella_wiki_details_content")

    local top          = self.details_root.panel_height / 2
    local left         = -self.details_root.panel_width / 2

    local y            = top - 29

    if item == nil then
        -- 空面板没有图标也没有皮肤，箭头会回调到这两个字段，先清干净
        self.detail_title = nil
        self.detail_icon = nil
        self.skin_pages = nil
        self.skin_index = 1

        y = y - 20
        local empty = details_root:AddChild(Text(HEADERFONT, 18, S.EMPTY, UICOLOURS.BROWN_DARK))
        empty:SetPosition(0, y)
        -- 空面板连文字区都没建，直接给个"滚不动"
        details_root.scroll_max = 0
        return details_root
    end

    ---------------------------------------------
    -- 名字
    ---------------------------------------------
    y = y - NAME_FONT_SIZE / 2
    local title = details_root:AddChild(Text(HEADERFONT, NAME_FONT_SIZE, item.name, UICOLOURS.BROWN_DARK))
    title:SetPosition(0, y)
    y = y - NAME_FONT_SIZE / 2 - 4

    ---------------------------------------------
    -- prefab 名（方便查代码/刷物品）
    ---------------------------------------------
    if self.settings.show_prefab_id ~= false then
        y = y - PREFAB_FONT_SIZE / 2
        local prefab_text = details_root:AddChild(Text(HEADERFONT, PREFAB_FONT_SIZE, item.prefab, UICOLOURS.BROWN_DARK))
        prefab_text:SetColour(.55, .45, .32, 1)
        prefab_text:SetPosition(0, y)
        y = y - PREFAB_FONT_SIZE / 2
    end

    MakeDetailsLine(details_root, 0, y - 10, -.55, TEX_LINE_BREAK)
    y = y - 30

    ---------------------------------------------
    -- 图标
    ---------------------------------------------
    local image_size = DETAIL_ICON_SIZE
    local frame_x = left + image_size / 2 + DETAIL_ICON_X

    local frame = details_root:AddChild(Image(ATLAS, "slot_detail.tex"))
    frame:SetClickable(false)
    frame:ScaleToSize(image_size, image_size)
    y = y - image_size / 2
    frame:SetPosition(frame_x, y)

    local icon = details_root:AddChild(Image(item.atlas, item.image))
    icon:ScaleToSize(image_size - DETAIL_ICON_INSET, image_size - DETAIL_ICON_INSET)
    icon:SetPosition(frame_x, y)

    -- 存下名字和图标：左右箭头换皮肤时只动这两样，别的都不用重建
    self.detail_title = title
    self.detail_icon = icon

    -- 切换页 = 本体 + 各皮肤。本体永远排第一页，切回第一页就是物品自己的名字和图标。
    self.skin_pages = {
        { name = item.name, atlas = item.atlas, image = item.image },
    }
    for _, skin in ipairs(item.skins or {}) do
        table.insert(self.skin_pages, skin)
    end
    self.skin_index = 1

    -- 只有本体一条就不加箭头了，免得点了个没反应的按钮
    if #self.skin_pages > 1 then
        local function MakeArrow(dir)
            local arrow = details_root:AddChild(SKIN.Button(dir < 0 and "arrow_left" or "arrow_right", nil, "", 34, 34))
            arrow:SetPosition(frame_x + dir * (image_size / 2 + SKIN_ARROW_GAP), y)
            arrow:SetOnClick(function()
                -- 越界由 ShowSkinPage 自己绕回去，这里只管往左右挪一格
                self:ShowSkinPage(self.skin_index + dir)
            end)
            return arrow
        end

        MakeArrow(-1)
        MakeArrow(1)
    end

    y = y - image_size / 2 - 8

    ---------------------------------------------
    -- 文字区（标签 + 介绍）——只有这一块能滚
    ---------------------------------------------
    -- 名字/prefab/图标/换皮肤箭头都钉在面板上不动，从这里往下才是"文字"。
    -- 文字区顶边贴着图标下沿，底边离面板下边缘留 TEXT_VIEW_MARGIN，
    -- 中间剩下的空间就是正文能用的高度；文字比这还高就靠滚轮看（见 ScrollDetails）。
    local text_top    = y
    local text_view_h = text_top + PANEL_HEIGHT / 2 - TEXT_VIEW_MARGIN
    if text_view_h < TEXT_VIEW_MIN_HEIGHT then text_view_h = TEXT_VIEW_MIN_HEIGHT end

    -- 裁剪框坐标 = 「以本控件原点为中心、左下角锚定」的矩形（原版惯例，
    -- 见 worldsettingstab.lua:44：控件摆到哪，框就跟到哪）。本控件摆在文字区
    -- 顶边的中点上，所以框就是从 0 往下 text_view_h 那么一块。
    local text_view = details_root:AddChild(Widget("stella_wiki_text_view"))
    text_view:SetPosition(0, text_top)
    text_view:SetScissor(-PANEL_WIDTH / 2, -text_view_h, PANEL_WIDTH, text_view_h)

    -- 滚轮挪的是这一层，裁剪框和上面那些钉住的东西都不动。
    local text_root = text_view:AddChild(Widget("stella_wiki_text_content"))
    details_root.scroll_content = text_root

    -- 后面所有行都改在文字区里排：顶边就是 0，往下是负的
    y = 0

    ---------------------------------------------
    -- 补充信息行（标签 + 值，两列）
    ---------------------------------------------
    if item.tags ~= nil and #item.tags > 0 then
        for _, tag in ipairs(item.tags) do
            local label, value = tag[1], tag[2]
            if label ~= nil then
                y = y - TAG_FONT_SIZE / 2
                local label_text = text_root:AddChild(Text(HEADERFONT, TAG_FONT_SIZE, tostring(label),
                    UICOLOURS.BROWN_DARK))
                local label_w = label_text:GetRegionSize()

                if value ~= nil then
                    local value_text = text_root:AddChild(Text(HEADERFONT, TAG_FONT_SIZE, tostring(value),
                        UICOLOURS.BROWN_DARK))
                    local value_w = value_text:GetRegionSize()

                    -- 「标签 + 值」当成一个整体居中摆，间距固定。
                    -- 也可以写作「标签框右边压在 -10 上、值框左边压在 +10 上」
                    -- （`label:SetHAlign(ANCHOR_RIGHT)` + `value:SetHAlign(ANCHOR_LEFT)`），
                    -- 但那样摆出来左右都是犬牙，不如按量出来的宽度自己算整齐。
                    local total = label_w + TAG_GAP + value_w
                    label_text:SetPosition(-total / 2 + label_w / 2, y)
                    value_text:SetPosition(total / 2 - value_w / 2, y)
                else
                    label_text:SetPosition(0, y)
                end
                y = y - TAG_FONT_SIZE / 2 - 4
            end
        end
        y = y - 4
    end

    ---------------------------------------------
    -- 介绍正文
    ---------------------------------------------
    MakeDetailsLine(text_root, 0, y, .49)
    y = y - 14

    -- 按字体实际宽度排版，超出可视高度的内容由滚动区域展示。
    local body = text_root:AddChild(Text(HEADERFONT, DESC_FONT_SIZE, "", UICOLOURS.BROWN_DARK))

    local measure = TEXT_LAYOUT.Measure(body, HEADERFONT, DESC_FONT_SIZE)
    local wrapped = TEXT_LAYOUT.Wrap(item.desc, DESC_MAX_WIDTH, measure)
    body:SetString(wrapped)

    -- Text 这块"文本框"永远以 SetPosition 的坐标为中心；SetHAlign/SetVAlign 改的只是
    -- **框里的每行**从框的哪边起排（默认 MIDDLE = 各行在框里居中）。
    -- SetVAlign(ANCHOR_TOP) 也不是"把 y 当顶边"，而是"每行在框里靠上排"，
    -- 框心还是压在 y 上，正文整块会浮上去压住标签行；照原版烹饪指南做法，
    -- 排完版（降字号重排之后）量出真实宽高，再把框心换算到该在的地方。
    -- (cookbookpage_crockpot.lua:248-250)
    -- 框心压在 0 上、框最多 DESC_MAX_WIDTH 宽，左右各留 20 的边距，
    -- 正好落在文字区裁剪框（±PANEL_WIDTH/2）里头。
    local _, body_h = body:GetRegionSize()
    body:SetPosition(0, y - body_h / 2)

    -- 框里每行左对齐（折行出来的续行就不会再各自居中飘在中间了）
    body:SetHAlign(ANCHOR_LEFT)

    -- 文字（标签 + 分隔线 + 正文）总共多高，减去文字区的高度就是能往上滑多远。
    -- 正文底边在 y - body_h，文字从顶边 0 排下来，所以总高是 body_h - y。
    local content_height = body_h - y
    details_root.scroll_max = math.max(0, content_height - text_view_h)

    return details_root
end

---------------------------------------------------------------------------
-- 文字区滚动
---------------------------------------------------------------------------
---换物品之后重新算一遍能滚多远，并把文字拨回顶部。
---
--- 滚动量 `desc_scroll` 是「文字往上挪了多少」：
---   0              = 文字顶边贴在文字区顶边（看开头）
---   desc_scroll_max = 文字底边贴在文字区底边（看结尾）
--- 超出多少由 PopulateDetailPanel 排完版算出来记在 content.scroll_max 上。
function StellaWikiScreen:ResetDetailScroll()
    self.desc_scroll = 0

    local content = self.details_content
    self.desc_scroll_max = (content ~= nil and content.scroll_max) or 0

    if content ~= nil and content.scroll_content ~= nil then
        content.scroll_content:SetPosition(0, 0)
    end
end

---滚轮滚动右下角的文字区。
---@param dir number 1 = 往下看（文字往上走），-1 = 往上看（文字往下走）
---@return boolean 真的动了才返回 true
function StellaWikiScreen:ScrollDetails(dir)
    self:MarkNavigation()
    local content = self.details_content
    local max_scroll = self.desc_scroll_max or 0
    if content == nil or content.scroll_content == nil or max_scroll <= 0 then return false end

    local scroll = (self.desc_scroll or 0) + dir * DETAILS_SCROLL_STEP
    if scroll < 0 then scroll = 0 end
    if scroll > max_scroll then scroll = max_scroll end
    if scroll == self.desc_scroll then return false end

    self.desc_scroll = scroll
    content.scroll_content:SetPosition(0, scroll)
    return true
end

---------------------------------------------------------------------------
-- 换皮肤
---------------------------------------------------------------------------
---切到第 index 页（1 = 本体，往后依次是配置里的皮肤）。
--- 越界自动绕回另一头，所以左右箭头可以一直按下去。
---@param index number
function StellaWikiScreen:ShowSkinPage(index)
    self:MarkNavigation()
    local pages = self.skin_pages
    if pages == nil or #pages == 0 then return end

    if index < 1 then index = #pages end
    if index > #pages then index = 1 end
    self.skin_index = index

    local page = pages[index]

    -- 名字：切到皮肤那几页时，右栏顶上的名字就换成皮肤名
    if self.detail_title ~= nil and self.detail_title.inst:IsValid() then
        self.detail_title:SetString(page.name)
    end

    -- 图标：换完要重新量一次尺寸，SetTexture 会按新贴图的原始大小改回去
    if self.detail_icon ~= nil and self.detail_icon.inst:IsValid() then
        self.detail_icon:SetTexture(page.atlas, page.image)
        self.detail_icon:ScaleToSize(DETAIL_ICON_SIZE - DETAIL_ICON_INSET,
            DETAIL_ICON_SIZE - DETAIL_ICON_INSET)
    end
end

---------------------------------------------------------------------------
-- 关闭 / 输入
---------------------------------------------------------------------------
function StellaWikiScreen:ReleaseBookPause()
    if self.autopaused then
        self.autopaused = false
        SetAutopaused(false)
    end
end

function StellaWikiScreen:UpdateBookPause()
    if self._closed then return end
    local clients = GetPlayerClientTable()
    local alone = ThePlayer == self.owner and self.owner:IsValid() and not self.owner:HasTag("playerghost")
        and #clients == 1 and clients[1].userid == self.owner.userid
    local waiting = next(self._book_requests) ~= nil
    if alone and not waiting then
        if not self.autopaused then self.autopaused = true; SetAutopaused(true) end
        -- The book opts in without changing the player's global pause preference.
        if not Profile:GetAutopauseEnabled() then TheNet:SetAutopaused(true) end
    else
        self:ReleaseBookPause()
    end
    local text = self._book_request_error or (waiting and "正在处理操作…" or
        self.autopaused and "单人已暂停 · 可正常操作" or "多人联机 · 世界继续运行")
    self.pause_hint:SetString(text)
end

function StellaWikiScreen:BeginBookRequest(token)
    self._book_requests[token] = true
    self._book_request_error = nil
    self:UpdateBookPause()
end

function StellaWikiScreen:FinishBookRequest(token, message)
    self._book_requests[token] = nil
    self._book_request_error = message
    self:UpdateBookPause()
end

function StellaWikiScreen:OnUpdate(dt)
    if self._closed then return end
    self._pause_elapsed = (self._pause_elapsed or 0) + dt
    if self._pause_elapsed >= .25 then self._pause_elapsed = 0; self:UpdateBookPause() end
    return StellaWikiScreen._base.OnUpdate(self, dt)
end

function StellaWikiScreen:Close()
    if not self._closed and self.inst ~= nil and self.inst:IsValid() then
        TheFrontEnd:PopScreen(self)
    end
end

function StellaWikiScreen:OnDestroy()
    if self._closed then return end
    self._closed = true
    self:ReleaseBookPause()
    BOOK_RPC.Detach(self)
    if self._memory_loaded or self._memory_interacted then self:SaveMemory() end
    self.inst:RemoveEventCallback("death", self._ondeath, self.owner)
    self.inst:RemoveEventCallback("healthdelta", self._onhealthdelta, self.owner)
    if self._classified then
        self.inst:RemoveEventCallback("isghostmodedirty", self._onghostmode, self._classified)
    end
    StellaWikiScreen._base.OnDestroy(self)
end

function StellaWikiScreen:OnControl(control, down)
    if self.active_tab == "keybindings" and require("core_stella/personal_settings").BlocksControls() then return true end
    if control == CONTROL_MENU_BACK or control == CONTROL_CANCEL then return true end
    local page=self.system_pages.skills
    if page and page.reforge and page.reforge._token then
        if self.close_button.focus then return self.close_button:OnControl(control, down) end
        if self.black.focus then return self.black:OnControl(control, down) end
        return page.reforge:OnModalControl(control,down)
    end
    self:MarkNavigation()
    if StellaWikiScreen._base.OnControl(self, control, down) then return true end

    -- 滚轮上下翻右下角的文字区（同原版皮肤界面 skinsscreen.lua:406-414 的写法）。
    -- 得放在 _base 之后：鼠标停在左边网格上时，滚轮会被网格自己的 TrueScrollList
    -- 先接走（Widget:OnControl 里 parent_scroll_list 那一段）并返回 true，
    -- 这里就不执行了，不会两边一起滚。
    -- SCROLLBACK = 滚轮往上拨（往前翻，看文字开头），SCROLLFWD = 往下拨（看后面的）。
    if down and self.active_tab == "wiki" then
        if control == CONTROL_SCROLLBACK then
            if self:ScrollDetails(-1) then return true end
        elseif control == CONTROL_SCROLLFWD then
            if self:ScrollDetails(1) then return true end
        end
    end

    -- 图鉴里用不到控制台
    if control == CONTROL_OPEN_DEBUG_CONSOLE then
        return true
    end

    return false
end

function StellaWikiScreen:GetHelpText()
    local controller_id = TheInput:GetControllerID()
    local t = {}

    -- 文字真的比文字区高的时候才提示（写法同 TrueScrollList:GetHelpText 的滚动提示）
    if (self.desc_scroll_max or 0) > 0 then
        local up_ctrl = TheInput:ResolveVirtualControls(CONTROL_SCROLLBACK)
        local down_ctrl = TheInput:ResolveVirtualControls(CONTROL_SCROLLFWD)
        if up_ctrl ~= nil then
            up_ctrl = TheInput:GetLocalizedControl(controller_id, up_ctrl)
        end
        if down_ctrl ~= nil then
            down_ctrl = TheInput:GetLocalizedControl(controller_id, down_ctrl)
        end
        if up_ctrl ~= nil or down_ctrl ~= nil then
            table.insert(t, (up_ctrl or "") .. (up_ctrl ~= nil and down_ctrl ~= nil and "/" or "")
                .. (down_ctrl or "") .. " " .. STRINGS.UI.HELP.SCROLL)
        end
    end

    table.insert(t, "点击书外空白或右上角 X 关闭手记")
    return table.concat(t, "  ")
end

return StellaWikiScreen
