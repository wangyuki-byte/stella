local assets =
{
    Asset("ANIM", "anim/stella_wisteria.zip"),
    Asset("ANIM", "anim/stella_wisteria_skin1.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_wisteria.xml"),
    Asset("ATLAS", "images/inventoryimages/stella_wisteria_skin1.xml"),
    Asset("MINIMAP_IMAGE", "stella_wisteria"),
}

local prefabs = {}

--有效范围
local distance = 50

local function onlightning(inst)
    -- 被闪电击中时的特效和音效
    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.SoundEmitter:PlaySound("dontstarve/common/lightningrod")
    if inst.Light == nil then
        inst.entity:AddLight()
    end
    inst.Light:Enable(true)
    inst.Light:SetRadius(15)
    inst.Light:SetFalloff(1)
    inst.Light:SetIntensity(.7)
    inst.Light:SetColour(180 / 255, 90 / 255, 255 / 255)
    inst:DoTaskInTime(15, function()
        inst.AnimState:ClearBloomEffectHandle()
        if inst.Light then
            inst.Light:Enable(false)
        end
    end)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddLight()
    inst.entity:AddSoundEmitter()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, 2)

    inst.AnimState:SetBank("stella_wisteria")
    inst.AnimState:SetBuild("stella_wisteria")
    inst.AnimState:PlayAnimation("idle", true)

    inst:AddTag("stella_wisteria")
    inst:AddTag("watersource")
    inst:AddTag("plant")
    inst:AddTag("tree")
    inst:AddTag("lightningrod")
    inst:AddTag("tornado_nosucky")
    inst:AddTag("siving_ctl")

    inst.Transform:SetScale(2, 2, 2)

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon("stella_wisteria.tex")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.CHOP)
    inst.components.workable:SetWorkLeft(15)
    inst.components.workable:SetOnFinishCallback(function(inst, worker)
        inst.components.lootdropper:DropLoot()
        inst:Remove()
    end)

    if TUNING.MOD_STELLA.is_legion_enabled then
        inst:AddComponent("botanycontroller")
        local bc = inst.components.botanycontroller
        bc.type = 3 -- 1水 2土 3水土全能
        bc.moisture = 999999
        bc.nutrients = { 999999, 999999, 999999 }
        bc.moisture_max = 999999
        bc.nutrient_max = 999999
        -- 让植株能识别为营养器
        inst.legiontag_sivctl_timely = true
        bc.cg = true
        -- 定时主动供给
        if bc.task_timely == nil then
            bc.task_timely = inst:DoPeriodicTask(1, function()
                bc:TimelySupply()
            end)
        end
    end

    --监听闪电
    inst:ListenForEvent("lightningstrike", onlightning)

    -- 周期性自动施肥、灭火、照料农作物、抑制枯萎
    inst:DoPeriodicTask(1, function()
        --秒杀亮茄
        for _, v in pairs(TheSim:FindEntities(inst:GetPosition().x, 0, inst:GetPosition().z, distance, { "lunarthrall_plant" })) do
            if v.components.health ~= nil and not v.components.health:IsDead() then
                v.components.health:Kill()
            elseif v.Remove ~= nil then
                v:Remove()
            end
        end
        if TUNING.MOD_STELLA.is_legion_enabled then
            --补满自己的肥料
            if inst.components.botanycontroller then
                local bc = inst.components.botanycontroller
                bc.moisture = bc.moisture_max
                bc.nutrients[1] = bc.nutrient_max
                bc.nutrients[2] = bc.nutrient_max
                bc.nutrients[3] = bc.nutrient_max
            end
        end
        -- 施肥相关
        local poop = SpawnPrefab("compostwrap")
        for _, v in pairs(TheSim:FindEntities(inst:GetPosition().x, 0, inst:GetPosition().z, distance, nil, { "player", "INLIMBO", "FX", "NOCLICK" })) do
            --兼容棱镜
            if TUNING.MOD_STELLA.is_legion_enabled then
                --补充光耀能量和生命能量
                if v and v:HasTag("siving_derivant") then
                    if v.tradeditems == nil then
                        v.tradeditems = { light = 0, health = 0 }
                    end
                    if v.tradeditems then
                        v.tradeditems.light = math.clamp(0, (v.tradeditems.light or 0) + 0.1, 10)
                        v.tradeditems.health = math.clamp(0, (v.tradeditems.health or 0) + 0.1, 10)
                    end
                end
                if v.components.genetrans then
                    v.components.genetrans.energynum = math.clamp((v.components.genetrans.energynum or 0) + 1, 0,
                        v.components.genetrans.energynum_max or 500)
                    v.components.genetrans.time_mult = 2
                end
            end
            -- 农作物地块施肥
            if v.components.crop ~= nil and not (v.components.crop:IsReadyForHarvest() or v:HasTag("withered")) then
                v.components.crop:Fertilize(poop)
            end
            -- 作物种植地施肥
            if v.components.grower ~= nil and v.components.grower:IsEmpty() then
                v.components.grower:Fertilize(poop)
            end
            -- 可施肥植物施肥,恢复作物为野生状态
            if v.components.pickable ~= nil and v.components.pickable:CanBeFertilized() then
                v.components.pickable.transplanted = false
                v.components.pickable:Fertilize(poop, inst)
            end
            --农田补充养分和水分
            local pos = inst:GetPosition()
            local x, y, z = pos.x, pos.y, pos.z
            for k1 = -distance, distance, 4 do
                for k2 = -distance, distance, 4 do
                    local tile = TheWorld.Map:GetTileAtPoint(x + k1, 0, z + k2)
                    if tile == GROUND.FARMING_SOIL then
                        TheWorld.components.farming_manager:AddSoilMoistureAtPoint(x + k1, 0, z + k2, 100)
                        local tile_x, tile_z = TheWorld.Map:GetTileCoordsAtPoint(x + k1, 0, z + k2)
                        TheWorld.components.farming_manager:AddTileNutrients(tile_x, tile_z, 100, 100, 100)
                    end
                end
            end
        end
        if poop ~= nil then
            poop:Remove()
        end
        -- 照料农作物
        local FOLLOWER_ONEOF_TAGS = { "farm_plant" }
        local ents = TheSim:FindEntities(inst:GetPosition().x, 0, inst:GetPosition().z, distance, nil, nil,
            FOLLOWER_ONEOF_TAGS)
        for _, v in pairs(ents) do
            if v.components.farmplanttendable ~= nil then
                v.components.farmplanttendable:TendTo(inst)
            end
        end
        -- 灭火相关
        for _, v in pairs(TheSim:FindEntities(inst:GetPosition().x, 0, inst:GetPosition().z, distance, nil, { "INLIMBO", "FX", "NOCLICK", "campfire" })) do
            if v.components.burnable ~= nil then
                if v.components.burnable.burning then
                    v.components.burnable:Extinguish()
                end
                if v.components.burnable.smoldering then
                    v.components.burnable:StopSmoldering(-1)
                end
            end
        end
    end)

    return inst
end

return Prefab("stella_wisteria", fn, assets, prefabs),
    MakePlacer("stella_wisteria_placer", "stella_wisteria", "stella_wisteria", "idle")
