---@diagnostic disable: lowercase-global, undefined-global, trailing-space
local prefab_id = "stella_book_2"
local assets_id = "stella_kuorong"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assets_id .. ".xml"),
}

local prefabs =
{
    prefab_id,
}

require("core_stella/hooks/stella_rpc")

local SPELLS = {}
for i = 1, 49 do
    SPELLS["stella_stamp_" .. i] = {
        label = "表情" .. i,
        onselect = function(inst)
        end,
        execute = function(inst)
            Stella_Stamp_Send(i)
        end,
        atlas = "images/stamps/stella_stamps.xml",
        normal = i .. ".tex",
        widget_scale = .3,
    }
end

--插入魔法
local function updatespells(inst, owner)
    local spells = {}
    for i = 1, 49 do
        table.insert(spells, SPELLS["stella_stamp_" .. i]) -- 插入对象而不是字符串
    end
    inst.components.spellbook:SetItems(spells)
    if TheWorld.ismastersim and inst._updatespells ~= nil then
        inst._updatespells:push()
    end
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
    -- inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    inst:AddTag("nosteal")

    inst:AddComponent("spellbook")
    inst.components.spellbook:SetRequiredTag('player')
    inst.components.spellbook:SetRadius(250)
    inst.components.spellbook:SetFocusRadius(255)
    inst.components.spellbook:SetItems(SPELLS)
    inst.components.spellbook.CanBeUsedBy = function(self, doer)
        return inst ~= nil and inst:IsValid()
            and doer ~= nil and doer:IsValid()
    end

    inst._updatespells = net_event(inst.GUID, "stella_book_2._updatespells")

    if not TheWorld.ismastersim then
        inst:ListenForEvent("stella_book_2._updatespells", updatespells)
        return inst
    end

    inst:AddComponent("inspectable")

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
