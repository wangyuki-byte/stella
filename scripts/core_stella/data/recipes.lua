---@diagnostic disable: lowercase-global, undefined-global, trailing-space

---@type data_recipe[]

CHARACTER_INGREDIENT.STELLA_CORELIA = "stella_corelia"

local old_IsCharacterIngredient = IsCharacterIngredient
function IsCharacterIngredient(ingredienttype)
	if ingredienttype == CHARACTER_INGREDIENT.STELLA_CORELIA then
		return true
	end
	return old_IsCharacterIngredient(ingredienttype)
end

local data = {
	-- {
	-- 	recipe_name = 'choleknife_recipe_1', --食谱ID
	-- 	ingredients = { --配方
	-- 		Injectatlas('pack_gold',1),
	-- 		Ingredient('rope',2),
	-- 		Ingredient('log',2),
	-- 	},
	-- 	tech = TECH.SCIENCE_ONE, --所需科技 ,TECH.LOST 表示需要蓝图才能解锁
	-- 	isOriginalItem = true, --是官方物品(官方物品严禁写atlas和image路径,因为是自动获取的),不写则为自定义物品
	-- 	config ={ --其他的一些配置,可不写
	-- 		--制作出来的物品,不写则默认制作出来的预制物为食谱ID
	-- 		product = 'choleknife',
	-- 		--xml路径,不写则默认路径为,'images/inventoryimages/'..product..'.xml' 或 'images/inventoryimages/'..recipe_name..'.xml'
	-- 		atlas = 'images/choleknife.xml',
	-- 		--图片名称,不写则默认名称为 product..'.tex' 或 recipe_name..'.tex'
	-- 		image = 'choleknife.tex',
	-- 		--制作出的物品数量,不写则为1
	-- 		numtogive = 40,
	-- 		--不需要解锁
	-- 		nounlock = false,
	-- 	},
	-- 	filters = {'CHARACTER'} --将物品添加到这些分类中
	-- },

	-- {
	-- 	recipe_name = "stella_krampus_sack",
	-- 	ingredients = {
	-- 		Ingredient("sketch", 10),
	-- 	},
	-- 	-- tech = TECH.LOST,
	-- 	isOriginalItem = true,
	-- 	config = {
	-- 		builder_tag = 'stella',
	-- 		product = "krampus_sack",
	-- 	},
	-- 	filters = { 'CHARACTER' },
	-- },

	{
		recipe_name = "stella_winter", -- 冬季魔法
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		config = {
			builder_tag = 'stella',
			product = "stella_winter",
			actionstr = 'STELLA_WINTER',
			hint_msg = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_autumn", -- 秋季魔法
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		config = {
			builder_tag = 'stella',
			product = "stella_autumn",
			actionstr = 'STELLA_WINTER',
			hint_msg = 'STELLA_AUTUMN',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_spring", -- 春季魔法
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		config = {
			builder_tag = 'stella',
			product = "stella_spring",
			actionstr = 'STELLA_WINTER',
			hint_msg = 'STELLA_SPRING',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_summer", -- 夏季魔法
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		config = {
			builder_tag = 'stella',
			product = "stella_summer",
			actionstr = 'STELLA_WINTER',
			hint_msg = 'STELLA_SUMMER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_pitmagic",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 20),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "stella_pitmagic",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_buildmagic",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 200),
		},
		-- tech = TECH.SCIENCE_TWO,
		config = {
			builder_tag = 'stella',
			product = "stella_buildmagic",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_twigs",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 50),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "stella_twigs",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_berrybush",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 50),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "stella_berrybush",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_grass",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 50),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "stella_grass",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},


	{
		recipe_name = "stella_rain",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 50),
		},
		-- tech = TECH.MAGIC_THREE,
		config = {
			builder_tag = 'stella',
			product = "stella_rain",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_temperature",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 50),
		},
		-- tech = TECH.MAGIC_THREE,
		config = {
			builder_tag = 'stella',
			product = "stella_temperature",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_fullmoon",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "stella_fullmoon",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_newmoon",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "stella_newmoon",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},
	{
		recipe_name = "stella_day",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "stella_day",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},
	{
		recipe_name = "stella_night",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "stella_night",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_fertilizer",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 50),
		},
		-- tech = TECH.SCIENCE_TWO,
		config = {
			builder_tag = 'stella',
			product = "stella_fertilizer",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_recovery",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		-- tech = TECH.ANCIENT_THREE,
		config = {
			builder_tag = 'stella',
			product = "stella_recovery",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_convertmagic",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		-- tech = TECH.ANCIENT_THREE,
		config = {
			builder_tag = 'stella',
			product = "stella_convertmagic",
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_summonmagic",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "stella_summonmagic",
			actionstr = 'STELLA_ROCKICE',
			sg_state = 'castspell',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_rockice",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		config = {
			builder_tag = 'stella',
			product = "stella_rockice",
			actionstr = 'STELLA_ROCKICE',
			sg_state = 'castspell',
			hint_msg = 'STELLA_ROCKICE',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_stafflight",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 20),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "stafflight",
			placer = 'stafflight_placer',
			atlas = 'images/inventoryimages/stella_stafflight.xml',
			image = 'stella_stafflight.tex',
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_staffcoldlight",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 20),
		},
		-- tech = TECH.LOST,
		config = {
			builder_tag = 'stella',
			product = "staffcoldlight",
			placer = 'staffcoldlight_placer',
			atlas = 'images/inventoryimages/stella_staffcoldlight.xml',
			image = 'stella_staffcoldlight.tex',
			actionstr = 'STELLA_WINTER',
		},
		filters = { 'STELLA' },
	},


	--------------------------------------这是分割线-------------------------------------------
	{
		recipe_name = "stella_potion_speed",            -- 加速药水
		ingredients = {
			Ingredient("butterflywings", 2),            -- 象征轻盈
			Ingredient("honey", 1),                     -- 甜食
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10), -- 星源
		},
		tech = TECH.MAGIC_TWO,
		config = {
			builder_tag = 'stella',
			product = "stella_potion_speed",
			atlas = "images/inventoryimages/stella_potion_speed.xml",
			image = "stella_potion_speed.tex",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_potion_power", -- 强壮药水
		ingredients = {
			Ingredient("meat", 2),     -- 力量
			Ingredient("red_cap", 1),  -- 红蘑菇
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		tech = TECH.MAGIC_TWO,
		config = {
			builder_tag = 'stella',
			product = "stella_potion_power",
			atlas = "images/inventoryimages/stella_potion_power.xml",
			image = "stella_potion_power.tex",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_potion_float", -- 踏空药水
		ingredients = {
			Ingredient("feather_crow", 2), -- 羽毛
			Ingredient("moonglass", 1), -- 月亮碎片
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		tech = TECH.MAGIC_TWO,
		config = {
			builder_tag = 'stella',
			product = "stella_potion_float",
			atlas = "images/inventoryimages/stella_potion_float.xml",
			image = "stella_potion_float.tex",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_potion_invisible", -- 隐形药水
		ingredients = {
			Ingredient("cave_banana", 1),  -- 香蕉
			Ingredient("nightmarefuel", 2), -- 噩梦燃料
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		tech = TECH.MAGIC_TWO,
		config = {
			builder_tag = 'stella',
			product = "stella_potion_invisible",
			atlas = "images/inventoryimages/stella_potion_invisible.xml",
			image = "stella_potion_invisible.tex",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_potion_twist", -- 扭曲药水
		ingredients = {
			Ingredient("blue_cap", 1), -- 蓝蘑菇
			Ingredient("red_cap", 1),  -- 红蘑菇
			Ingredient("green_cap", 1), -- 绿蘑菇
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		tech = TECH.MAGIC_TWO,
		config = {
			builder_tag = 'stella',
			product = "stella_potion_twist",
			atlas = "images/inventoryimages/stella_potion_twist.xml",
			image = "stella_potion_twist.tex",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_potion_health", -- 生命药水
		ingredients = {
			Ingredient("spidergland", 2), -- 蜘蛛腺体
			Ingredient("red_cap", 1),   -- 红蘑菇
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		tech = TECH.MAGIC_TWO,
		config = {
			builder_tag = 'stella',
			product = "stella_potion_health",
			atlas = "images/inventoryimages/stella_potion_health.xml",
			image = "stella_potion_health.tex",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_potion_hunger", -- 饱腹药水
		ingredients = {
			Ingredient("meat", 1),      -- 肉
			Ingredient("carrot", 2),    -- 胡萝卜
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		tech = TECH.MAGIC_TWO,
		config = {
			builder_tag = 'stella',
			product = "stella_potion_hunger",
			atlas = "images/inventoryimages/stella_potion_hunger.xml",
			image = "stella_potion_hunger.tex",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_potion_poison", -- 毒药水
		ingredients = {
			Ingredient("red_cap", 2),   -- 红蘑菇
			Ingredient("mosquitosack", 1), -- 蚊子血囊
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		tech = TECH.MAGIC_TWO,
		-- tech = TECH.HERMITCRABSHOP_ONE,
		config = {
			builder_tag = 'stella',
			product = "stella_potion_poison",
			atlas = "images/inventoryimages/stella_potion_poison.xml",
			image = "stella_potion_poison.tex",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_potion_lucky", -- 幸运药水
		ingredients = {
			Ingredient("lightninggoathorn", 1),
			Ingredient("butter", 1),
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		tech = TECH.MAGIC_TWO,
		-- tech = TECH.HERMITCRABSHOP_ONE,
		config = {
			builder_tag = 'stella',
			product = "stella_potion_lucky",
			atlas = "images/inventoryimages/stella_potion_lucky.xml",
			image = "stella_potion_lucky.tex",
		},
		filters = { 'CHARACTER' },
	},



	{
		recipe_name = "stella_potion_starlight", -- 星辉药水
		ingredients = {
			Ingredient("moonrocknugget", 2), -- 月岩
			Ingredient("lightbulb", 2),    -- 萤光果
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		tech = TECH.MAGIC_TWO,
		config = {
			builder_tag = 'stella',
			product = "stella_potion_starlight",
			atlas = "images/inventoryimages/stella_potion_starlight.xml",
			image = "stella_potion_starlight.tex",
		},
		filters = { 'CHARACTER' },
	},

	--原版物品
	{
		recipe_name = "stella_opalpreciousgem",
		ingredients = {
			Ingredient("redgem", 1),
			Ingredient("bluegem", 1),
			Ingredient("yellowgem", 1),
			Ingredient("orangegem", 1),
			Ingredient("greengem", 1),
			Ingredient("purplegem", 1),
		},
		-- isAlwaysShown = true,
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "opalpreciousgem",
			description = 'stella_opalpreciousgem',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_moonrocknugget",
		ingredients = {
			Ingredient("rocks", 2),
		},
		-- isAlwaysShown = true,
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "moonrocknugget",
			description = 'stella_moonrocknugget',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_redgem",
		ingredients = {
			Ingredient("goldnugget", 5),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "redgem",
			description = 'stella_redgem',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_bluegem",
		ingredients = {
			Ingredient("goldnugget", 5),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "bluegem",
			description = 'stella_bluegem',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_yellowgem",
		ingredients = {
			Ingredient("redgem", 2),
			Ingredient("bluegem", 2),
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 20),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "yellowgem",
			description = 'stella_yellowgem',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_orangegem",
		ingredients = {
			Ingredient("redgem", 2),
			Ingredient("bluegem", 2),
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 20),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "orangegem",
			description = 'stella_orangegem',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_greengem",
		ingredients = {
			Ingredient("redgem", 2),
			Ingredient("bluegem", 2),
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 20),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "greengem",
			description = 'stella_greengem',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_bottle",
		ingredients = {
			Ingredient("moonglass", 3),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "messagebottleempty",
			description = 'stella_bottle',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_nightmarefuel",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.SANITY, 10),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "nightmarefuel",
			description = 'stella_nightmarefuel',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_ancientaltar",
		ingredients = {
			Ingredient("thulecite", 12),
			Ingredient("redgem", 1),
			Ingredient("bluegem", 1),
			Ingredient("purplegem", 1),
			Ingredient("yellowgem", 1),
			Ingredient("orangegem", 1),
			Ingredient("greengem", 1),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "ancient_altar",
			placer = "ancient_altar_placer",
			atlas = "images/inventoryimages/stella_ancientaltar.xml",
			image = "stella_ancientaltar.tex",
			description = 'stella_ancientaltar',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER', 'STRUCTURES' },
	},

	{
		recipe_name = "stella_gears",
		ingredients = {
			Ingredient("transistor", 2),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "gears",
			description = 'stella_gears',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_thulecite",
		ingredients = {
			Ingredient("cutstone", 3),
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "thulecite",
			description = 'stella_thulecite',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_marble",
		ingredients = {
			Ingredient("cutstone", 2),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "marble",
			description = 'stella_marble',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_fireflies",
		ingredients = {
			Ingredient("lightbulb", 3),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "fireflies",
			description = 'stella_fireflies',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},


	{
		recipe_name = "stella_livinglog",
		ingredients = {
			Ingredient("log", 3),
			Ingredient(CHARACTER_INGREDIENT.HEALTH, 20),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "livinglog",
			description = 'stella_livinglog',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_mandrake",
		ingredients = {
			Ingredient("cutgrass", 5),
			Ingredient(CHARACTER_INGREDIENT.HEALTH, 20),
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 20),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "mandrake",
			description = 'stella_mandrake',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_butter",
		ingredients = {
			Ingredient("butterflywings", 3),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "butter",
			description = 'stella_butter',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_wobster_sheller",
		ingredients = {
			Ingredient("pondfish", 2),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "wobster_sheller_land",
			description = 'stella_wobster_sheller',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_monkeytail",
		ingredients = {
			Ingredient("cutgrass", 3),
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "dug_monkeytail",
			description = 'stella_monkeytail',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_cactus",
		ingredients = {
			Ingredient("cactus_meat", 3),
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 10),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "cactus",
			description = 'stella_cactus',
			placer = "cactus_placer",
			atlas = "images/inventoryimages/stella_cactus.xml",
			image = "stella_cactus.tex",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_tree_rock_seed",
		ingredients = {
			Ingredient("cutstone", 2),
			Ingredient("flint", 2),
			-- Ingredient("nitre", 2),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "tree_rock_seed",
			description = 'stella_cactus',
		},
		filters = { 'CHARACTER' },
	},


	{
		recipe_name = "stella_shadowheart_infused",
		ingredients = {
			Ingredient("nightmarefuel", 30),
			Ingredient("meat", 5),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "shadowheart_infused",
			description = 'stella_cactus',
		},
		filters = { 'CHARACTER' },
	},


	{
		recipe_name = "stella_security_pulse_cage_full",
		ingredients = {
			Ingredient("moonstorm_spark", 5),
			Ingredient("moonglass_charged", 25),
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "security_pulse_cage_full",
			description = 'stella_cactus',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_treegrowthsolution",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 5),
		},
		-- tech = TECH.LOST,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "treegrowthsolution",
			description = 'stella_armorskeleton',
		},
		filters = { 'CHARACTER' },
	},





	--月亮和暗影物品
	{
		recipe_name = "stella_moonglass",
		ingredients = {
			Ingredient("moonrocknugget", 2),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "moonglass",
			description = 'stella_moonglass',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_lunarplant_husk",
		ingredients = {
			Ingredient("plantmeat", 3),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "lunarplant_husk",
			description = 'stella_lunarplant_husk',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_purebrilliance",
		ingredients = {
			Ingredient("moonglass", 3),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "purebrilliance",
			description = 'stella_purebrilliance',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_voidcloth",
		ingredients = {
			Ingredient("cutreeds", 2),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "voidcloth",
			description = 'stella_voidcloth',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_dreadstone",
		ingredients = {
			Ingredient("voidcloth", 3),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "dreadstone",
			description = 'stella_dreadstone',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_horrorfuel",
		ingredients = {
			Ingredient("nightmarefuel", 3),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "horrorfuel",
			description = 'stella_horrorfuel',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_alterguardianhatshard",
		ingredients = {
			Ingredient("purebrilliance", 5),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "alterguardianhatshard",
			description = 'stella_alterguardianhatshard',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_alterguardianhat",
		ingredients = {
			Ingredient("alterguardianhatshard", 5),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "alterguardianhat",
			description = 'stella_alterguardianhat',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_armorskeleton",
		ingredients = {
			Ingredient("fossil_piece", 5),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "armorskeleton",
			description = 'stella_armorskeleton',
			hint_msg = 'NEEDSCELESTIAL_ONE',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_shadowheart",
		ingredients = {
			Ingredient("horrorfuel", 3),
			Ingredient("dreadstone", 3),
		},
		tech = TECH.LOST,
		isAlwaysShown = true,
		isOriginalItem = true,
		config = {
			builder_tag = 'stella',
			product = "shadowheart",
			description = 'stella_shadowheart',
			hint_msg = 'STELLA_BUILD',
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_opalpreciousgem2",
		ingredients = {
			Ingredient("stella_gem1", 2),
		},
		-- tech = TECH.WANDERINGTRADERSHOP,
		isOriginalItem = true,
		config = {
			-- builder_tag = 'stella',
			product = "opalpreciousgem",
			description = 'stella_opalpreciousgem',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_alterguardianhatshard2",
		ingredients = {
			Ingredient("stella_gem1", 3),
		},
		-- tech = TECH.WANDERINGTRADERSHOP,
		isOriginalItem = true,
		config = {
			-- builder_tag = 'stella',
			product = "alterguardianhatshard",
			description = 'stella_alterguardianhatshard',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_lunar_seed",
		ingredients = {
			Ingredient("stella_gem1", 5),
		},
		-- tech = TECH.WANDERINGTRADERSHOP,
		isOriginalItem = true,
		config = {
			-- builder_tag = 'stella',
			product = "lunar_seed",
			description = 'stella_lunar_seed',
		},
		filters = { 'STELLA' },
	},



	------------------------------------------专属物品---------------------------------
	{
		recipe_name = "stella_sword",
		ingredients = {
			Ingredient("stella_gem1", 1),
			Ingredient("glasscutter", 1),
			Ingredient("ruins_bat", 1),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_sword",
		},
		filters = { 'CHARACTER' },
	},
	{
		recipe_name = "stella_gun",
		ingredients = {
			Ingredient("stella_sword", 3),
			Ingredient("stella_gem1", 15),
			Ingredient("gunpowder", 20),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_gun",
		},
		filters = { 'CHARACTER' },
	},
	{
		recipe_name = "stella_cloth",
		ingredients = {
			Ingredient("shroom_skin", 2),
			Ingredient("bearger_fur", 2),
			Ingredient("goose_feather", 10),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_cloth",
		},
		filters = { 'CHARACTER' },
	},
	{
		recipe_name = "stella_backpack",
		ingredients = {
			Ingredient("dragon_scales", 2),
			Ingredient("manrabbit_tail", 10),
			Ingredient("goose_feather", 10),
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_backpack",
		},
		filters = { 'STELLA' },
	},
	{
		recipe_name = "stella_hammer",
		ingredients = {
			Ingredient("multitool_axe_pickaxe", 2),
			Ingredient("marble", 5),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_hammer",
		},
		filters = { 'CHARACTER' },
	},
	{
		recipe_name = "stella_staff",
		ingredients = {
			Ingredient("stella_gem1", 2),
			Ingredient("yellowstaff", 1),
			Ingredient("opalstaff", 1),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_staff",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_tp_scroll",
		ingredients = {
			Ingredient("papyrus", 2),                   -- 纸
			Ingredient("nightmarefuel", 2),             -- 噩梦燃料
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 20), -- 星源
		},
		config = {
			builder_tag = 'stella',
			product = "stella_tp_scroll",
		},
		filters = { 'CHARACTER' },
	},
	{
		recipe_name = "stella_amulet",
		ingredients = {
			Ingredient("greenamulet", 3),
			Ingredient("thulecite", 5),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_amulet",
		},
		filters = { 'CHARACTER' },
	},
	{
		recipe_name = "stella_hat",
		ingredients = {
			Ingredient("silk", 3),
			Ingredient("beefalowool", 5),
			Ingredient("manrabbit_tail", 5),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_hat",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_knife",
		ingredients = {
			Ingredient("stella_xinghuishi", 15),
			Ingredient("gnarwail_horn", 3),
			Ingredient("stella_cc_coffee", 5),
			Ingredient("ice", 10),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_knife",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_fork",
		ingredients = {
			Ingredient("stella_xinghuishi", 15),
			Ingredient("malbatross_beak", 1),
			Ingredient("moonrocknugget", 15),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_fork",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_hat2",
		ingredients = {
			Ingredient("petals", 100),
			Ingredient("cutgrass", 25),
		},
		tech = TECH.LOST,
		config = {
			product = "stella_hat2",
		},
		filters = { 'STELLA' },
	},


	{
		recipe_name = "stella_nongsuo",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 200),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_nongsuo",
		},
		filters = { 'CHARACTER' },
	},
	{
		recipe_name = "stella_nongsuo2",
		ingredients = {
			Ingredient('stella_gem1', 1),
		},
		config = {
			numtogive = 5,
			builder_tag = 'stella',
			product = "stella_nongsuo",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_card",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 30),
		},
		-- tech = TECH.HERMITCRABSHOP_ONE,
		config = {
			builder_tag = 'stella',
			product = "stella_card",
		},
		filters = { 'CHARACTER' },
		-- filters = { 'CRAFTING_STATION' }
	},

	{
		recipe_name = "stella_kuorong",
		ingredients = {
			Ingredient("stella_gem1", 5),
			Ingredient("alterguardianhatshard", 10),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_kuorong",
		},
		filters = { 'CHARACTER' },
	},


	{
		recipe_name = "stella_sword5", -- 嗜血之剑
		ingredients = {
			Ingredient("stella_gem1", 1), -- 星源宝石
			Ingredient("glasscutter", 1), -- 玻璃刀
			Ingredient("ruins_bat", 1), -- 铥矿棒
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_sword5",
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_armor",
		ingredients = {
			Ingredient("minotaurhorn", 1),
			Ingredient("marble", 10),
		},
		config = {
			product = "stella_armor",
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_sword2", -- 临渊
		ingredients = {
			-- Ingredient("stella_kuorong", 1), -- 星源结晶
			Ingredient("yellowgem", 3), -- 黄宝石
			Ingredient("moonglass", 5), -- 月亮碎片
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_sword2",
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_sword3", -- 灼炎神刃
		ingredients = {
			-- Ingredient("stella_gem3", 1), -- 星辉结晶
			Ingredient("redgem", 3), -- 红宝石
			Ingredient("gunpowder", 5), -- 火药
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_sword3",
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_sword4", -- 滑步剑
		ingredients = {
			Ingredient("stella_gem1", 1), -- 星源宝石
			Ingredient("gears", 3), -- 机械零件
			Ingredient("purplegem", 2), -- 紫宝石
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_sword4",
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_cookpot_2",
		ingredients = {
			Ingredient("cutstone", 3),
			Ingredient("gears", 1),
			Ingredient("charcoal", 2),
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_cookpot_2",
			min_spacing = 1,
			placer = "stella_cookpot_placer",
			image = "stella_cookpot.tex",
			atlas = "images/inventoryimages/stella_cookpot.xml",
		},
		filters = { 'STELLA', 'STRUCTURES' },
	},

	{
		recipe_name = "stella_icebox",
		ingredients = {
			Ingredient("cutstone", 5),
			Ingredient("gears", 2),
			Ingredient("marble", 10),
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_icebox",
			min_spacing = 1,
			placer = "stella_icebox_placer",
		},
		filters = { 'STELLA', 'STRUCTURES' },
	},

	{
		recipe_name = "stella_chester",
		ingredients = {
			Ingredient("boards", 5),
			Ingredient("manrabbit_tail", 5),
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_chester",
			-- fxover = {
			-- 	bank = 'stella_chester_skin1',
			-- 	build = 'stella_chester_skin1',
			-- 	anim = 'idle'
			-- },
			min_spacing = 1,
			placer = "stella_chester_placer",
		},
		filters = { 'STELLA', 'STRUCTURES' },
	},
	{ --配方
		recipe_name = 'stella_turret',

		ingredients = {
			Ingredient("cutstone", 5),
			Ingredient("gunpowder", 10),
			-- Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		config = {
			-- builder_tag = 'stella',
			product = 'stella_turret',
			placer = 'stella_turret_placer',
			min_spacingc = 5,
			atlas = 'images/inventoryimages/dapao.xml',
			image = 'dapao.tex',
		},
		filters = { 'STELLA', 'STRUCTURES' },
	},

	{
		recipe_name = "stella_book",
		ingredients = {
			Ingredient("dragonfruit", 100),
			Ingredient('fx_stella_orange', 100),
			Ingredient("garlic", 100),
			Ingredient("potato", 100),
			Ingredient("pumpkin", 100),
			Ingredient("stella_jinghua", 100),
		},
		config = {
			product = "stella_book",
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_wisteria",
		ingredients = {
			Ingredient("log", 25),
			Ingredient("petals", 100),
			Ingredient("stella_jinghua", 100),
			-- Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 300),
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_wisteria",
			placer = "stella_wisteria_placer",
			min_spacing = 5,
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_crater_pool",
		ingredients = {
			Ingredient("ice", 25),
			Ingredient("moonrocknugget", 25),
			Ingredient("redgem", 5),
			Ingredient("dragon_scales", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_crater_pool",
			placer = "stella_crater_pool_placer",
			min_spacing = 3,
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_duorou",
		ingredients = {
			Ingredient("cactus_meat", 3),
			Ingredient("cutstone", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_duorou",
			min_spacing = 1,
			placer = "stella_duorou_placer",
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_flower_1",
		ingredients = {
			Ingredient("petals", 15),
			Ingredient("cutstone", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_flower_1",
			placer = "stella_flower_1_placer",
			min_spacing = 1,
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_flower_2",
		ingredients = {
			Ingredient("petals", 15),
			Ingredient("cutstone", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_flower_2",
			placer = "stella_flower_2_placer",
			min_spacing = 1,
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_gem1",
		ingredients = {
			Ingredient("stella_xinghuishi", 5),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_gem1",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_xinghuishi",
		ingredients = {
			Ingredient("stella_gem1", 1),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_xinghuishi",
			numtogive = 3,
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "stella_coffee_ground",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		config = {
			builder_tag = 'stella',
			product = "stella_coffee_ground",
		},
		filters = { 'CHARACTER' },
	},

	{
		recipe_name = "dug_stella_rose",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 100),
		},
		config = {
			builder_tag = 'stella',
			product = "dug_stella_rose",
			image = "stella_rose_dug.tex",
			atlas = "images/inventoryimages/stella_rose_dug.xml",
		},
		filters = { 'CHARACTER' },
	},


	{
		recipe_name = "stella_fx_stella_orange_seeds",
		ingredients = {
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 50),
		},
		config = {
			builder_tag = 'stella',
			product = "fx_stella_orange_seeds",
		},
		filters = { 'CHARACTER' },
	},
	--武器和联动等等
	-- 鸽之星联动配方
	-- {
	-- 	recipe_name = "stella_gezhixing_sword",
	-- 	ingredients = {
	-- 		Ingredient("stella_sword", 1),
	-- 		Ingredient("stella_gem1", 8),
	-- 	},
	-- 	tech = TECH.NONE,
	-- 	config = {
	-- 		builder_tag = "stella",
	-- 		product = "stella_gezhixing_sword",
	-- 		atlas = "images/inventoryimages/stella_gezhixing_sword.xml",
	-- 		image = "stella_gezhixing_sword.tex",
	-- 	},
	-- 	filters = { "CHARACTER" },
	-- },

	{
		recipe_name = "stella_gezhixing_bow",
		ingredients = {
			Ingredient("stella_sword", 1),
			Ingredient("stella_gem1", 5),
		},
		tech = TECH.NONE,
		config = {
			builder_tag = "stella",
			product = "stella_gezhixing_bow",
			atlas = "images/inventoryimages/stella_gezhixing_bow.xml",
			image = "stella_gezhixing_bow.tex",
		},
		filters = { "CHARACTER" },
	},

	{
		recipe_name = "stella_gezhixing_sword2",
		ingredients = {
			Ingredient("gezhixing_geziyumao", 8),
			Ingredient("gezhixing_gedao", 1),
			Ingredient("stella_sword", 1),
			Ingredient("stella_gem1", 1),
		},
		tech = TECH.NONE,
		config = {
			builder_tag = "gezhixing",
			product = "stella_gezhixing_sword",
			atlas = "images/inventoryimages/stella_gezhixing_sword.xml",
			image = "stella_gezhixing_sword.tex",
		},
		filters = { "CHARACTER" },
	},

	{
		recipe_name = "stella_gezhixing_bow2",
		ingredients = {
			Ingredient("gezhixing_geziyumao", 8),
			Ingredient("gezhixing_gedao", 1),
			Ingredient("stella_sword", 1),
			Ingredient("stella_gem1", 1),
		},
		tech = TECH.NONE,
		config = {
			builder_tag = "gezhixing",
			product = "stella_gezhixing_bow",
			atlas = "images/inventoryimages/stella_gezhixing_bow.xml",
			image = "stella_gezhixing_bow.tex",
		},
		filters = { "CHARACTER" },
	},

	{
		recipe_name = "stella_cat_item",
		ingredients = {
			Ingredient("log", 10),
		},
		config = {
			product = "stella_cat_item",
			atlas = "images/inventoryimages/stella_chester_skin1.xml",
			image = "stella_chester_skin1.tex",
			min_spacing = 1,
		},
		filters = { 'STELLA' },
	},
	{
		recipe_name = "stella_cat_entity_2",
		ingredients = {
			Ingredient("log", 10),
		},
		config = {
			product = "stella_cat_entity_2",
			placer = "stella_cat_entity_2_placer",
			min_spacing = 1,
			atlas = "images/inventoryimages/stella_chester_skin1.xml",
			image = "stella_chester_skin1.tex",
		},
		filters = { 'STELLA', 'STRUCTURES' },
	},

	{
		recipe_name = "stella_light",
		ingredients = {
			Ingredient("shroom_skin", 1),
			Ingredient("log", 10),
			Ingredient("cutstone", 5),
		},
		config = {
			product = "stella_light",
			placer = "stella_light_placer",
			min_spacing = 1,
			atlas = "images/inventoryimages/stella_light.xml",
			image = "stella_light.tex",
		},
		filters = { 'STELLA', 'STRUCTURES' },
	},

	{
		recipe_name = "stella_trash_can",
		ingredients = {
			Ingredient("cutstone", 1),
		},
		config = {
			product = "stella_trash_can",
			placer = "stella_trash_can_placer",
			min_spacing = 1,
			atlas = "images/inventoryimages/stella_trash_can.xml",
			image = "stella_trash_can.tex",
		},
		filters = { 'STELLA', 'STRUCTURES' },
	},

	{
		recipe_name = "stella_woodcan",
		ingredients = {
			Ingredient("boards", 1),
		},
		config = {
			product = "stella_woodcan",
			placer = "stella_woodcan_placer",
			min_spacing = 1,
			atlas = "images/inventoryimages/stella_woodcan.xml",
			image = "stella_woodcan.tex",
		},
		filters = { 'STELLA', 'STRUCTURES' },
	},


	-- {
	-- 	recipe_name = "stella_light",
	-- 	ingredients = {
	-- 		Ingredient("stella_gem1", 15),
	-- 		Ingredient("stella_hammer", 1),
	-- 		Ingredient("stella_cloth", 1),
	-- 	},
	-- 	config = {
	-- 		product = "stella_fenshen",
	-- 		placer = "stella_fenshen_placer",
	-- 		min_spacing = 1,
	-- 		atlas = "images/avatars/avatar_stella.xml",
	-- 		image = "avatar_stella.tex",
	-- 	},
	-- 	filters = { 'STELLA' },
	-- },

	--地皮配方
	{
		recipe_name = "turf_stella_pink",
		ingredients = {
			Ingredient("cutgrass", 2),
			Ingredient("twigs", 2),
			Ingredient("beefalowool", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "turf_stella_pink",
			numtogive = 4,
		},
		filters = { 'STELLA', 'DECOR' },
	},

	{
		recipe_name = "turf_stella_blue",
		ingredients = {
			Ingredient("cutgrass", 2),
			Ingredient("twigs", 2),
			Ingredient("beefalowool", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "turf_stella_blue",
			numtogive = 4,
		},
		filters = { 'STELLA', 'DECOR' },
	},

	{
		recipe_name = "turf_stella_green",
		ingredients = {
			Ingredient("cutgrass", 2),
			Ingredient("twigs", 2),
			Ingredient("beefalowool", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "turf_stella_green",
			numtogive = 4,
		},
		filters = { 'STELLA', 'DECOR' },
	},

	{
		recipe_name = "turf_stella_orange",
		ingredients = {
			Ingredient("cutgrass", 2),
			Ingredient("twigs", 2),
			Ingredient("beefalowool", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "turf_stella_orange",
			numtogive = 4,
		},
		filters = { 'STELLA', 'DECOR' },
	},

	{
		recipe_name = "turf_stella_purple",
		ingredients = {
			Ingredient("cutgrass", 2),
			Ingredient("twigs", 2),
			Ingredient("beefalowool", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "turf_stella_purple",
			numtogive = 4,
		},
		filters = { 'STELLA', 'DECOR' },
	},

	{
		recipe_name = "turf_stella_blue2",
		ingredients = {
			Ingredient("cutgrass", 2),
			Ingredient("twigs", 2),
			Ingredient("beefalowool", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "turf_stella_blue2",
			numtogive = 4,
		},
		filters = { 'STELLA', 'DECOR' },
	},

	{
		recipe_name = "turf_stella_xunyicao",
		ingredients = {
			Ingredient("cutgrass", 2),
			Ingredient("twigs", 2),
			Ingredient("beefalowool", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "turf_stella_xunyicao",
			numtogive = 4,
		},
		filters = { 'STELLA', 'DECOR' },
	},

	{
		recipe_name = "turf_stella_xingkong",
		ingredients = {
			Ingredient("cutgrass", 2),
			Ingredient("twigs", 2),
			Ingredient("beefalowool", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "turf_stella_xingkong",
			numtogive = 4,
		},
		filters = { 'STELLA', 'DECOR' },
	},

	-------------------------------------------------花之屋售卖的物品
	{
		recipe_name = "stella_gem1_2",
		ingredients = {
			Ingredient("bearger_fur", 1),
		},
		tech = TECH.STELLA_FLOWER_HOUSE_1,
		config = {
			nounlock = true,
			product = "stella_gem1",
			numtogive = 2,
		},
		filters = { 'PROTOTYPERS' },
	},
	{
		recipe_name = "stella_gem1_3",
		ingredients = {
			Ingredient("dragon_scales", 1),
		},
		tech = TECH.STELLA_FLOWER_HOUSE_1,
		config = {
			nounlock = true,
			product = "stella_gem1",
			numtogive = 2,
		},
		filters = { 'PROTOTYPERS' },
	},
	{
		recipe_name = "stella_gem1_3",
		ingredients = {
			Ingredient("goose_feather", 2),
		},
		tech = TECH.STELLA_FLOWER_HOUSE_1,
		config = {
			nounlock = true,
			product = "stella_gem1",
			numtogive = 1,
		},
		filters = { 'PROTOTYPERS' },
	},
	{
		recipe_name = "stella_gem1_4",
		ingredients = {
			Ingredient("townportaltalisman", 1),
		},
		tech = TECH.STELLA_FLOWER_HOUSE_1,
		config = {
			nounlock = true,
			product = "stella_gem1",
			numtogive = 1,
		},
		filters = { 'PROTOTYPERS' },
	},
	{
		recipe_name = "stella_gem1_5",
		ingredients = {
			Ingredient("deerclops_eyeball", 1),
		},
		tech = TECH.STELLA_FLOWER_HOUSE_1,
		config = {
			nounlock = true,
			product = "stella_gem1",
			numtogive = 2,
		},
		filters = { 'PROTOTYPERS' },
	},

	{
		recipe_name = "stella_xinghuishi_1",
		ingredients = {
			Ingredient("meat", 10),
		},
		tech = TECH.STELLA_FLOWER_HOUSE_1,
		config = {
			nounlock = true,
			product = "stella_xinghuishi",
			numtogive = 1,
		},
		filters = { 'PROTOTYPERS' },
	},

	{
		recipe_name = "stella_xinghuishi_1",
		ingredients = {
			Ingredient("monstermeat", 15),
		},
		tech = TECH.STELLA_FLOWER_HOUSE_1,
		config = {
			nounlock = true,
			product = "stella_xinghuishi",
			numtogive = 1,
		},
		filters = { 'PROTOTYPERS' },
	},

	{
		recipe_name = "stella_bearger_fur_1",
		ingredients = {
			Ingredient("stella_xinghuishi", 15),
		},
		tech = TECH.STELLA_FLOWER_HOUSE_1,
		isOriginalItem = true,
		config = {
			nounlock = true,
			product = "bearger_fur",
			numtogive = 1,
		},
		filters = { 'PROTOTYPERS' },
	},

	{
		recipe_name = "stella_deerclops_eyeball_1",
		ingredients = {
			Ingredient("stella_xinghuishi", 15),
		},
		tech = TECH.STELLA_FLOWER_HOUSE_1,
		isOriginalItem = true,
		config = {
			nounlock = true,
			product = "deerclops_eyeball",
			numtogive = 1,
		},
		filters = { 'PROTOTYPERS' },
	},

	{
		recipe_name = "stella_townportaltalisman_1",
		ingredients = {
			Ingredient("stella_xinghuishi", 5),
		},
		tech = TECH.STELLA_FLOWER_HOUSE_1,
		isOriginalItem = true,
		config = {
			nounlock = true,
			product = "townportaltalisman",
			numtogive = 1,
		},
		filters = { 'PROTOTYPERS' },
	},


	{
		recipe_name = "stella_house",
		ingredients = {
			Ingredient("boards", 12),
			Ingredient("cutstone", 8),
			Ingredient("silk", 8),
			Ingredient("petals", 12),
			Ingredient("stella_xinghuishi", 6),
		},
		tech = TECH.SCIENCE_TWO,
		config = {
			product = "stella_house",
			placer = "stella_house_placer",
			min_spacing = 5,
			atlas = "images/inventoryimages/stella_house.xml",
			image = "stella_house.tex",
		},
		filters = { 'STELLA', 'STRUCTURES' },
	},

	{
		recipe_name = "stella_flower_house",
		ingredients = {
			Ingredient("stella_xinghuishi", 100),
			Ingredient("petals", 500),
		},
		tech = TECH.NONE,
		config = {
			product = "stella_flower_house",
			placer = "stella_flower_house_placer",
			min_spacing = 5,
		},
		filters = { 'STELLA' },
	},

	-- {
	-- 	recipe_name = "stella_cc_coffee_1",
	-- 	ingredients = {
	-- 		Ingredient("stella_xinghuishi", 8),
	-- 	},
	-- 	tech = TECH.STELLA_FLOWER_HOUSE_1,
	-- 	config = {
	-- 		nounlock = true,
	-- 		product = "stella_cc_coffee",
	-- 		numtogive = 1,
	-- 	},
	-- 	filters = { 'PROTOTYPERS' },
	-- },
	-- {
	-- 	recipe_name = "stella_orange_cake_1",
	-- 	ingredients = {
	-- 		Ingredient("stella_xinghuishi", 8),
	-- 	},
	-- 	tech = TECH.STELLA_FLOWER_HOUSE_1,
	-- 	config = {
	-- 		nounlock = true,
	-- 		product = "stella_orange_cake",
	-- 		numtogive = 1,
	-- 	},
	-- 	filters = { 'PROTOTYPERS' },
	-- },

	-- {
	-- 	recipe_name = "stella_rose_cake_1",
	-- 	ingredients = {
	-- 		Ingredient("stella_xinghuishi", 8),
	-- 	},
	-- 	tech = TECH.STELLA_FLOWER_HOUSE_1,
	-- 	config = {
	-- 		nounlock = true,
	-- 		product = "stella_rose_cake",
	-- 		numtogive = 1,
	-- 	},
	-- 	filters = { 'PROTOTYPERS' },
	-- },

	-- {
	-- 	recipe_name = "stella_rose_juice_1",
	-- 	ingredients = {
	-- 		Ingredient("stella_xinghuishi", 8),
	-- 	},
	-- 	tech = TECH.STELLA_FLOWER_HOUSE_1,
	-- 	config = {
	-- 		nounlock = true,
	-- 		product = "stella_rose_juice",
	-- 		numtogive = 1,
	-- 	},
	-- 	filters = { 'PROTOTYPERS' },
	-- },


	-- {
	-- 	recipe_name = "stella_rose_tea_1",
	-- 	ingredients = {
	-- 		Ingredient("stella_xinghuishi", 8),
	-- 	},
	-- 	tech = TECH.STELLA_FLOWER_HOUSE_1,
	-- 	config = {
	-- 		nounlock = true,
	-- 		product = "stella_rose_tea",
	-- 		numtogive = 1,
	-- 	},
	-- 	filters = { 'PROTOTYPERS' },
	-- },
}


local extra_data = {

	{
		recipe_name = "stella_potion_copy", -- 复制药水
		ingredients = {
			Ingredient("papyrus", 1), -- 纸
			Ingredient("nightmarefuel", 5), -- 噩梦燃料
			Ingredient('stella_xinghuishi', 1),
		},
		isAlwaysShown = true,
		tech = TECH.LOST,
		config = {
			-- builder_tag = 'stella',
			product = "stella_potion_copy",
			atlas = "images/inventoryimages/stella_potion_copy.xml",
			image = "stella_potion_copy.tex",
			-- hint_msg = 'STELLA_ROCKICE',
		},
		filters = { 'STELLA' },
	},

	{
		recipe_name = "stella_paper",
		ingredients = {
			Ingredient("papyrus", 1),
			Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, 20),
		},
		config = {
			numtogive = 4,
			builder_tag = 'stella',
			product = "stella_paper",
		},
		filters = { 'CHARACTER' },
	},
	{
		recipe_name = "stella_bbn",
		ingredients = {
			Ingredient("stella_gem1", 5),
			Ingredient("manrabbit_tail", 10),
			Ingredient("beefalowool", 10),
			Ingredient("sewing_kit", 5),
			Ingredient("greengem", 5),
		},
		-- tech = TECH.STELLA_ALCHEMY_MACHINE_1,
		config = {
			builder_tag = 'stella',
			product = "stella_bbn",
		},
		filters = { 'CHARACTER' },
	},
	{
		recipe_name = "stella_cookpot",
		ingredients = {
			Ingredient("cutstone", 5),
			Ingredient("gears", 3),
			Ingredient("charcoal", 10),
			Ingredient("stella_gem1", 1),
		},
		config = {
			-- builder_tag = 'stella',
			product = "stella_cookpot",
			min_spacing = 1,
			placer = "stella_cookpot_placer",
		},
		filters = { 'STELLA', 'STRUCTURES' },
	},
}

if not TUNING.MOD_STELLA.copy then
	table.insert(data, extra_data[1])
	table.insert(data, extra_data[4])
end

if not TUNING.MOD_STELLA.pack2 then
	table.insert(data, extra_data[2])
end

if not TUNING.MOD_STELLA.bbn2 then
	table.insert(data, extra_data[3])
end

--[[
AddRecipe2(name, ingredients, tech, config, filters)

name -- string 配方名 默认为代码名
ingredients = { -- table 配方需求材料
    Ingredient("log", 1),
    Ingredient("suki_jasmine", 1,"images/inventoryimages/suki_jasmine.xml"), -- 非原版物品需要手动指明贴图路径
    Ingredient(CHARACTER_INGREDIENT.HEALTH, 20) -- 三维消耗只能为5的倍数
}
tech -- 需求科技 必须是TECH表内的值
config = { -- table
    atlas = (atlas and resolvefilepath(atlas)),                         -- 制作栏图标:使用原版图标时可空.
    imagefn = type(image) == "function" and image or nil,               -- 用于变化的图标.
    image = self.imagefn == nil and image or (self.product .. ".tex"),  -- 制作栏图标:使用原版图标时可空.
    builder_tag = builder_tag or nil,                                   -- 配方制作需要角色拥有该标签:可空.        例:"wendy"是仅温蒂显示该配方并可制作.
    station_tag = station_tag or nil,                                   -- 只有具有相应标签的制造站才能显示和制作这个物品.
    product = product or name,                                          -- 实际获得的成品:默认为配方名,当配方名与代码名不同时需求.
    no_deconstruction = no_deconstruction or false,                     -- 为true时该配方无法被魔法拆解.
    canbuild = canbuild or nil,                                         -- function(inst, builder)end用于判断是否被允许制作这个配方,如果返回false,则返回一个建造动作失败的消息.
    actionstr = actionstr or nil,                                       -- 配方下面执行的提示,默认道具为建造,建筑为放置.

    -- 这俩参数只能填"name",需要自定义,不影响原内容
    -- STRINGS.NAMES[string.upper(name)] = "新配方名字"
    -- STRINGS.RECIPE_DESC[string.upper(name)] = "新配方描述"
    nameoverride = nameoverride or nil,                                 -- 制作栏名字,可空,默认为product.
    description = "description" or nil,                                 -- 制作栏描述,可空.默认为product.

    --这部分参数一般来讲用不上,顺手整理一下.
    sg_state= sg_state or buildingstate or nil,                         -- 执行配方时角色的状态或动作,比如说割活木,nil时为dolongaction.
    require_special_event = require_special_event or nil,               -- 需要特殊事件触发,应该是活动限定.
    dropitem = dropitem or false,                                       -- 为true时将成品丢地上.
    allowautopick = allowautopick or false,                             -- 允许拾取产物,不清楚为什么会有这个参数存在,在韦伯制造蜘蛛巢和植物人变异植物配方使用.
    hint_msg = hint_msg or nil,                                         -- 提示该配方在什么地方做或者有什么前提的文本:一般用于科雷年需求,对部分配方单独进行提示
    manufactured = manufactured or nil,                                 -- 该物品需要通过制造站加工而不是通过建造组件,用于万圣节疯狂实验室的各种实验和冬季盛宴的烤箱.

    --非建筑类配方使用.
    nounlock = nounlock or false,                                       -- 为true时第一次成功使用该配方后不永久解锁该配方,常用于移动科技站.
    numtogive = 1,                                                      -- 获得成品数量:可空,默认1.

    --建筑类配方使用.
    placer = prefab.."_placer",                                         -- 放置虚影.
    min_spacing = min_spacing or 3.2,                                   -- 建筑最小建造间距.
    build_distance= build_distance or 1                                 -- 建造时离建造目的地的最大距离.
    build_mode = build_mode or BUILDMODE.LAND,                          -- 建筑放置区域需求:可空,默认为地面.
    testfn = testfn end or nil,                                         -- function(pt, rot)建筑额外的摆放限制.和canbuild差不多,但不会返回消息.
}
filters -- table 制作栏过滤器 默认放入模组栏MODS

配方所需科技的值
TECH ={
    NONE = TechTree.Create(),       -- 无需科技
    SCIENCE_ONE = { SCIENCE = 1 },  -- 科学机器
    SCIENCE_TWO = { SCIENCE = 2 },  -- 炼金引擎
    SCIENCE_THREE = { SCIENCE = 3 },-- 炼金引擎 书籍

    -- 魔法从2级开始
    MAGIC_TWO = { MAGIC = 2 },      -- 灵子分解器
    MAGIC_THREE = { MAGIC = 3 },    -- 暗影操控器

    ANCIENT_TWO = { ANCIENT = 2 },  -- 远古伪科学站
    ANCIENT_THREE = { ANCIENT = 3 },-- 无
    ANCIENT_FOUR = { ANCIENT = 4 }, -- 远古伪科学站（完整）

    CELESTIAL_ONE = { CELESTIAL = 1 },      -- 天体宝球 月亮祭坛
    CELESTIAL_THREE = { CELESTIAL = 3 },    -- 天体宝球（升级） 月亮祭坛

    SHADOW_TWO = { SHADOW = 3 },    -- 暗影 无

    CARTOGRAPHY_TWO = { CARTOGRAPHY = 2 },  -- 制图桌

    SEAFARING_ONE = { SEAFARING = 1 },  -- 智囊团
    SEAFARING_TWO = { SEAFARING = 2 },  -- 智囊团（仅有锚雕塑草图使用）

    SCULPTING_ONE = { SCULPTING = 1 },  -- 雕塑
    SCULPTING_TWO = { SCULPTING = 2 },

    ORPHANAGE_ONE = { ORPHANAGE = 1 },  -- 宠物巢穴
    ......
}

可作为配方原料的角色三维
CHARACTER_INGREDIENT = {
    HEALTH = "decrease_health",
    MAX_HEALTH = "half_health",
    SANITY = "decrease_sanity",
    MAX_SANITY = "half_sanity",
	OLDAGE = "decrease_oldage",     -- 旺达的年龄?
}

过滤器
CRAFTING_FILTERS = {
    CHARACTER	冒险家物品
    TOOLS	    工具
    LIGHT	    光源
    PROTOTYPERS	原型工具和制作站
    REFINE	    精炼材料
    WEAPONS	    武器
    ARMOUR	    盔甲
    CLOTHING	服装
    RESTORATION	治疗
    MAGIC	    暗影魔法
    DECOR	    装饰
    STRUCTURES	建筑
    CONTAINERS	储物方案
    COOKING	    烹饪
    GARDENING	食物和耕种
    FISHING	    钓鱼
    SEAFARING	航行
    RIDING	    骑乘皮弗娄牛
    WINTER	    冬季物品
    SUMMER	    夏季物品
    RAIN	    雨具
    EVERYTHING	所有物品
    FAVORITES	收藏夹
    CRAFTING_STATION	制作站
    SPECIAL_EVENT	    特殊活动
    MODS	    模组物品
}

添加制作原型机 AddPrototyperDef(prototyper_prefab, prototyper_def)

其中，prototyper_prefab 是用于原型机的 prefab 名，prototyper_def 是一个包含以下属性的表：

icon_atlas (string): 图标文档
icon_image (string): 图标图片
action_str (string): 「建造」按钮显示的字符串，比如神龛显示的是「供奉」
is_crafting_station (bool): 是否是制作站，也就是是否只能在停留附近时才能制作对应物品
filter_text (string): 在过滤器上的名称

]]


--制作栏中所有物品的相关数据
--[[
    数据示例：
    {
        prefabname:必选，产品的prefab名，为空时则要填写config中的product
        name_cn：物品的中文名称,只有在prefabname不为空时才会设置对应的中文名称
        describe:物品的人物检查描述，默认是通用检查语句，如果需要针对特殊角色特殊检查，需要额外写
        desc：物品制作栏中的描述
        ingredients:格式为{Ingredient(参数1，参数2，参数3，参数4，参数5)}
                    [
                        参数1:string,原料的prefab名
                        参数2：number，所需对应原料的数量
                        参数3：string，可选参数，所需原料的图集路径，即atlas路径，如果用的是官方的图或者提前注册过了，可以不写，一般为了不必要的麻烦都会顺带写上
                        参数:4：bool，该产品拆解时是否会返还这个原料，可选
                        参数5：string，该材料的image名，注意需要加.tex文件后缀，一般用于alats文件中image名和alats名不一致的情况，但是为了保险一般启用alts路径的时候都会带上
                    ]
        tech：解锁所需的科技能级，必须使用常量表TECH的值，比如TECH.NONE这种
        config：额外配置表，格式如下：
                    {
                        1.placer:string,放置物prefab名，如果为空则不生成放置物,举例:'wall_stone_placer'
                        2.min_spacing:number,放置物最小间距，如果为空则无间距
                        3.nounlock:bool,是否需要解锁，如果为true，该配方不需要解锁就能看到和制作
                        4.numtogive:number,制作时产出的数量，默认为1
                        5.product:string,产品prefab名，如果与配方名不同，则实际产出是product，但是制作菜单页面的相关描述是配方名
                        6.builder_tag:string,只有拥有该标签的角色才能看到该配方
                        7.builder_skill:string,只有拥有该技能树技能名称的角色才能看到该配方
                        8.no_builder_tag:string或table，拥有这些标签的角色无法看到该配方
                        9.no_builder_skill：string，拥有该名称技能树的角色无法看到该配方
                        10.atlas：产品的图集路径，即atlas路径，如果用的是官方的图或者提前注册过了，可以不写，一般为了不必要的麻烦都会顺带写上
                        11.image：string或function，指定配方在制作菜单中显示的图标文件名，或返回图标的函数，必须要和atlas中的tex配对，注意需要加.tex文件后缀
                        12.nameoverride：string，覆盖制作菜单中显示的配方名称
                        13.description：string，覆盖制作菜单中显示的描述
                        14.actionstr：string，自定义制作按钮显示的动作文字
                        15.hint_msg：string，配合force_hint使用，用于提示玩家解锁配方时需要的条件
                        16.force_hint：bool，是否强制显示本该被隐藏的锁定配方，举例：
                                        对于沃尔特的专属配方，当该配置为true时，如果玩家不是沃尔特：显示但锁定，提示需要沃尔特；如果是沃尔特但未学会技能：显示但锁定，提示需要学习技能。具体提示内容是根据hint_msg来决定的
                        17.testfn：function，自定义建造位置测试函数，用于验证是否可以在指定位置建造,返回值为bool，表示是否能够在该位置建造，参数如下：
                            [
                                1.pt（放置位置坐标，Vector3 或包含 x, y, z 的表）
                                2.rot（建筑的旋转角度，number）
                            ]

                        18.canbuild：自定义制作条件检查函数，返回一个布尔值和sting的error_msg，表示是否制作成功以及失败原因，函数参数详情如下：
                            [
                                recipe：(table) 配方对象实例，当前正在尝试制作的配方
                                builder：table，建造者实例，通常是玩家
                                pt ：(Vector3 或 nil)，可选，制作位置坐标（对于放置类物品）
                                rotation： (number或nil)可选，旋转角度
                                station：（table），可选，当前使用的制作站实体
                            ]
                        19.sg_state：string，覆盖制作时使用的状态图状态（旧名：buildingstate）
                        20.override_numtogive_fn：function，返回一个数字，用于动态计算制作数量的函数，会覆盖numtogive
                        21.build_mode：数字，指定建造模式，目前游戏支持的有：
                            [
                                BUILDMODE.NONE = 0（无特定模式）
                                BUILDMODE.LAND = 1（陆地建造）
                                BUILDMODE.WATER =2（ 水上建造）
                            ]
                        22.build_distance：number，建造距离，人物摆放建筑时需要走到鼠标一定范围内才会触发建造动作
                        23.no_deconstruction：bool或function，禁止拆解该物品，如果是true则完全禁止，如果是函数，参数为inst，能通过控制函数的返回值来达到部分禁止
                        24.decon_ignores_finiteuses：bool或function，用于决定分解物品时，是否要考虑物品的耐久度来计算返还材料的数量，如果是true则不考虑，如果是函数，参数为inst，能通过控制函数的返回值来达到部分情况考虑
                        25.manufactured：boolean，如果为true，由制作站处理物品创建，而不是建造者组件。举例：
                            当为false时，是由玩家的builder组件生成物品并放入背包。
                            当为true时，由制作台的prototyper组件的onactivate函数处理
                            具体例子就是官方的疯狂科学实验室，制作对应的药水后，制作台会将药水发射到玩家附近
                        26.station_tag：string，指定需要特定标签的制作站才能制作
                        27.limitedamount：number，设置配方的限量制作数量，即最多只能做几个
                        28.require_special_event：string，指定需要特定的特殊事件才能制作，如winter_feast表示只有冬季盛宴才能制作
                        29.dropitem：bool，制作完成后是掉落在地还是放入背包
                        30.fxover：table，用在制作菜单中为配方图标添加特效动画覆盖层。举例：
                            fxover={
                                bank="inventory_fx_shadow",
                                build="inventory_fx_shadow",
                                anim="idle"
                            }
                            官方通过这个参数为老麦的暗影魔术帽子添加了暗影特效
                        31.filter：string 或 table，指定配方在制作菜单中的过滤器分类，现在一般都不在这里写，而是直接在AddRecipe2的最后一项参数中填写
                        32.forward_ingredients：table，技当某个材料的基础配方被技能树锁定时，提供替代配方，举例：
                            [
                                no_builder_skill="walter_camp_rope",  -- 沃尔特野营技能会锁定这个配方
                                forward_ingredients={"walter_rope"}   -- 转发到沃尔特的绳子配方
                            ]
                            沃尔特学会野营技能后，普通绳子配方被锁定,当其他配方需要绳子作为材料时，自动使用沃尔特的特殊绳子配方,保证制作流程不会因技能树而中断
                        33.source_recipename：string，用于解构配方，指向原始制作配方，主要服务于薇诺娜的配方扫描器,举例:
                            [
                                {source_recipename = "steeringwheel_item"}
                            ]
                            玩家用薇诺娜扫描已部署的船舵,扫描器通过source_recipename找到原始的steeringwheel_item配方,解锁的是制作船舵的配方，而不是解构配方
                        34.allowautopick：bool，控制有特殊建造要求的物品是否可以被自动拾取系统收集。说明：
                            [
                                有builder_tag或builder_skill的配方 → 默认不能自动拾取,设置allowautopick = true → 覆盖默认行为，允许拾取
                                比如沃姆伍德有自动收集植物的能力，但默认情况下，有builder_skill要求的物品会被标记为donotautopick，而设置allowautopick = true可以让这些特殊物品重新被自动收集。

                            ]
                    }
        filters：table，用于设置配方在制作菜单中的过滤器分类。目前官方的分类如下：
                [
                    "TOOLS"：工具
                    "LIGHT"：光源
                    "PROTOTYPERS"：原型机和制作站
                    "REFINE"：精炼材料
                    "WEAPONS"：武器
                    "ARMOUR"：护甲
                    "CLOTHING"：服装
                    "RESTORATION"：治疗
                    "MAGIC"：魔法
                    "DECOR"：装饰
                    "STRUCTURES"：建筑
                    "CONTAINERS"：存储
                    "COOKING"：烹饪
                    "GARDENING"：食物和园艺
                    "FISHING"：钓鱼
                    "SEAFARING"：航海
                    "RIDING"：骑行
                    "WINTER"：冬季物品
                    "SUMMER"：夏季物品
                    "RAIN"：雨具
                ]

    }
]]



---@type data_destruction_recipes[]
local destruction_recipes = {
}

return data, destruction_recipes
