local function is_xiaoxing(inst)
    return inst.userid == 'KU_8EfLGqnj' or inst.userid == 'OU_76561199236588655' or inst.userid == 'KU_XgLCsUxG'
end

AddPrefabPostInit("stella", function(inst)
    if not TheWorld.ismastersim then
        return
    end
    inst:DoTaskInTime(0, function()
        if is_xiaoxing(inst) then
            inst.components.hunger:SetRate(0)
            inst.components.stella_corelia:SetMax(9999)
            inst.components.stella_corelia:SetVal(9999)
            if inst.planttask then
                inst.planttask:Cancel()
                inst.planttask = nil
            end
        end
    end)
end)

local inventory_icons = {
    "stella_corelia",
    "stella_gem1",
    "stella_kuorong",
    "stella_gem3",
    "stella_sword",
    "turf_stella_pink",
    "turf_stella_blue",
    "turf_stella_green",
    "turf_stella_orange",
    "turf_stella_blue2",
    "turf_stella_purple",
    "turf_stella_xingkong",
    "turf_stella_xunyicao",
    'stella_sword',
    'stella_backpack',
    'stella_staff',
    'stella_amulet',
    'stella_hammer',
    'dapao',
    'stella_hourglass',
    'stella_hat',
    'stella_sword2',
    'stella_sword3',
    'stella_sword4',
    'stella_sword5',
    'stella_gezhixing_sword',
    'stella_gezhixing_bow',
    'stella_cloth',
    'stella_cookpot',
    'stella_icebox',
    'stella_chester',
    'stella_duorou',
    'stella_coffee',
    'stella_book',
    'stella_wisteria',
    'stella_chester_skin1',
    'stella_crater_pool',
    'stella_flower_1',
    'stella_flower_2',
    "stella_light",
    'stella_hat2',
    'stella_jinghua',
    'stella_armor',
    'stella_xinghui',
    'stella_xinghuishi',
    'stella_key',
    'stella_juice',
    'stella_chocolate',
    'stella_cupcake',
    'stella_nuggets',
    'stella_cc_coffee',
    'stella_orange_cake',
    'stella_paper',
    'stella_package',
    'fx_stella_orange_seeds',
    'fx_stella_orange_seeds_cooked',
    'fx_stella_orange',
    'fx_stella_orange_cooked',
    'stella_potion_speed',
    'stella_potion_power',
    'stella_potion_float',
    'stella_potion_invisible',
    'stella_potion_twist',
    'stella_potion_health',
    'stella_potion_hunger',
    'stella_potion_poison',
    'stella_potion_copy',
    'stella_potion_eternal_life',
    'stella_potion_starlight',
    'stella_potion_thunder',
    'stella_knife',
    'stella_fork',
    'stella_trash_can',
    'stella_woodcan',
    'stella_libao',
    'stella_rose',
    'stella_rose_flower',
    'stella_rose_cake',
    'stella_rose_tea',
    'stella_rose_juice',
    'stella_cat_skin1',
    'stella_cat_skin2',
    'stella_gun',
    'stella_bbn',
}
-- 按钮位置存档相关
local btnpos_cache = nil
local function loadBtnPos(callback)
    TheSim:GetPersistentString("stella_example_btn_pos", function(success, data)
        local pos = {}
        if success and data and data ~= "" then
            local ok, t = pcall(function() return RunInSandbox(data) end)
            if ok and t then
                pos = t
            end
        end
        btnpos_cache = pos
        if callback then callback(pos) end
    end)
end
local function saveBtnPos()
    if btnpos_cache then
        local str = DataDumper(btnpos_cache, nil, true)
        TheSim:SetPersistentString("stella_example_btn_pos", str, false)
    end
end

-- 随机图片工具
local function get_random_icon()
    local idx = math.random(1, #inventory_icons)
    return inventory_icons[idx]
end
if TUNING.MOD_STELLA.kaifa then
    --关闭一些烦人的设置
    TUNING.WANDERINGTRADER_ENABLED = false           -- 是否启用流浪商人，由世界设置管理
    TUNING.ACIDRAIN_ENABLED = true                   -- 是否启用酸雨机制，由世界设置管理
    TUNING.WALRUS_REGEN_ENABLED = true               -- 海象再生机制开关
    TUNING.BEEFALO_MATING_ENABLED = true             -- 牛交配机制开关
    TUNING.BATCAVE_ENABLED = true                    -- 蝙蝠洞生成机制开关
    TUNING.CAVE_ENTRANCE_BATS_ENABLED = true         -- 洞穴入口蝙蝠生成机制开关
    TUNING.SPIDERDEN_ENABLED = true                  -- 蜘蛛巢生成机制开关
    TUNING.HOUNDMOUND_ENABLED = false                -- 猎犬丘生成机制开关
    TUNING.FROG_POND_ENABLED = true                  -- 青蛙池塘生成机制开关
    TUNING.MOSQUITO_POND_ENABLED = true              -- 蚊子池塘生成机制开关
    TUNING.BEEHIVE_ENABLED = true                    -- 蜂巢生成机制开关
    TUNING.WASPHIVE_ENABLED = true                   -- 杀人蜂巢生成机制开关
    TUNING.BEEBOX_ENABLED = true                     -- 蜂箱生成机制开关
    TUNING.MOLE_ENABLED = true                       -- 鼹鼠生成机制开关
    TUNING.RABBIT_ENABLED = true                     -- 兔子生成机制开关
    TUNING.CATCOONDEN_ENABLED = true                 -- 浣猫巢穴生成机制开关
    TUNING.GRASSGEKKO_MORPH_ENABLED = true           -- 草壁虎变异机制开关
    TUNING.MOONSPIDERDEN_ENABLED = true              -- 月亮蜘蛛巢穴生成机制开关
    TUNING.COOKIECUTTER_SPAWNER_ENABLED = true       -- 曲奇切割机生成机制开关
    TUNING.SALTSTACK_GROWTH_ENABLED = true           -- 盐堆生长机制开关
    TUNING.MERMHOUSE_ENABLED = true                  -- 鱼人屋生成机制开关
    TUNING.MERMWATCHTOWER_ENABLED = true             -- 鱼人哨塔生成机制开关
    TUNING.WOBSTER_DEN_ENABLED = true                -- 龙虾洞生成机制开关
    TUNING.MOLEBAT_ENABLED = true                    -- 鼹鼠蝙蝠生成机制开关
    TUNING.DUSTMOTHDEN_ENABLED = true                -- 尘蛾巢穴生成机制开关
    TUNING.PIGHOUSE_ENABLED = true                   -- 猪屋生成机制开关
    TUNING.RABBITHOUSE_ENABLED = true                -- 兔屋生成机制开关
    TUNING.SLURTLEHOLE_ENABLED = true                -- 蜗牛洞生成机制开关
    TUNING.MONKEYBARREL_ENABLED = true               -- 猴子桶生成机制开关
    TUNING.MUSHGNOME_ENABLED = true                  -- 蘑菇侏儒生成机制开关
    TUNING.NIGHTMARELIGHT_ENABLED = true             -- 梦魇灯生成机制开关
    TUNING.NIGHTMAREFISSURE_ENABLED = true           -- 梦魇裂隙生成机制开关
    TUNING.DROPPERWEB_ENABLED = true                 -- 洞穴蜘蛛网生成机制开关
    TUNING.SPIDERHOLE_ENABLED = true                 -- 洞穴蜘蛛洞生成机制开关
    TUNING.OCEANVINE_ENABLED = true                  -- 海洋藤蔓生成机制开关
    TUNING.GRASSGATOR_ENABLED = true                 -- 草鳄鱼生成机制开关
    TUNING.MONKEYHUT_ENABLED = true                  -- 猴子小屋生成机制开关
    TUNING.MONKEYISLAND_PORTAL_ENABLED = true        -- 猴岛传送门生成机制开关
    TUNING.PIRATE_RAIDS_ENABLED = true               -- 海盗袭击事件开关
    TUNING.HEALTH_PENALTY_ENABLED = true             -- 健康惩罚机制开关
    TUNING.OTTERDEN_ENABLED = false                  -- 水獭巢穴生成机制开关
    TUNING.SHADOWTHRALL_PARASITE_WAVE_ENABLED = true -- 暗影寄生波事件开关
    TUNING.CAVE_MITE_ENABLED = true                  -- 洞穴螨虫生成机制开关


    --开发者模式下：
    local ImageButton = require "widgets/imagebutton"
    local function MakeDragableUI(self, dragtype, dragdata)
        self.candrag_drag = true
        local dragpos_btn = {}

        local function loadDragPos_btn()
            TheSim:GetPersistentString("drag_bbn_btn_pos", function(load_success, data)
                if load_success and data ~= nil then
                    local success, allpos = RunInSandbox(data)
                    if success and allpos then
                        for k, v in pairs(allpos) do
                            if dragpos_btn[k] == nil then
                                dragpos_btn[k] = Vector3(v.x or 0, v.y or 0, v.z or 0)
                            end
                        end
                    end
                end
            end)
        end

        local function saveDragPos_btn()
            if next(dragpos_btn) then
                local str = DataDumper(dragpos_btn, nil, true)
                TheSim:SetPersistentString("drag_bbn_btn_pos", str, false)
            end
        end

        function GetBbnBtnDragPos(dragtype)
            if dragpos_btn[dragtype] == nil then
                loadDragPos_btn()
            end
            return dragpos_btn[dragtype]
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
                dragpos_btn[dragtype] = newpos
            end
            saveDragPos_btn()
        end

        -- 打开时设置坐标
        local newpos = GetBbnBtnDragPos(dragtype) or (dragdata and dragdata.pos)
        if newpos then
            self:SetPosition(newpos)
        end
    end


    -- 统一RPC注册
    AddModRPCHandler("stella", "stella_button_all", function(player, btn_idx)
        if not is_xiaoxing(player) then
            if player.components.talker then
                player.components.talker:Say("未找到开发者权限！")
            end
            return
        end
        local core = player.components.stella_corelia
        if not core then return end
        if btn_idx == 1 then
            -- 星源100%
            core:SetVal(core:GetMax())
        elseif btn_idx == 2 then
            -- 星源0%
            core:SetVal(0)
        elseif btn_idx == 3 then
            -- 星源+100上限
            core:SetMax(core:GetMax() + 100)
            core:SetVal(core:GetMax())
        elseif btn_idx == 4 then
            -- 星源-100上限
            local newmax = math.max(0, core:GetMax() - 100)
            core:SetMax(newmax)
            core:SetVal(newmax)
        elseif btn_idx == 5 then
            -- 星源无消耗
            core:SetNoConsume(true)
            if player.components.talker then
                player.components.talker:Say("星源无消耗模式已开启！")
            end
        elseif btn_idx == 6 then
            -- 恢复消耗
            core:SetNoConsume(false)
            if player.components.talker then
                player.components.talker:Say("星源消耗恢复！")
            end
        end
    end)

    local function AddExampleButtons(self)
        if not (self.owner and self.owner:HasTag('stella')) then
            return
        end

        -- 主按钮（不可拖动，左键弹出B，右键换图）
        if not self.stella_mainbtn then
            local main_icon = inventory_icons[1]
            self.stella_mainbtn = self:AddChild(ImageButton("images/inventoryimages/" .. main_icon .. ".xml",
                main_icon .. ".tex"))
            self.stella_mainbtn:SetHAnchor(ANCHOR_LEFT)
            self.stella_mainbtn:SetVAnchor(ANCHOR_TOP)
            self.stella_mainbtn:SetPosition(120, -80, 0)
            self.stella_mainbtn:SetScale(1.2, 1.2)
            self.stella_mainbtn.move_on_click = false
            self.stella_mainbtn.scale_on_focus = false
            self.stella_mainbtn.OnControl = function(btnself, control, down)
                if control == CONTROL_ACCEPT and down then -- 左键
                    if self.stella_B then
                        self.stella_B:Show()
                        self.stella_B.isopen = true
                    end
                    return true
                elseif control == CONTROL_SECONDARY and down then -- 右键
                    local newicon = get_random_icon()
                    btnself.image:SetTexture("images/inventoryimages/" .. newicon .. ".xml", newicon .. ".tex")
                    return true
                end
                return ImageButton.OnControl(btnself, control, down)
            end
        end

        -- B面板（初始隐藏，缩放0.8，包含多个按钮和底部关闭按钮）
        if not self.stella_B then
            local Widget = require "widgets/widget"
            local Image = require "widgets/image"
            local ImageButton = require "widgets/imagebutton"
            local TEMPLATES = require "widgets/redux/templates"
            self.stella_B = self:AddChild(Widget("stella_B_panel"))
            self.stella_B:SetHAnchor(ANCHOR_MIDDLE)
            self.stella_B:SetVAnchor(ANCHOR_MIDDLE)
            self.stella_B:SetPosition(0, 0, 0)
            self.stella_B:SetScale(0.8, 0.8)
            self.stella_B.isopen = false
            self.stella_B:Hide()
            -- 背景
            self.stella_B.bg = self.stella_B:AddChild(Image("images/stella_cat_ui.xml", "stella_cat_ui.tex"))
            self.stella_B.bg:SetPosition(0, 0, 0)

            -- 按钮配置表
            local btn_cfgs = {
                { text = "星源：100%", color = { 1, 1, 0, 1 } },
                { text = "星源：0%", color = { 1, 1, 0, 1 } },
                { text = "增加100上限", color = { 0.5, 1, 0.5, 1 } },
                { text = "减少100上限", color = { 1, 0.5, 0.5, 1 } },
                { text = "星源无消耗", color = { 0.5, 0.8, 1, 1 } },
                { text = "恢复消耗", color = { 1, 0.8, 0.5, 1 } },
            }
            local btn_per_row = 4
            local btn_spacing = 120
            local row_spacing = 50
            local x_offset = 160 -- 右移160像素
            self.stella_B.btns = {}
            for i, cfg in ipairs(btn_cfgs) do
                local row = math.floor((i - 1) / btn_per_row)
                local col = (i - 1) % btn_per_row
                local btn = self.stella_B:AddChild(ImageButton("images/ui.xml", "button_small.tex",
                    "button_small_over.tex", "button_small_disabled.tex"))
                btn:SetPosition(-btn_spacing * 2 + col * btn_spacing + x_offset, row * -row_spacing, 0)
                btn:SetText(cfg.text)
                btn:SetTextSize(24)
                -- btn.text:SetColour(unpack(cfg.color))
                btn:SetOnClick(function()
                    SendModRPCToServer(MOD_RPC['stella']['stella_button_all'], i)
                end)
                table.insert(self.stella_B.btns, btn)
            end

            -- 新的底部关闭按钮
            self.stella_B.closebtn = self.stella_B:AddChild(
                TEMPLATES.StandardButton(
                    function()
                        self.stella_B:Hide(); self.stella_B.isopen = false
                    end,
                    "关闭", { 120, 40 }
                )
            )
            self.stella_B.closebtn:SetPosition(120, -350)
        end
    end
    AddClassPostConstruct("widgets/statusdisplays", AddExampleButtons)
end
