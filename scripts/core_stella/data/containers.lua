---@diagnostic disable: lowercase-global, undefined-global, trailing-space
---@type data_containerUI
local params = {}
params.stella_backpack = {
    widget = {
        animbank = "ui_krampusbag_2x8",
        animbuild = "stella_backpack_ui",
        slotpos = {},
        slotbg = {},
        buttoninfo = {
            text = '整理',
            position = Vector3(-85, 260, 0),
            fn = function(container_inst, doer)
                SendModRPCToServer(MOD_RPC["stella_chester"]["put_items"], container_inst)
            end
        },
        pos = Vector3(-50, -120, 0),
        dragtype_drag = 'stella_backpack',
        unique = 'stella_backpack',
        enable_Page = true,
        page_grid_num = 16,
        max_page = TUNING.MOD_STELLA.backpack_ui,
        page_text_x = -78, --文字
        page_text_y = -380,
        page_btn_spacing = 100,
        page_btn_x = -133, --按钮
        page_btn_y = -385,
        page_btn_x_scale = .7,
        page_btn_y_scale = .7,
        isskin = true,
    },
    stella_backpack_skin_1 = {
        animbank = "stella_backpack_skin_1_ui",
        animbuild = "stella_backpack_skin_1_ui",
        slotpos = {},
        slotbg = {},
        buttoninfo = {
            text = '整理',
            position = Vector3(-125, 430, 0),
            fn = function(container_inst, doer)
                SendModRPCToServer(MOD_RPC["stella_chester"]["put_items"], container_inst)
            end
        },
        pos = Vector3(-50, -120, 0),
        dragtype_drag = 'stella_backpack',
        unique = 'stella_backpack',
        enable_Page = true,
        page_grid_num = 16,
        max_page = 3,
        page_text_x = -120, --文字
        page_text_y = -350,
        page_btn_spacing = 100,
        page_btn_x = -175, --按钮
        page_btn_y = -355,
        page_btn_x_scale = .7,
        page_btn_y_scale = .7,
    },
    stella_backpack_skin_2 = {
        animbank = "stella_backpack_skin_2_ui",
        animbuild = "stella_backpack_skin_2_ui",
        slotpos = {},
        slotbg = {},
        buttoninfo = {
            text = '整理',
            position = Vector3(-125, 430, 0),
            fn = function(container_inst, doer)
                SendModRPCToServer(MOD_RPC["stella_chester"]["put_items"], container_inst)
            end
        },
        pos = Vector3(-50, -120, 0),
        dragtype_drag = 'stella_backpack',
        unique = 'stella_backpack',
        enable_Page = true,
        page_grid_num = 16,
        max_page = 3,
        page_text_x = -120, --文字
        page_text_y = -350,
        page_btn_spacing = 100,
        page_btn_x = -175, --按钮
        page_btn_y = -355,
        page_btn_x_scale = .7,
        page_btn_y_scale = .7,
    },
    type = 'stella_backpack',
    acceptsstacks = true,
    itemtestfn = function()
        return true
    end,
    issidewidget = false,
    openlimit = 1,
}

-- 2x8
local slot_w = 75
local slot_h = 75
local start_x = -37.5
local start_y = 262.5

local offset_x = -85
local offset_y = -57

for page = 1, params.stella_backpack.widget.max_page do
    for y = 0, 7 do
        for x = 0, 1 do
            table.insert(params.stella_backpack.widget.slotpos,
                Vector3(start_x + slot_w * x + offset_x, start_y - slot_h * y + offset_y, 0))
            table.insert(params.stella_backpack.widget.slotbg, {
                image = "stella_backpack_slot.tex",
                atlas = "images/stella_backpack_slot.xml"
            })
        end
    end
end


-- 2x8
local slot_w = 75
local slot_h = 75
local start_x = -37.5
local start_y = 262.5

local offset_x = -122
local offset_y = 40

for page = 1, params.stella_backpack.stella_backpack_skin_1.max_page do
    for y = 0, 7 do
        for x = 0, 1 do
            local idx = y * 2 + x + 1
            table.insert(params.stella_backpack.stella_backpack_skin_1.slotpos,
                Vector3(start_x + slot_w * x + offset_x, start_y - slot_h * y + offset_y, 0))
            if x == 0 then
                -- 左边10格
                table.insert(params.stella_backpack.stella_backpack_skin_1.slotbg, {
                    image = "stella_backpack_skin_1_slot.tex",
                    atlas = "images/inventoryimages/stella_backpack_skin_1_slot.xml"
                })
            else
                -- 右边10格
                table.insert(params.stella_backpack.stella_backpack_skin_1.slotbg, {
                    image = "stella_backpack_skin_1_slot_2.tex",
                    atlas = "images/inventoryimages/stella_backpack_skin_1_slot_2.xml"
                })
            end
        end
    end
end


params.stella_sword = {
    widget = {
        animbank = 'ui_alterguardianhat_1x1',
        animbuild = 'ui_alterguardianhat_1x1',
        slotpos = {},
        slotbg = {},
        pos = Vector3(0, 160, 0),
        dragtype_drag = 'stella_sword',
    },
    type = 'stella_sword',
    acceptsstacks = true,
    itemtestfn = function(container, item, slot)
        if item == nil then
            return false
        end
        return true
    end
}

table.insert(params.stella_sword.widget.slotpos, Vector3(-2, 18, 0))


params.stella_bbn =
{
    widget =
    {
        slotpos = {},
        slotbg = {
            { image = "stella_slots.tex", atlas = "images/stella_slots.xml" },
            { image = "stella_slots.tex", atlas = "images/stella_slots.xml" },
            { image = "stella_slots.tex", atlas = "images/stella_slots.xml" },
            { image = "stella_slots.tex", atlas = "images/stella_slots.xml" },
            { image = "stella_slots.tex", atlas = "images/stella_slots.xml" },
            { image = "stella_slots.tex", atlas = "images/stella_slots.xml" },
            { image = "stella_slots.tex", atlas = "images/stella_slots.xml" },
            { image = "stella_slots.tex", atlas = "images/stella_slots.xml" },
            { image = "stella_slots.tex", atlas = "images/stella_slots.xml" },
        },
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        pos = Vector3(200, 300, 0),
        side_align_tip = 160,
        dragtype_drag = 'stella_bbn',
    },
    type = "stella_bbn",
    openlimit = 1,
    itemtestfn = function(container, item, slot)
        return true
    end,
}

for y = 2, 0, -1 do
    for x = 0, 2 do
        table.insert(params.stella_bbn.widget.slotpos, Vector3(80 * x - 80 * 2 + 80, 80 * y - 80 * 2 + 80, 0))
    end
end


-- 5x5箱子，支持5页
params.stella_chester = {
    widget = {
        animbank = "stella_chester_ui",
        animbuild = "stella_chester_ui",
        slotpos = {},
        slotbg = {},
        pos = Vector3(-80, -120, 0),
        side_align_tip = 160,
        buttoninfo = {
            text = '整理',
            position = Vector3(-20, 220, 0),
            fn = function(container_inst, doer)
                SendModRPCToServer(MOD_RPC["stella_chester"]["put_items"], container_inst)
            end
        },
        dragtype_drag = 'stella_chester',
        unique = 'stella_chester',
        enable_Page = true,     -- 开启翻页
        page_grid_num = 25,     -- 每页25格
        max_page = 5,           -- 5页
        page_text_x = -20,      -- 文字x坐标（自动计算，居中偏左）
        page_text_y = -220,     -- 文字y坐标（自动计算，底部偏下）
        page_btn_spacing = 150, -- 按钮间距
        page_btn_x = -100,      -- 按钮x坐标（自动计算，左侧）
        page_btn_y = -220,      -- 按钮y坐标（自动计算，底部偏下）
        page_btn_x_scale = .7,
        page_btn_y_scale = .7,
        isskin = true,
    },

    stella_chester_skin1 = {
        animbank = "stella_chester_skin1_ui",
        animbuild = "stella_chester_skin1_ui",
        slotpos = {},
        slotbg = {},
        pos = Vector3(-80, -120, 0),
        side_align_tip = 160,
        buttoninfo = {
            text = '整理',
            position = Vector3(-10, 230, 0),
            fn = function(container_inst, doer)
                SendModRPCToServer(MOD_RPC["stella_chester"]["put_items"], container_inst)
            end
        },
        dragtype_drag = 'stella_icebox',
        unique = 'stella_icebox',
        enable_Page = true,     -- 开启翻页
        page_grid_num = 25,     -- 每页25格
        max_page = 5,           -- 5页
        page_text_x = 0,        -- 文字x坐标
        page_text_y = -210,     -- 文字y坐标
        page_btn_spacing = 150, -- 按钮间距
        page_btn_x = -85,       -- 按钮x坐标
        page_btn_y = -215,      -- 按钮y坐标
        page_btn_x_scale = .7,
        page_btn_y_scale = .7,
    },


    type = 'chest',
    acceptsstacks = true,
    itemtestfn = function() return true end,
    issidewidget = false,
    -- openlimit = 1,
}

local chest_slot_offset_x = -23
local chest_slot_offset_y = 0

for page = 1, params.stella_chester.widget.max_page do
    for y = 0, 4 do
        for x = 0, 4 do
            table.insert(params.stella_chester.widget.slotpos,
                Vector3(80 * x - 160 + chest_slot_offset_x,
                    80 * (4 - y) - 160 + chest_slot_offset_y, 0))
            table.insert(params.stella_chester.widget.slotbg, {
                image = "stella_chester_slot.tex",
                atlas = "images/stella_chester_slot.xml"
            })
        end
    end
end


local chest_slot_offset_x1 = -10
local chest_slot_offset_y1 = 10

for page = 1, params.stella_chester.stella_chester_skin1.max_page do
    for y = 0, 4 do
        for x = 0, 4 do
            table.insert(params.stella_chester.stella_chester_skin1.slotpos,
                Vector3(80 * x - 160 + chest_slot_offset_x1,
                    80 * (4 - y) - 160 + chest_slot_offset_y1, 0))
            table.insert(params.stella_chester.stella_chester_skin1.slotbg, {
                image = "stella_chester_skin1_slot.tex",
                atlas = "images/stella_chester_skin1_slot.xml"
            })
        end
    end
end



-- 5x5冰箱，支持5页
params.stella_icebox = {
    widget = {
        animbank = "stella_icebox_ui",
        animbuild = "stella_icebox_ui",
        slotpos = {},
        slotbg = {},
        pos = Vector3(-80, -120, 0),
        buttoninfo = {
            text = '整理',
            position = Vector3(10, 210, 0),
            fn = function(container_inst, doer)
                SendModRPCToServer(MOD_RPC["stella_chester"]["put_items"], container_inst)
            end
        },
        side_align_tip = 160,
        dragtype_drag = 'stella_icebox',
        unique = 'stella_icebox',
        enable_Page = true,     -- 开启翻页
        page_grid_num = 25,     -- 每页25格
        max_page = 5,           -- 5页
        page_text_x = 15,       -- 文字x坐标
        page_text_y = -230,     -- 文字y坐标
        page_btn_spacing = 150, -- 按钮间距
        page_btn_x = -60,       -- 按钮x坐标
        page_btn_y = -230,      -- 按钮y坐标
        page_btn_x_scale = .7,
        page_btn_y_scale = .7,
    },
    type = 'chest',
    acceptsstacks = true,
    itemtestfn = function() return true end,
    issidewidget = false,
    -- openlimit = 1,
}

local fridge_slot_offset_x = 12
local fridge_slot_offset_y = -12

for page = 1, params.stella_icebox.widget.max_page do
    for y = 0, 4 do
        for x = 0, 4 do
            table.insert(params.stella_icebox.widget.slotpos,
                Vector3(80 * x - 160 + fridge_slot_offset_x,
                    80 * (4 - y) - 160 + fridge_slot_offset_y, 0))
            table.insert(params.stella_icebox.widget.slotbg, {
                image = "stella_icebox_slot.tex",
                atlas = "images/stella_icebox_slot.xml"
            })
        end
    end
end


--漂浮猫猫
params.stella_cat = {
    widget = {
        animbank = "stella_chester_skin1_ui",
        animbuild = "stella_chester_skin1_ui",
        slotpos = {},
        slotbg = {},
        pos = Vector3(-80, -120, 0),
        side_align_tip = 160,
        dragtype_drag = 'stella_cat',
        unique = 'stella_cat',
        buttoninfo = {
            text = '整理',
            position = Vector3(-10, 230, 0),
            fn = function(container_inst, doer)
                SendModRPCToServer(MOD_RPC["stella_chester"]["put_items"], container_inst)
            end
        },
    },
    type = 'chest',
    acceptsstacks = true,
    itemtestfn = function() return true end,
    issidewidget = false,
}

local chest_slot_offset_x2 = -10
local chest_slot_offset_y2 = 10

for y = 0, 4 do
    for x = 0, 4 do
        table.insert(params.stella_cat.widget.slotpos,
            Vector3(80 * x - 160 + chest_slot_offset_x2,
                80 * (4 - y) - 160 + chest_slot_offset_y2, 0))
        table.insert(params.stella_cat.widget.slotbg, {
            image = "stella_chester_skin1_slot.tex",
            atlas = "images/stella_chester_skin1_slot.xml"
        })
    end
end

--灯
params.stella_light = {
    widget = {
        animbank = 'ui_alterguardianhat_1x1',
        animbuild = 'ui_alterguardianhat_1x1',
        slotpos = {},
        slotbg = {},
        pos = Vector3(0, 160, 0),
        dragtype_drag = 'stella_light',
    },
    type = 'stella_light',
    acceptsstacks = false,
    itemtestfn = function(container, item, slot)
        if item == nil then
            return false
        end
        return true
    end
}

table.insert(params.stella_light.widget.slotpos, Vector3(-2, 18, 0))




params.stella_trash_can = {
    widget = {
        animbank = "stella_chester_skin1_ui",
        animbuild = "stella_chester_skin1_ui",
        slotpos = {},
        slotbg = {},
        pos = Vector3(-80, -120, 0),
        side_align_tip = 160,
        buttoninfo = {
            text = '销毁',
            position = Vector3(-10, 230, 0),
            fn = function(container_inst, doer)
                SendModRPCToServer(MOD_RPC["stella_trash_can"]["destroy_items"], container_inst)
            end
        },
        dragtype_drag = 'stella_trash_can',
        unique = 'stella_trash_can',
    },
    type = 'chest',
    acceptsstacks = true,
    itemtestfn = function() return true end,
    issidewidget = false,
}

local chest_slot_offset_x1 = -10
local chest_slot_offset_y1 = 10
for y = 0, 4 do
    for x = 0, 4 do
        table.insert(params.stella_trash_can.widget.slotpos,
            Vector3(80 * x - 160 + chest_slot_offset_x1,
                80 * (4 - y) - 160 + chest_slot_offset_y1, 0))
        table.insert(params.stella_trash_can.widget.slotbg, {
            image = "stella_chester_skin1_slot.tex",
            atlas = "images/stella_chester_skin1_slot.xml"
        })
    end
end


params.stella_woodcan = {
    widget = {
        animbank = "stella_chester_skin1_ui",
        animbuild = "stella_chester_skin1_ui",
        slotpos = {},
        slotbg = {},
        pos = Vector3(-80, -120, 0),
        side_align_tip = 160,
        dragtype_drag = 'stella_woodcan',
        unique = 'stella_woodcan',
        buttoninfo = {
            text = '整理',
            position = Vector3(-10, 230, 0),
            fn = function(container_inst, doer)
                SendModRPCToServer(MOD_RPC["stella_chester"]["put_items"], container_inst)
            end
        },
        enable_Page = true,     -- 开启翻页
        page_grid_num = 25,     -- 每页25格
        max_page = 5,           -- 5页
        page_text_x = 0,        -- 文字x坐标
        page_text_y = -210,     -- 文字y坐标
        page_btn_spacing = 150, -- 按钮间距
        page_btn_x = -85,       -- 按钮x坐标
        page_btn_y = -215,      -- 按钮y坐标
        page_btn_x_scale = .7,
        page_btn_y_scale = .7,
    },
    type = 'chest',
    acceptsstacks = true,
    itemtestfn = function() return true end,
    issidewidget = false,
}

local chest_slot_offset_x1 = -10
local chest_slot_offset_y1 = 10
for page = 1, params.stella_woodcan.widget.max_page do
    for y = 0, 4 do
        for x = 0, 4 do
            table.insert(params.stella_woodcan.widget.slotpos,
                Vector3(80 * x - 160 + chest_slot_offset_x1,
                    80 * (4 - y) - 160 + chest_slot_offset_y1, 0))
            table.insert(params.stella_woodcan.widget.slotbg, {
                image = "stella_chester_skin1_slot.tex",
                atlas = "images/stella_chester_skin1_slot.xml"
            })
        end
    end
end


return params
