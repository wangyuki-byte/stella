local DATA = require("core_stella/data/talents")
local BookRPC = require("core_stella/book_rpc")
local function Register(name, fn)
    AddModRPCHandler("stella_talents", name, BookRPC.Register("stella_talents", name, fn))
end
local CRAFT = require("core_stella/talent_crafting")
local MIGRATION = require("core_stella/talent_migration")
local spawnrecord = GLOBAL.SpawnSaveRecord
GLOBAL.SpawnSaveRecord = function(saved, ...)
    return spawnrecord(MIGRATION.Record(saved), ...)
end
-- 原版包裹直接 SpawnPrefab，需在读档时提前替换其内部的旧记录。
AddComponentPostInit("unwrappable", function(self)
    local load = self.OnLoad
    self.OnLoad = function(c, data, ...)
        if data and data.items then
            for i, record in ipairs(data.items) do data.items[i] = MIGRATION.Record(record) end
        end
        return load(c, data, ...)
    end
end)
AddComponentPostInit("stackable", function(self)
    local load = self.OnLoad
    self.OnLoad = function(s, data, ...)
        local result = load(s, data, ...)
        if data and data.stella_vault_stack then
            s.inst:DoTaskInTime(0, function() MIGRATION.SplitLegacyStack(s) end)
        end
        return result
    end
end)

for id, def in pairs(DATA.items) do
    local key = string.upper(id)
    STRINGS.NAMES[key] = def.name
    STRINGS.RECIPE_DESC[key] = def.desc
    STRINGS.CHARACTERS.GENERIC.DESCRIBE[key] = def.desc
    RegisterInventoryItemAtlas("images/inventoryimages/" .. id .. ".xml", id .. ".tex")
end
-- 启动时统一注册；配方由天赋奖励授予，不能通过科技站解锁。
for _, id in ipairs(DATA.recipe_order) do
    local def = DATA.recipes[id]
    local ingredients = {}
    for _, v in ipairs(def.materials) do
        local custom = v[1]:sub(1, 7) == "stella_"
        ingredients[#ingredients + 1] = Ingredient(v[1], v[2], custom and "images/inventoryimages/" .. v[1] .. ".xml" or
            nil, v[1] ~= CRAFT.sand)
    end
    if def.corelia then ingredients[#ingredients + 1] = Ingredient(CHARACTER_INGREDIENT.STELLA_CORELIA, def.corelia) end
    AddRecipe2(id, ingredients, TECH.LOST, {
        builder_tag = "stella",
        atlas = "images/inventoryimages/" .. id .. ".xml",
        image = id .. ".tex",
        numtogive = def.count or 1
    }, { "STELLA" })
end
AddPrefabPostInit("stella", function(inst)
    if TheWorld.ismastersim then inst:AddComponent("stella_talents") end
end)
Register("configure", function(player, key)
    local t = player and player.components.stella_talents
    if t and t:Alive() and type(key) == "string" and #key < 20 then
        local now = GetStaticTime()
        if now - (t._last_config or -1) < .15 then return end
        t._last_config = now; t:Configure(key)
    end
end)
Register("unlock_all", function(player)
    local t = player and player.components and player.components.stella_talents
    if not t then return end
    local now = GetStaticTime()
    if t._last_unlock and now - t._last_unlock < .15 then return end
    -- 使用 RPC 的实际调用者；组件再次检查角色、生存状态和手记 ID 白名单。
    if t:UnlockAll() then t._last_unlock = now end
end)
Register("set_locked", function(player, id, locked)
    -- 用 0/1 传输开关状态，避免 RPC 将 false 当作 nil；兼容显式布尔参数。
    if locked == 0 then locked = false elseif locked == 1 then locked = true end
    local t = player and player.components and player.components.stella_talents
    if not t or not player:IsValid() or not player:HasTag("stella")
        or type(id) ~= "string" or not DATA.by_id[id] or type(locked) ~= "boolean" then
        return
    end
    local now = GetStaticTime()
    if t._last_lock and now - t._last_lock < .15 then return end
    if t:SetLocked(id, locked) then t._last_lock = now end
end)

AddComponentPostInit("builder", function(self)
    local has, get, remove = self.HasIngredients, self.GetIngredients, self.RemoveIngredients
    self.HasIngredients = function(b, recipe, ...) return CRAFT.Check(b, recipe, has, ...) end
    self.GetIngredients = function(b, name, ...) return CRAFT.Ingredients(b, name, get, ...) end
    self.RemoveIngredients = function(b, ingredients, name, ...)
        local spent = 0
        for _, n in pairs(ingredients[CRAFT.sand] or {}) do spent = spent + n end
        local free = b.freebuildmode
        local _, before = b.inst.components.inventory:Has(CRAFT.sand, 999999, true)
        local result = remove(b, ingredients, name, ...)
        local _, after = b.inst.components.inventory:Has(CRAFT.sand, 999999, true)
        if not free and spent > 0 and before > after and b.inst.components.stella_talents then
            b.inst.components
                .stella_talents:Record("star_craft")
        end
        return result
    end
end)
AddClassPostConstruct("components/builder_replica", function(self)
    local has = self.HasIngredients
    self.HasIngredients = function(b, recipe, ...)
        if b.inst.components.builder then return b.inst.components.builder:HasIngredients(recipe) end
        return CRAFT.Check(b, recipe, has, ...)
    end
end)
-- 万象星砂替材的界面表现参考 yatis2 的星砂：原料框数量不变, 只把需要星砂
-- 顶替的那几格换成星砂图标, 数量写成「持有星砂 / 这一格要用的星砂」,
-- 不再追加额外说明文字; 悬浮提示仍是原版控件自带的材料名。
local SAND_IMAGE = CRAFT.sand .. ".tex"
local SAND_ATLAS

local function SandAtlas()
    if SAND_ATLAS == nil and GetInventoryItemAtlas ~= nil and resolvefilepath ~= nil then
        local atlas = GetInventoryItemAtlas(SAND_IMAGE)
        SAND_ATLAS = atlas ~= nil and resolvefilepath(atlas) or false
    end
    return SAND_ATLAS or nil
end

local function CountText(on_hand, need)
    if on_hand > 999 then return string.format("999+/%d", need) end
    return string.format("%d/%d", on_hand, need)
end

-- 科技材料框排在原料前, 按位置对应最稳(与原版 IngredientUI 顺序一致)。
local function OverlayStardust(widget, recipe, plan)
    local holder = widget ~= nil and widget.ingredients or nil
    local widgets = holder ~= nil and holder.ingredient_widgets or nil
    if widgets == nil or plan == nil or plan.need == nil then return end
    -- 身上没有星砂时保持原版原料义, 不做任何替换。
    if (plan.available or 0) <= 0 then return end
    local offset = 0
    for _, tech in ipairs(recipe.tech_ingredients or {}) do
        if type(tech.type) == "string" and tech.type:sub(-9) == "_material" then
            offset = offset + 1
        end
    end
    local atlas = SandAtlas()
    for index, ingredient in ipairs(recipe.ingredients or {}) do
        local id = ingredient.type
        local need, real = plan.need[id], plan.counts[id]
        if id ~= CRAFT.sand and need ~= nil and real ~= nil and real < need then
            local box = widgets[offset + index]
            if box ~= nil then
                local sand = need - real
                if atlas ~= nil and box.ing ~= nil then box.ing:SetTexture(atlas, SAND_IMAGE) end
                if box.quant ~= nil then
                    box.quant:SetString(CountText(plan.available, sand))
                    if plan.enough then
                        box.quant:SetColour(1, 1, 1, 1)
                    else
                        box.quant:SetColour(255 / 255, 155 / 255, 155 / 255, 1)
                    end
                end
            end
        end
    end
end

AddClassPostConstruct("widgets/redux/craftingmenu_ingredients", function(self)
    local original = self.SetRecipe
    self.SetRecipe = function(widget, recipe, ...)
        local result = original(widget, recipe, ...)
        local plan = CRAFT.ForPlayer(widget.owner, recipe)
        if plan ~= nil then OverlayStardust(widget, recipe, plan) end
        return result
    end
    if self.recipe then self:SetRecipe(self.recipe) end
end)

-- 右侧配方详情用同一份遮盖逻辑, 保证列表与详情显示一致。
AddClassPostConstruct("widgets/redux/craftingmenu_details", function(self)
    local original = self.PopulateRecipeDetailPanel
    self.PopulateRecipeDetailPanel = function(widget, data, ...)
        local result = original(widget, data, ...)
        local recipe = data ~= nil and data.recipe or nil
        if recipe ~= nil and widget.ingredients ~= nil then
            local plan = CRAFT.ForPlayer(widget.owner, recipe)
            if plan ~= nil then OverlayStardust(widget, recipe, plan) end
        end
        return result
    end
end)

AddComponentPostInit("health", function(self)
    local setval, isinvincible = self.SetVal, self.IsInvincible
    self.IsInvincible = function(h, ...)
        local t = h.inst.components.stella_talents
        return (t and t:Guarded()) or isinvincible(h, ...)
    end
    self.SetVal = function(h, val, cause, afflicter, ...)
        local t = h.inst.components.stella_talents
        if t then val = t:PreventDeath(val) or val end
        return setval(h, val, cause, afflicter, ...)
    end
end)
AddComponentPostInit("stella_corelia", function(self)
    local save = self.OnSave
    self.OnSave = function(c, ...)
        local data = save(c, ...)
        if data and data.max then data.max = data.max - (c._talent_max_bonus or 0) end
        return data
    end
end)

AddComponentPostInit("stewer", function(self)
    local start = self.StartCooking
    self.StartCooking = function(c, doer, ...)
        local oldtask = c.task
        local result = start(c, doer, ...)
        if DATA.Has(doer, "workshop") and c.task and c.task ~= oldtask and not c.done and c.targettime then
            local talents = doer.components.stella_talents
            local epoch = talents and talents.epochs.workshop
            -- 原生 LongUpdate 完整处理完成回调和保鲜时间，不复制锅的私有逻辑。
            c.inst:DoTaskInTime(1, function()
                if c.inst:IsValid() and talents and talents:Current("workshop", epoch)
                    and not c.done and c.targettime and c.LongUpdate then
                    c:LongUpdate(math.max(0, c.targettime - GetStaticTime()) + .01)
                end
            end)
        end
        return result
    end
end)
