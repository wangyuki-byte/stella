---@diagnostic disable: undefined-global, inject-field

MakeItemSkin("stella_hammer", "stella_hammer_skin1", {
    name = '星星法杖',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_hammer_skin1.xml",
    image = "stella_hammer_skin1",
    build = "stella_hammer_skin1",
    bank = "stella_hammer_skin1",
    anim = "idle",
    basebuild = "stella_hammer",
    basebank = "stella_hammer",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_hammer_skin1"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_hammer")
        inst.AnimState:SetBuild("stella_hammer")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end
})

MakeItemSkin("stella_staff", "stella_staff_skin1", {
    name = '小星专属の法杖',
    rarity = "小星",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_hammer_skin1.xml",
    image = "stella_hammer_skin1",
    build = "stella_hammer_skin1",
    bank = "stella_hammer_skin1",
    anim = "idle",
    basebuild = "stella_staff",
    basebank = "stella_staff",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_hammer_skin1"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_hammer")
        inst.AnimState:SetBuild("stella_hammer")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_staff_skin1")
    end,
})



MakeItemSkin("stella_staff", "stella_staff_skin_3", {
    name = '花鸟',
    rarity = "小星",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_staff_skin_3.xml",
    image = "stella_staff_skin_3",
    build = "stella_staff_skin_3",
    bank = "stella_staff_skin_3",
    anim = "idle",
    basebuild = "stella_staff",
    basebank = "stella_staff",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_staff_skin_3"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_staff")
        inst.AnimState:SetBuild("stella_staff")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})

MakeItemSkin("stella_staff", "stella_staff_skin_4", {
    name = '星泪',
    rarity = "小星",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_staff_skin_4.xml",
    image = "stella_staff_skin_4",
    build = "stella_staff_skin_4",
    bank = "stella_staff_skin_4",
    anim = "idle",
    basebuild = "stella_staff",
    basebank = "stella_staff",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_staff_skin_4"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_staff")
        inst.AnimState:SetBuild("stella_staff")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})
--星之剑皮肤
MakeItemSkin("stella_sword", "stella_sword_skin1", {
    name = '天使之剑',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/nagisa_sword.xml",
    image = "nagisa_sword",
    build = "nagisa_sword",
    bank = "nagisa_sword",
    anim = "idle",
    basebuild = "stella_sword",
    basebank = "stella_sword",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_nagisa_sword"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_sword")
        inst.AnimState:SetBuild("stella_sword")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end
})

MakeItemSkin("stella_sword", "stella_sword_skin2", {
    name = '临渊',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_sword_skin2.xml",
    image = "stella_sword_skin2",
    build = "stella_sword_skin2",
    bank = "stella_sword_skin2",
    anim = "idle",
    basebuild = "stella_sword",
    basebank = "stella_sword",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_sword_skin2"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_sword")
        inst.AnimState:SetBuild("stella_sword")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_sword_skin2")
    end,
})

MakeItemSkin("stella_sword", "stella_sword_skin3", {
    name = '灼炎神刃',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_sword_skin3.xml",
    image = "stella_sword_skin3",
    build = "stella_sword_skin3",
    bank = "stella_sword_skin3",
    anim = "idle",
    basebuild = "stella_sword",
    basebank = "stella_sword",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_sword_skin3"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_sword")
        inst.AnimState:SetBuild("stella_sword")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
    checkfn = function(i, name)
        return STELLA_CHECKSKIN("stella_sword_skin3")
    end,
})



MakeItemSkin("stella_knife", "stella_knife_skin2", {
    name = '临渊',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_sword_skin2.xml",
    image = "stella_sword_skin2",
    build = "stella_sword_skin2",
    bank = "stella_sword_skin2",
    anim = "idle",
    basebuild = "stella_knife",
    basebank = "stella_knife",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_sword_skin2"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_knife")
        inst.AnimState:SetBuild("stella_knife")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})

MakeItemSkin("stella_knife", "stella_knife_skin3", {
    name = '灼炎神刃',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_sword_skin3.xml",
    image = "stella_sword_skin3",
    build = "stella_sword_skin3",
    bank = "stella_sword_skin3",
    anim = "idle",
    basebuild = "stella_knife",
    basebank = "stella_knife",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_sword_skin3"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_knife")
        inst.AnimState:SetBuild("stella_knife")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})


--四个武器
MakeItemSkin("stella_sword2", "stella_swords_skin2", {
    name = '临渊',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_sword_skin2.xml",
    image = "stella_sword_skin2",
    build = "stella_sword_skin2",
    bank = "stella_sword_skin2",
    anim = "idle",
    basebuild = "stella_sword2",
    basebank = "stella_sword2",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_sword_skin2"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_sword2")
        inst.AnimState:SetBuild("stella_sword2")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})


MakeItemSkin("stella_sword3", "stella_swords_skin3", {
    name = '灼炎神刃',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_sword_skin3.xml",
    image = "stella_sword_skin3",
    build = "stella_sword_skin3",
    bank = "stella_sword_skin3",
    anim = "idle",
    basebuild = "stella_sword3",
    basebank = "stella_sword3",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_sword_skin3"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_sword3")
        inst.AnimState:SetBuild("stella_sword3")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})



MakeItemSkin("dragonflyfurnace", "stella_dragonflyfurnace_skin1", {
    name = '香炉',
    rarity = "典雅",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_xianglu.xml",
    image = "stella_xianglu",
    build = "stella_xianglu",
    bank = "stella_xianglu",
    anim = "idle",
    basebuild = "dragonfly_furnace",
    basebank = "dragonfly_furnace",
    baseanim = "hi",
    init_fn = function(inst)
        inst["pifu"] = "stella_xianglu"
        inst:DoTaskInTime(0, function()
            inst.AnimState:PlayAnimation("idle", true)
        end)
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("dragonfly_furnace")
        inst.AnimState:SetBuild("dragonfly_furnace")
        inst.AnimState:PlayAnimation("hi")
        inst["pifu"] = nil
    end,
})













MakeItemSkin("stella_cat_entity_2", "stella_cat_skin2", {
    name = '皓月',
    rarity = "可爱",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_cat_skin2.xml",
    image = "stella_cat_skin2",
    build = "stella_cat_skin2",
    bank = "stella_cat_skin2",
    anim = "idle",
    basebuild = "stella_chester_skin1",
    basebank = "stella_chester_skin1",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_cat_skin2"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester_skin1")
        inst.AnimState:SetBuild("stella_chester_skin1")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})
MakeItemSkin("stella_cat_entity", "stella_cat_skin2", {
    name = '皓月',
    rarity = "可爱",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_cat_skin2.xml",
    image = "stella_cat_skin2",
    build = "stella_cat_skin2",
    bank = "stella_cat_skin2",
    anim = "idle",
    basebuild = "stella_chester_skin1",
    basebank = "stella_chester_skin1",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_cat_skin2"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester_skin1")
        inst.AnimState:SetBuild("stella_chester_skin1")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})

MakeItemSkin("stella_cat_item", "stella_cat_skin2", {
    name = '皓月',
    rarity = "可爱",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_cat_skin2.xml",
    image = "stella_cat_skin2",
    build = "stella_cat_skin2",
    bank = "stella_cat_skin2",
    anim = "idle",
    basebuild = "stella_chester_skin1",
    basebank = "stella_chester_skin1",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_cat_skin2"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester_skin1")
        inst.AnimState:SetBuild("stella_chester_skin1")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})


MakeItemSkin("stella_cat_entity_2", "stella_cat_skin3", {
    name = '精灵',
    rarity = "可爱",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_cat_skin3.xml",
    image = "stella_cat_skin3",
    build = "stella_cat_skin3",
    bank = "stella_cat_skin3",
    anim = "idle",
    basebuild = "stella_chester_skin1",
    basebank = "stella_chester_skin1",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_cat_skin3"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester_skin1")
        inst.AnimState:SetBuild("stella_chester_skin1")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})
MakeItemSkin("stella_cat_entity", "stella_cat_skin3", {
    name = '精灵',
    rarity = "可爱",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_cat_skin3.xml",
    image = "stella_cat_skin3",
    build = "stella_cat_skin3",
    bank = "stella_cat_skin3",
    anim = "idle",
    basebuild = "stella_chester_skin1",
    basebank = "stella_chester_skin1",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_cat_skin3"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester_skin1")
        inst.AnimState:SetBuild("stella_chester_skin1")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})

MakeItemSkin("stella_cat_item", "stella_cat_skin3", {
    name = '精灵',
    rarity = "可爱",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_cat_skin3.xml",
    image = "stella_cat_skin3",
    build = "stella_cat_skin3",
    bank = "stella_cat_skin3",
    anim = "idle",
    basebuild = "stella_chester_skin1",
    basebank = "stella_chester_skin1",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_cat_skin3"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester_skin1")
        inst.AnimState:SetBuild("stella_chester_skin1")
        inst.AnimState:PlayAnimation("idle")
        inst["pifu"] = nil
    end,
})


MakeItemSkin("stella_backpack", "stella_backpack_skin1", {
    name = '翅膀',
    rarity = "可爱",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_backpack_skin1.xml",
    image = "stella_backpack_skin1",
    build = "stella_backpack_skin1",
    bank = "stella_backpack_skin1",
    anim = "idle",
    basebuild = "stella_backpack",
    basebank = "stella_backpack",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_backpack_skin1"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("backpack1")
        inst.AnimState:SetBuild("stella_backpack")
        inst.AnimState:PlayAnimation("anim")
        inst["pifu"] = nil
    end,
})


MakeItemSkin("stella_backpack", "stella_backpack_skin2", {
    name = '猫猫',
    rarity = "可爱",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_backpack_skin2.xml",
    image = "stella_backpack_skin2",
    build = "stella_backpack_skins2",
    bank = "stella_backpack_skins2",
    anim = "idle",
    basebuild = "stella_backpack",
    basebank = "stella_backpack",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_backpack_skin2"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("backpack1")
        inst.AnimState:SetBuild("stella_backpack")
        inst.AnimState:PlayAnimation("anim")
        inst["pifu"] = nil
    end,
})


MakeItemSkin("stella_backpack", "stella_backpack_skin3", {
    name = '翅膀',
    rarity = "可爱",
    rarityorder = 1,
    raritycorlor = { 1, 0.4, 0.7, 1 },
    atlas = "images/inventoryimages/stella_backpack_skin3.xml",
    image = "stella_backpack_skin3",
    build = "stella_backpack_skins3",
    bank = "stella_backpack_skins3",
    anim = "idle",
    basebuild = "stella_backpack",
    basebank = "stella_backpack",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_backpack_skin3"
        -- if inst.components.stella_container_skin then
        --     inst.components.stella_container_skin:SetSkinName("stella_backpack_skin_1")
        -- end
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("backpack1")
        inst.AnimState:SetBuild("stella_backpack")
        inst.AnimState:PlayAnimation("anim")
        inst["pifu"] = nil
        -- if inst.components.stella_container_skin then
        --     inst.components.stella_container_skin:SetSkinName("normal")
        -- end
    end,
})


MakeItemSkin("stella_chester", "stella_chester_skin3", {
    name = '水晶箱子',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_chester_skin3.xml",
    image = "stella_chester_skin3",
    build = "stella_chester_skin3",
    bank = "stella_chester_skin3",
    anim = 'idle',
    basebuild = "stella_chester",
    basebank = "stella_chester",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_chester_skin3"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_chester")
        inst.AnimState:SetBuild("stella_chester")
        inst.AnimState:PlayAnimation("idle", true)
        inst["pifu"] = nil
    end,
})

MakeItemSkin("stella_icebox", "stella_icebox_skin_1", {
    name = '水晶箱子',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_icebox_skin_1.xml",
    image = "stella_icebox_skin_1",
    build = "stella_icebox_skin_1",
    bank = "stella_icebox_skin_1",
    anim = 'idle',
    basebuild = "stella_icebox",
    basebank = "stella_icebox",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "stella_icebox_skin_1"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_icebox")
        inst.AnimState:SetBuild("stella_icebox")
        inst.AnimState:PlayAnimation("idle", true)
        inst["pifu"] = nil
    end,
})



MakeItemSkin("stella_fork", "stella_fork_skin_1", {
    name = '童话',
    rarity = "绚丽",
    rarityorder = 1,
    raritycorlor = { 0.3, 0.5, 1, 1 },
    atlas = "images/inventoryimages/stella_fork_skin_1.xml",
    image = "stella_fork_skin_1",
    build = "stella_fork_skin_1",
    bank = "stella_fork_skin_1",
    anim = 'idle',
    basebuild = "stella_fork",
    basebank = "stella_fork",
    baseanim = "idle",
    init_fn = function(inst)
        inst["pifu"] = "swap_stella_fork_skin_1"
    end,
    clear_fn = function(inst)
        inst.AnimState:SetBank("stella_fork")
        inst.AnimState:SetBuild("stella_fork")
        inst.AnimState:PlayAnimation("idle", true)
        inst["pifu"] = nil
    end,
})
