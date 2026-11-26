---@class ent
---@field stella_sword_container_stuff_onplayer table<PrefabID,ent>


---@class stella_sword_container_stuff
---@field onequip nil|fun(inst:ent,owner:ent)
---@field onunequip nil|fun(inst:ent,owner:ent)

---@type table<PrefabID,stella_sword_container_stuff>
local map = {
    redgem = {
        onequip = function(inst, owner)
            if owner and owner.components.combat then
                owner:AddTag("fire_enhanced")
                owner.components.combat.onhitotherfn = function(attacker, target)
                    if math.random() < 0.3 then
                        if target.components.burnable then
                            target.components.burnable:Ignite()
                            target.components.health:DoFireDamage(30) --30点火焰伤害
                        end
                    end
                end
            end
        end,
        onunequip = function(inst, owner)
            if owner then
                owner:RemoveTag("fire_enhanced")
                owner.components.combat.onhitotherfn = nil
            end
        end
    },

    bluegem = {
        onequip = function(inst, owner)
            if owner and owner.components.combat then
                owner.components.combat.onhitotherfn = function(attacker, target)
                    if math.random() < 0.2 then
                        if target and target.components.freezable then
                            target.components.freezable:Freeze(1)
                        end
                    end
                end
            end
        end,
        onunequip = function(inst, owner)
            if owner and owner.components.combat then
                owner.components.combat.onhitotherfn = nil
            end
        end
    },
}

for k, _ in pairs(map) do
    AddPrefabPostInit(k, function(inst)
        inst:AddTag('stella_sword_container_stuff_cangocontianer')
    end)
end

---comment
---@param isequip boolean
---@param container ent
---@param gem ent
---@param gem_prefab PrefabID
---@param player ent
local function switchGem(isequip, container, gem, gem_prefab, player)
    local entry = map[gem_prefab]
    if not entry then return end
    if isequip then
        local onequip = entry.onequip
        if onequip then
            onequip(gem, player)
        end
    else
        local onunequip = entry.onunequip
        if onunequip then
            onunequip(gem, player)
        end
    end
end

AddPrefabPostInit('stella_sword', function(inst)
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent('container')
    inst.components.container:WidgetSetup('stella_sword')

    inst:ListenForEvent('itemget',
        ---comment
        ---@param _ ent
        ---@param data event_data_itemget
        function(_, data)
            if data then
                local item = data.item
                if item then
                    local item_prefab = item.prefab
                    if item_prefab and map[item_prefab] then
                        -- 宝石放入箱子后,给箱子加一个tag,用于判断箱子里是否有对应的宝石了
                        inst:AddTag('stella_sword_container_has_' .. item_prefab)
                        -- 获得宝石,添加对应的能力
                        local owner = inst.components.inventoryitem and inst.components.inventoryitem.owner or nil
                        if owner and owner:HasTag('player') and inst.components.equippable and inst.components.equippable:IsEquipped() then
                            switchGem(true, inst, item, item_prefab, owner)
                        end
                        -- 将宝石挂到人物上
                        if owner then
                            if owner.stella_sword_container_stuff_onplayer == nil then
                                owner.stella_sword_container_stuff_onplayer = {}
                            end
                            owner.stella_sword_container_stuff_onplayer[item_prefab] = item
                        end
                    end
                end
            end
        end)

    inst:ListenForEvent('itemlose',
        ---comment
        ---@param _ ent
        ---@param data event_data_itemlose
        function(_, data)
            if data then
                local item = data.prev_item
                if item then
                    local item_prefab = item.prefab
                    if item_prefab and map[item_prefab] then
                        inst:RemoveTag('stella_sword_container_has_' .. item_prefab)
                        local owner = inst.components.inventoryitem and inst.components.inventoryitem.owner or nil
                        if owner and owner:HasTag('player') and inst.components.equippable and inst.components.equippable:IsEquipped() then
                            switchGem(false, inst, item, item_prefab, owner)
                        end
                        -- 将挂在人物上的宝石移除
                        if owner and owner.stella_sword_container_stuff_onplayer then
                            owner.stella_sword_container_stuff_onplayer[item_prefab] = nil
                        end
                    end
                end
            end
        end)

    local old_onequipfn = inst.components.equippable.onequipfn
    inst.components.equippable.onequipfn = function(inst, owner, from_ground, ...)
        local allitems = inst.components.container:GetAllItems()
        for _, item in ipairs(allitems or {}) do
            local item_prefab = item and item.prefab
            if item_prefab then
                if owner.stella_sword_container_stuff_onplayer == nil then
                    owner.stella_sword_container_stuff_onplayer = {}
                end
                owner.stella_sword_container_stuff_onplayer[item_prefab] = item
                switchGem(true, inst, item, item_prefab, owner)
            end
        end
        return old_onequipfn ~= nil and old_onequipfn(inst, owner, from_ground, ...) or nil
    end

    local old_onunequipfn = inst.components.equippable.onunequipfn
    inst.components.equippable.onunequipfn = function(inst, owner, ...)
        owner.stella_sword_container_stuff_onplayer = nil
        local allitems = inst.components.container:GetAllItems()
        for _, item in ipairs(allitems or {}) do
            local item_prefab = item and item.prefab
            if item_prefab then
                switchGem(false, inst, item, item_prefab, owner)
            end
        end
        return old_onunequipfn ~= nil and old_onunequipfn(inst, owner, ...) or nil
    end
end)
