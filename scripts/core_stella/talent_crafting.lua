-- 同一份替材计划用于客户端预览、可制作判断和服务器扣料。
local DATA=require("core_stella/data/talents")
local M={ sand="stella_universal_stardust" }
local function copy(t) local out={} for k,v in pairs(t) do out[k]=v end return setmetatable(out,getmetatable(t)) end
local function rounded(n) return RoundBiasedUp and RoundBiasedUp(n) or math.floor(n+.5) end

function M.Plan(recipe,count,modifier,mode)
    local need,order,real={}, {}, {}
    modifier=modifier or 1
    for _,v in ipairs(recipe.ingredients or {}) do
        if v.amount>0 then
            if not need[v.type] then need[v.type]=0;order[#order+1]=v.type end
            need[v.type]=need[v.type]+math.max(1,rounded(v.amount*modifier))
        end
    end
    local sand=need[M.sand] or 0
    local available=count(M.sand)
    for _,id in ipairs(order) do
        if id~=M.sand then
            real[id]=math.min(need[id],count(id))
            sand=sand+need[id]-real[id]
        end
    end
    local enough=available>=sand
    if mode=="first" and enough then
        local spare=available-sand
        for _,id in ipairs(order) do
            if id~=M.sand then
                local replace=math.min(spare,real[id])
                real[id]=real[id]-replace;sand=sand+replace;spare=spare-replace
            end
        end
    end
    real[M.sand]=sand
    local ordered={}
    for _,id in ipairs(order) do if id~=M.sand and real[id]>0 then ordered[#ordered+1]=id end end
    if sand>0 then ordered[#ordered+1]=M.sand end
    -- need: 每格原始需求(未打折前的整数), 供界面把缺料格换成星砂显示。
    return {need=need,counts=real,order=ordered,sand=sand,available=available,enough=enough,
        substituted=math.max(0,sand-(need[M.sand] or 0))}
end
function M.ForPlayer(player,recipe)
    if not recipe or not DATA.Has(player,"creation") then return nil end
    local builder=player.components.builder or player.replica.builder
    local inventory=player.components.inventory or player.replica.inventory
    if not builder or not inventory then return nil end
    local modifier=builder.ingredientmod or builder:IngredientMod()
    local mode=DATA.GetMode(player)
    return M.Plan(recipe,function(id) local _,n=inventory:Has(id,999999,true);return n or 0 end,modifier,mode)
end
function M.Allowed(player,recipe)
    return recipe.name~=M.sand and (not DATA.recipes[recipe.name] or DATA.HasRecipe(player,recipe.name))
end
function M.Check(builder,recipe,original,...)
    if type(recipe)=="string" then recipe=GetValidRecipe(recipe) end
    if not recipe then return original(builder,recipe,...) end
    if not M.Allowed(builder.inst,recipe) then return false end
    local plan=M.ForPlayer(builder.inst,recipe)
    if not plan then return original(builder,recipe,...) end
    local view=copy(recipe);view.ingredients={}
    if not original(builder,view,...) then return false end
    local free=builder.freebuildmode or (builder.classified and builder.classified.isfreebuildmode:value())
    return free or plan.enough
end
function M.Ingredients(builder,name,original,...)
    local recipe=AllRecipes[name]
    local plan=M.ForPlayer(builder.inst,recipe)
    if not plan then return original(builder,name,...) end
    local ingredients={}
    for _,id in ipairs(plan.order) do
        ingredients[id]=builder.inst.components.inventory:GetCraftingIngredient(id,plan.counts[id])
    end
    local discounted=false
    for _,v in ipairs(recipe.ingredients) do
        if math.max(1,rounded(v.amount*builder.ingredientmod))<v.amount then discounted=true end
    end
    return ingredients,discounted
end
function M.Preview(player,recipe)
    local plan=M.ForPlayer(player,recipe)
    if not plan then return recipe,nil end
    local view=copy(recipe);view.ingredients={}
    for _,id in ipairs(plan.order) do
        local asset=DATA.items[id] and id
        view.ingredients[#view.ingredients+1]=Ingredient(id,plan.counts[id],
            asset and "images/inventoryimages/"..asset..".xml" or nil,nil,asset and asset..".tex" or nil)
    end
    return view,plan
end
return M
