---@diagnostic disable: undefined-global, inject-field
local MakePlayerCharacter = require 'prefabs/player_common'
local PersonalData = require("core_stella/data/personal_settings")

---@alias stella_prefab
---| "stella"
---| "stella_sword"
---| "stella_hourglass"
---| "stella_hat"
---| "stella_backpack"

local avatar_name = 'stella'
local assets = {
	Asset('SCRIPT', 'scripts/prefabs/player_common.lua'),

	--人物皮肤
	Asset('ANIM', 'anim/' .. avatar_name .. '.zip'), --星璃
	Asset("ANIM", "anim/stella_skin1.zip"),       --鸽之星
	Asset("ANIM", "anim/stella_skin2.zip"),       --独角兽
	Asset("ANIM", "anim/stella_skin4.zip"),       --三色堇
	Asset("ANIM", "anim/zisesansejin.zip"),       --结城希亚
	Asset("ANIM", "anim/stella_skin5.zip"),       --圣园未花
	Asset("ANIM", "anim/stella_skin6.zip"),       --萌妹
	Asset("ANIM", "anim/stella_skin8.zip"),       --Vyrawna
	Asset("ANIM", "anim/stella_skin9.zip"),       --怀旧
	Asset("ANIM", "anim/march_seven.zip"),        --三月七
	Asset("ANIM", "anim/march_seven_sp.zip"),     --三月七SP
	-- Asset("ANIM", "anim/visuna.zip"),             --薇斯纳
	Asset("ANIM", "anim/asta.zip"),               --艾丝妲
	-- Asset("ANIM", "anim/silver_wolf.zip"),        --银狼
	Asset("ANIM", "anim/sandrone.zip"),           --桑多涅
	Asset("ANIM", "anim/fortuna.zip"),            --福尔图娜


	-- Asset("ANIM", "anim/hanako.zip"),             --花子
	Asset("ANIM", "anim/dragonlady.zip"), --墨玖
	Asset("ANIM", "anim/stella_skin_fine_1.zip"),
	Asset("ANIM", "anim/stella_skin_fine_2.zip"),
	--灵魂，有一些皮肤没有
	Asset('ANIM', 'anim/ghost_' .. avatar_name .. '_build.zip'),
	Asset("ANIM", "anim/ghost_stella_skin2_build.zip"),
	Asset("ANIM", "anim/ghost_stella_skin4_build.zip"),
	Asset("ANIM", "anim/ghost_stella_skin5_build.zip"),
	Asset("ANIM", "anim/ghost_stella_skin8_build.zip"),
	Asset("ANIM", "anim/ghost_stella_skin_fine_2_build.zip"),
	Asset("ANIM", "anim/ghost_dragonlady_build.zip"),
	-- Asset("ANIM", "anim/ghost_hanako_build.zip"),
}

local prefabs = { "stella_backpack", "stella_libao" }
for _, definition in ipairs(PersonalData.starting) do
	for _, option in ipairs(definition.options) do
		if type(option.value) == "string" then prefabs[#prefabs + 1] = option.value end
	end
end
---------------------------------------------------------------------------
---------------------------------------------------------------------------
local function onbecamehuman(inst, data, isloading)
	inst.components.locomotor:SetExternalSpeedMultiplier(inst, avatar_name .. '_speed_mod', 1)
	-- 只有通过星源复活才补满三维并扣除星源
	if inst._stella_fullrevive then
		if inst.components.health then
			inst.components.health:SetPercent(1)
		end
		if inst.components.sanity then
			inst.components.sanity:SetPercent(1)
		end
		if inst.components.hunger then
			inst.components.hunger:SetPercent(1)
		end
		-- 复活时扣除星源
		if inst._stella_need_cost_corelia and inst.components.stella_corelia then
			inst.components.stella_corelia:DoDelta(-100)
		end
		inst._stella_fullrevive = nil
		inst._stella_need_cost_corelia = nil
	end
end

local function onbecameghost(inst, data)
	inst.components.locomotor:RemoveExternalSpeedMultiplier(inst, avatar_name .. '_speed_mod')

	-- 死亡5秒后判断是否复活
	inst:DoTaskInTime(5, function()
		if inst.components.stella_corelia and inst.components.stella_corelia:GetVal() > 100 then
			inst._stella_need_cost_corelia = true -- 标记需要扣除星源
			inst._stella_fullrevive = true -- 标记为星源复活
			inst:PushEvent("respawnfromghost")
		end
	end)
end
---------------------------------------------------------------------------
---------------------------------------------------------------------------

local function OnSave(inst, data)

end

local function onload(inst, data)
	inst.components.stella_personalsettings:LoadedExisting()
	inst:ListenForEvent('ms_respawnedfromghost', onbecamehuman)
	inst:ListenForEvent('ms_becameghost', onbecameghost)

	if inst:HasTag('playerghost') then
		onbecameghost(inst)
	else
		onbecamehuman(inst)
	end
end

----隐藏身体，头部装备，手部武器
local function Onstella_equip(inst)
	if not inst or not inst:IsValid() then return end
	inst:DoTaskInTime(0, function()
		if not inst:IsValid() then return end
		for key, symbols in pairs({hide_hat={"swap_hat"},hide_body={"swap_body","swap_body_tall"}}) do
			for _, symbol in ipairs(symbols) do
				if PersonalData.Get(inst,key) then inst.AnimState:HideSymbol(symbol)
				else inst.AnimState:ShowSymbol(symbol) end
			end
		end
		local inventory=inst.components.inventory
		local item=inventory and inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
		local saved=inst._stella_weapon_appearance
		if saved and saved.item~=item then inst._stella_weapon_appearance=nil;saved=nil end
		local weapon=item and item.components.weapon
		local excluded=item and (item.prefab:sub(1,7)=="stella_" or item.components.tool or item.prefab=="sword_lunarplant")
		if PersonalData.Get(inst,"hide_weapon") and weapon and not excluded and (weapon.attackrange or 0)<=2 then
			local build,symbol=inst.AnimState:GetSymbolOverride("swap_object")
			if not saved or build~="swap_stella_sword" then
				inst._stella_weapon_appearance={item=item,build=build,symbol=symbol}
			end
			inst.AnimState:OverrideSymbol("swap_object","swap_stella_sword","swap_stella_sword")
		elseif saved then
			if saved.build then inst.AnimState:OverrideSymbol("swap_object",saved.build,saved.symbol)
			else inst.AnimState:ClearOverrideSymbol("swap_object") end
			inst._stella_weapon_appearance=nil
		end
	end)
end

local function fakeUnlockRecipe(self, recname, ...)
	if not (self.inst and self.inst:HasTag("stella")) then
		if self.stella_oldUnlockRecipe then
			return self.stella_oldUnlockRecipe(self, recname, ...)
		end
		return
	end
	if self.stella_oldUnlockRecipe then
		local recipe = GetValidRecipe(recname)
		if recipe and recipe.nounlock then
			recipe.nounlock = false
			self.stella_oldUnlockRecipe(self, recname, ...)
			recipe.nounlock = true
		else
			self.stella_oldUnlockRecipe(self, recname, ...)
		end
	end
end

--自动照顾农作物
local function Stella_AutoTendPlants(inst)
	if inst.stella_plant_task then
		inst.stella_plant_task:Cancel()
	end
	inst.stella_plant_task = inst:DoPeriodicTask(1, function()
		if inst:IsValid() and not inst:HasTag("playerghost") then
			local x, y, z = inst.Transform:GetWorldPosition()
			-- 查找附近的农作物
			local plants = TheSim:FindEntities(x, y, z, 8, { "tendable_farmplant", }, { "INLIMBO" })
			for _, plant in ipairs(plants) do
				if plant.components.farmplanttendable then
					if plant.components.farmplanttendable:TendTo(nil) then
						-- 每照顾一个作物回复1点星源
						if inst.components.stella_corelia then
							inst.components.stella_corelia:DoDelta(1)
						end
					end
				end
			end
		end
	end)
end

--监听击杀事件
local function OnKilled(inst, data)
	if not (inst.components and inst.components.stella_corelia) then return end
	local victim = data and data.victim
	if not (victim and victim:IsValid() and victim.components and victim.components.health) then return end

	local val = 0
	if victim:HasTag("epic") or victim:HasTag("boss") then
		val = 50
	else
		local maxhp = victim.components.health.maxhealth or 0
		if maxhp <= 100 then
			val = 3
		elseif maxhp <= 300 then
			val = 5
		elseif maxhp <= 500 then
			val = 10
		elseif maxhp <= 1000 then
			val = 20
		end
	end

	if val > 0 then
		inst.components.stella_corelia:DoDelta(val)
	end
end

-- 扣san时回复等量生命，扣生命时回复等量san
local function OnSanityDelta(inst, data)
	if inst._stella_ignore_sanity or (not PersonalData.Get(inst, "zhuanhuan")) then return end
	if data and data.oldpercent and data.newpercent and data.newpercent < data.oldpercent then
		local max = inst.components.sanity.max
		local delta = (data.oldpercent - data.newpercent) * max * PersonalData.Get(inst, "zhuanhuan")
		if delta > 0 and inst.components.health and not inst.components.health:IsDead() then
			inst._stella_ignore_health = true
			inst.components.health:DoDelta(delta)
			inst._stella_ignore_health = nil
		end
	end
end

local function OnHealthDelta(inst, data)
	if inst._stella_ignore_health or (not PersonalData.Get(inst, "zhuanhuan")) then return end
	if data and data.oldpercent and data.newpercent and data.newpercent < data.oldpercent then
		local max = inst.components.health.maxhealth
		local delta = (data.oldpercent - data.newpercent) * max * PersonalData.Get(inst, "zhuanhuan")
		if delta > 0 and inst.components.sanity then
			inst._stella_ignore_sanity = true
			inst.components.sanity:DoDelta(delta)
			inst._stella_ignore_sanity = nil
		end
	end
end

local function onsanitymodechanged(inst, data)
	onsanitydelta(inst)
end

local PLANTS_RANGE = 1
local MAX_PLANTS = 18
local PLANTFX_TAGS = { "wormwood_plant_fx" }
local function PlantTick(inst) -- 步步生花
	if inst.sg:HasStateTag("ghostbuild") or inst.components.health:IsDead() or not inst.entity:IsVisible() then
		return
	end

	local chance = TheWorld.state.isspring and 1
		or TheWorld.state.issummer and 3 / 4
		or TheWorld.state.isautumn and 2 / 4
		or TheWorld.state.iswinter and 1 / 4
		or 1                                                                  -- 长花概率

	if (chance < 1 and math.random() > chance) or inst:GetCurrentPlatform() then -- GetCurrentPlatform 获取当前平台
		return
	end

	local x, y, z = inst.Transform:GetWorldPosition()
	if #TheSim:FindEntities(x, y, z, PLANTS_RANGE, PLANTFX_TAGS) < MAX_PLANTS then -- 若生成的特效花小于最大数量
		local map = TheWorld.Map
		local pt = Vector3(0, 0, 0)
		local offset = FindValidPositionByFan(math.random() * 2 * PI, math.random() * PLANTS_RANGE, 3, -- 确定位置是否可以生成?
			function(offset)
				pt.x = x + offset.x
				pt.z = z + offset.z
				return map:CanPlantAtPoint(pt.x, 0, pt.z)
					and #TheSim:FindEntities(pt.x, 0, pt.z, .5, PLANTFX_TAGS) < 3
					and map:IsDeployPointClear(pt, nil, .5)
					and not map:IsPointNearHole(pt, .4)
			end
		)
		if offset then
			local plant = SpawnPrefab("wormwood_plant_fx")
			plant.Transform:SetPosition(x + offset.x, 0, z + offset.z)
			-- 随机选择 选择最近没有使用过的花
			local rnd = math.random()
			rnd = table.remove(inst.plantpool, math.clamp(math.ceil(rnd * rnd * #inst.plantpool), 1, #inst.plantpool))
			table.insert(inst.plantpool, rnd)
			plant:SetVariation(rnd)
		end
	end
end

--精神光环,30/min
local function CalcSanityAura(inst)
	return 30 / 54
end

local function ReticuleTargetAllowWaterFn()
	local player = ThePlayer
	local ground = TheWorld.Map
	local pos = Vector3()
	for r = 7, 0, -.25 do
		pos.x, pos.y, pos.z = player.entity:LocalToWorldSpace(r, 0, 0)
		if ground:IsPassableAtPoint(pos.x, 0, pos.z, true) and not ground:IsGroundTargetBlocked(pos) then
			return pos
		end
	end
	return pos
end


local EMPTY_SPELLS = {}
local SPELLBOOK_RADIUS = 100
local SPELLBOOK_FOCUS_RADIUS = SPELLBOOK_RADIUS + 2

local function SetupMagicWheel(inst)
	inst:AddComponent("spellbook")
	inst.components.spellbook:SetRequiredTag("stella")
	inst.components.spellbook:SetRadius(SPELLBOOK_RADIUS)
	inst.components.spellbook:SetFocusRadius(SPELLBOOK_FOCUS_RADIUS)
	inst.components.spellbook:SetItems(EMPTY_SPELLS)
	inst.components.spellbook.opensound = "meta5/woby/bigwoby_actionwheel_UI"
	inst.components.spellbook.CanBeUsedBy = function(self, doer)
		if inst ~= nil and inst:IsValid() and doer:HasTag("stella") and self.items ~= nil and #self.items > 0 then
			return true
		end
		return false
	end

	inst:AddComponent("aoetargeting")
	inst.components.aoetargeting:SetAllowWater(true)
	inst.components.aoetargeting.reticule.targetfn = ReticuleTargetAllowWaterFn
	inst.components.aoetargeting.reticule.validcolour = { 1, .75, 0, 1 }
	inst.components.aoetargeting.reticule.invalidcolour = { .5, 0, 0, 1 }
	inst.components.aoetargeting.reticule.ease = true
	inst.components.aoetargeting.reticule.mouseenabled = true
	inst.components.aoetargeting.reticule.twinstickmode = 1
	inst.components.aoetargeting.reticule.twinstickrange = 8
	inst.components.aoetargeting:SetRange(25)
	inst.components.aoetargeting.alwaysvalid = true
end

local SPELLS = require("core_stella/data/stella_wheel")
local function updatespells(player)
	if player == nil and not TheWorld.ismastersim then
		player = ThePlayer or nil
	end
	local spells = shallowcopy(EMPTY_SPELLS)
	if player ~= nil and player:HasTag("stella") then
		for i, v in pairs(SPELLS) do
			table.insert(spells, v)
		end
	end
	player.components.spellbook:SetItems(spells)
end

local function SuperJumpSpellFn(weapon, doer, pos)
	return true
end
---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- 主/客机
local common_postinit = function(inst)
	inst:AddTag(avatar_name)
	inst:AddTag('reader')                         --读书
	inst:AddTag('magician')                       --魔法
	inst:AddTag("chessfriend")                    --不惊扰齿轮怪
	inst:AddTag('gestaltprotection')              --不被月亮虚影攻击
	inst:AddTag("stronggrip")                     --不会脱手
	inst:AddTag("dl_dragonlady")                  --墨玖
	inst:AddTag("spiderdisguise")                 --蜘蛛帽
	inst:AddTag('fastpicker')                     --快速采集
	inst:AddTag('stella_basic')                   --基础皮肤

	if TheNet:GetServerGameMode() == "quagmire" then --熔炉相关
		inst:AddTag("quagmire_foodie")
		inst:AddTag("quagmire_shopper")
	end
	inst.MiniMapEntity:SetIcon(avatar_name .. ".tex")
	SetupMagicWheel(inst)
	inst:DoTaskInTime(0, updatespells)
end
-- 主机
local master_postinit = function(inst)
	inst.starting_inventory = {}
	inst:AddComponent("stella_personalsettings")
	inst.OnNewSpawn = function(player) player.components.stella_personalsettings:NewSpawn() end

	inst.talker_path_override = "stella/" --路径
	inst.soundsname = 'stella'         --语音
	-- inst.SoundEmitter:SetVolume('stella',1.5) --设置音量，似乎没用?

	inst.components.health:SetMaxHealth(TUNING[string.upper(avatar_name) .. '_HEALTH'])
	inst.components.hunger:SetMax(TUNING[string.upper(avatar_name) .. '_HUNGER'])
	inst.components.sanity:SetMax(TUNING[string.upper(avatar_name) .. '_SANITY'])

	inst.components.foodaffinity:AddPrefabAffinity("taffy", TUNING.AFFINITY_15_CALORIES_HUGE) --最喜欢的食物是太妃糖

	inst.components.locomotor.walkspeed = 8                                                --行走速度

	inst.components.health.disable_penalty = true                                          --没有死亡惩罚

	inst.components.talker.speechsymbol = "stella"                                         --台词

	inst.components.sanity.night_drain_mult = 0                                            --免疫夜晚理智流失

	inst.components.sanity.neg_aura_mult = 0                                               --免疫怪物带来的理智流失

	inst.components.hunger.hungerrate = 1 * TUNING.WILSON_HUNGER_RATE                      --饥饿速度

	inst.components.builder.science_bonus = 2                                              --二本科技

	inst.skeleton_prefab = nil                                                             --没有骨架

	inst.OnSave = OnSave
	inst.OnLoad = onload

	-- inst.OnNewSpawn = onload
	-- inst.AnimState:SetBloomEffectHandle(resolvefilepath("scripts/shader/i2song.ksh"))

	inst:AddComponent("reader")
	inst:AddComponent("magician")
	inst:AddComponent("stella_xiaoxing") --小星
	inst:AddComponent('stella_corelia') --星源
	inst:AddComponent('stella_steal') --虚空窃手
	inst:AddComponent('stella_wheel') --轮盘魔法
	inst:AddComponent('stella_fly')   --飞行
	inst:AddComponent('stella_aurora') --星辉流光（常驻着色器，画面在 hooks/stella_shader.lua）
	inst:AddComponent("stella_wp_trinity_enemyselect")
	inst:AddComponent("aoespell")     --aoe法术
	inst.components.aoespell:SetSpellFn(SuperJumpSpellFn)

	-- inst:AddComponent("prototyper") --二本科技
	-- inst.components.prototyper.trees = TUNING.PROTOTYPER_TREES.ALCHEMYMACHINE

	-- inst:AddComponent('stella_health')                                     --最大生命提升

	inst.components.planardefense:AddBonus(inst, 25, "stella_combat_defense") --25位面防御

	-- inst:ListenForEvent("sanitymodechanged", onsanitymodechanged)
	-- inst:ListenForEvent("sanitydelta", onsanitydelta)

	inst:ListenForEvent("sanitydelta", OnSanityDelta)
	inst:ListenForEvent("healthdelta", OnHealthDelta)

	inst:AddComponent("sanityaura")
	inst.components.sanityaura.aurafn = CalcSanityAura

	if inst.components.luckuser then
		inst.components.luckuser:SetLuckSource(1, "stella_start_luck") --自带1幸运
	end

	-- inst.components.builder.stella_oldUnlockRecipe = inst.components.builder.UnlockRecipe --不会遗忘制作过的配方
	-- inst.components.builder.UnlockRecipe = fakeUnlockRecipe

	if inst.components.cursable then --免疫猴子诅咒
		inst.components.cursable.IsCursable = function(...)
			return false
		end
		inst.components.cursable.ApplyCurse = function(...)
		end
	end

	inst._stella_apply_personal_settings = function(player)
		if PersonalData.Get(player,"walk") then
			if not player.planttask then
				player.plantpool = {1,2,3,4}
				player.planttask = player:DoPeriodicTask(.25,PlantTick)
			end
		elseif player.planttask then
			player.planttask:Cancel();player.planttask=nil
		end
		Onstella_equip(player)
	end

	inst:DoTaskInTime(0, function()
		--免疫查理肘击
		if inst.components.grue then
			inst.components.grue:AddImmunity("stella_charlie")
		end
		inst:PushEvent('on_enable_better_nightvision_dirty')
	end)
	-- inst.components.builder:GiveAllRecipes()

	inst:ListenForEvent("equip", Onstella_equip)
	inst:ListenForEvent("Onstella_equip", Onstella_equip)
	inst:ListenForEvent("killed", OnKilled) --监听击杀事件

	Stella_AutoTendPlants(inst)          --自动照料农作物
end



-- 人物皮肤
local function MakeSTELLASkin(name, data, notemp, free)
	local d = {}
	d.rarity = '典藏'
	d.rarityorder = 2
	d.raritycorlor = { 0 / 255, 255 / 255, 249 / 255, 1 }
	d.release_group = -1001
	d.skin_tags = { 'BASE', avatar_name, 'CHARACTER' }
	d.skins = {
		normal_skin = name,
		ghost_skin = 'ghost_' .. avatar_name .. '_build'
	}
	if not free then
		d.checkfn = STELLA_API.STELLASkinCheckFn
		d.checkclientfn = STELLA_API.STELLASkinCheckFn
	end
	d.share_bigportrait_name = avatar_name
	d.FrameSymbol = 'Reward'
	for k, v in pairs(data) do
		d[k] = v
	end
	STELLA_API.MakeCharacterSkin(avatar_name, name, d)
	if not notemp then
		local d2 = shallowcopy(d)
		d2.rarity = '限时体验'
		d2.rarityorder = 80
		d2.raritycorlor = { 0.957, 0.769, 0.188, 1 }
		d2.FrameSymbol = 'heirloom'
		d2.name = data.name .. '(限时)'
		STELLA_API.MakeCharacterSkin(avatar_name, name .. '_tmp', d2)
	end
end

function MakeSTELLAFreeSkin(name, data)
	MakeSTELLASkin(name, data, true, true)
end

MakeSTELLAFreeSkin(avatar_name .. '_none', {
	name = '星璃', -- 皮肤的名称
	des = '*可爱捏', -- 皮肤界面的描述
	quotes = '\'你好呀\'', -- 选人界面的描述
	rarity = '经典', -- 珍惜度 官方不存在的珍惜度则直接覆盖字符串
	rarityorder = 1, -- 珍惜度的排序 用于按优先级排序 基本没啥用
	raritycorlor = { 189 / 255, 73 / 255, 73 / 255, 1 }, -- {R,G,B,A}
	skins = { normal_skin = avatar_name, ghost_skin = 'ghost_' .. avatar_name .. '_build' },
	build_name_override = avatar_name,
	share_bigportrait_name = avatar_name .. '_none',
})


MakeSTELLAFreeSkin('stella_skin1', {
	name = '咕咕星',
	des = '*可爱捏',
	quotes = '\'你好呀\'',
	rarity = '联动',
	rarityorder = 2,
	raritycorlor = { 0.5, 0.8, 1, 1 },
	skins = { normal_skin = 'stella_skin1', ghost_skin = 'ghost_' .. avatar_name .. '_build' },
	build_name_override = 'stella_skin1',
	share_bigportrait_name = avatar_name .. '_none',
})

MakeSTELLAFreeSkin("stella_skin2", {
	name = "独角兽",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "联动",
	rarityorder = 3,
	raritycorlor = { 0.5, 0.8, 1, 1 },
	skins = { normal_skin = "stella_skin2", ghost_skin = "ghost_stella_skin2_build" },
	build_name_override = "stella_skin2",
	share_bigportrait_name = avatar_name .. '_none',
})

MakeSTELLAFreeSkin("stella_skin3", {
	name = "阿堇",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "联动",
	rarityorder = 4,
	raritycorlor = { 0.5, 0.8, 1, 1 },
	skins = { normal_skin = "zisesansejin", ghost_skin = 'ghost_' .. avatar_name .. '_build' },
	build_name_override = "zisesansejin",
	share_bigportrait_name = avatar_name .. '_none',
})

MakeSTELLAFreeSkin("stella_skin4", {
	name = "结城希亚",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "联动",
	rarityorder = 5,
	raritycorlor = { 0.6, 0.3, 0.8, 1 },
	skins = { normal_skin = "stella_skin4", ghost_skin = 'ghost_stella_skin4_build' },
	build_name_override = "stella_skin4",
	share_bigportrait_name = avatar_name .. '_none',
})

MakeSTELLAFreeSkin("stella_skin5", {
	name = "圣园未花",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "联动",
	rarityorder = 6,
	raritycorlor = { 1, 0.6, 0.9, 1 },
	skins = { normal_skin = "stella_skin5", ghost_skin = 'ghost_stella_skin5_build' },
	build_name_override = "stella_skin5",
	share_bigportrait_name = avatar_name .. '_none',
})

MakeSTELLAFreeSkin("stella_skin6", {
	name = "萌妹I72",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "联动",
	rarityorder = 7,
	raritycorlor = { 1, 0.95, 0.3, 1 },
	skins = { normal_skin = "stella_skin6", ghost_skin = 'ghost_' .. avatar_name .. '_build' },
	build_name_override = "stella_skin6",
	share_bigportrait_name = avatar_name .. '_none',
})

MakeSTELLAFreeSkin("stella_skin7", {
	name = "墨玖",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "联动",
	rarityorder = 8,
	raritycorlor = { 1, 0.95, 0.3, 1 },
	skins = { normal_skin = "dragonlady", ghost_skin = 'ghost_dragonlady_build' },
	build_name_override = "dragonlady",
	share_bigportrait_name = avatar_name .. '_none',
})

MakeSTELLAFreeSkin("stella_skin8", {
	name = "Vyrawna",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "联动",
	rarityorder = 9,
	raritycorlor = { 1, 0.95, 0.3, 1 },
	skins = { normal_skin = "stella_skin8", ghost_skin = 'ghost_stella_skin8_build' },
	build_name_override = "stella_skin8",
	share_bigportrait_name = 'stella_skin8',
})

MakeSTELLAFreeSkin("stella_skin9", {
	name = "怀旧",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "典藏",
	rarityorder = 10,
	raritycorlor = { 1, 0.95, 0.3, 1 },
	skins = { normal_skin = "stella_skin9", ghost_skin = 'ghost_' .. avatar_name .. '_build' },
	build_name_override = "stella_skin9",
	share_bigportrait_name = avatar_name .. '_none',
})


MakeSTELLAFreeSkin("march_seven", {
	name = "三月七",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "典藏",
	rarityorder = 11,
	raritycorlor = { 1, 0.95, 0.3, 1 },
	skins = { normal_skin = "march_seven", ghost_skin = 'ghost_' .. avatar_name .. '_build' },
	build_name_override = "march_seven",
	share_bigportrait_name = avatar_name .. '_none',
})


MakeSTELLAFreeSkin("march_seven_sp", {
	name = "三月七（巡猎）",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "典藏",
	rarityorder = 12,
	raritycorlor = { 1, 0.95, 0.3, 1 },
	skins = { normal_skin = "march_seven_sp", ghost_skin = 'ghost_' .. avatar_name .. '_build' },
	build_name_override = "march_seven_sp",
	share_bigportrait_name = avatar_name .. '_none',
})

-- MakeSTELLAFreeSkin("visuna", {
-- 	name = "薇斯纳",
-- 	des = "*可爱捏",
-- 	quotes = "'你好呀'",
-- 	rarity = "典藏",
-- 	rarityorder = 8,
-- 	raritycorlor = { 1, 0.95, 0.3, 1 },
-- 	skins = { normal_skin = "visuna", ghost_skin = 'ghost_' .. avatar_name .. '_build' },
-- 	build_name_override = "visuna",
-- 	share_bigportrait_name = avatar_name .. '_none',
-- })

MakeSTELLAFreeSkin("asta", {
	name = "艾丝妲",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "典藏",
	rarityorder = 13,
	raritycorlor = { 1, 0.95, 0.3, 1 },
	skins = { normal_skin = "asta", ghost_skin = 'ghost_' .. avatar_name .. '_build' },
	build_name_override = "asta",
	share_bigportrait_name = avatar_name .. '_none',
})

MakeSTELLAFreeSkin("sandrone", {
	name = "桑多涅",
	des = "*可爱捏",
	quotes = "'你好呀'",
	rarity = "典藏",
	rarityorder = 14,
	raritycorlor = { 1, 0.95, 0.3, 1 },
	skins = { normal_skin = "sandrone", ghost_skin = 'ghost_' .. avatar_name .. '_build' },
	build_name_override = "sandrone",
	share_bigportrait_name = avatar_name .. '_none',
})

-- MakeSTELLAFreeSkin("fortuna", {
-- 	name = "福尔图娜",
-- 	des = "*可爱捏",
-- 	quotes = "'你好呀'",
-- 	rarity = "典藏",
-- 	rarityorder = 15,
-- 	raritycorlor = { 1, 0.95, 0.3, 1 },
-- 	skins = { normal_skin = "fortuna", ghost_skin = 'ghost_' .. avatar_name .. '_build' },
-- 	build_name_override = "fortuna",
-- 	share_bigportrait_name = avatar_name .. '_none',
-- })

-- MakeSTELLAFreeSkin("silver_wolf", {
-- 	name = "银狼",
-- 	des = "*可爱捏",
-- 	quotes = "'你好呀'",
-- 	rarity = "典藏",
-- 	rarityorder = 8,
-- 	raritycorlor = { 1, 0.95, 0.3, 1 },
-- 	skins = { normal_skin = "silver_wolf", ghost_skin = 'ghost_' .. avatar_name .. '_build' },
-- 	build_name_override = "silver_wolf",
-- 	share_bigportrait_name = avatar_name .. '_none',
-- })

return MakePlayerCharacter(avatar_name, prefabs, assets, common_postinit, master_postinit, prefabs)
