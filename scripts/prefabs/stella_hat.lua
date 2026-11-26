local prefab_id = "stella_hat"
local assets_id = "stella_hat"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_1.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_1.xml"),
    Asset("MINIMAP_IMAGE", assets_id),
}

local prefabs =
{
    prefab_id,
}

---onequipfn
---@param inst ent
---@param owner ent
local function onequip(inst, owner, from_ground)
    inst._amulet_owner = owner
    --未开启皮肤时
    inst:DoTaskInTime(0, function()
        if inst["pifu"] then
            inst.components.stella_hat_skin_manager:Equip(owner)
        else
            if (not owner.stella_skin_fine_1) and owner.prefab == "stella" then
                owner.AnimState:OverrideSymbol("swap_hat", assets_id, 'swap_hat')
                owner.AnimState:Show("HAT")
                owner.AnimState:Hide("HAIR_HAT")
                owner.AnimState:Show("HAIR_NOHAT")
                owner.AnimState:Show("HAIR")
                owner.AnimState:Show("HEAD")
                owner.AnimState:Hide("HEAD_HAT")
                owner.AnimState:Hide("HEAD_HAT_NOHELM")
                owner.AnimState:Hide("HEAD_HAT_HELM")
            end
        end
    end)
    -- -- 夜视开启
    -- if owner._enable_better_nightvision then
    --     owner._enable_better_nightvision:set(true)
    --     owner:PushEvent("stella_on_enable_better_nightvision_dirty")
    -- end
end

---onunequipfn
---@param inst ent
---@param owner ent
local function onunequip(inst, owner)
    inst._amulet_owner = nil
    inst.components.stella_hat_skin_manager:UnEquip(owner)
    -- -- 夜视关闭
    -- if owner._enable_better_nightvision then
    --     owner._enable_better_nightvision:set(false)
    --     owner:PushEvent("stella_on_enable_better_nightvision_dirty")
    -- end
end



local function onsave(inst, data)
    data.custom_water = inst.components.waterproofer:GetEffectiveness()
    data.custom_eq = inst.components.equippable.dapperness
end


local function onload(inst, data)
    if data then
        if data.custom_water then
            inst.components.waterproofer:SetEffectiveness(data.custom_water)
        end
        if data.custom_eq then
            inst.components.equippable.dapperness = data.custom_eq
        end
    end
end


-- local function fakeGetInsulation(self)
--     local inst = self.inst
--     local owner = inst._amulet_owner
--     local temperature = owner and owner.components.temperature
--     local playertemp = temperature and temperature:GetCurrent() or TUNING.STARTING_TEMP
--     local overheat = playertemp > TUNING.OVERHEAT_TEMP
--     local frozen = playertemp < 0
--     local worldtem = TheWorld.state.temperature
--     if worldtem < TUNING.STARTING_TEMP then
--         self:SetWinter()
--         local var1 = inst.winter_insulation
--         self.insulation = overheat and 0
--         return self.insulation, self:GetType()
--     end
--     self:SetSummer()
--     local var2 = inst.summer_insulation
--     self.insulation = frozen and 0 or var2
--     return self.insulation, self:GetType()
-- end

local function fakeGetInsulation(self)
    local inst = self.inst
    local owner = inst._amulet_owner
    local temperature = owner and owner.components.temperature
    local playertemp = temperature and temperature:GetCurrent() or TUNING.STARTING_TEMP
    local overheat = playertemp > TUNING.OVERHEAT_TEMP
    local frozen = playertemp < 0
    local worldtem = TheWorld.state.temperature
    if worldtem < TUNING.STARTING_TEMP then
        self:SetWinter()
        -- local var1 = inst.components.stella_hat_lvlup:Get('beefalowool')
        local var1 = inst.winter_insulation or 0
        self.insulation = overheat and 0 or var1 * 20
        return self.insulation, self:GetType()
    end
    self:SetSummer()
    -- local var2 = inst.components.stella_hat_lvlup:Get('cactus_flower')
    local var2 = inst.summer_insulation or 0
    self.insulation = frozen and 0 or var2 * 20
    return self.insulation, self:GetType()
end


local function FindHatSlot(owner, inst)
    if owner and owner.components.inventory then
        for slot, item in pairs(owner.components.inventory.equipslots) do
            if item == inst then
                return slot
            end
        end
    end
    return nil
end

local function OnDayNight(inst)
    if TheWorld.state.isnight then
        inst:AddTag("nightvision")
    else
        inst:RemoveTag("nightvision")
    end
    -- 强制刷新装备效果
    local owner = inst.components.inventoryitem and inst.components.inventoryitem.owner
    if owner and owner.components.inventory then
        local slot = FindHatSlot(owner, inst)
        if slot then
            owner.components.inventory:Unequip(slot)
            owner.components.inventory:Equip(inst)
        end
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    -- inst.entity:AddLight()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("anim")

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    -- inst.Light:SetFalloff(0.5)
    -- inst.Light:SetIntensity(.8)
    -- inst.Light:SetRadius(1.3)
    -- inst.Light:SetColour(128/255, 20/255, 128/255)
    -- inst.Light:Enable(true)

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(assets_id .. ".tex")

    inst:AddTag("nosteal")
    inst:AddTag("goggles")
    inst:AddTag("stella_hat")
    -- inst:AddTag('nightvision')
    inst:AddTag('shadowdominance')

    -- inst.MiniMapEntity:SetIcon(prefab_id..".tex")

    if not TheWorld.ismastersim then
        return inst
    end

    inst.summer_insulation = 0
    inst.winter_insulation = 0

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"
    -- inst.components.inventoryitem:SetOnDroppedFn(function()
    -- end)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.HAT or EQUIPSLOTS.HEAD
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.1
    inst.components.equippable.dapperness = 12 / 54
    inst.components.equippable.insulated = true

    inst:AddComponent("insulator")
    inst.components.insulator:SetInsulation(0)
    inst.components.insulator.GetInsulation = fakeGetInsulation

    inst:AddComponent("stella_hat_skin_manager")

    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(0)

    -- inst:AddComponent("stella_hat_lvlup")

    inst:AddComponent("shadowdominance")

    -- 监听昼夜变化
    inst:WatchWorldState("isnight", OnDayNight)
    -- 初始化一次
    OnDayNight(inst)

    inst.OnSave = onsave
    inst.OnLoad = onload

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
