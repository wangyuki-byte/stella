local modid = 'stella'
local trade_data = require('core_stella/data/trade')

local function ContainsStardust(record, seen)
    if type(record) ~= "table" then return false end
    if record.prefab == "stella_universal_stardust" then return true end
    seen = seen or {}
    if seen[record] then return false end
    seen[record] = true
    for _, value in pairs(record) do
        if ContainsStardust(value, seen) then return true end
    end
    return false
end

-- 叉鱼功能方法
-- @param pond 池塘实体
-- @param doer 使用叉子的角色
-- @return boolean 是否成功叉到鱼
local function SpearFish(pond, doer)
    if not pond or not pond.components.fishable then
        return false
    end
    -- 检查池塘中是否有鱼
    local fishleft = pond.components.fishable:GetFishPercent()
    if fishleft <= 0 then
        return false
    end
    -- 从池塘中获取一条鱼（必定成功）
    local fish = pond.components.fishable:HookFish(doer)
    if not fish then
        -- 如果HookFish失败，尝试直接移除一条鱼
        fish = pond.components.fishable:RemoveFish(nil)
    end
    if fish then
        -- 将鱼从池塘中永久移除
        pond.components.fishable:RemoveFish(fish)
        -- 计算鱼的位置（在池塘附近）
        local pondPos = pond:GetPosition()
        local doerPos = doer:GetPosition()
        local offset = doerPos - pondPos
        local spawnPos = doerPos + offset:GetNormalized() * 1.5
        -- 设置鱼的位置和物理状态
        if fish.Physics ~= nil then
            fish.Physics:SetActive(true)
            fish.Physics:Teleport(spawnPos:Get())
        else
            fish.Transform:SetPosition(spawnPos:Get())
        end
        -- 确保鱼在世界中持续存在
        fish.persists = true
        fish.entity:Show()
        if fish.DynamicShadow ~= nil then
            fish.DynamicShadow:Enable(true)
        end
        -- 触发事件通知
        doer:PushEvent("picksomething", { object = pond, loot = fish })
        -- 播放音效
        if doer.SoundEmitter then
            doer.SoundEmitter:PlaySound("dontstarve/common/fishingpole_fishcatch")
        end
        return true
    end

    return false
end



local function PickRangeCheck(doer, target)
    if target == nil then
        return
    end
    local extrarange = 0
    if doer.replica.combat then
        if target:HasAnyTag("jostlepick", "jostlerummage", "jostlesearch") then
            extrarange = doer.replica.combat:GetWeaponAttackRange()
        end
    end
    local target_x, target_y, target_z = target.Transform:GetWorldPosition()
    local doer_x, doer_y, doer_z = doer.Transform:GetWorldPosition()
    local target_r = target:GetPhysicsRadius(0) + 4 + extrarange
    local dst = distsq(target_x, target_z, doer_x, doer_z)
    return dst <= target_r * target_r
end

local function ExtraPickRange(doer, dest, bufferedaction)
    local extrarange = 0
    if bufferedaction then
        if bufferedaction.target then
            if doer.replica.combat then
                if bufferedaction.target:HasAnyTag("jostlepick", "jostlerummage", "jostlesearch") then
                    extrarange = doer.replica.combat:GetWeaponAttackRange()
                end
            end
        end
    end
    if dest ~= nil then
        local target_x, target_y, target_z = dest:GetPoint()

        local is_on_water = TheWorld.Map:IsOceanTileAtPoint(target_x, 0, target_z) and
            not TheWorld.Map:IsPassableAtPoint(target_x, 0, target_z)
        if is_on_water then
            return 0.75 + extrarange
        end
    end
    return 0 + extrarange
end

---@type data_componentaction[]
local data = {
    -- 官方的三个组件的修理, finiteuses armor fueled, 给一堆物品时, 尽可能多的消耗物品来修理, 具体数据只需填进 `TUNING.MOD_STELLA.REPAIR_COMMON`, 此处逻辑不用动
    {
        id = 'ACTION_STELLA_COMMON_REPAIR',
        str = '修复',
        fn = function(act)
            local doer, item, target = act.doer, act.invobject, act.target
            if doer and item and target and doer:IsValid() and item:IsValid() and target:IsValid() then
                local compo = TUNING.MOD_STELLA.REPAIR_COMMON[target.prefab].type
                local repair_percent = item.prefab and
                    TUNING.MOD_STELLA.REPAIR_COMMON[target.prefab].repair_percent[item.prefab]
                local cur_percent = target.components[compo] and target.components[compo]:GetPercent()
                if repair_percent and cur_percent then
                    if doer and doer.SoundEmitter then
                        local prefab = item.prefab
                        local sound = (prefab == 'nightmarefuel' or prefab == 'horrorfuel') and
                            'dontstarve/common/nightmareAddFuel' or 'aqol/new_test/metal'
                        doer.SoundEmitter:PlaySound(sound)
                    end

                    local new_percent = math.min(1, cur_percent + repair_percent)
                    target.components[compo]:SetPercent(new_percent)
                    SUGAR_stella:consumeOneItem(item)

                    while item and item:IsValid() and (target.components[compo]:GetPercent() + repair_percent) <= 1 do
                        local _cur_percent = target.components[compo]:GetPercent()
                        local _new_percent = math.min(1, _cur_percent + repair_percent)
                        target.components[compo]:SetPercent(_new_percent)
                        SUGAR_stella:consumeOneItem(item)
                    end

                    if target:HasTag(target.prefab .. '_nodurability') then
                        target:RemoveTag(target.prefab .. '_nodurability')
                    end
                    return true
                end
            end
            return false
        end,
        state = 'give',
        actiondata = {
            mount_valid = true,
            priority = 5,
        },
        type = "USEITEM",
        component = 'inventoryitem',
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            if right and doer:HasTag("player") and target.prefab and TUNING.MOD_STELLA.REPAIR_COMMON[target.prefab] then
                local canrepair = inst and inst.prefab and
                    TUNING.MOD_STELLA.REPAIR_COMMON[target.prefab].repair_percent[inst.prefab]
                if canrepair then
                    return true
                end
            end
            return false
        end
    },
    {
        id = 'ACTION_STELLA_TRADE',
        str = function(act)
            local _tar, _item = act.target, act.invobject
            local _tbl = _item and _tar and trade_data.map[_tar.prefab] and trade_data.map[_tar.prefab][_item.prefab]
            local _str = _tbl and _tbl.str or STRINGS.MOD_STELLA.ACTIONS.ACTION_STELLA_TRADE
            return _str
        end,
        fn = function(act)
            local target, item, doer = act.target, act.invobject, act.doer
            if target and item and doer and target:IsValid() and item:IsValid() and doer:IsValid() then
                local fixed = trade_data.map[target.prefab] and trade_data.map[target.prefab][item.prefab] or nil
                local testfn_server = fixed and fixed.testfn_server or nil
                if testfn_server and not testfn_server(item, target, doer) then
                    return false
                end
                if target.components.stella_trader then
                    return target.components.stella_trader:AddMany(item, doer)
                end
            end
            return false
        end,
        state = function(inst, act)
            local _tar, _item = act.target, act.invobject
            local _tbl = _item and _tar and trade_data.map[_tar.prefab] and trade_data.map[_tar.prefab][_item.prefab]
            local sg = _tbl and _tbl.state or 'give'
            return sg
        end,
        actiondata = {
            mount_valid = true,
            priority = 99,
        },
        type = "USEITEM",
        component = 'stella_tradeable',
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            local fixed = trade_data.map[target.prefab] and trade_data.map[target.prefab][inst.prefab] or nil
            if fixed and target.replica.stella_trader then
                local i, max = fixed.index, fixed.max
                local testfn = fixed.testfn
                local res_testfn = true
                if testfn and not testfn(inst, target, doer) then res_testfn = false end
                return not target.replica.stella_trader:IsMax(i, max) and res_testfn
            end
            return false
        end
    },

    --stella定义的动作
    {
        id = 'ACTION_STELLA_PICKUP_RABBIT',
        str = "捡起",
        fn = function(act)
            local doer = act.doer
            local target = act.target
            if doer and target and target.prefab == "rabbit" and target:IsValid() and doer.components.inventory then
                if target.components.inventoryitem == nil then
                    target:AddComponent("inventoryitem")
                end
                doer.components.inventory:GiveItem(target)
                return true
            end
            return false
        end,
        state = "doshortaction", -- 使用短动作动画
        canqueuer = "allclick",
        actiondata = {
            mount_valid = true,
            priority = 10,
        },
        type = "SCENE",            -- 右键点击场景物体
        component = "inspectable", -- 兔子有 inspectable 组件
        testfn_type_SCENE = function(inst, doer, actions, right)
            return right and inst.prefab == "rabbit" and doer:HasTag("stella")
        end,
    },

    {
        id = 'ACTION_STELLA_PICKUP_BIRD',
        str = "捡起",
        fn = function(act)
            local doer = act.doer
            local target = act.target
            if doer and target and target:HasTag("bird") and target:IsValid() and doer.components.inventory then
                if target.components.inventoryitem == nil then
                    target:AddComponent("inventoryitem")
                end
                doer.components.inventory:GiveItem(target)
                return true
            end
            return false
        end,
        state = "doshortaction",
        actiondata = {
            mount_valid = true,
            priority = 10,
        },
        type = "SCENE",
        component = "inspectable",
        testfn_type_SCENE = function(inst, doer, actions, right)
            return right and inst:HasTag("bird") and doer:HasTag("stella")
        end,
    },

    {
        id = 'ACTION_STELLA_STEAL_PLUS',
        str = "摸",
        fn = function(act)
            local doer = act.doer
            local target = act.target
            if doer and target and doer.components.stella_steal then
                if target:HasTag("player") then
                    return doer.components.stella_steal:StealFromPlayer(target)
                else
                    return doer.components.stella_steal:StealFromEntity(target)
                end
            end
            return false
        end,
        state = "domediumaction",
        canqueuer = "allclick",
        actiondata = {
            mount_valid = false,
            priority = 99,
            distance = math.huge,
        },
        type = "SCENE",
        component = "inspectable",
        testfn_type_SCENE = function(inst, doer, actions, right)
            local mode = require("core_stella/data/personal_settings").Get(doer, "steal")
            if not mode or (mode == 'stella' and inst:HasTag('player')) then
                return false
            end
            --判断一下不能偷的目标(首先不能偷自己)
            if inst:HasTag('stella') then
                return false
            end
            --灵魂没有物品栏，没法偷东西
            if inst:HasTag("playerghost") then
                return false
            end
            --判断该生物是否可偷(生物都有health，这里用health组件来判断)
            return right and inst and inst.replica.health and doer and doer.replica.stella_steal and
                not doer.replica.stella_steal:IsOnCooldown(inst.prefab)
        end,
    },
    {
        id = 'ACTION_STELLA_DODGE',
        str = '滑铲',
        fn = function(act)
            return true
        end,
        state = "dodge",
        actiondata = {
            mount_valid = false,
            distance = 6,
            priority = 10,
        },
        type = 'POINT',
        component = 'inventoryitem',
        testfn_type_POINT = function(inst, doer, pos, actions, right)
            if not right or not doer then
                return false
            end
            local inventory = doer.components and doer.components.inventory or doer.replica and doer.replica.inventory
            if not inventory then return false end
            local weapon = inventory.GetEquippedItem and inventory:GetEquippedItem(EQUIPSLOTS.HANDS) or nil
            return weapon and weapon.prefab == "stella_sword4"
        end
    },
    {
        id = 'ACTION_STELLA_TWIST',
        str = "扭曲",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            local target = act.target
            if item and item.prefab == "stella_potion_twist" and target and target:IsValid() then
                local twist_map = TUNING.MOD_STELLA.TWIST_TARGETS or {}
                local new_prefab = twist_map[target.prefab]
                if new_prefab then
                    local x, y, z = target.Transform:GetWorldPosition()
                    target:Remove()
                    local newent = SpawnPrefab(new_prefab)
                    if newent then
                        newent.Transform:SetPosition(x, y, z)
                    end
                    if item.components.stackable ~= nil then
                        item.components.stackable:Get():Remove()
                    else
                        item:Remove()
                    end
                    if doer and doer.components.talker then
                        doer.components.talker:Say("发生了奇妙的变化！")
                    end
                    return true
                else
                    if doer and doer.components.talker then
                        doer.components.talker:Say("这个目标无法被扭曲。")
                    end
                end
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 50,
        },
        type = 'USEITEM',
        component = 'inventoryitem',
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            if inst and inst.prefab == "stella_potion_twist" and target and TUNING.MOD_STELLA.TWIST_TARGETS and TUNING.MOD_STELLA.TWIST_TARGETS[target.prefab] then
                return true
            end
            return false
        end
    },

    {
        id = 'ACTION_STELLA_COPY',
        str = "复制",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            if item and item.prefab == "stella_potion_copy" and act.target and act.target:IsValid() then
                local target = act.target
                if not target or target.prefab == "stella_universal_stardust" then
                    return false
                end
                local record = target:GetSaveRecord()
                if ContainsStardust(record) then return false end
                if target.prefab == 'stella_book' then
                    return false
                end
                if target.prefab == "bundle" then
                    return false
                end
                if target.prefab == "gift" then
                    return false
                end
                local has_container =
                    target.components.container or
                    target.components.stackable
                local new_item
                if target.prefab ~= 'stella_package' then
                    if has_container then
                        new_item = SpawnPrefab(target.prefab)
                    else
                        if record then
                            new_item = SpawnSaveRecord(record)
                        end
                    end
                end
                if new_item then
                    if target.Transform and (not target.components.inventoryitem or not target.components.inventoryitem.owner) then
                        -- 复制到目标远处（5~8格随机距离）
                        local x, y, z = target.Transform:GetWorldPosition()
                        local angle = math.random() * 2 * math.pi
                        local distance = 2 + math.random() * 3 -- 1-4格
                        local dx = math.cos(angle) * distance
                        local dz = math.sin(angle) * distance
                        new_item.Transform:SetPosition(x + dx, y, z + dz)
                    else
                        -- 复制到玩家物品栏
                        doer.components.inventory:GiveItem(new_item)
                    end
                end
                if item.components.stackable then
                    item.components.stackable:Get(1):Remove()
                else
                    item:Remove()
                end
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 50,
        },
        type = 'USEITEM',
        component = 'inventoryitem',
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            return right and inst.prefab == "stella_potion_copy" and target and target:IsValid() and
                target.prefab ~= "stella_universal_stardust" and not target:HasTag('player')
        end
    },

    -- {
    --     id = 'ACTION_STELLA_COPY_SELF',
    --     str = "复制",
    --     fn = function(act)
    --         local doer = act.doer1
    --         local item = act.invobject
    --         local fenshen = SpawnPrefab("stella_fenshen")
    --         if fenshen and doer and item then
    --             local pos = doer:GetPosition()
    --             fenshen.Transform:SetPosition(pos.x + 1, pos.y, pos.z + 1)
    --             fenshen.components.follower:SetLeader(doer)
    --             SUGAR_stella:consumeOneItem(item)
    --             return true
    --         end
    --         return false
    --     end,
    --     state = "give",
    --     actiondata = {
    --         mount_valid = true,
    --         priority = 99,
    --     },
    --     type = 'INVENTORY',
    --     component = 'inventoryitem',
    --     testfn_type_INVENTORY = function(inst, doer, actions, right)
    --         return right and inst.prefab == "stella_potion_copy" and doer and doer:HasTag("stella")
    --     end
    -- },

    -- {
    --     id = 'ACTION_STELLA_LVLUP',
    --     str = '升级',
    --     fn = function(act)
    --         local item = act.invobject
    --         local weapon = act.target
    --         if item and weapon and item:IsValid() and weapon:IsValid() and weapon.components.stella_sword_lvlup and item.prefab then
    --             if weapon.components.stella_sword_lvlup:IsMax(item.prefab) then
    --                 return false
    --             end
    --             weapon.components.stella_sword_lvlup:AddItem(item.prefab)
    --             SUGAR_stella:consumeOneItem(item)
    --             return true
    --         end
    --         return false
    --     end,
    --     state = "give",
    --     canqueuer = "allclick",
    --     actiondata = {
    --         mount_valid = true,
    --         priority = 6,
    --     },
    --     type = 'USEITEM',
    --     component = 'inventoryitem',
    --     testfn_type_USEITEM = function(inst, doer, target, actions, right)
    --         if inst and inst.prefab and target and target.replica.stella_sword_lvlup then
    --             local prefab = inst.prefab
    --             if TUNING.MOD_STELLA.weapon.stella_sword.lvlup[prefab] then
    --                 if not target.replica.stella_sword_lvlup:IsMax(prefab) then
    --                     return true
    --                 end
    --             end
    --         end
    --         return false
    --     end
    -- },

    -- {
    --     id = 'ACTION_STELLA_BACKPACK_LVLUP',
    --     str = '升级',
    --     fn = function(act)
    --         local item = act.invobject
    --         local backpack = act.target
    --         if item and backpack and item:IsValid() and backpack:IsValid() and backpack.components.stella_backpack_lvlup and item.prefab then
    --             if backpack.components.stella_backpack_lvlup:IsMax(item.prefab) then
    --                 return false
    --             end
    --             backpack.components.stella_backpack_lvlup:AddItem(item.prefab)
    --             SUGAR_stella:consumeOneItem(item)
    --             return true
    --         end
    --         return false
    --     end,
    --     state = "give",
    --     canqueuer = "allclick",
    --     actiondata = {
    --         mount_valid = true,
    --         priority = 6,
    --     },
    --     type = 'USEITEM',
    --     component = 'inventoryitem',
    --     testfn_type_USEITEM = function(inst, doer, target, actions, right)
    --         if inst and inst.prefab and target and target.replica and target.replica.stella_backpack_lvlup then
    --             local prefab = inst.prefab
    --             if TUNING.MOD_STELLA.backpack.lvlup[prefab] then
    --                 if not target.replica.stella_backpack_lvlup:IsMax(prefab) then
    --                     return true
    --                 end
    --             end
    --         end
    --         return false
    --     end
    -- },
    -- {
    --     id = 'ACTION_STELLA_HAT_LVLUP',
    --     str = '升级',
    --     fn = function(act)
    --         local item = act.invobject
    --         local hat = act.target
    --         if item and hat and item:IsValid() and hat:IsValid() and hat.components.stella_hat_lvlup and item.prefab then
    --             if hat.components.stella_hat_lvlup:IsMax(item.prefab) then
    --                 return false
    --             end
    --             hat.components.stella_hat_lvlup:AddItem(item.prefab)
    --             SUGAR_stella:consumeOneItem(item)
    --             return true
    --         end
    --         return false
    --     end,
    --     state = "give",
    --     canqueuer = "allclick",
    --     actiondata = {
    --         mount_valid = true,
    --         priority = 6,
    --     },
    --     type = 'USEITEM',
    --     component = 'inventoryitem',
    --     testfn_type_USEITEM = function(inst, doer, target, actions, right)
    --         if inst and inst.prefab and target and target.replica and target.replica.stella_hat_lvlup then
    --             local prefab = inst.prefab
    --             if TUNING.MOD_STELLA.hat.lvlup[prefab] then
    --                 if not target.replica.stella_hat_lvlup:IsMax(prefab) then
    --                     return true
    --                 end
    --             end
    --         end
    --         return false
    --     end
    -- },

    -- {
    --     id = 'ACTION_STELLA_GEZHIXING_SWORD_LVLUP',
    --     str = '升级',
    --     fn = function(act)
    --         local item = act.invobject
    --         local sword = act.target
    --         if item and sword and item:IsValid() and sword:IsValid() and sword.components.stella_gezhixing_sword_lvlup and item.prefab then
    --             if sword.components.stella_gezhixing_sword_lvlup:IsMax(item.prefab) then
    --                 return false
    --             end
    --             sword.components.stella_gezhixing_sword_lvlup:AddItem(item.prefab)
    --             SUGAR_stella:consumeOneItem(item)
    --             return true
    --         end
    --         return false
    --     end,
    --     state = "give",
    --     canqueuer = "allclick",
    --     actiondata = {
    --         mount_valid = true,
    --         priority = 6,
    --     },
    --     type = 'USEITEM',
    --     component = 'inventoryitem',
    --     testfn_type_USEITEM = function(inst, doer, target, actions, right)
    --         if inst and inst.prefab and target and target.replica and target.replica.stella_gezhixing_sword_lvlup then
    --             local prefab = inst.prefab
    --             if TUNING.MOD_STELLA.stella_gezhixing_sword.lvlup[prefab] then
    --                 if not target.replica.stella_gezhixing_sword_lvlup:IsMax(prefab) then
    --                     return true
    --                 end
    --             end
    --         end
    --         return false
    --     end
    -- },

    {
        id = 'ACTION_STELLA_REVIVE',
        str = "复活",
        fn = function(act)
            local doer = act.doer
            local target = act.target
            if doer and target and doer:HasTag("stella") and target:HasTag("playerghost") and target:HasTag("player") then
                target:PushEvent("respawnfromghost", { source = doer })
                if doer.components.talker then
                    doer.components.talker:Say("重返人间吧！")
                end
                -- 回复150点星源
                if doer.components.stella_corelia then
                    doer.components.stella_corelia:DoDelta(15)
                end
                return true
            end
            return false
        end,
        state = "dolongaction",
        actiondata = {
            mount_valid = true,
            priority = 50,
        },
        type = "SCENE",
        component = "inspectable",
        testfn_type_SCENE = function(inst, doer, actions, right)
            return right and doer and doer:HasTag("stella") and inst and inst:HasTag("playerghost") and
                inst:HasTag("player")
        end,
    },

    {
        id = 'STELLA_TALENT_USE',
        str = "使用",
        fn = function(act)
            local item, t = act.invobject, act.doer and act.doer.components.stella_talents
            local inventoryitem = item and item.components and item.components.inventoryitem
            if not inventoryitem or not t or not t:Alive() or inventoryitem:GetGrandOwner() ~= act.doer then
                return false
            end
            if item.prefab == "stella_abundance_bell" then return t:CastGarden() end
            return false
        end,
        state = "doshortaction",
        actiondata = {
            mount_valid = true,
            priority = 10,
            rmb = true,
        },
        type = 'INVENTORY',
        component = 'inventoryitem',
        testfn_type_INVENTORY = function(inst, doer, actions)
            -- UseItemFromInvTile 不传 right，背包动作不能依赖该参数。
            return doer and doer:HasTag("stella") and inst and inst.prefab == "stella_abundance_bell"
        end
    },

    {
        id = 'ACTION_STELLA_CARD_DRAW',
        str = "抽卡",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            if doer and item and item.prefab == "stella_card" and item.OnCardUse then
                item:OnCardUse(doer)
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 99,
        },
        type = 'INVENTORY',
        component = 'inventoryitem',
        testfn_type_INVENTORY = function(inst, doer, actions)
            return inst and inst.prefab == "stella_card"
        end
    },


    {
        id = 'ACTION_STELLA_LEARN_RECIPE',
        str = "学习",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            if doer and item and doer:HasTag("stella") then
                local learn_map = TUNING.MOD_STELLA.STELLA_LEARN_RECIPE_MAP
                local recipe = learn_map[item.prefab]
                if recipe and doer.components.builder and not doer.components.builder:KnowsRecipe(recipe) then
                    doer.components.builder:UnlockRecipe(recipe)
                    SUGAR_stella:consumeOneItem(item)
                    if doer.components.talker then
                        doer.components.talker:Say("已学会配方！")
                    end
                    return true
                end
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 99,
        },
        type = 'INVENTORY',
        component = 'inventoryitem',
        testfn_type_INVENTORY = function(inst, doer, actions)
            if not (doer and inst and doer:HasTag("stella")) then return false end
            local learn_map = TUNING.MOD_STELLA.STELLA_LEARN_RECIPE_MAP
            local recipe = learn_map[inst.prefab]
            local builder = doer.components.builder or (doer.replica and doer.replica.builder)
            if not builder then return false end
            if builder.KnowsRecipe then
                return recipe and not builder:KnowsRecipe(recipe)
            end
            return recipe ~= nil
        end
    },

    {
        id = 'ACTION_STELLA_LEARN_ALL_LOST',
        str = "学习",
        fn = function(act)
            local doer = act.doer
            local target = act.target
            if doer and target and doer:HasTag("stella") and target.prefab == "ancient_altar" then
                local recipe = TUNING.MOD_STELLA.STELLA_ANCIENTALTAR_RECIPE
                if recipe and doer.components.builder and not doer.components.builder:KnowsRecipe(recipe) then
                    doer.components.builder:UnlockRecipe(recipe)
                    if doer.components.talker then
                        doer.components.talker:Say("已学会配方！")
                    end
                    return true
                end
            end
            return false
        end,
        state = "dolongaction",
        actiondata = {
            mount_valid = true,
            priority = 100,
        },
        type = "SCENE",
        component = "inspectable",
        testfn_type_SCENE = function(inst, doer, actions, right)
            if not (doer and inst and doer:HasTag("stella")) then return false end

            local learn = TUNING.MOD_STELLA.STELLA_ANCIENTALTAR_RECIPE
            local builder = doer.components.builder or (doer.replica and doer.replica.builder)
            if not builder then return false end
            if builder.KnowsRecipe then
                return right and learn and (not builder:KnowsRecipe(learn)) and inst.prefab == "ancient_altar"
            end
            return learn ~= nil
        end
    },


    {
        id = 'ACTION_STELLA_BOX_UNLOCK',
        str = "开启",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            local target = act.target
            if item and item.prefab == "stella_key" and target and target.prefab == "stella_box" and target.OnUnlockWithKey then
                target:OnUnlockWithKey(doer, item)
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 100,
        },
        type = 'USEITEM',
        component = 'inventoryitem',
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            return right and inst and inst.prefab == "stella_key" and target and target.prefab == "stella_box"
        end
    },

    {
        id = 'ACTION_STELLA_AMULET_REPAIR',
        str = "修复",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            local target = act.target
            if item and item.prefab == "greengem" and target and target.prefab == "stella_amulet" and target.components.finiteuses then
                local per = target.components.finiteuses:GetUses() + 10
                local per = math.min(per, 20)
                target.components.finiteuses:SetUses(per)
                if item.components.stackable then
                    item.components.stackable:Get(1):Remove()
                else
                    item:Remove()
                end
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 50,
        },
        type = 'USEITEM',
        component = 'inventoryitem',
        testfn_type_USEITEM = function(inst, doer, target, actions)
            return inst and inst.prefab == "greengem" and target and target.prefab == "stella_amulet"
        end
    },

    {
        id = 'ACTION_STELLA_TOGGLE_HAMMER',
        str = function(act)
            local item = act.invobject
            if item and item:HasTag("stella_hammer_closed") then
                return "开启"
            else
                return "关闭"
            end
        end,
        fn = function(act)
            local item = act.invobject
            local doer = act.doer
            if item and item.prefab == "stella_hammer" and item.ToggleHammer then
                item:ToggleHammer()
                if doer and doer.components.talker then
                    if item:HasTag("stella_hammer_closed") then
                        doer.components.talker:Say("已关闭锤铲功能！")
                    else
                        doer.components.talker:Say("已开启锤铲功能！")
                    end
                end
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            priority = 99,
        },
        type = 'INVENTORY',
        component = 'inventoryitem',
        testfn_type_INVENTORY = function(inst, doer, actions)
            if not (inst and inst.prefab == "stella_hammer" and doer) then
                return false
            end
            local inventory = doer.components and doer.components.inventory or doer.replica and doer.replica.inventory
            if not inventory then return false end
            return inventory:GetEquippedItem(EQUIPSLOTS.HANDS) == inst
        end
    },

    {
        id = 'ACTION_STELLA_AMULET_BUILDHALF_TOGGLE',
        str = function(act)
            local item = act.invobject
            if item and item:HasTag("stella_amulet_buildhalf") then
                return "关闭"
            else
                return "开启"
            end
        end,
        fn = function(act)
            local item = act.invobject
            local doer = act.doer
            if item and doer and item.prefab == "stella_amulet" and doer.components.builder then
                item.stella_amulet_buildhalf = not item.stella_amulet_buildhalf
                if item.stella_amulet_buildhalf then
                    item:AddTag("stella_amulet_buildhalf")
                    doer.components.builder.ingredientmod = 0.5
                    if doer.components.talker then
                        doer.components.talker:Say("建造消耗减半已开启！")
                    end
                else
                    item:RemoveTag("stella_amulet_buildhalf")
                    doer.components.builder.ingredientmod = 1
                    if doer.components.talker then
                        doer.components.talker:Say("建造消耗减半已关闭！")
                    end
                end
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 90,
        },
        type = 'INVENTORY',
        component = 'inventoryitem',
        testfn_type_INVENTORY = function(inst, doer, actions)
            -- 只在装备时显示
            return inst and inst.prefab == "stella_amulet"
                and doer and (doer.components and doer.components.inventory or doer.replica and doer.replica.inventory)
                and
                ((doer.components and doer.components.inventory and doer.components.inventory:EquipHasTag('stella_amulet')
                    or (doer.replica and doer.replica.inventory and doer.replica.inventory:EquipHasTag('stella_amulet'))))
        end
    },

    {
        id = 'ACTION_PACKING_WRAP',
        str = "打包",
        fn = function(act)
            local target = act.target
            local doer = act.doer
            local inv = act.invobject

            if target == nil or not target:IsValid() then
                return
            end
            if target.ownerlist and target.ownerlist.master and target.ownerlist.master ~= doer.userid then
                return false, "OWNERSHIP_DETERMINATION_FAILED"
            end
            if target.components.teleporter ~= nil and target.components.teleporter:IsBusy() then
                return false, "BUSY_GOAL"
            end
            local targetpos = target:GetPosition()
            local package = SpawnPrefab("stella_package")
            if not (package and package.components.stella_pack) then
                if package then package:Remove() end
                return
            end
            if not package.components.stella_pack:CanPack(target) then
                package:Remove() -- 移除生成的打包盒
                return false, "RESTRICTED_ITEMS"
            end
            package.components.stella_pack:Pack(target)
            if doer and doer.SoundEmitter then
                doer.SoundEmitter:PlaySound("dontstarve/common/staff_dissassemble")
            end
            if inv.components.stackable then
                inv.components.stackable:Get(1):Remove()
            else
                inv:Remove()
            end
            doer.components.inventory:GiveItem(package)
            return true
        end,
        state = "dolongaction",
        actiondata = { priority = 99 },
        type = 'USEITEM',
        component = 'inventoryitem',
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            return right and inst and inst.prefab == "stella_paper" and target and target:IsValid() and
                not target:HasTag("player")
        end
    },

    {
        id = 'ACTION_STELLA_TP_SCROLL',
        str = "传送",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            if doer and item and item.prefab == "stella_tp_scroll" then
                -- 服务器通知客户端打开地图
                if doer.userid then
                    local x, y, z = doer.Transform:GetWorldPosition()
                    SendModRPCToClient(GetClientModRPC("stella", "stella_showmap"), doer.userid, x, z, "tp_scroll")
                    -- 用tag标记本次卷轴（tag客户端可见，testfn可用）
                    doer:AddTag("stella_tp_scroll_map")
                    -- 记录卷轴实体（服务端用，地图动作fn里消耗）
                    doer._stella_tp_scroll_item = item
                end
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 99,
        },
        type = 'INVENTORY',
        component = 'inventoryitem',
        testfn_type_INVENTORY = function(inst, doer, actions)
            return inst and inst.prefab == "stella_tp_scroll"
        end
    },

    -- {
    --     id = 'ACTION_STELLA_HOURGLASS',
    --     str = function(act)
    --         local item = act.invobject
    --         if item and item:HasTag("hourglass_has_shark") then
    --             return "放出"
    --         else
    --             return "收回"
    --         end
    --     end,
    --     fn = function(act)
    --         local item = act.invobject
    --         local doer = act.doer
    --         if item and doer and item.prefab == "stella_hourglass" and item.components.stella_hourglassholder then
    --             item.OnRightClick(item, doer)
    --             return true
    --         end
    --         return false
    --     end,
    --     state = "give",
    --     actiondata = {
    --         mount_valid = true,
    --         priority = 99,
    --     },
    --     type = 'INVENTORY',
    --     component = 'inventoryitem',
    --     testfn_type_INVENTORY = function(inst, doer, target, actions, right)
    --         return inst and inst.prefab == "stella_hourglass"
    --             and doer and doer:HasTag("stella")
    --     end
    -- },
    {
        id = 'ACTION_STELLA_BBN_USE',
        str = "使用",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            if doer and item and doer.components.stella_bbn_container then
                doer.components.stella_bbn_container:UseBnn(item)
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 99,
        },
        type = 'INVENTORY',
        component = 'inventoryitem',
        testfn_type_INVENTORY = function(inst, doer, actions)
            return inst and inst.prefab == "stella_bbn"
        end
    },

    {
        id = 'ACTION_STELLA_GEZHIXING_BOW_FIRE',
        str = "发射",
        fn = function(act)
            local doer = act.doer
            local weapon = act.invobject
            if doer and weapon and weapon.prefab == "stella_gezhixing_bow" and weapon.OnRightClick then
                weapon:OnRightClick(doer)
                if weapon.components.rechargeable then
                    weapon.components.rechargeable:Discharge(15)
                end
                return true
            end
            return false
        end,
        state = "STELLAA",
        actiondata = {
            mount_valid = true,
            priority = 999,
            distance = math.huge,
        },
        type = 'POINT',
        component = 'inventoryitem',
        testfn_type_POINT = function(inst, doer, pos, actions, right)
            if right and inst.prefab == "stella_gezhixing_bow" and inst:HasTag("stella_gezhixing_bow_notcd") then
                return true
            end
            return false
        end,
    },

    -- {
    --     id = 'ACTION_STELLA_UPGRADE_REGEN',
    --     str = "吃",
    --     fn = function(act)
    --         local doer, item = act.doer, act.invobject
    --         if doer and item and doer:IsValid() and item:IsValid() and doer.components.health then
    --             if doer and item and doer:IsValid() and item:IsValid() and doer.components.health then
    --                 if doer.components.stella_health then
    --                     doer.components.stella_health:lvlup()
    --                 end
    --                 SUGAR_stella:consumeOneItem(item)
    --                 return true
    --             end
    --         end
    --         return false
    --     end,
    --     state = 'eat',
    --     actiondata = {
    --         mount_valid = true,
    --         priority = 99,
    --     },
    --     type = "INVENTORY",
    --     component = 'inventoryitem',
    --     testfn_type_INVENTORY = function(inst, doer, actions, right)
    --         if not (doer and inst) then return false end
    --         if inst.prefab ~= "stella_gem1" then return false end
    --         if doer.prefab == "stella" then
    --             return true
    --         end
    --         return false
    --     end
    -- },

    {
        id = "ACTION_STELLA_SKIN_DESTINATION_UI",
        str = "传送",
        fn = function(act)
            if act.doer ~= nil and act.target ~= nil and act.doer:HasTag("player")
                and act.target.components.stella_travelable
                and not act.target:HasTag("burnt")
                and not act.target:HasTag("fire") then
                act.target.components.stella_travelable:BeginSkinTravel(act.doer)
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            priority = 99,

        },
        type = "SCENE",
        component = "stella_travelable",
        testfn_type_SCENE = function(inst, doer, actions, right)
            return right and not inst:HasTag("burnt") and not inst:HasTag("fire")
        end,
    },

    {
        id = "ACTION_STELLA_ADD_FUEL",
        str = "添加燃料",
        fn = function(act)
            local doer, item, target = act.doer, act.invobject, act.target
            if doer and item and target and target.components.fueled and item.components.fuel then
                if target.components.fueled:CanAcceptFuelItem(item) then
                    local item = item.components.stackable and item.components.stackable:Get(1) or item
                    target.components.fueled:TakeFuelItem(item, doer)
                    return true
                end
            end
            return false
        end,
        state = "give",
        actiondata = {
            priority = 10000,
        },
        type = "USEITEM",
        component = "inventoryitem",
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            return inst and inst.prefab == 'stella_gem1' and target and target.prefab == 'stella_light'
        end

    },

    {
        id = 'ACTION_STELLA_XUYUAN',
        str = "许愿",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            local target = act.target
            if item and item.prefab == "lucky_goldnugget" and target and target.prefab == "stella_crater_pool" and target.xunyuan then
                target:xunyuan(item)
                if item.components.stackable then
                    item.components.stackable:Get(1):Remove()
                else
                    item:Remove()
                end
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 999,
        },
        type = 'USEITEM',
        component = 'inventoryitem',
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            return inst and inst.prefab == "lucky_goldnugget" and target and
                target.prefab == "stella_crater_pool"
        end
    },

    {
        id = "ACTION_STELLA_HARVEST_JINGHUA",
        str = "采集",
        fn = function(act)
            local target = act.target
            local doer = act.doer
            if target and target.components.stella_jinghua and target.components.stella_jinghua:HasJinghua() then
                return target.components.stella_jinghua:Harvest(doer)
            end
            return false
        end,
        state = "doshortaction",
        actiondata = {
            priority = 999,
            mount_valid = true,
        },
        type = "SCENE",
        component = "stella_jinghua",
        testfn_type_SCENE = function(inst, doer, actions, right)
            if inst and inst.replica and inst.replica.stella_jinghua and inst.replica.stella_jinghua:GetVal() > 0 then
                return true
            end
            return false
        end,
    },


    {
        id = "ACTION_STELLA_MAGICTOOL_BIG",
        str = "变大",
        fn = function(act)
            local target = act.target
            if target and target.components.stella_magictool then
                target.components.stella_magictool:MakeBig()
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            priority = 1,
            distance = math.huge,
        },
        type = "EQUIPPED",
        component = "stella_magictool",
        testfn_type_EQUIPPED = function(inst, doer, target, actions, right)
            return right and target:HasTag("_stella_magictool") and inst and inst:HasTag("stella_magictool") and
                TUNING.MOD_STELLA.bigandsmall
        end,
    },


    {
        id = "ACTION_STELLA_MAGICTOOL_SMALL",
        str = "变小",
        fn = function(act)
            local target = act.target
            if target and target.components.stella_magictool then
                target.components.stella_magictool:MakeSmall()
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            priority = 1,
            distance = math.huge,
        },
        type = "EQUIPPED",
        component = "stella_magictool",
        testfn_type_EQUIPPED = function(inst, doer, target, actions, right)
            return right and target:HasTag("_stella_magictool") and inst and inst:HasTag("stella_magictool2") and
                TUNING.MOD_STELLA.bigandsmall
        end,
    },

    {
        id = "ACTIION_STELLA_OCEAN_BECOME_LAND",
        str = function(act)
            local item = act.invobject
            if item and item:HasTag("stella_fork_ground") then
                return "填海造陆"
            else
                return "挖海"
            end
        end,
        fn = function(act)
            local item = act.invobject
            local pt = act:GetActionPoint()
            if item then
                return item.become_land(item, pt)
            end
            return false
        end,
        state = 'terraform',
        actiondata = {
            tile_placer = "gridplacer",
        },
        type = "POINT",
        component = "equippable",
        testfn_type_POINT = function(inst, doer, pos, actions, right)
            return right and doer and inst and inst.prefab == "stella_fork" and inst:HasTag("stella_fork_ok")
        end,
    },
    {
        id = 'ACTION_STELLA_CHANGE_FORK',
        str = '切换',
        fn = function(act)
            local item = act.invobject
            local doer = act.doer
            if item and item.prefab == "stella_fork" and item.change_fork_tile then
                item.change_fork_tile(item)
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            priority = 99,
        },
        type = 'INVENTORY',
        component = 'inventoryitem',
        testfn_type_INVENTORY = function(inst, doer, actions, right)
            return inst and inst.prefab == "stella_fork" and doer and
                (doer.components and doer.components.inventory or doer.replica and doer.replica.inventory)
                and
                ((doer.components and doer.components.inventory and doer.components.inventory:EquipHasTag('stella_fork')
                    or (doer.replica and doer.replica.inventory and doer.replica.inventory:EquipHasTag('stella_fork'))))
        end
    },

    -- {
    --     id = 'ACTION_PANSY_WEAPONBLOCK',
    --     str = "格挡",
    --     fn = function(act)
    --         return true
    --     end,
    --     state = "stella_block",
    --     actiondata = {
    --         mount_valid = true,
    --         priority = 12,
    --         distance = 36,
    --         rmb = true,
    --     },
    --     type = "POINT",
    --     component = "stella_weaponblock",
    --     testfn_type_POINT = function(inst, doer, pos, actions, right)
    --         if right and inst:HasTag("stella_can_weaponblock") and not inst:HasTag("jab")
    --             and not TheWorld.Map:IsGroundTargetBlocked(pos)
    --             and not (doer.replica.rider and doer.replica.rider:IsRiding() and doer:HasTag("steeringboat"))
    --         then
    --             return true
    --         end
    --         return false
    --     end,
    -- },

    {
        id = 'ACTION_STELLA_FISHING',
        str = "叉鱼",
        fn = function(act)
            local target = act.target
            local doer = act.doer
            -- 检查目标是否是池塘且具有fishable组件
            if not target or not target.components.fishable then
                return false
            end
            -- 检查池塘中是否有鱼
            local fishleft = target.components.fishable:GetFishPercent()
            if fishleft <= 0 then
                return false
            end
            return SpearFish(target, doer)
        end,
        state = "dig_start",
        actiondata = {
            priority = 99,
        },
        type = 'EQUIPPED',
        component = 'inventoryitem',
        testfn_type_EQUIPPED = function(inst, doer, target, actions, right)
            return right and inst and inst:IsValid() and inst:HasTag("stella_fork") and target and target:IsValid() and
                target:HasTag("pond")
        end,
    },

    {
        id = 'ACTION_STELLA_STATUE_SUMMON',
        str = "献祭",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            local target = act.target
            if item and item.prefab == "stella_gem1" and target and target.prefab and target.prefab:find("chesspiece_") == 1 then
                -- 获取雕像类型
                local piece_name = target.prefab:gsub("^chesspiece_", ""):gsub("_marble", ""):gsub("_stone", ""):gsub(
                    "_moonglass", "")
                local summon_prefab = "shadow_" .. piece_name
                local x, y, z = target.Transform:GetWorldPosition()
                local ent = SpawnPrefab(summon_prefab) or SpawnPrefab(piece_name)
                if ent then
                    ent.Transform:SetPosition(x + math.random() - 0.5, y, z + math.random() - 0.5)
                end
                -- 删除雕像
                target:Remove()
                -- 消耗献祭物品
                if item.components.stackable then
                    item.components.stackable:Get(1):Remove()
                else
                    item:Remove()
                end
                return true
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 100,
        },
        type = "USEITEM",
        component = "inventoryitem",
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            return right
                and inst and inst.prefab == "stella_gem1"
                and target and target.prefab and target.prefab:find("chesspiece_") == 1
        end
    },
    {
        id = 'ACTION_STELLA_HAMMER_BUFFMINE',
        str = "破坏",
        fn = function(act)
            local target = act.target
            local doer = act.doer
            if doer and target and target.components.workable then
                target.components.workable.workleft = 0
                target.components.workable.onfinish(target, doer)
                return true
            end
            return false
        end,
        state = "castspell",
        actiondata = {
            priority = 10,
            mount_valid = true,
        },
        type = "EQUIPPED",
        component = "equippable",
        testfn_type_EQUIPPED = function(inst, doer, target, actions, right)
            return right and inst and inst.prefab == "stella_hammer" and target and target.prefab == "daywalker_pillar"
        end,

    },
    {
        id = 'ACTION_STELLA_GEM1_ADVANCE_LUNAR',
        str = "推进月亮裂隙阶段",
        fn = function(act)
            local doer, item, target = act.doer, act.invobject, act.target
            if doer and item and target and item.prefab == "stella_gem1" and target.prefab == "lunarrift_portal" then
                if target.TryStageUp then
                    target:TryStageUp(true) -- 强制推进
                    if doer.components.talker then
                        doer.components.talker:Say("月亮裂隙已推进阶段")
                    end
                    SUGAR_stella:consumeOneItem(item)
                    return true
                end
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 10,
        },
        type = "USEITEM",
        component = "inventoryitem",
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            return inst and inst.prefab == "stella_gem1" and target and target.prefab == "lunarrift_portal"
        end
    },
    {
        id = 'ACTION_STELLA_GEM1_ADVANCE_SHADOW',
        str = "推进暗影裂隙阶段",
        fn = function(act)
            local doer, item, target = act.doer, act.invobject, act.target
            if doer and item and target and item.prefab == "stella_gem1" and target.prefab == "shadowrift_portal" then
                if target.TryStageUp then
                    target:TryStageUp()
                    if doer.components.talker then
                        doer.components.talker:Say("暗影裂隙已推进阶段")
                    end
                    SUGAR_stella:consumeOneItem(item)
                    return true
                end
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 10,
        },
        type = "USEITEM",
        component = "inventoryitem",
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            return inst and inst.prefab == "stella_gem1" and target and target.prefab == "shadowrift_portal"
        end
    },

    {
        id = 'ACTION_STELLA_GEM1_COOLDOWN_ATRIUM',
        str = "冷却归零",
        fn = function(act)
            local doer, item, target = act.doer, act.invobject, act.target
            if doer and item and target and item.prefab == "stella_gem1" and target.prefab == "atrium_gate" then
                if target.components and target.components.worldsettingstimer then
                    -- 直接停止冷却计时器
                    if target.components.worldsettingstimer:ActiveTimerExists("cooldown") then
                        target.components.worldsettingstimer:StopTimer("cooldown")
                    end
                    -- 立即切换到可用状态
                    if target.AnimState then
                        target.AnimState:PlayAnimation("idle")
                    end
                    if target.components.trader then
                        target.components.trader:Enable()
                    end
                    if target.SoundEmitter then
                        target.SoundEmitter:KillSound("loop")
                    end
                    if doer.components.talker then
                        doer.components.talker:Say("远古大门冷却已归零")
                    end
                    SUGAR_stella:consumeOneItem(item)
                    return true
                end
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 10,
        },
        type = "USEITEM",
        component = "inventoryitem",
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            return inst and inst.prefab == "stella_gem1" and target and target.prefab == "atrium_gate"
        end
    },

    {
        id = 'ACTION_STELLA_GEM1_MONKEYISLAND_PORTAL',
        str = "喷发十次",
        fn = function(act)
            local doer, item, target = act.doer, act.invobject, act.target
            if doer and item and target and item.prefab == "stella_gem1" and target.prefab == "monkeyisland_portal" then
                if target.Test then
                    for i = 1, 10 do
                        target:Test()
                    end
                    if doer.components.talker then
                        doer.components.talker:Say("传送门十连喷发！")
                    end
                    SUGAR_stella:consumeOneItem(item)
                    return true
                end
            end
            return false
        end,
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 10,
        },
        type = "USEITEM",
        component = "inventoryitem",
        testfn_type_USEITEM = function(inst, doer, target, actions, right)
            return inst and inst.prefab == "stella_gem1" and target and target.prefab == "monkeyisland_portal"
        end
    },
    {
        id = 'ACTION_STELLA_CTRL_RIGHTCLICK',
        str = "回收猫猫",
        fn = function(act)
            local doer = act.doer
            local target = act.target
            if doer and target and target.prefab == "stella_cat_entity" then
                target:onhammered()
                if doer and doer:HasTag("stella_cat_huishou") then
                    doer:RemoveTag("stella_cat_huishou")
                end
                return true
            end
            return false
        end,
        canqueuer = 'rightclick',
        state = "give",
        actiondata = {
            mount_valid = true,
            priority = 999,
        },
        type = "SCENE",
        component = "inspectable",
        testfn_type_SCENE = function(inst, doer, actions, right)
            return right and inst and inst.prefab == "stella_cat_entity" and doer and doer:HasTag("stella_cat_huishou")
        end,
    },

    {
        id = 'ACTION_STELLA_OPEN_LIBAO',
        str = "打开",
        fn = function(act)
            local doer = act.doer
            local item = act.invobject
            if doer and item and item.prefab == "stella_libao" and item.onopen then
                item.onopen(doer)
                item:Remove()
                return true
            end
            return false
        end,
        state = "dolongaction",
        actiondata = {
            mount_valid = true,
            priority = 99,
        },
        type = 'INVENTORY',
        component = 'inventoryitem',
        testfn_type_INVENTORY = function(inst, doer, actions)
            return inst and inst.prefab == "stella_libao"
        end
    },

    {
        id = 'ACTION_STELLA_AREAPICK',
        str = "收割",
        fn = function(act)
            local equip = act.invobject or
                (act.doer.components.inventory and act.doer.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS))
            if act.doer ~= nil and act.target ~= nil and equip ~= nil and equip.components.stella_areapicker ~= nil then
                local sameprefab =
                    (act.doer.components.playercontroller ~= nil
                        and not act.doer.components.playercontroller:IsControlPressed(CONTROL_ACTION))
                    and not (act.target:HasTag("farm_plant") or (act.target.prefab and string.find(act.target.prefab, "flower_cave")))
                return equip.components.stella_areapicker:Pick(act.doer, act.target, sameprefab)
            end
        end,
        state = "dojostleaction",
        actiondata = {
            mount_valid = true,
            priority = 75,
            canforce = true,
            rangecheckfn = PickRangeCheck,
            extra_arrive_dist = ExtraPickRange,
        },
        type = "EQUIPPED",
        component = "stella_areapicker",
        testfn_type_EQUIPPED = function(inst, doer, target, actions, right)
            return right and inst:HasTag("areapicker")
                and target and target:HasTag("plant") and target:HasTag("pickable")
        end,
    },
}


-- 动作定义格式说明
-- {
-- 	id,           -- 动作ID（唯一标识）
-- 	str,          -- 动作显示名字（多语言字符串）
-- 	fn,           -- 动作执行函数，参数为 act（动作上下文，包含执行者、目标、物品等）
-- 	actiondata,   -- 其他动作数据，如优先级、距离、是否允许骑乘等
-- 	state,        -- 关联的状态机状态（SGstate），可以是字符串或函数
-- 	canqueuer,    -- 是否兼容排队论，allclick为默认，rightclick为右键动作
-- }

-- 组件动作绑定格式说明
-- {
-- 	type,         -- 动作类型（SCENE、USEITEM、POINT、EQUIPPED、INVENTORY等）
-- 	component,    -- 绑定的组件名
-- 	tests,        -- 测试函数列表，决定何时显示该动作
-- }

-------------------------------------------------
-- 动作类型参数说明
-- SCENE      -- 场景点击（如采集）
-- USEITEM    -- 使用物品（如添加燃料）
-- POINT      -- 对地面操作（如种田）
-- EQUIPPED   -- 装备时激活（如火把点火）
-- INVENTORY  -- 物品栏右键（如吃东西）
-- ISVALID    -- 判断动作是否有效
-------------------------------------------------

---@type data_componentaction_change[]
local change = {

}

return data, change
