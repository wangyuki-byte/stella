---@diagnostic disable: lowercase-global, undefined-global, trailing-space

GLOBAL.setmetatable(env, { __index = function(t, k) return GLOBAL.rawget(GLOBAL, k) end })

---@type string
local modid = 'stella'

---@type LAN_TOOL_COORDS
COORDS_stella = require('core_' .. modid .. '/utils/coords')
---@type LAN_TOOL_SUGARS
SUGAR_stella = require('core_' .. modid .. '/utils/sugar')

rawset(GLOBAL, 'COORDS_stella', COORDS_stella)
rawset(GLOBAL, 'SUGAR_stella', SUGAR_stella)


PrefabFiles = {
	'stella_talent_items',
	'stella_talent_fx',
	'stella_module_buffs',
	'stella_module_dishes',
	'stella_module_particle',
	'stella_sword',
	'stella_backpack',
	'stella_magic',
	'stella_potion',
	'stella_staff',
	'stella_card',
	'stella_box',
	'stella_amulet',
	'stella_key',
	'stella_hammer',
	'stella_gem',
	'stella_paper',
	'stella_package',
	'stella_turret',
	'stella_turret_fx',
	'stella_tp',
	'stella_pertal',
	'stella_tigershark',
	'stella_tigershark_shadow',
	'stella_sharkitten',
	'stella_hourglass',
	'stella_hat',
	'stella_swords',
	'stella_bbn',
	'stella_gezhixing_sword',
	'stella_gezhixing_bow',
	'stella_arrow',
	'stella_cloths',
	'stella_nongsuo',
	'stella_kuorong',
	'stella_cookpot',
	'stella_icebox',
	'stella_chester',
	'stella_duorou',
	'stella_coffee',
	'stella_coffee_fruit',
	'stella_orange',
	'stella_maodian',
	'stella_book',
	'stella_wisteria',
	'stella_plant',
	'stella_crater_pool',
	'stella_cat',
	'stella_light',
	"stella_travelable_classified",
	'stella_hat2',
	'stella_jinghua',
	'stella_butterfly_fx',
	'stella_hat_fx',
	'stella_xingyuan_armor',
	'stella_armor',
	'stella_kuang',
	'stella_xinghuishi',
	'stella_magictool',
	-- 'stella_npc',
	'stella_knife',
	'stella_fork',
	'stella_trash_can',
	'stella_woodcan',
	'stella_libao',
	'stella_rose',
	'stella_book_2',
	'stella_gun',
	'stella_gun_fx',
	'stella_alchemy_machine',
	'stella_flower_house',
	'stella_backpack_fx',
	'stella_xingli',
	'stella_abc',
	'stella_chair',
	'stella_flamethrower_fx',
	'stella_mutated_fx',
	'stella_flamethrower_fx_2',
	'stella_mutated_fx_2',
	'stella_feizhen',
	'stella_magic_stone',
	'stella_shadowmeteor',
	'stella_god',
	-- 'mlpile',
	'stella_hatskin_fx',
	'stella_house',
	'stella_house_room',
	'stella_house_door',
	'stella_house_decor',
	'stella_house_barrier',
	'stella_house_panel',
	'stella_task_skip_card',
}
---@type asset[]
Assets = {
	Asset("ATLAS", "images/stella_house/room_parlour.xml"),
	Asset("IMAGE", "images/stella_house/room_parlour.tex"),
	Asset("ATLAS", "images/stella_house/room_bedroom.xml"),
	Asset("IMAGE", "images/stella_house/room_bedroom.tex"),
	Asset("ATLAS", "images/stella_house/room_kitchen.xml"),
	Asset("IMAGE", "images/stella_house/room_kitchen.tex"),
	Asset("ATLAS", "images/stella_house/room_garden.xml"),
	Asset("IMAGE", "images/stella_house/room_garden.tex"),
	Asset("ATLAS", "images/stella_house/room_storage.xml"),
	Asset("IMAGE", "images/stella_house/room_storage.tex"),
	Asset("ATLAS", "images/stella_house/room_laboratory.xml"),
	Asset("IMAGE", "images/stella_house/room_laboratory.tex"),
	Asset("ATLAS", "images/stella_house/room_library.xml"),
	Asset("IMAGE", "images/stella_house/room_library.tex"),
	Asset("ATLAS", "images/stella_house/room_exit.xml"),
	Asset("IMAGE", "images/stella_house/room_exit.tex"),
	Asset("ATLAS", "images/stella_house/house_navigation_bg.xml"),
	Asset("IMAGE", "images/stella_house/house_navigation_bg.tex"),
	Asset("ATLAS", "images/stella_house/house_card_frame.xml"),
	Asset("IMAGE", "images/stella_house/house_card_frame.tex"),
	Asset("ATLAS", "images/stella_house/house_item_slot.xml"),
	Asset("IMAGE", "images/stella_house/house_item_slot.tex"),
	Asset("ATLAS", "images/stella_house/house_storage_frame.xml"),
	Asset("IMAGE", "images/stella_house/house_storage_frame.tex"),
	Asset("ATLAS", "images/journal/book.xml"),
	Asset("IMAGE", "images/journal/book.tex"),
	Asset("ATLAS", "images/journal/panels.xml"),
	Asset("IMAGE", "images/journal/panels.tex"),
	Asset("ATLAS", "images/journal/ui.xml"),
	Asset("IMAGE", "images/journal/ui.tex"),


	-- 星璃常驻的暗影着色器 (源码 scripts/shader/stella_aurora.vs/.ps, 重编译命令见文件头)
	-- Asset("SHADER", "scripts/shader/stella_aurora.ksh"),

	-- 跳进传送门那 4 秒盖屏幕用的隧道效果 (源码 scripts/shader/stella_portal_travel.vs/.ps)
	-- Asset("SHADER", "scripts/shader/stella_portal_travel.ksh"),

	-- Asset("SHADER", "scripts/shader/stella_shader1.ksh"),
	-- Asset("SHADER", "scripts/shader/i2song.ksh"),

	Asset("ATLAS", "images/inventoryimages/stella_cactus.xml"),
	Asset("ATLAS", "images/inventoryimages/stella_ancientaltar.xml"),
	Asset("ATLAS", "images/inventoryimages/stella_stafflight.xml"),
	Asset("ATLAS", "images/inventoryimages/stella_staffcoldlight.xml"),

	Asset("ANIM", "anim/shot.zip"),
	Asset("ATLAS", "images/inventoryimages/stella_corelia.xml"),

	Asset("ANIM", "anim/player_actions_roll.zip"),
	Asset("ANIM", "anim/inventory_fx_stella.zip"),

	Asset("ANIM", "anim/stella_backpack_ui.zip"),
	Asset("ANIM", "anim/stella_chester_ui.zip"),
	Asset("ANIM", "anim/stella_chester_skin1_ui.zip"),
	Asset("ANIM", "anim/stella_icebox_ui.zip"),
	Asset("ANIM", "anim/stella_backpack_skin_1_ui.zip"),
	Asset("ANIM", "anim/stella_backpack_skin_2_ui.zip"),
	Asset("ANIM", "anim/ui_board_5x3.zip"),
	Asset("ANIM", "anim/stella_xianglu.zip"),
	Asset("ANIM", "anim/player_pistol.zip"), --手枪射击动作

	Asset("ATLAS", "images/stella_backpack_slot.xml"),
	Asset("ATLAS", "images/stella_chester_slot.xml"),
	Asset("ATLAS", "images/stella_chester_skin1_slot.xml"),
	Asset("ATLAS", "images/stella_icebox_slot.xml"),
	Asset("ATLAS", "images/stella_slots.xml"),
	Asset("ATLAS", "images/stella_cat_ui.xml"),
	Asset("ATLAS", "images/inventoryimages/stella_backpack_skin_1_slot.xml"),
	Asset("ATLAS", "images/inventoryimages/stella_backpack_skin_1_slot_2.xml"),


	Asset("ATLAS", "images/inventoryimages/turf_stella_pink.xml"),
	Asset("ATLAS", "images/inventoryimages/turf_stella_blue.xml"),
	Asset("ATLAS", "images/inventoryimages/turf_stella_blue2.xml"),
	Asset("ATLAS", "images/inventoryimages/turf_stella_green.xml"),
	Asset("ATLAS", "images/inventoryimages/turf_stella_orange.xml"),
	Asset("ATLAS", "images/inventoryimages/turf_stella_purple.xml"),
	Asset("ATLAS", "images/inventoryimages/turf_stella_xingkong.xml"),
	Asset("ATLAS", "images/inventoryimages/turf_stella_xunyicao.xml"),
	Asset("ATLAS", "images/inventoryimages/stella_xianglu.xml"),

	Asset("ANIM", "anim/stella_pink.zip"),
	Asset("ANIM", "anim/stella_blue.zip"),
	Asset("ANIM", "anim/stella_blue2.zip"),
	Asset("ANIM", "anim/stella_green.zip"),
	Asset("ANIM", "anim/stella_orange.zip"),
	Asset("ANIM", "anim/stella_purple.zip"),
	Asset("ANIM", "anim/wanyuan_turf.zip"), --你缘的地皮包

	--轮盘施法
	Asset("ATLAS", "images/wheel/stella_flower.xml"),
	Asset("ATLAS", "images/wheel/stella_areapick.xml"),
	Asset("ATLAS", "images/wheel/stella_teamclear.xml"),
	Asset("ATLAS", "images/wheel/stella_areasleep.xml"),

	--人物自带的轮盘
	Asset("ANIM", "anim/stella_magic_spell.zip"),
	Asset("ATLAS", "images/wheel/stella_star_flame.xml"),
	Asset("ATLAS", "images/wheel/stella_magicrock.xml"),
	Asset("ATLAS", "images/wheel/stella_meteor.xml"),
	Asset("ATLAS", "images/wheel/stella_talent_starfall.xml"),

	--表情包
	Asset("ATLAS", "images/stamps/stella_stamps.xml"),
	--科技站
	Asset("ATLAS", "images/stella_alchemy_machine.xml"),
	Asset("ATLAS", "images/techtree/stella_flower_house.xml"),

	Asset("ATLAS", "images/load_ui/stella_load_menu.xml"),

	--星璃图鉴 (scripts/widget/stella_wiki.lua)：原版烹饪指南的贴图 + 书本按钮图标
	Asset("ATLAS", "images/quagmire_recipebook.xml"),
	Asset("ATLAS", "images/inventoryimages1.xml")
}

PreloadAssets = {
	Asset("ATLAS", "images/load_ui/stella_load_menu.xml")
}

if Settings.loading_screen_keys ~= nil then
	table.insert(Settings.loading_screen_keys, "stella_load_2")
end
table.insert(Assets, Asset("ATLAS", "images/load_ui/stella_load_2.xml"))
table.insert(Assets, Asset("IMAGE", "images/load_ui/stella_load_2.tex"))
table.insert(PreloadAssets, Asset("ATLAS", "images/load_ui/stella_load_2.xml"))
table.insert(PreloadAssets, Asset("IMAGE", "images/load_ui/stella_load_2.tex"))

ReloadPreloadAssets()

--注册材料图标
local inventory_icons = {
	"stella_task_skip_card",
	"stella_corelia",
	"stella_gem1",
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
	'stella_cat_skin2',
	'stella_gun',
	'stella_bbn',
	'dapao',
	'fx_hamigua_seeds',
	'fx_stella_orange',
	'fx_stella_orange_cooked',
	'fx_stella_orange_oversized',
	'fx_stella_orange_seeds',
	'fx_stella_orange_seeds_cooked',
	'nagisa_gun',
	'nagisa_sword',
	'stella_abc',
	'stella_amulet',
	'stella_ancientaltar',
	'stella_armor',
	'stella_autumn',
	'stella_backpack',
	'stella_backpack_skin1',
	'stella_backpack_skin2',
	'stella_backpack_skin3',
	'stella_backpack_skin_1_slot',
	'stella_backpack_skin_1_slot_2',
	'stella_backpack_ui',
	'stella_bbn',
	'stella_berrybush',
	'stella_book',
	'stella_box',
	'stella_buildmagic',
	'stella_cactus',
	'stella_card',
	'stella_cat_skin2',
	'stella_cat_skin3',
	'stella_cc_coffee',
	'stella_chester',
	'stella_chester_skin3',
	'stella_chocolate',
	'stella_cloth',
	'stella_coffee',
	'stella_coffee_fruit',
	'stella_coffee_ground',
	'stella_convertmagic',
	'stella_cookpot',
	'stella_corelia',
	'stella_crater_pool',
	'stella_cupcake',
	'stella_dabao',
	'stella_day',
	'stella_duorou',
	'stella_fengren',
	'stella_fertilizer',
	'stella_flower_1',
	'stella_flower_2',
	'stella_flower_house',
	'stella_house',
	'stella_fork',
	'stella_fork_skin_1',
	'stella_fullmoon',
	'stella_gem1',
	'stella_gem3',
	'stella_gezhixing_bow',
	'stella_gezhixing_sword',
	'stella_grass',
	'stella_gun',
	'stella_hammer',
	'stella_hammer_skin1',
	'stella_hat',
	'stella_hat2',
	'stella_hourglass',
	'stella_icebox',
	'stella_icebox_skin_1',
	'stella_icebox_skin_2',
	'stella_icebox_skin_3',
	'stella_icebox_skin_5',
	'stella_jinghua',
	'stella_juice',
	'stella_key',
	'stella_knife',
	'stella_kuorong',
	'stella_libao',
	'stella_light',
	'stella_miqu',
	'stella_newmoon',
	'stella_night',
	'stella_nongsuo',
	'stella_nuggets',
	'stella_orange_cake',
	'stella_package',
	'stella_paper',
	'stella_pigify',
	'stella_pitmagic',
	'stella_playerhouse_city',
	'stella_potion_copy',
	'stella_potion_eternal_life',
	'stella_potion_float',
	'stella_potion_health',
	'stella_potion_hunger',
	'stella_potion_invisible',
	'stella_potion_lucky',
	'stella_potion_poison',
	'stella_potion_power',
	'stella_potion_speed',
	'stella_potion_starlight',
	'stella_potion_thunder',
	'stella_potion_twist',
	'stella_rain',
	'stella_recovery',
	'stella_rice',
	'stella_rockice',
	'stella_rose',
	'stella_rose_cake',
	'stella_rose_dug',
	'stella_rose_flower',
	'stella_rose_juice',
	'stella_rose_tea',
	'stella_spring',
	'stella_staff',
	'stella_staffcoldlight',
	'stella_stafflight',
	'stella_staff_skin_3',
	'stella_staff_skin_4',
	'stella_summer',
	'stella_summonmagic',
	'stella_sword',
	'stella_sword2',
	'stella_sword3',
	'stella_sword4',
	'stella_sword5',
	'stella_sword_skin2',
	'stella_sword_skin3',
	'stella_temperature',
	'stella_tentacles',
	'stella_tp_scroll',
	'stella_trash_can',
	'stella_twigs',
	'stella_wheat',
	'stella_winter',
	'stella_wisteria',
	'stella_woodcan',
	'stella_xianglu',
	'stella_xinghui',
	'stella_xinghuishi',
	'turf_stella_blue',
	'turf_stella_blue2',
	'turf_stella_green',
	'turf_stella_orange',
	'turf_stella_pink',
	'turf_stella_purple',
	'turf_stella_xingkong',
	'turf_stella_xunyicao',
	'stella_wisteria_skin1',
	'stella_sword5_skin_1',
	'stella_staff_skin_2',
	'stella_icebox_skin_4',
	'stella_hammer_skin_2',
	'stella_chester_skin1',
	'stella_cat_skin1',
	-- 'build_stella_wisteria_skin1',
	-- 'build_stella_sword5_skin_1',
	-- 'build_stella_staff_skin_2',
	-- 'build_stella_icebox_skin_4',
	-- 'build_stella_hammer_skin_2',
	-- 'build_stella_chester_skin1',
	-- 'build_stella_cat_skin1',
}
local tab = {}
for _, name in ipairs(inventory_icons) do
	table.insert(Assets, Asset("ATLAS", "images/inventoryimages/" .. name .. ".xml"))
	table.insert(Assets, Asset("IMAGE", "images/inventoryimages/" .. name .. ".tex"))
	RegisterInventoryItemAtlas("images/inventoryimages/" .. name .. ".xml", name .. ".tex")
	AddMinimapAtlas("images/inventoryimages/" .. name .. ".xml")
	tab[name] = resolvefilepath_soft("images/inventoryimages/" .. name .. ".xml")
end

local inventory_icons_skins = {
	'stella_wisteria_skin1',
	'stella_sword5_skin_1',
	'stella_staff_skin_2',
	'stella_icebox_skin_4',
	'stella_hammer_skin_2',
	'stella_chester_skin1',
	'stella_cat_skin1',
}
for _, name in ipairs(inventory_icons_skins) do
	table.insert(Assets, Asset("ATLAS_BUILD", "images/inventoryimages/" .. name .. ".xml", 256))
end

local DrawingTool = require("components/drawingtool")
local oldGetImageToDraw = DrawingTool.GetImageToDraw
function DrawingTool:GetImageToDraw(target)
	local image, ent, atlas, bgimage, bgatlas = oldGetImageToDraw(self, target)
	if image and tab[image] then
		atlas = tab[image]
	end
	return image, ent, atlas, bgimage, bgatlas
end

modimport('scripts/core_' .. modid .. '/managers/stella_techtree.lua')

local filter_samansha_def = {
	name = "STELLA",
	atlas = "images/inventoryimages/stella_corelia.xml",
	image = "stella_corelia.tex",
}
-- 添加自定义过滤器
AddRecipeFilter(filter_samansha_def, 27)

-- 导入常量表
modimport('scripts/core_' .. modid .. '/data/tuning.lua')

-- 导入mod配置
local mod_info = {
	'lang',
	'autocook',
	'backpack_ui',
	'chester',
	'playerspawn',
	'icebox',
	'buling',
	'copy',
	'pack2',
	'bbn2',
	'island',
	'book',
	'legion',
	'equip',
	'bigandsmall',
	'kaifa',
	'cat_light',
}

for _, v in ipairs(mod_info) do
	TUNING.MOD_STELLA[v] = GetModConfigData('stella_' .. v)
end

--橙子
modimport('scripts/stategraphs/farm_plant_fx_stella_orange.lua')

-- 导入工具
modimport('scripts/core_' .. modid .. '/utils/_register.lua')

-- 导入功能API
modimport('scripts/core_' .. modid .. '/api/_register.lua')

-- 导入语言文件
modimport('scripts/core_' .. modid .. '/languages/' .. TUNING.MOD_STELLA['lang'] .. '.lua')

-- 导入人物
modimport('scripts/data_avatar/data_avatar_stella.lua')

-- 导入调用器
-- modimport('scripts/core_' .. modid .. '/callers/caller_attackperiod.lua')
modimport('scripts/core_' .. modid .. '/callers/caller_badge.lua')
modimport('scripts/core_' .. modid .. '/callers/caller_ca.lua')
modimport('scripts/core_' .. modid .. '/callers/caller_changeactionsg.lua')
modimport('scripts/core_' .. modid .. '/callers/caller_container.lua')
modimport('scripts/core_' .. modid .. '/callers/caller_dish.lua')
modimport('scripts/core_' .. modid .. '/callers/caller_keyhandler.lua')
-- modimport('scripts/core_'..modid..'/callers/caller_onlyusedby.lua')


--导入一下sg
modimport('scripts/stategraphs/dodge.lua')
modimport('scripts/stategraphs/SGdapao.lua')
modimport('scripts/stategraphs/SGstella_tigershark_ground.lua')
modimport('scripts/stategraphs/SGstella_tigershark_water.lua')
modimport('scripts/stategraphs/SGstella_sharkitten.lua')
-- modimport('scripts/stategraphs/SGstella_npc.lua')
modimport('scripts/stategraphs/SGstella_cat.lua')



-- 导入零散功能模块
-- modimport('scripts/core_' .. modid .. '/managers/atk_speed_from_alt.lua') -- alt写的修改攻速模块
modimport('scripts/core_' .. modid .. '/managers/bugfix_aoetargeting.lua') -- 当你使用官方组件来写技能时,貌似会因为没有正确移除 reticule 组件,导致玩家的轮盘施法放不出来,本文件就是用来修复这个bug的
-- modimport('scripts/core_'..modid..'/managers/bugfix_souljump.lua') -- 当你使用官方组件来写武器技能时, 会导致和 小恶魔的灵魂跳跃 冲突, 具体我忘了, 总之这个文件就是用来修复这个bug的
-- modimport('scripts/core_'..modid..'/managers/build_data_transfer.lua') -- 功能(需要填写): 制作物品过程涉及数据传输 (只能传输1件原材料的数据)
-- modimport('scripts/core_'..modid..'/managers/cantequip_whennodurability.lua') -- 功能(无需修改): 本文件用来管理,装备耐久用尽时的逻辑
-- modimport('scripts/core_' .. modid .. '/managers/cd_in_itemtile.lua') -- 功能(无需修改): 在物品栏以数字形式显示的cd
modimport('scripts/core_' .. modid .. '/managers/bleed_layer_in_itemtile.lua') -- 功能(无需修改): 在物品栏以数字形式显示的出血层数
-- modimport('scripts/core_' .. modid .. '/managers/dmg_sys.lua') -- 管理: 用这个文件管理伤害处理吧
-- modimport('scripts/core_'..modid..'/managers/event_hook.lua') -- 功能(需要填写): 勾 event
-- modimport('scripts/core_'..modid..'/managers/invincible.lua') -- 功能(无需修改): 设置无敌的
-- modimport('scripts/core_'..modid..'/managers/is_mod_enabled.lua') -- 功能(无需修改): 判断某个mod有没有开启 的前置
-- modimport('scripts/core_'..modid..'/managers/last_atk_weapon.lua') -- 功能(无需修改): 获取攻击者上次使用的武器
modimport('scripts/core_' .. modid .. '/managers/participate_kill.lua') -- 功能(无需修改): 联合击杀(参与击杀), 判断生物死亡时, 某个玩家有没有贡献伤害(参与战斗)
-- modimport('scripts/core_'..modid..'/managers/quick_announce.lua') -- 功能(需要填写): alt + 左键点击库存物品宣告
-- modimport('scripts/core_' .. modid .. '/managers/sort_recipes.lua')     -- 功能(需要填写): 给配方排序
modimport('scripts/core_stella/managers/trade.lua') -- 功能(无需修改,但需要填写其他地方): 添加通用的交易升级功能
modimport('scripts/core_stella/managers/misc.lua')  -- 杂项
-- modimport('scripts/core_mentor/managers/hovertext.lua') -- 功能(无需修改): 添加悬浮提示

-- 导入UI
modimport('scripts/ui/stella_travelable_screen.lua')
modimport('scripts/ui/stella_wiki.lua')         -- 星璃图鉴：状态栏旁的书本按钮 + 图鉴界面

-- 注册客机组件
local replicable_components = {
	'stella_corelia',
	'stella_sword_lvlup',
	'stella_backpack_lvlup',
	'stella_hat_lvlup',
	'stella_cd_in_itemtile',
	'stella_gezhixing_sword_lvlup',
	'stella_pack',
	'stella_steal',
	'stella_travelable',
	'stella_jinghua',
	'stella_wheel',
	'stella_container_skin',
}
for _, comp in ipairs(replicable_components) do
	AddReplicableComponent(comp)
end

-- 导入钩子 It's my勾
---@type string[]
local files_hook = {
	'stella_book_requests',
	'stella_personalsettings',
	'stella_journal',
	'stella_dailyshop',
	'stella_house_containers',
	'stella_ability',
	'stella_lvlup',
	'stella_magic',
	'stella_friendlydragonfly',
	'stella_getmagic',
	'stella_sword_containers',
	'stella_swords',
	'stella_tp',
	'stella_liandong',
	'stella_attack',
	'stella_container',
	'stella_playerspawn',
	'stella_rpc',
	'stella_cat',
	'stella_ondeath',
	'stella_xinghui',
	'stella_loadscreen',
	-- 'stella_portal_fx',
	'stella_wheel',
	'stella_kaifa',
	'stella_house_system',
	-- 'stella_test',
	-- 'stella_task',
	-- 'stella_map',
	-- 'stella_shader',
}
for _, v in ipairs(files_hook) do
	modimport('scripts/core_' .. modid .. '/hooks/' .. v .. '.lua')
end

--钩子后边导入配方
modimport('scripts/core_' .. modid .. '/callers/caller_recipes.lua')
-- Native container definitions and art must be registered before world prefabs spawn.
modimport('scripts/core_stella/hooks/stella_furniture.lua')
modimport('scripts/core_stella/hooks/stella_decor.lua') -- 75 independent furniture recipes; filter next to STELLA
modimport('scripts/core_stella/hooks/stella_decor_ui.lua') -- storage/table panels shared by host and guests
modimport('scripts/core_stella/hooks/stella_talents.lua')


-- 导入皮肤数据
modimport('scripts/api_skins/stella_cdk.lua')
modimport('scripts/skins_data/stella_skins.lua')
modimport('scripts/skins_data/stella_vipskins.lua')
