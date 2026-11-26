---@diagnostic disable: inject-field
-- 皮肤API
GLOBAL.STELLA_API = env


local avatar_name = 'stella'

local modid = 'stella'

table.insert(PrefabFiles, 'avatar_' .. avatar_name)

local assets_avatar = {
	Asset('ATLAS', 'images/saveslot_portraits/' .. avatar_name .. '.xml'),

	Asset('ATLAS', 'images/selectscreen_portraits/' .. avatar_name .. '.xml'),

	Asset('ATLAS', 'images/selectscreen_portraits/' .. avatar_name .. '_silho.xml'),

	Asset('ATLAS', 'bigportraits/' .. avatar_name .. '.xml'),

	Asset('ATLAS', 'images/map_icons/' .. avatar_name .. '.xml'),

	Asset('ATLAS', 'images/avatars/avatar_' .. avatar_name .. '.xml'),

	Asset('ATLAS', 'images/avatars/avatar_ghost_' .. avatar_name .. '.xml'),

	Asset('ATLAS', 'images/avatars/self_inspect_' .. avatar_name .. '.xml'),

	Asset('ATLAS', 'images/names_' .. avatar_name .. '.xml'),

	Asset('ATLAS', 'bigportraits/' .. avatar_name .. '_none.xml'),

	Asset('ATLAS', 'bigportraits/stella_skin_fine_2.xml'),

	Asset('ATLAS', 'bigportraits/stella_skin8.xml'),

	Asset("SOUNDPACKAGE", "sound/" .. avatar_name .. ".fev"),

	Asset("SOUND", "sound/" .. avatar_name .. ".fsb"),
}

for _, v in pairs(assets_avatar) do
	table.insert(Assets, v)
end

--[[---注意事项
1. 目前官方自从熔炉之后人物的界面显示用的都是那个椭圆的图
2. 官方人物目前的图片跟名字是分开的
3. 用打包工具生成好tex后
	bigportraits/xxx_none.xml 中 Element name 加上后缀 _oval
    images/names_xxx.xml 中 Element name 去掉前缀 names_
]]


modimport('scripts/api_skins/' .. avatar_name .. '_skins') -- 皮肤api

local PersonalData = require("core_stella/data/personal_settings")
TUNING.GAMEMODE_STARTING_ITEMS.DEFAULT.STELLA = PersonalData.StartingItems(PersonalData.Defaults("starting"))
for _, definition in ipairs(PersonalData.starting) do
	for _, option in ipairs(definition.options) do
		if type(option.value) == "string" then
			TUNING.STARTING_ITEM_IMAGE_OVERRIDE[option.value] = {
				atlas = "images/inventoryimages/" .. option.value .. ".xml", image = option.value .. ".tex",
			}
		end
	end
end
for _, prefab in ipairs({ "stella_backpack", "stella_libao" }) do
	TUNING.STARTING_ITEM_IMAGE_OVERRIDE[prefab] = {
		atlas = "images/inventoryimages/" .. prefab .. ".xml", image = prefab .. ".tex",
	}
end
if not TheNet:IsDedicated() then
	local Personal = require("core_stella/personal_settings")
	Personal.Load(Personal.RefreshStartingDisplay)
end


-- 角色注册
AddMinimapAtlas("images/map_icons/" .. avatar_name .. ".xml")
AddModCharacter(avatar_name, "FEMALE")

-- 三维
TUNING[string.upper(avatar_name) .. '_HEALTH'] = 200
TUNING[string.upper(avatar_name) .. '_HUNGER'] = 275
TUNING[string.upper(avatar_name) .. '_SANITY'] = 300


local avatar_info = {
	['cn'] = {
		-- 选人界面的描述
		titles = "天才魔法师",
		names = "星璃",
		descriptions = "*可爱捏",
		quotes = "\'你好呀'",
		survivability = "轻松",
		-- 描述
		myname = '星璃', -- 角色名
		others_desc_me = '好可爱！', -- 其他人描述我
		me_desc_another_me = '%s,你是世界上的另一个我嘛?', -- 自己描述自己
	},
	['en'] = {
		titles = "Genius Magician",
		names = "Stella",
		descriptions = "*Cute and energetic\n*Good at magic\n*Loves adventure",
		quotes = "\"Hello there!\"",
		survivability = "Easy",
		myname = 'Stella',
		others_desc_me = 'Such a cute girl!',
		me_desc_another_me = '%s, are you another me in this world?',
	},
}

STRINGS.CHARACTER_TITLES[avatar_name] = avatar_info[TUNING.MOD_STELLA['lang']].titles
STRINGS.CHARACTER_NAMES[avatar_name] = avatar_info[TUNING.MOD_STELLA['lang']].names
STRINGS.CHARACTER_DESCRIPTIONS[avatar_name] = avatar_info[TUNING.MOD_STELLA['lang']]
	.descriptions
STRINGS.CHARACTER_QUOTES[avatar_name] = avatar_info[TUNING.MOD_STELLA['lang']].quotes
STRINGS.CHARACTER_SURVIVABILITY[avatar_name] = avatar_info[TUNING.MOD_STELLA['lang']]
	.survivability

if STRINGS.CHARACTERS.STELLA == nil then
	STRINGS.CHARACTERS.STELLA = {}
end

if STRINGS.CHARACTERS.STELLA.DESCRIBE == nil then
	STRINGS.CHARACTERS.STELLA.DESCRIBE = {}
end

STRINGS.NAMES.STELLA = avatar_info[TUNING.MOD_STELLA['lang']].myname
STRINGS.CHARACTERS.GENERIC.DESCRIBE.STELLA = avatar_info[TUNING.MOD_STELLA['lang']]
	.others_desc_me
STRINGS.CHARACTERS.STELLA.DESCRIBE.STELLA = avatar_info[TUNING.MOD_STELLA['lang']]
	.me_desc_another_me
