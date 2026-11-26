local prefab_id = "stella_fork"
local assets_id = "stella_fork"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
    Asset("ANIM", "anim/" .. assets_id .. "_skin_1.zip"),
    Asset("ANIM", "anim/swap_" .. assets_id .. "_skin_1.zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. "_skin_1.xml"),
}

local prefabs =
{
    prefab_id,
}

---onequipfn
---@param inst ent
---@param owner ent
---@param from_ground boolean
local function onequip(inst, owner, from_ground)
    if inst["pifu"] then
        owner.AnimState:OverrideSymbol("swap_object", inst["pifu"], inst["pifu"])
    else
        owner.AnimState:OverrideSymbol("swap_object", "swap_" .. assets_id, "swap_" .. assets_id)
    end
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
end

---onunequipfn
---@param inst ent
---@param owner ent
local function onunequip(inst, owner)
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
end


local function TopographicRenovation(inst, pt)
    local world = TheWorld
    local map = world.Map
    local _x, _y, _z = pt:Get()
    local x, y = map:GetTileCoordsAtPoint(_x, _y, _z)
    for _, ent in ipairs(TheWorld.Map:GetEntitiesOnTileAtPoint(_x, _y, _z)) do
        if ent:HasTag("soil") then
            ent:PushEvent("collapsesoil")
        end
    end
    local tile
    if inst.tile == 'ground' then
        tile = GROUND.DIRT
    elseif inst.tile == 'ocean' then
        tile = GROUND.OCEAN_COASTAL
    else
        return false
    end
    map:SetTile(x, y, tile)
    map:RebuildLayer(tile, x, y)
    world.minimap.MiniMap:RebuildLayer(tile, x, y)
    return true
end

local function change_fork_tile(inst)
    if inst.tile == nil then
        inst.tile = "ground"
        inst:AddTag("stella_fork_ok")
        inst:AddTag("stella_fork_ground")
    elseif inst.tile == 'ground' then
        inst.tile = 'ocean'
        inst:AddTag("stella_fork_ok")
        inst:RemoveTag("stella_fork_ground")
    else
        inst.tile = nil
        inst:RemoveTag("stella_fork_ok")
    end
end

local function onsave(inst, data)
    data.tile = inst.tile
end

local function onload(inst, data)
    if data and data.tile then
        inst.tile = data.tile
        if inst.tile == "ground" then
            inst:AddTag("stella_fork_ok")
            inst:AddTag("stella_fork_ground")
        elseif inst.tile == "ocean" then
            inst:AddTag("stella_fork_ok")
            inst:RemoveTag("stella_fork_ground")
        else
            inst:RemoveTag("stella_fork_ok")
            inst:RemoveTag("stella_fork_ground")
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
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst.entity:SetPristine()

    inst:AddTag("nosteal")
    inst:AddTag("allow_action_on_impassable")
    inst:AddTag("stella_fork")
    inst:AddTag("stella_fork_ground")

    -- inst.MiniMapEntity:SetIcon(prefab_id..".tex")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"


    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.2

    inst:AddComponent("oar")
    inst.components.oar.force = TUNING.BOAT.OARS.MALBATROSS.FORCE

    inst.become_land = TopographicRenovation

    inst.change_fork_tile = change_fork_tile

    inst.tile = nil

    inst.OnSave = onsave
    inst.OnLoad = onload

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
