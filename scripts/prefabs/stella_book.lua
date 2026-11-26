---@diagnostic disable: lowercase-global, undefined-global, trailing-space
local prefab_id = "stella_book"
local assets_id = "stella_book"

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


local SPELLS = {
    ["stella_flower_spell"] = {
        label = "花语",
        onselect = function(inst)
        end,
        execute = function(inst)
            SendModRPCToServer(MOD_RPC["stella"]["stella_cast_flowerfield"], inst)
        end,
        atlas = "images/wheel/stella_flower.xml",
        normal = "stella_flower.tex",
        widget_scale = .9,
    },
    ["stella_areapick_spell"] = {
        label = "收获",
        onselect = function(inst)
        end,
        execute = function(inst)
            SendModRPCToServer(MOD_RPC["stella"]["stella_cast_areapick"], inst)
        end,
        atlas = "images/wheel/stella_areapick.xml",
        normal = "stella_areapick.tex",
        widget_scale = .9,
    },
    ["stella_teamclear_spell"] = {
        label = "净化",
        onselect = function(inst)
        end,
        execute = function(inst)
            SendModRPCToServer(MOD_RPC["stella"]["stella_cast_teamclear"], inst)
        end,
        atlas = "images/wheel/stella_teamclear.xml",
        normal = "stella_teamclear.tex",
        widget_scale = .9,
    },
    ["stella_areasleep_spell"] = {
        label = "催眠",
        onselect = function(inst) end,
        execute = function(inst)
            SendModRPCToServer(MOD_RPC["stella"]["stella_cast_areasleep"], inst)
        end,
        atlas = "images/wheel/stella_areasleep.xml",
        normal = "stella_areasleep.tex",
        widget_scale = .9,
    },
}

--插入魔法
local function updatespells(inst, owner)
    local spells = {}
    table.insert(spells, SPELLS["stella_flower_spell"])
    table.insert(spells, SPELLS["stella_areapick_spell"])
    table.insert(spells, SPELLS["stella_teamclear_spell"])
    table.insert(spells, SPELLS["stella_areasleep_spell"])
    inst.components.spellbook:SetItems(spells)
    if TheWorld.ismastersim and inst._updatespells ~= nil then
        inst._updatespells:push()
    end
end

local onfinish = function(inst)
    inst:Remove()
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst.entity:SetPristine()
    inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    inst:AddTag("nosteal")

    inst:AddComponent("spellbook")
    inst.components.spellbook:SetRequiredTag('player')
    inst.components.spellbook:SetRadius(100)
    inst.components.spellbook:SetFocusRadius(102)
    inst.components.spellbook:SetItems(SPELLS)
    inst.components.spellbook.CanBeUsedBy = function(self, doer)
        return inst ~= nil and inst:IsValid()
            and doer ~= nil and doer:IsValid()
    end

    inst._updatespells = net_event(inst.GUID, "stella_book._updatespells")

    if not TheWorld.ismastersim then
        inst:ListenForEvent("stella_book._updatespells", updatespells)
        return inst
    end

    inst:AddComponent("inspectable")


    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(500)
    inst.components.finiteuses:SetUses(500)
    inst.components.finiteuses:SetOnFinished(onfinish)

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = assets_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assets_id .. ".xml"

    inst.updatespells = updatespells

    inst:DoTaskInTime(0, function()
        if inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner ~= nil then
            inst:updatespells(inst.components.inventoryitem.owner)
        end
    end)
    MakeHauntableLaunch(inst)
    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
