local prefab_id = "stella_backpack"
local assest_id = prefab_id

local prefabs = {
    "stella_backpack",
}

local assets = {
    Asset("ANIM", "anim/" .. assest_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assest_id .. ".xml"),
    Asset("ANIM", "anim/" .. assest_id .. "_skin1.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assest_id .. "_skin1.xml"),
    Asset("ANIM", "anim/" .. assest_id .. "_skin2.zip"),
    Asset("ANIM", "anim/" .. assest_id .. "_skins2.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assest_id .. "_skin2.xml"),
    Asset("ANIM", "anim/" .. assest_id .. "_skin3.zip"),
    Asset("ANIM", "anim/" .. assest_id .. "_skins3.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assest_id .. "_skin3.xml"),
    Asset("MINIMAP_IMAGE", assest_id),
}

local function RemoveBodyFx(owner, fx_index)
    if owner[fx_index] ~= nil then
        owner[fx_index]:Remove()
        owner[fx_index] = nil
    end
end

local function onequip(inst, owner)
    if inst["pifu"] then
        if inst["pifu"] == 'stella_backpack_skin1' then
            local fx = SpawnPrefab("stella_backpack_fx")
            fx:AddBodyFx(owner, "stella_backpack_fx_front", "front", 0, 25, -0.1)
            local fx = SpawnPrefab("stella_backpack_fx")
            fx:AddBodyFx(owner, "stella_backpack_fx_back", "back", 0, 20, 1)
            -- local fx = SpawnPrefab("stella_backpack_fx")
            -- fx:AddBodyFx(owner, "stella_backpack_fx_side", "left", -15, 50, -0.1)
        elseif inst["pifu"] == 'stella_backpack_skin2' then
            -- local fx = SpawnPrefab("stella_backpack_fx2")
            -- fx:AddBodyFx(owner, "stella_backpack_fx_front", "front", 0, -60, -0.1)
            local fx = SpawnPrefab("stella_backpack_fx2")
            fx:AddBodyFx(owner, "stella_backpack_fx_back", "back", 0, -60, 0)
            -- local fx = SpawnPrefab("stella_backpack_fx2")
            -- fx:AddBodyFx(owner, "stella_backpack_fx_side", "side", -80, -60, -0.05)
        elseif inst["pifu"] == 'stella_backpack_skin3' then
            local fx = SpawnPrefab("stella_backpack_fx3")
            fx:AddBodyFx(owner, "stella_backpack_fx_front", "idle_front", 0, 0, -0.1)
            local fx = SpawnPrefab("stella_backpack_fx3")
            fx:AddBodyFx(owner, "stella_backpack_fx_back", "idle_back", 0, 0, 1)
            local fx = SpawnPrefab("stella_backpack_fx3")
            fx:AddBodyFx(owner, "stella_backpack_fx_side", "idle_side", -15, 0, -0.1)
        end
    else
        owner.AnimState:OverrideSymbol("swap_body", "stella_backpack", "swap_body")
    end
    if inst.components.container ~= nil then
        inst.components.container:Open(owner)
    end
end

local function onunequip(inst, owner)
    if inst["pifu"] then
        RemoveBodyFx(owner, "stella_backpack_fx_front")
        RemoveBodyFx(owner, "stella_backpack_fx_back")
        RemoveBodyFx(owner, "stella_backpack_fx_side")
    else
        owner.AnimState:ClearOverrideSymbol("swap_body")
    end
    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
    end
end

local function onequiptomodel(inst, owner)
    inst.components.container:Close(owner)
end

local function onsave(inst, data)
    data.custom_water = inst.components.waterproofer:GetEffectiveness()
    data.custom_eq = inst.components.equippable.dapperness
    data.custom_preserver = inst.components.preserver:GetPerishRateMultiplier()
    data.custom_armor = inst.components.armor:GetAbsorption()
    data.custom_planardefense = inst.components.planardefense.basedefense
end


local function onload(inst, data)
    if data then
        if data.custom_water then
            inst.components.waterproofer:SetEffectiveness(data.custom_water)
        end
        if data.custom_preserver then
            inst.components.preserver:SetPerishRateMultiplier(data.custom_preserver)
        end
        if data.custom_eq then
            inst.components.equippable.dapperness = data.custom_eq
        end
        if data.custom_armor then
            inst.components.armor:SetAbsorption(data.custom_armor)
        end
        if data.custom_planardefense then
            inst.components.planardefense:SetBaseDefense(data.custom_planardefense)
        end
    end
end

--动态切换保暖/散热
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
        local var1 = inst.components.stella_backpack_lvlup:Get('beefalowool')
        self.insulation = overheat and 0 or var1 * 20
        return self.insulation, self:GetType()
    end
    self:SetSummer()
    local var2 = inst.components.stella_backpack_lvlup:Get('cactus_flower')
    self.insulation = frozen and 0 or var2 * 20
    return self.insulation, self:GetType()
end


local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.entity:AddMiniMapEntity()

    MakeInventoryPhysics(inst)


    inst.AnimState:SetBank("backpack1")
    inst.AnimState:SetBuild("stella_backpack")
    inst.AnimState:PlayAnimation("anim", true)

    inst:AddTag("backpack")
    inst:AddTag("stella_backpack")
    inst:AddTag('hide_percentage')
    inst:AddTag("waterproofer")
    inst:AddTag("fridge")

    inst.foleysound = "dontstarve/movement/foley/krampuspack"

    MakeInventoryFloatable(inst, "med", 0.1, 0.65, nil, nil)


    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    inst:AddTag("nosteal")

    -- inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    -- inst.components.inventoryitem.cangoincontainer = false
    inst.components.inventoryitem.canonlygoinpocket = false
    inst.components.inventoryitem.imagename = assest_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_backpack.xml"

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.BACK or EQUIPSLOTS.BODY
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable:SetOnEquipToModel(onequiptomodel)
    inst.components.equippable.walkspeedmult = 1.1
    inst.components.equippable.insulated = true

    -- inst.OnSave = onsave
    -- inst.OnLoad = onload

    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(0)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("stella_backpack")
    inst.components.container:EnableInfiniteStackSize(true)

    inst:AddComponent("preserver")
    inst.components.preserver:SetPerishRateMultiplier(1)

    inst:AddComponent("stella_container_skin")

    -- inst:AddComponent("insulator")
    -- inst.components.insulator:SetInsulation(0)
    -- inst.components.insulator.GetInsulation = fakeGetInsulation

    inst:AddComponent("planardefense")
    inst.components.planardefense:SetBaseDefense(0)

    inst:AddComponent("armor")
    inst.components.armor:InitIndestructible(0)

    MakeHauntableLaunchAndDropFirstItem(inst)

    return inst
end

return Prefab("stella_backpack", fn, assets, prefabs)
