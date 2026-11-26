local prefab_id = 'stella_amulet'
local assest_id = prefab_id

local assets =
{
    Asset("ANIM", "anim/" .. assest_id .. ".zip"),
    Asset("ATLAS", "images/inventoryimages/" .. assest_id .. ".xml"),
    Asset("MINIMAP_IMAGE", prefab_id),
}

local function onequip(inst, owner)
    owner:AddTag("stella_bunnyman_friend")

    if inst.components.finiteuses and inst.components.finiteuses:GetUses() > 0 then
        if inst.stella_amulet_buildhalf and owner.components.builder then
            owner.components.builder.ingredientmod = 0.5
        else
            owner.components.builder.ingredientmod = 1
        end
    end
    -- 监听建造事件，消耗耐久
    inst._onitembuild = function(owner, data)
        if not (data and data.discounted == false) then
            if inst.components.finiteuses and inst.components.finiteuses:GetUses() > 0 then
                inst.components.finiteuses:Use(1)
                if inst.components.finiteuses:GetUses() <= 0 and owner.components.builder then
                    owner.components.builder.ingredientmod = 1
                end
            end
        end
    end
    inst:ListenForEvent("consumeingredients", inst._onitembuild, owner)
    inst._amulet_owner = owner

    -- 冻结CD逻辑
    inst._onhit = function(owner, data)
        local attacker = data and data.attacker
        if attacker and attacker.components.freezable and not owner.stella_amulet_freeze_cd then
            attacker.components.freezable:Freeze(3)
            owner.stella_amulet_freeze_cd = true
            owner:DoTaskInTime(10, function() owner.stella_amulet_freeze_cd = nil end)
        end
    end
    owner:ListenForEvent("attacked", inst._onhit)
end

local function onunequip(inst, owner)
    owner:RemoveTag("stella_bunnyman_friend")

    if owner.components.builder ~= nil then
        owner.components.builder.ingredientmod = 1
    end
    if inst._onitembuild then
        inst:RemoveEventCallback("consumeingredients", inst._onitembuild, owner)
        inst._onitembuild = nil
    end
    inst._amulet_owner = nil

    -- 移除冻结监听
    if inst._onhit then
        owner:RemoveEventCallback("attacked", inst._onhit)
        inst._onhit = nil
    end
end

local function onfinished(inst)
    -- 用完后不移除，只移除建造减半能力
    if inst._amulet_owner and inst._amulet_owner.components.builder then
        inst._amulet_owner.components.builder.ingredientmod = 1
    end
    inst._amulet_owner = nil
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddNetwork()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddMiniMapEntity()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("stella_amulet")
    inst.AnimState:SetBuild("stella_amulet")
    inst.AnimState:PlayAnimation("idle")

    inst.entity:SetPristine()

    inst.MiniMapEntity:SetIcon(prefab_id .. ".tex")

    inst:AddTag("nosteal")
    MakeInventoryFloatable(inst, "med", nil, 0.75)
    inst:AddTag("amulet")
    inst:AddTag("stella_amulet")

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.NECK or EQUIPSLOTS.BODY
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable.walkspeedmult = 1.15
    inst.components.equippable.dapperness = 8 / 54

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.foleysound = "dontstarve/movement/foley/jewlery"
    inst.components.inventoryitem.imagename = assest_id
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. assest_id .. ".xml"
    inst.components.inventoryitem.keepondeath = true

    inst:AddComponent('stella_corelia')
    inst.components.stella_corelia:SetMax(20)

    inst.stella_amulet_buildhalf = false

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(20)
    inst.components.finiteuses:SetUses(20)
    inst.components.finiteuses:SetOnFinished(onfinished)

    return inst
end

return Prefab(prefab_id, fn, assets)
