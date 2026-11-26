local DATA = require("core_stella/data/talents")
local M = {}

function M.IsPlant(ent)
    return ent:IsValid() and (DATA.pickables[ent.prefab] or
        (ent:HasTag("farm_plant") and ent.plant_def and ent.plant_def.product))
end

-- 原生 Pick 负责正常掉落、采摘事件与植物生命周期；只汇聚本次产生的掉落。
function M.Harvest(owner, plant, enhanced, give)
    if not M.IsPlant(plant) then return false end
    local pos, def = plant:GetPosition(), plant.plant_def
    if enhanced then
        if def and plant.components.growable then
            for _ = 1, 8 do
                if not plant:IsValid() or (plant.components.pickable and plant.components.pickable:CanBePicked()) then break end
                local grow = plant.components.growable
                local stage = grow:GetStage()
                grow:DoGrowth()
                if not plant:IsValid() or grow:GetStage() == stage then break end
            end
        elseif plant.components.pickable then
            local pickable=plant.components.pickable
            -- Regen 本身不取消旧任务，否则它会在原定时间再次把刚采过的植物变成熟。
            if pickable.task then pickable.task:Cancel();pickable.task=nil end
            if pickable.useexternaltimer and pickable.stopregentimer then pickable.stopregentimer(plant) end
            pickable:Regen()
        end
    end
    if not plant:IsValid() then return false end
    local pick = plant.components.pickable
    if not pick or not pick:CanBePicked() then return false end
    local spawned = {}
    local onloot = function(_, data) if data and data.loot then spawned[#spawned+1]=data.loot end end
    plant:ListenForEvent("loot_prefab_spawned", onloot)
    local success,loot=pick:Pick(owner)
    if plant:IsValid() then plant:RemoveEventCallback("loot_prefab_spawned", onloot) end
    if not success then return false end
    for _,item in ipairs(loot or {}) do spawned[#spawned+1]=item end
    for _, item in ipairs(spawned) do
        if item:IsValid() and item.components.inventoryitem and not item.components.inventoryitem.owner then
            owner.components.inventory:GiveItem(item,nil,owner:GetPosition())
        end
    end
    if enhanced and def then
        give(def.product, 1)
        -- 收获已移除旧植物时才补种，使用原生 farmplantable，保留种植事件。
        if not plant:IsValid() and def.seed then
            local seeds = owner.components.inventory:FindItem(function(item)
                return item.prefab==def.seed and item.components.farmplantable~=nil
            end)
            if seeds then
                local soil = SpawnPrefab("farm_soil")
                if soil then
                    soil.Transform:SetPosition(pos:Get())
                    local seed=owner.components.inventory:RemoveItem(seeds,false)
                    if not seed then soil:Remove()
                    elseif not seed.components.farmplantable:Plant(soil,owner) then
                        owner.components.inventory:GiveItem(seed,nil,pos)
                        if soil:IsValid() then soil:Remove() end
                    end
                end
            end
        end
    end
    return true
end
return M
