---@diagnostic disable: undefined-global, inject-field

MakeItemSkin("stella_hammer", "stella_hammer_skin_2", {
    name = '战争回响',
    rarity = "远古",
    rarityorder = 1,
    build_name_override = "build_stella_hammer_skin_2",
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_hammer_skin_2.xml",
    image = "stella_hammer_skin_2",
    build = "stella_hammer_skin_2",
    bank = "stella_hammer_skin_2",
    anim = "idle",
    basebuild = "stella_hammer",
    basebank = "stella_hammer",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_hammer_skin_2"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_hammer")
        inst.AnimState:SetBuild("stella_hammer")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_hammer_skin_2")
    end,
})


MakeItemSkin("stella_staff", "stella_staff_skin_2", {
    name = '肝爆机',
    rarity = "爆肝",
    rarityorder = 1,
    build_name_override = "build_stella_staff_skin_2",
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_staff_skin_2.xml",
    image = "stella_staff_skin_2",
    build = "stella_staff_skin_2",
    bank = "stella_staff_skin_2",
    anim = "idle",
    basebuild = "stella_staff",
    basebank = "stella_staff",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_staff_skin_2"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_staff")
        inst.AnimState:SetBuild("stella_staff")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_staff_skin_2")
    end,
})


MakeItemSkin("stella_sword5", "stella_sword5_skin_1", {
    name = '嗜血星影',
    rarity = "嗜血",
    rarityorder = 1,
    build_name_override = "build_stella_sword5_skin_1",
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_sword5_skin_1.xml",
    image = "stella_sword5_skin_1",
    build = "stella_sword5_skin_1",
    bank = "stella_sword5_skin_1",
    anim = "idle",
    basebuild = "stella_sword5",
    basebank = "stella_sword5",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_sword5_skin_1"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_sword5")
        inst.AnimState:SetBuild("stella_sword5")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_sword5_skin_1")
    end,
})


MakeItemSkin("stella_chester", "stella_chester_skin1", {
    name = '猫箱',
    rarity = "绚丽",
    rarityorder = 1,
    build_name_override = "build_stella_chester_skin1",
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_chester_skin1.xml",
    image = "stella_chester_skin1",
    build = "stella_chester_skin2",
    bank = "stella_chester_skin2",
    anim = 'idle',
    basebuild = "stella_chester",
    basebank = "stella_chester",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_chester_skin1"
        inst:DoTaskInTime(1, function()
            -- if inst._skinname then
            --     inst._skinname:set(inst:GetSkinBuild() or "None")
            -- end
            if inst.components.stella_container_skin then
                inst.components.stella_container_skin:SetSkinName("stella_chester_skin1")
            end
            inst.AnimState:PlayAnimation("idle", true)
        end)
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester")
        inst.AnimState:SetBuild("stella_chester")
        inst.AnimState:PlayAnimation("idle", true)
        inst["pifu"] = nil
        if inst.components.stella_container_skin then
            inst.components.stella_container_skin:SetSkinName("normal")
        end
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_chester_skin1")
    end,
})


local avatar_name = "stella"
STELLA_API.MakeCharacterSkin(avatar_name, "stella_skin_fine_1", {
    name = "梦幻之星", -- 皮肤显示名称
    des = "*身着精致蓝白裙装，银色长发配紫色花朵装饰，尽显梦幻气质。", -- 皮肤描述
    quotes = "很高兴与你相遇~", -- 选人界面语录
    rarity = "梦幻", -- 稀有度（可自定义字符串）
    -- build_name_override = "build_stella_skin_fine_1", -- 皮肤的build名称
    rarityorder = 20, -- 稀有度排序
    raritycorlor = { 0.6, 0.3, 0.8, 1 }, -- 稀有度颜色
    skins = { normal_skin = "stella_skin_fine_1", ghost_skin = 'ghost_stella_build' },
    -- build_name_override = "stella_skin_fine_1", -- 皮肤的build名称
    share_bigportrait_name = avatar_name .. '_none',
    FrameSymbol = 'heirloom', -- 头像边框
    init_fn = function(inst)
        inst.stella_skin_fine_1 = true
        inst:AddTag('stella_skin_fine')
        inst:RemoveTag('stella_basic')
    end,
    clear_fn = function(inst)
        inst.stella_skin_fine_1 = nil
        inst:RemoveTag('stella_skin_fine')
        inst:AddTag('stella_basic')
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_skin_fine_1")
    end,
})

STELLA_API.MakeCharacterSkin(avatar_name, "stella_skin_fine_2", {
    name = "米莉姆", -- 皮肤显示名称
    des = "*活泼可爱的少女！", -- 皮肤描述
    quotes = "很高兴与你相遇~", -- 选人界面语录
    rarity = "典藏", -- 稀有度（可自定义字符串）
    -- build_name_override = "build_stella_skin_fine_1", -- 皮肤的build名称
    rarityorder = 20, -- 稀有度排序
    raritycorlor = { 0.6, 0.3, 0.8, 1 }, -- 稀有度颜色
    skins = { normal_skin = "stella_skin_fine_2", ghost_skin = 'ghost_stella_skin_fine_2_build' },
    -- build_name_override = "stella_skin_fine_1", -- 皮肤的build名称
    share_bigportrait_name = 'stella_skin_fine_2',
    FrameSymbol = 'heirloom', -- 头像边框
    init_fn = function(inst)
        inst.stella_skin_fine_2 = true
        inst:AddTag('stella_skin_fine')
        inst:RemoveTag('stella_basic')
    end,
    clear_fn = function(inst)
        inst.stella_skin_fine_2 = nil
        inst:RemoveTag('stella_skin_fine')
        inst:AddTag('stella_basic')
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_skin_fine_2")
    end,
})


--紫藤花树皮肤
MakeItemSkin("stella_wisteria", "stella_wisteria_skin1", {
    name = '粉花',
    rarity = "绚丽",
    rarityorder = 1,
    build_name_override = "build_stella_wisteria_skin1",
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_wisteria_skin1.xml",
    image = "stella_wisteria_skin1",
    build = "stella_wisteria_skin1",
    bank = "stella_wisteria_skin1",
    anim = "idle",
    basebuild = "stella_wisteria",
    basebank = "stella_wisteria",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_wisteria_skin1"
        inst:DoTaskInTime(1, function()
            inst.AnimState:PlayAnimation("idle", true)
        end)
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_wisteria")
        inst.AnimState:SetBuild("stella_wisteria")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_wisteria_skin1")
    end,
})


-- 漂浮猫猫皮肤
MakeItemSkin("stella_cat_entity_2", "stella_cat_skin1", {
    name = 'lolita',
    rarity = "可爱",
    rarityorder = 1,
    build_name_override = "build_stella_cat_skin1",
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_cat_skin1.xml",
    image = "stella_cat_skin1",
    build = "stella_cat_skin1",
    bank = "stella_cat_skin1",
    anim = "idle",
    basebuild = "stella_chester_skin1",
    basebank = "stella_chester_skin1",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_cat_skin1"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester_skin1")
        inst.AnimState:SetBuild("stella_chester_skin1")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_cat_skin1")
    end,
})
MakeItemSkin("stella_cat_entity", "stella_cat_skin1", {
    name = 'lolita',
    rarity = "可爱",
    rarityorder = 1,
    build_name_override = "build_stella_cat_skin1",
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_cat_skin1.xml",
    image = "stella_cat_skin1",
    build = "stella_cat_skin1",
    bank = "stella_cat_skin1",
    anim = "idle",
    basebuild = "stella_chester_skin1",
    basebank = "stella_chester_skin1",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_cat_skin1"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester_skin1")
        inst.AnimState:SetBuild("stella_chester_skin1")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_cat_skin1")
    end,
})

MakeItemSkin("stella_cat_item", "stella_cat_skin1", {
    name = 'lolita',
    rarity = "可爱",
    rarityorder = 1,
    build_name_override = "build_stella_cat_skin1",
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_cat_skin1.xml",
    image = "stella_cat_skin1",
    build = "stella_cat_skin1",
    bank = "stella_cat_skin1",
    anim = "idle",
    basebuild = "stella_chester_skin1",
    basebank = "stella_chester_skin1",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_cat_skin1"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester_skin1")
        inst.AnimState:SetBuild("stella_chester_skin1")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_cat_skin1")
    end,
})


MakeItemSkin("stella_icebox", "stella_icebox_skin_4", {
    name = '大蛋糕',
    rarity = "绚丽",
    rarityorder = 1,
    build_name_override = "build_stella_icebox_skin_4",
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_icebox_skin_4.xml",
    image = "stella_icebox_skin_4",
    build = "stella_icebox_skin_4",
    bank = "stella_icebox_skin_4",
    anim = 'idle',
    basebuild = "stella_icebox",
    basebank = "stella_icebox",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_icebox_skin_4"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_icebox")
        inst.AnimState:SetBuild("stella_icebox")
        inst.AnimState:PlayAnimation("idle", true)
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_icebox_skin_4")
    end,
})

MakeItemSkin("stella_hat", "stella_hat_skin_1", {
    name = '星空',
    rarity = "绚丽",
    rarityorder = 1,
    -- build_name_override = "build_stella_icebox_skin_4",
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_hat_skin_1.xml",
    image = "stella_hat_skin_1",
    build = "stella_hat_skin_1",
    bank = "stella_hat_skin_1",
    anim = 'idle',
    basebuild = "stella_hat",
    basebank = "stella_hat",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_hat_skin_1"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_hat")
        inst.AnimState:SetBuild("stella_hat")
        inst.AnimState:PlayAnimation("idle", true)
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_hat_skin_1")
    end,
})
