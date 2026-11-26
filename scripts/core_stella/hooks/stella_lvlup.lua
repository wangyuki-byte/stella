---@diagnostic disable: lowercase-global, undefined-global, trailing-space, missing-parameter, inject-field

local containers = require "containers"
local params = containers.params

params.stella_sharkitten = deepcopy(params.chester)
params.stella_sharkitten.widget.buttoninfo = nil


params.stella_tigershark = deepcopy(params.chester)
params.stella_tigershark.widget.buttoninfo = nil

params.stella_cookpot = deepcopy(params.cookpot)

params.stella_cookpot_2 = deepcopy(params.cookpot)

FUELTYPE = GLOBAL.FUELTYPE or {}
FUELTYPE.STELLA_LIGHTBURN = "STELLA_LIGHTBURN"


--配方名前缀喵
local recname = "stella_gem1"
--商品信息
local NewWares = {
    ["stella_gem1"] = { --商品prefab
        min = 1,
        max = 2,
        limit = 3, --进货最小值、进货最大值、库存最大值   （16分钟进货一次）
        ingredients = { Ingredient("moonrocknugget", 15), }, --配方
        numtogive = 1, --每次交易数量(可nil)
        des = "我就知道你需要这个", --配方描述（可nil）
    },
}

for product, v in pairs(NewWares) do
    local recipename = recname .. product
    STRINGS.RECIPE_DESC[string.upper(recipename)] = v.des
    v.recipe = recipename
    AddRecipe2(recipename, v.ingredients, TECH.LOST,
        {
            limitedamount = true,
            nounlock = true,
            actionstr = "WANDERINGTRADERSHOP",
            sg_state = "give",
            product = product,
            numtogive = v.numtogive,
            description = recipename,
        })
end

local function RerollWares(inst, wares, ...)
    inst:AddWares(NewWares)
    return inst.stella_gem1(inst, ...)
end

AddPrefabPostInit("wanderingtrader", function(inst)
    if inst.RerollWares then
        inst.stella_gem1 = inst.RerollWares
        inst.RerollWares = RerollWares
    end
end)

--能力值配方
local function AddNewCharacterIngredient(Builder)
    local old_HasCharacterIngredient = Builder.HasCharacterIngredient
    function Builder:HasCharacterIngredient(ingredient)
        if ingredient.type == CHARACTER_INGREDIENT.STELLA_CORELIA then
            local amount_required = ingredient.amount
            local current = 0
            if self.inst.components.stella_corelia ~= nil then
                current = math.ceil(self.inst.components.stella_corelia.val)
            elseif self.inst.replica.stella_corelia ~= nil then
                current = math.ceil(self.inst.replica.stella_corelia:GetVal())
            end
            return current >= amount_required, current
        end
        return old_HasCharacterIngredient(self, ingredient)
    end

    local old_RemoveIngredients = Builder.RemoveIngredients
    if not old_RemoveIngredients then
        return
    end
    function Builder:RemoveIngredients(ingredients, recname, discounted)
        if self.freebuildmode then
            return
        end
        local recipe = AllRecipes[recname]
        if recipe then
            for k, v in pairs(recipe.character_ingredients) do
                if v.type == CHARACTER_INGREDIENT.STELLA_CORELIA then
                    self.inst.components.stella_corelia:DoDelta(-v.amount)
                end
            end
        end
        old_RemoveIngredients(self, ingredients, recname, discounted)
    end
end


AddComponentPostInit("builder", function(self)
    AddNewCharacterIngredient(self)

    local old_RemoveIngredients = self.RemoveIngredients
    function self:RemoveIngredients(ingredients, recname, discounted)
        if self.inst.components.inventory:EquipHasTag('stella_hat2') and math.random() < 0.5 then
            return
        end
        return old_RemoveIngredients(self, ingredients, recname, discounted)
    end

end)

AddClassPostConstruct("components/builder_replica", function(self)
    AddNewCharacterIngredient(self)
end)


-- --剑和背包的升级组件
-- AddPrefabPostInit('stella_sword', function(inst)
--     if not TheWorld.ismastersim then
--         return inst
--     end
--     inst:AddComponent("stella_sword_lvlup")
-- end)

-- AddPrefabPostInit('stella_backpack', function(inst)
--     if not TheWorld.ismastersim then
--         return inst
--     end
--     inst:AddComponent("stella_backpack_lvlup")
-- end)


--宝箱
AddPrefabPostInit("rabbithole", function(inst)
    if not TheWorld.ismastersim then return end

    local old_onfinish = inst.components.workable and inst.components.workable.onfinish
    inst.components.workable:SetOnFinishCallback(function(inst, worker)
        -- 20%概率生成宝箱
        if math.random() < 0.2 then
            local x, y, z = inst.Transform:GetWorldPosition()
            local box = SpawnPrefab("stella_box")
            if box then
                box.Transform:SetPosition(x, y, z)
            end
        end
        if old_onfinish then
            old_onfinish(inst, worker)
        end
    end)
end)
AddPrefabPostInit("pandoraschest", function(inst)
    if not TheWorld.ismastersim then return end
    -- 只生成一个神秘宝箱，且最多存在一个
    inst:DoTaskInTime(0, function()
        if inst.components.container then
            local count = 0
            for k, v in pairs(inst.components.container.slots) do
                if v and v.prefab == "stella_box" then
                    count = count + 1
                end
            end
            if count < 1 then
                local loot = SpawnPrefab("stella_box")
                if loot then
                    inst.components.container:GiveItem(loot)
                end
            end
        end
    end)
end)


-- local boss_list = {
--     "leif", "bearger", "dragonfly", "moose", "beequeen", "toadstool_dark", "toadstool",
--     "klaus", "malbatross", "crabking", "antlion", "minotaur", "ancient_herald",
--     "stalker_atrium", "lordfruitfly", "eyeofterror", "twinofterror2", "alterguardian_phase3",
--     "celestialchampion", "spiderqueen", "warg", "deerclops", "mutatedwarg", "mutateddeerclops", "mutatedbearger",
--     "sharkboi", "worm_boss", "alterguardian_phase4_lunarrift"
-- }

-- for _, prefab in ipairs(boss_list) do
--     AddPrefabPostInit(prefab, function(inst)
--         if not TheWorld.ismastersim then return end
--         if inst.components.lootdropper then
--             inst.components.lootdropper:AddChanceLoot("stella_key", 0.5)  -- 50%掉落钥匙
--             inst.components.lootdropper:AddChanceLoot("stella_gem1", 0.5) -- 50%掉落
--         end
--     end)
-- end

--给boss增加掉落
-- AddComponentPostInit("lootdropper", function(self)
--     self.inst:DoTaskInTime(0, function()
--         if self.inst:HasTag('epic') then
--             self.inst.components.lootdropper:AddChanceLoot("stella_key", 0.5)  -- 50%掉落钥匙
--             self.inst.components.lootdropper:AddChanceLoot("stella_gem1", 0.5) -- 50%掉落
--         end
--     end)
-- end)

--给boss增加掉落
AddPrefabPostInitAny(function(inst)
    if not TheWorld.ismastersim then return end
    if inst:HasTag('epic') and inst.components.lootdropper then
        inst.components.lootdropper:AddChanceLoot("stella_key", 0.1)  -- 10%掉落钥匙
        inst.components.lootdropper:AddChanceLoot("stella_gem1", 0.5) -- 50%掉落
    end
end)

--击败犀牛获得武器
AddPrefabPostInit("minotaur", function(inst)
    if not TheWorld.ismastersim then return end
    if inst.components.lootdropper then
        inst.components.lootdropper:AddChanceLoot("stella_gezhixing_sword", 1) -- 100%掉落
    end
end)

AddPrefabPostInit("dragonfly", function(inst)
    if not TheWorld.ismastersim then return end
    if inst.components.lootdropper then
        inst.components.lootdropper:AddChanceLoot("stella_potion_copy_blueprint", 1) -- 100%掉落
    end
end)

AddPrefabPostInit("beequeen", function(inst)
    if not TheWorld.ismastersim then return end
    if inst.components.lootdropper then
        inst.components.lootdropper:AddChanceLoot("stella_hat2_blueprint", 1) -- 100%掉落
    end
end)

AddPrefabPostInit("daywalker2", function(inst)
    if not TheWorld.ismastersim then return end
    if inst.components.lootdropper then
        inst.components.lootdropper:AddChanceLoot("stella_book_2", 1) -- 100%掉落
    end
end)


AddPlayerPostInit(function(inst)
    if inst.prefab ~= "stella" then return end
    inst:ListenForEvent("oneat", function(inst, data)
        if not data or not data.food or not inst.components.stella_corelia then
            return
        end
        local food = data.food
        local hunger = 0
        if food.components.edible and food.components.edible.hungervalue then
            hunger = food.components.edible.hungervalue
        end
        -- 统计吃的次数
        local fname = food.prefab or "unknown"
        -- 计算基础回复
        local add = 0
        if fname == "taffy" then
            add = 50
        elseif fname == "stella_nongsuo" then
            add = 0
        elseif hunger < 25 then
            add = 5
        elseif hunger < 50 then
            add = 10
        elseif hunger < 100 then
            add = 20
        else -- hunger >= 100
            add = 30
        end
        if add > 0 then
            if inst.components.stella_corelia then
                inst.components.stella_corelia:DoDelta(add)
            end
        end
    end)
end)


local Combat = require "components/combat"
--新版 combat 把 GetAttacked 拆成 GetAttacked_Internal(普攻/范围/反伤/重定向都直接调 Internal),
--  这里必须包 Internal 才能覆盖全部伤害; 旧版没有 Internal 时回退包 GetAttacked。
local old_GetAttacked = Combat.GetAttacked_Internal
local wrap_internal = old_GetAttacked ~= nil
if not wrap_internal then
    old_GetAttacked = Combat.GetAttacked
end

local function OnGetAttacked(self, attacker, damage, weapon, stimuli, spdamage, from_doattack, ...)
    if self.inst and self.inst.components.inventory and self.inst.components.inventory:EquipHasTag("stella_armor") then
        if attacker and attacker.components.health then
            attacker.components.health:DoDelta(-damage, false, "stella_armor", true, nil, self.inst)
        end
    end
    if self.inst and self.inst.stella_forcefield then
        return 0 -- 有护盾标记时直接免疫伤害
    end
    return old_GetAttacked(self, attacker, damage, weapon, stimuli, spdamage, from_doattack, ...)
end

if wrap_internal then
    Combat.GetAttacked_Internal = OnGetAttacked
else
    Combat.GetAttacked = function(self, attacker, damage, weapon, stimuli, spdamage, ...)
        return OnGetAttacked(self, attacker, damage, weapon, stimuli, spdamage, nil, ...)
    end
end

--锅子的配方,抄的你缘嘻嘻嘻

local recipes = require("cooking")
for k, v in pairs(recipes.recipes) do
    if k and v and k ~= "portablespicer" then
        for a, b in pairs(v) do
            if not (b.spice or b.platetype) then --要把调味料理排除掉,把有盘子的料理排除掉(暴食的)
                local newrecipe = shallowcopy(b) --浅拷贝一份料理数据
                newrecipe.no_cookbook = true     --不应该显示到食谱书里去
                AddCookerRecipe("stella_cookpot", newrecipe)
                AddCookerRecipe("stella_cookpot_2", newrecipe)
            end
        end
    end
end


local cooking = require("cooking")
GLOBAL.Stella_flower_house = {}
for cooker, recipes in pairs(cooking.recipes) do
    if cooker ~= "portablespicer" then
        for foodname, recipe in pairs(recipes) do
            GLOBAL.Stella_flower_house[foodname] = {
                min = 1,
                max = 3,
                limit = 5, --库存最大值   （16分钟进货一次）
                ingredients = { Ingredient("stella_xinghuishi", 5) },
                numtogive = 1,
                des = "美味料理",
                recipe = "stella_flowerhouse_" .. foodname,
            }
            -- 注册配方
            if not AllRecipes["stella_flowerhouse_" .. foodname] then
                AddRecipe2(
                    "stella_flowerhouse_" .. foodname,
                    { Ingredient("stella_xinghuishi", 5) },
                    TECH.LOST,
                    {
                        limitedamount = true,
                        product = foodname,
                        numtogive = 1,
                        nounlock = true,
                        description = "stella_flower_house",
                        no_deconstruction = true,
                        actionstr = "WANDERINGTRADERSHOP",
                        sg_state = "give",
                    }
                )
            end
        end
    end
end



--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
-- ======================================================================================================
--[[ Runar 给的代码 嘎嘎有用 恩情还不完啊  ]]
-- ======================================================================================================
-- 实时更新全食谱hook版
-- local cooking = require "cooking"
-- local recipes = cooking.recipes
-- local pcookerlist = {}
-- local function AddRecipe2Cooker(cooker)
--     recipes[cooker] = recipes[cooker] or {}
--     for cr, recs in pairs(recipes) do
--         if cr ~= "portablespicer" and cr ~= cooker then
--             for recname, recipe in pairs(recs) do
--                 if recipes[cooker][recname] == nil then
--                     recipes[cooker][recname] = recipe
--                 end
--             end
--         end
--     end
-- end

-- local old_GetCandidateRecipes = GetCandidateRecipes
-- function GLOBAL.GetCandidateRecipes(cooker, ...)
--     if pcookerlist[cooker] then
--         AddRecipe2Cooker(cooker)
--         -- pcookerlist[cooker] = nil -- 启用就只执行一次
--     end
--     return old_GetCandidateRecipes(cooker, ...)
-- end

-- function AddProCooker(prefab) -- 调用这个
--     pcookerlist[prefab] = true
-- end

-- -- 让配方都加到自己的锅里面来
-- AddProCooker("stella_cookpot")
-- ======================================================================================================
--Mod加载完后给所有食谱添加一遍新调料的料理，以下代码参考了风铃大佬的小穹，风铃大佬牛逼！
-- local cooking = require("cooking")
-- local oldRegisterPrefabs = GLOBAL.ModManager.RegisterPrefabs
-- GLOBAL.ModManager.RegisterPrefabs = function(self, ...)
--     --这个时候 PrefabFiles文件还没有被加载
--     --所有的菜谱都过一遍，把需要添加新料理的食谱都记下来
--     for k, v in pairs(cooking.recipes) do
--         -- 菜谱不是添加到调味锅的
--         if k and v and k ~= "portablespicer" then
--             for a, b in pairs(v) do
--                 if not (b.spice or b.platetype) then --要把调味料理排除掉,把有盘子的料理排除掉(暴食的)
--                     local newrecipe = shallowcopy(b) --浅拷贝一份料理数据
--                     if b and b.name then
--                         -- print("食物|".. "|" .. b.name)
--                     end
--                     newrecipe.no_cookbook = true --不应该显示到食谱书里去
--                     AddCookerRecipe("stella_cookpot", newrecipe)
--                 end
--             end
--         end
--     end
--     oldRegisterPrefabs(self, ...)
-- end

--随机产出料理
AddSimPostInit(function()
    TheWorld:DoTaskInTime(0, function()
        local cooking = require("cooking")
        local old_CalculateRecipe = cooking.CalculateRecipe
        cooking.CalculateRecipe = function(cooker, names)
            if cooker == "stella_cookpot" then
                local recipes = cooking.recipes[cooker] or {}
                local recipe_list = {}
                for _, recipe in pairs(recipes) do
                    -- 判断是否有怪物度
                    if not (recipe.tags and recipe.tags.monster and recipe.tags.monster > 0) then
                        table.insert(recipe_list, recipe)
                    end
                end
                if #recipe_list > 0 then
                    local pick = recipe_list[math.random(#recipe_list)]
                    return pick.name, pick.cooktime or 1
                end
            end
            return old_CalculateRecipe(cooker, names)
        end
    end)
end)

-- 给随机种子列表添加橙子
local function AddStellaOrangeToVeggies()
    if VEGGIES and type(VEGGIES) == "table" then
        VEGGIES.fx_stella_orange = {
            seed_weight = 5,
            hunger = 5,
            health = 20,
            perishtime = TUNING.PERISH_MED * 3,
            sanity = 15,
        }
    end
end
AddSimPostInit(AddStellaOrangeToVeggies)

-- local UIAnim = require "widgets/uianim"
-- AddClassPostConstruct("widgets/redux/craftingmenu_pinslot", function(self)
--     local old_Refresh = self.Refresh
--     function self:Refresh(...)
--         old_Refresh(self, ...)
--         if self.owner and self.owner:HasTag("stella") and self.item_img then
--             if self.stella_stella_fxover == nil then
--                 self.stella_stella_fxover = self.item_img:AddChild(UIAnim())
--                 self.stella_stella_fxover:SetClickable(false)
--                 self.stella_stella_fxover:SetScale(.25)
--                 self.stella_stella_fxover:GetAnimState():AnimateWhilePaused(false)
--             end
--             self.stella_stella_fxover:GetAnimState():SetBank("inventory_fx_stella")
--             self.stella_stella_fxover:GetAnimState():SetBuild("inventory_fx_stella")
--             self.stella_stella_fxover:GetAnimState():PlayAnimation("idle", true)
--             self.stella_stella_fxover:GetAnimState():SetMultColour(1, 1, 1, 1)
--         end
--     end
-- end)
-- AddClassPostConstruct("widgets/redux/craftingmenu_skinselector", function(self)
--     local old_ctor = self.OnGainFocus
--     function self:OnGainFocus(...)
--         if self.owner and self.owner:HasTag("stella") and self.spinner and self.spinner.fgimage then
--             if self.spinner.stella_stella_fxover == nil then
--                 self.spinner.stella_stella_fxover = self.spinner.fgimage:AddChild(UIAnim())
--                 self.spinner.stella_stella_fxover:SetClickable(false)
--                 self.spinner.stella_stella_fxover:GetAnimState():AnimateWhilePaused(false)
--                 self.spinner.stella_stella_fxover:SetScale(.25)
--             end
--             self.spinner.stella_stella_fxover:GetAnimState():SetBank("inventory_fx_stella")
--             self.spinner.stella_stella_fxover:GetAnimState():SetBuild("inventory_fx_stella")
--             self.spinner.stella_stella_fxover:GetAnimState():PlayAnimation("idle", true)
--         end
--         if old_ctor then
--             old_ctor(self, ...)
--         end
--     end
-- end)

if TUNING.MOD_STELLA.buling then
    AddClassPostConstruct("widgets/redux/craftingmenu_hud", function(self)
        local old_RebuildRecipes = self.RebuildRecipes
        function self:RebuildRecipes()
            old_RebuildRecipes(self)
            for name, data in pairs(self.valid_recipes) do
                if data and data.recipe and data.recipe.fxover == nil then
                    data.recipe.fxover = {
                        bank = "inventory_fx_stella",
                        build = "inventory_fx_stella",
                        anim = "idle"
                    }
                end
            end
        end
    end)
end


-- for _, recipe in pairs(AllRecipes) do
--     if recipe.filters then
--         for _, filter in ipairs(recipe.filters) do
--             if filter == "STELLA" then
--                 recipe.config.fxover = {
--                     bank = "inventory_fx_stella",
--                     build = "inventory_fx_stella",
--                     anim = "idle"
--                 }
--                 break
--             end
--         end
--     end
-- end


--移动
-- AddComponentPostInit("locomotor", function(self)
--     self.stella_fly_height_override = 0
--     local oldRunForward = self.RunForward
--     function self:RunForward(direct, ...)
--         oldRunForward(self, direct, ...)
--         if self.stella_fly_height_override ~= 0 then
--             local a, b, c = self.inst.Physics:GetMotorVel()
--             local y = self.inst:GetPosition().y
--             -- 起飞时设置的飞行高度
--             local h = self.inst.components.stella_fly and self.inst.components.stella_fly:GetHeight()
--             if y and h then
--                 self.inst.Physics:SetMotorVel(a, (h - y) * 32, c)
--             end
--         end
--     end
-- end)

-- local function runfnhook(self)
--     local run = self.states.run
--     if run then
--         local old_enter = run.onenter
--         function run.onenter(inst, ...)
--             if old_enter then
--                 old_enter(inst, ...)
--             end
--             if inst:HasTag("stella_flying") then
--                 -- 我没做飞行状态的动画，就用的idle
--                 if not inst.AnimState:IsCurrentAnimation("idle_loop") then
--                     inst.AnimState:PlayAnimation("idle_loop", true)
--                 end
--                 inst.sg:SetTimeout(inst.AnimState:GetCurrentAnimationLength() + 0.01)
--             end
--         end
--     end

--     local run_start = self.states.run_start
--     if run_start then
--         local old_enter = run_start.onenter
--         function run_start.onenter(inst, ...)
--             if old_enter then
--                 old_enter(inst, ...)
--             end
--             if inst:HasTag("stella_flying") then
--                 inst.AnimState:PlayAnimation("idle_loop")
--             end
--         end
--     end

--     local run_stop = self.states.run_stop
--     if run_stop then
--         local old_enter = run_stop.onenter
--         function run_stop.onenter(inst, ...)
--             if old_enter then
--                 old_enter(inst, ...)
--             end
--             if inst:HasTag("stella_flying") then
--                 inst.AnimState:PlayAnimation("idle_loop")
--             end
--         end
--     end
-- end

-- AddStategraphPostInit("wilson", runfnhook)
-- AddStategraphPostInit("wilson_client", runfnhook)

--轮盘
local Wheel = require("widgets/wheel")
local old_SetItems = Wheel.SetItems
Wheel.SetItems = function(self, dataset, radius, focus_radius, dataset_name)
    old_SetItems(self, dataset, radius, focus_radius, dataset_name)
    for i, v in ipairs(dataset) do
        if v.anims and v.anims.close and v.anims.open and v.bank and v.build and v.checkopen and v.widget and v.widget.SetIdleAnim then
            -- 初始为close
            v.widget:SetIdleAnim(v.anims.close.anim, v.anims.close.loop)
            -- 动态切换
            v.widget.OnUpdateAnimState = function()
                if v.checkopen(self.owner) then
                    v.widget:SetIdleAnim(v.anims.open.anim, v.anims.open.loop)
                else
                    v.widget:SetIdleAnim(v.anims.close.anim, v.anims.close.loop)
                end
            end
            v.widget:StartUpdating()
            v.widget.OnUpdate = function(widget, dt)
                if widget.OnUpdateAnimState then
                    widget.OnUpdateAnimState()
                end
            end
        end
    end
end


local function DoToolWork(act, workaction)
    if
        act.target.components.workable ~= nil and act.target.components.workable:CanBeWorked() and
        act.target.components.workable.action == workaction
    then
        if act.target:HasTag("grass_tall") then
            local equipamento = act.doer.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
            if equipamento and (equipamento.prefab == "shears" or equipamento.prefab == "stella_hammer") then
                local x, y, z = act.target.Transform:GetWorldPosition()
                local gramaextra = SpawnPrefab("cutgrass")
                if gramaextra then gramaextra.Transform:SetPosition(x, y, z) end
            end
        end

        if act.target:HasTag("hedgetoshear") then
            local equipamento = act.doer.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
            if equipamento and (equipamento.prefab == "shears" or equipamento.prefab == "stella_hammer") then
                local x, y, z = act.target.Transform:GetWorldPosition()
                local gramaextra = SpawnPrefab("clippings")
                if gramaextra then gramaextra.Transform:SetPosition(x, y, z) end
            end
        end

        if act.target:HasTag("hangingvine") then
            local equipamento = act.doer.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
            if equipamento and (equipamento.prefab == "shears" or equipamento.prefab == "stella_hammer") then
                local x, y, z = act.target.Transform:GetWorldPosition()
                act.target:DoTaskInTime(1, function()
                    local gramaextra = SpawnPrefab("rope")
                    if gramaextra then gramaextra.Transform:SetPosition(x, y, z) end
                end)
            end
        end

        act.target.components.workable:WorkedBy(
            act.doer,
            (act.invobject ~= nil and act.invobject.components.tool ~= nil and
                act.invobject.components.tool:GetEffectiveness(workaction)) or
            (act.doer ~= nil and act.doer.components.worker ~= nil and
                act.doer.components.worker:GetEffectiveness(workaction)) or
            1
        )
    end
    return true
end

if TOOLACTIONS and TOOLACTIONS.HACK then
    TUNING.IS_SANHEYI = true
    AddPrefabPostInit("stella_hammer", function(inst)
        if not TheWorld.ismastersim then
            return
        end
        if inst.components.tool then
            inst.components.tool:SetAction(ACTIONS.HACK, 5)
        end
    end)

    -- local old_Hack = TOOLACTIONS.HACK.fn
    if ACTIONS.HACK then
        ACTIONS.HACK.fn = function(act, ...)
            return DoToolWork(act, GLOBAL.ACTIONS.HACK)
        end
    end
end
