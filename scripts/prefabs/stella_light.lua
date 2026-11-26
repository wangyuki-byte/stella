local prefab_id = "stella_light"
local assets_id = "stella_light"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("MINIMAP_IMAGE", assets_id),
}

local prefabs =
{
    prefab_id,
}


local function onbuild(inst)
    inst.AnimState:PlayAnimation("place")
    inst.AnimState:PushAnimation("idle", false)
end



--监听物品进出事件
local function UpdateMode(inst)
    local has_moon = false
    local has_shadow = false
    if inst.components.container ~= nil then
        local item = inst.components.container:GetItemInSlot(1)
        if item ~= nil then
            if item.prefab == "alterguardianhatshard" then
                has_moon = true
            elseif item.prefab == "shadowheart" then
                has_shadow = true
            end
        end
    end
    -- 切换模式
    if has_moon then
        inst.mode = "moon"
    elseif has_shadow then
        inst.mode = "shadow"
    else
        inst.mode = "normal"
    end
    inst:PushEvent("stella_light_modesizechange")
end

local function onfueled(inst)
    local old_size = inst.size
    local percent = inst.components.fueled:GetPercent()
    if percent > 0 then
        inst.components.fueled:StartConsuming()
    else
        inst.components.fueled:StopConsuming()
    end
    if percent > 0.8 then
        inst.size = "big"
        inst.Light:SetRadius(25)
        inst.Light:Enable(true)
    elseif percent > 0.3 then
        inst.size = "mid"
        inst.Light:SetRadius(10)
        inst.Light:Enable(true)
    elseif percent > 0 then
        inst.size = "small"
        inst.Light:SetRadius(5)
        inst.Light:Enable(true)
    else
        inst.size = nil
        inst.Light:Enable(false)
    end
    inst:PushEvent("stella_light_modesizechange")
end



local function OnModeSizeChange(inst)
    if inst.mode == "shadow" then
        if inst.size == "big" then
            inst.AnimState:PlayAnimation("shadow_big", true)
        elseif inst.size == "mid" then
            inst.AnimState:PlayAnimation("shadow_mid", true)
        elseif inst.size == "small" then
            inst.AnimState:PlayAnimation("shadow_small", true)
        else
            inst.AnimState:PlayAnimation("idle", true)
        end
    elseif inst.mode == "moon" then
        if inst.size == "big" then
            inst.AnimState:PlayAnimation("lunar_big", true)
        elseif inst.size == "mid" then
            inst.AnimState:PlayAnimation("lunar_mid", true)
        elseif inst.size == "small" then
            inst.AnimState:PlayAnimation("lunar_small", true)
        else
            inst.AnimState:PlayAnimation("idle", true)
        end
    else
        if inst.size == "big" then
            inst.AnimState:PlayAnimation("normal_big", true)
        elseif inst.size == "mid" then
            inst.AnimState:PlayAnimation("normal_mid", true)
        elseif inst.size == "small" then
            inst.AnimState:PlayAnimation("normal_small", true)
        else
            inst.AnimState:PlayAnimation("idle", true)
        end
    end
end


local function kill(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 50, { "_health" })
    if inst.mode == "shadow" then
        if inst.size == "big" then
            for _, v in ipairs(ents) do
                if v:HasTag("lunar") or v:HasTag("lunar_aligned") and not v:HasTag("epic") then
                    if v.components.health and not v.components.health:IsDead() then
                        v.components.health:Kill()
                    end
                end
            end
        elseif inst.size == "mid" then
            for _, v in ipairs(ents) do
                if v:HasTag("lunar") then
                    if v.components.health and not v.components.health:IsDead() then
                        v.components.health:Kill()
                    end
                end
            end
        end
    elseif inst.mode == "moon" then
        if inst.size == "big" then
            for _, v in ipairs(ents) do
                if v:HasTag("shadow") or v:HasTag("shadow_aligned") and not v:HasTag("epic") then
                    if v.components.health and not v.components.health:IsDead() then
                        v.components.health:Kill()
                    end
                end
            end
        elseif inst.size == "mid" then
            for _, v in ipairs(ents) do
                if v:HasTag("shadow") then
                    if v.components.health and not v.components.health:IsDead() then
                        v.components.health:Kill()
                    end
                end
            end
        end
    end
end

local onsave = function(inst, data)
    data.mode = inst.mode
    data.size = inst.size
end

local onload = function(inst, data)
    if data ~= nil then
        inst.mode = data.mode or "normal"
        inst.size = data.size or "small"
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddLight()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle", true)

    inst.Light:SetFalloff(0.5)
    inst.Light:SetIntensity(.8)
    inst.Light:SetRadius(3)
    inst.Light:SetColour(255 / 255, 220 / 255, 100 / 255)
    inst.Light:Enable(false)

    inst:AddTag("stella_light")

    inst.entity:SetPristine()

    inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    if not TheWorld.ismastersim then
        return inst
    end

    inst.mode = "normal"
    inst.size = nil

    inst:AddComponent("inspectable")

    inst:AddComponent("container")
    inst.components.container:WidgetSetup(prefab_id)
    inst.components.container:EnableInfiniteStackSize(true)

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.STELLA_LIGHTBURN
    inst.components.fueled.accepting = true
    inst.components.fueled.maxfuel = 2400
    inst.components.fueled.no_sewing = true
    inst.components.fueled:InitializeFuelLevel(0)
    inst.components.fueled:SetSectionCallback(function() onfueled(inst) end)
    inst.components.fueled:SetUpdateFn(function() onfueled(inst) end)
    inst.components.fueled:StartConsuming()

    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(15)
    inst.components.workable:SetOnFinishCallback(function(inst, worker)
        inst.components.lootdropper:DropLoot()
        inst:Remove()
    end)

    inst:ListenForEvent("itemget", function() UpdateMode(inst) end)
    inst:ListenForEvent("itemlose", function() UpdateMode(inst) end)
    inst:ListenForEvent("onbuilt", function() onbuild(inst) end)

    inst:DoPeriodicTask(1, kill)

    inst.OnSave = onsave
    inst.OnLoad = onload

    inst:ListenForEvent("stella_light_modesizechange", OnModeSizeChange)

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs),
    MakePlacer("common/inventory/" .. prefab_id .. "_placer", assets_id, assets_id, "idle")
