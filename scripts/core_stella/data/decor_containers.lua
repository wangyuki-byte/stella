-- Shared by mastersim AND clients. No client widgets are required here.
-- Each storage/table prefab has its own panel, its own real 64px slot atlas and
-- its own layout. Loaded on every peer so container widgets and the server's
-- authoritative container both see the same definitions.
local containers = require("containers")
local M = { atlas_root = "images/stella_decor_ui/", styles = {}, order = {} }
local rows = {
    -- suffix, current catalog name, silhouette, layout, capacity, source width, height
    {"lotus_orb_cabinet", "莲瓣抱珠柜", "lotus", "grid3", 9, 512, 512},
    {"begonia_wardrobe", "海棠圆角衣橱", "arched_wardrobe", "hanging9", 9, 512, 512},
    {"herb_apothecary", "九格药香柜", "apothecary", "grid3", 9, 512, 512},
    {"cloud_sewing_chest", "云匣绣线柜", "sewing", "sewing9", 9, 640, 512},
    {"bamboo_sachet_trunk", "竹编香囊箱", "bamboo_trunk", "trunk9", 9, 640, 512},
    {"jade_lute_case", "玉扣琴囊柜", "lute", "lute9", 9, 640, 512},
    {"butterfly_vanity_chest", "蝶翅妆奁柜", "butterfly", "vanity9", 9, 640, 512},
    {"lotus_tea_cupboard", "莲叶茶器柜", "tea_leaf", "tea9", 9, 512, 512},
    {"silk_scroll_cabinet", "绫罗卷轴柜", "scroll", "scroll9", 9, 512, 512},
    {"peach_grain_bin", "福桃粮囤", "peach_bin", "grid3", 9, 512, 512},
    {"oval_guest_vanity", "圆镜客房梳妆台", "oval_vanity", "oval_vanity9", 9, 640, 512},
    {"cedar_guest_wardrobe", "香杉挂衣柜", "flat_wardrobe", "wardrobe12", 12, 512, 512},
    {"lattice_wine_rack", "菱格藏酒架", "wine", "wine12", 12, 640, 512},
    {"brass_travel_chest", "金角远行箱", "travel", "trunk9", 9, 640, 512},
    {"linen_drawer_chest", "净绢五斗柜", "linen", "drawer12", 12, 512, 512},
    {"tea_leaf_urn_cabinet", "香茗陶罐柜", "urn", "urn16", 16, 640, 512},
    {"fabric_bolt_shelf", "横轴绸匹架", "fabric", "fabric16", 16, 640, 512},
    {"pantry_larder", "透纱备膳柜", "pantry", "grid4", 16, 512, 512},
    {"winding_cup_table", "曲水流杯案", "winding_table", "table4curve", 4, 640, 512, true},
    {"cloud_eight_immortals_table", "云肩八仙桌", "square_table", "table4square", 4, 512, 512, true},
    {"painted_fan_desk", "画扇书案", "fan_table", "table4line", 4, 640, 512, true},
    {"moon_zither_table", "琴弦抚月案", "zither_table", "table2line", 2, 640, 512, true},
    {"peony_banquet_table", "牡丹圆宴桌", "round_table", "table4diamond", 4, 512, 512, true},
    {"shared_feast_table", "长席共食案", "long_table", "table4line", 4, 640, 512, true},
    {"guest_bedside_table", "枕边小方几", "bedside_table", "table2vertical", 2, 512, 512, true},
    {"halfmoon_tea_table", "半月品茗几", "halfmoon_table", "table2line", 2, 640, 512, true},
}
local function Layout(capacity,tabletop)
    local cols=capacity==9 and 3 or capacity==12 and 4 or capacity==16 and 4 or 2
    local rows=math.ceil(capacity/cols)
    local points={}
    for i=0,capacity-1 do
        points[#points+1]=Vector3((i%cols-(cols-1)/2)*74,((rows-1)/2-math.floor(i/cols))*74,0)
    end
    return points
end
local function ItemTest(container, item)
    if not item or item:HasTag("irreplaceable") or item:HasTag("heavy")
        or item:HasTag("oversized") or item:HasTag("fire")
        or (item.components and item.components.burnable and item.components.burnable:IsBurning()) then return false end
    if container.widget and container.widget.stella_tabletop and (item:HasTag("smallcreature")
        or item:HasTag("alive") or item:HasTag("livingitem") or item.brain ~= nil or item.sg ~= nil) then return false end
    return (item.replica and item.replica.inventoryitem ~= nil)
        or (item.components and item.components.inventoryitem ~= nil)
end
for _, r in ipairs(rows) do
    local prefab = "stella_decor_" .. r[1]
    local style = { prefab = prefab, title = r[2], shape = r[3], layout = r[4], capacity = r[5],
        width = r[6], height = r[7], tabletop = r[8] == true }
    style.width=512;style.height=style.tabletop and 320 or 512
    style.title_y=46;style.title_size=24;style.title_width=344
    style.footer_y=style.height-42;style.footer_size=18;style.footer_width=360;style.footer_x=0
    style.slot_area={64,78,448,style.height-72};style.slot_sample={256,style.height/2}
    local slotpos=Layout(style.capacity,style.tabletop)
    assert(#slotpos == style.capacity, prefab .. " capacity/layout mismatch")
    local widget = { slotpos = slotpos, slotbg = {}, pos = Vector3(0, 160, 0), side_align_tip = 0,
        bgatlas = M.atlas_root .. prefab .. "_panel.xml", bgimage = prefab .. "_panel.tex",
        stella_decor_ui = true, stella_title = style.title, stella_shape = style.shape,
        stella_width = style.width, stella_height = style.height, stella_tabletop = style.tabletop,
        stella_title_y = style.title_y, stella_title_size = style.title_size, stella_title_width = style.title_width,
        stella_footer_y = style.footer_y, stella_footer_size = style.footer_size,
        stella_footer_x = style.footer_x, stella_footer_width = style.footer_width }
    for i = 1, #slotpos do
        widget.slotbg[i] = { atlas = M.atlas_root .. prefab .. "_slot.xml", image = prefab .. "_slot.tex" }
    end
    containers.params[prefab] = { widget = widget, type = "chest", acceptsstacks = true,
        openlimit = 1, itemtestfn = ItemTest }
    containers.MAXITEMSLOTS = math.max(containers.MAXITEMSLOTS, #slotpos)
    M.styles[prefab] = style
    M.order[#M.order + 1] = prefab
end
return M
