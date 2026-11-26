local json = require("json")

---@class components
---@field stella_steal component_stella_steal
local function on_cooldowns(self, value)
    self.inst.replica.stella_steal:SetCooldown(json.encode(value))
end

---@class component_stella_steal
---@field inst ent
---@field time number #冷却时间
---@field cooldowns table<string, boolean> #冷却时间表
---@field s_cooldowns string #冷却时间表的json字符串
local stella_steal = Class(
---@param self component_stella_steal
---@param inst ent
    function(self, inst)
        self.inst = inst
        self.time = 15      -- 默认冷却时间
        self.cooldowns = {} -- 冷却时间表
        self.s_cooldowns = json.encode(self.cooldowns)
    end,
    nil,
    {
        cooldowns = on_cooldowns
    })

---检查冷却
---@param prefab PrefabID # 生物预制名
function stella_steal:IsOnCooldown(prefab)
    return self.cooldowns[prefab] ~= nil
end

---设置冷却
---@param prefab PrefabID # 生物预制名
function stella_steal:SetCooldown(prefab)
    --设置cd时更新一次
    self.cooldowns[prefab] = true
    if self.inst.replica.stella_steal.SetCooldown then
        self.inst.replica.stella_steal:SetCooldown(json.encode(self.cooldowns))
    end
    --cd结束后更新一次
    self.inst:DoTaskInTime(self.time, function()
        self.cooldowns[prefab] = nil
        if self.inst.replica.stella_steal.SetCooldown then
            self.inst.replica.stella_steal:SetCooldown(json.encode(self.cooldowns))
        end
    end)
end

---偷取玩家物品
---@param target ent # 目标玩家实体
function stella_steal:StealFromPlayer(target)
    if require("core_stella/data/personal_settings").Get(self.inst,"steal") ~= "player" then return false end
    if target.components.inventory then
        local items = {}
        for k, v in pairs(target.components.inventory.itemslots) do
            if v and v:IsValid() then
                table.insert(items, v)
            end
        end
        if #items > 0 then
            local idx = math.random(#items)
            local item = items[idx]
            local stolen
            --只拿一个
            if item.components.stackable and item.components.stackable:StackSize() > 1 then
                stolen = item.components.stackable:Get(1)
            else
                stolen = item
            end
            --只有50%的概率会将物品从目标身上移除
            if math.random() < 0.5 then
                target.components.inventory:RemoveItem(stolen, false)
            end
            --给一个物品
            self.inst.components.inventory:GiveItem(stolen)
            --公屏播报
            local victim_name = STRINGS.NAMES[string.upper(target.prefab)] or target.prefab
            local item_name = STRINGS.NAMES[string.upper(stolen.prefab)] or stolen.prefab
            local log_message = string.format("%s从%s身上偷走了一件%s", self.inst.name, victim_name, item_name)
            SUGAR_stella:declare(log_message)
            --被偷的人会回复50点生命值
            if target.components.health then
                target.components.health:DoDelta(50)
            end
            if self.inst.SoundEmitter then
                self.inst.SoundEmitter:PlaySound("dontstarve/HUD/collect_resource")
            end
            if self.inst.components.talker then
                self.inst.components.talker:Say("拿来吧你")
            end
            return true
        else
            if self.inst.components.talker then
                self.inst.components.talker:Say("对方身无分文！")
            end
            return false
        end
    end
    return false
end

---偷取非玩家物品
---@param target ent # 目标实体
function stella_steal:StealFromEntity(target)
    if not require("core_stella/data/personal_settings").Get(self.inst,"steal") then return false end
    if not target or not target:IsValid() then
        return false
    end

    local prefab = target.prefab
    if self:IsOnCooldown(prefab) then
        if self.inst.components.talker then
            self.inst.components.talker:Say("冷却中，稍后再试！")
        end
        return true
    end

    local rand = math.random()
    -- 5%概率：怪物原地掉落所有掉落物
    if rand < 0.05 then
        if target.components.lootdropper then
            -- 获取所有可能掉落的物品
            local loot_table = target.components.lootdropper:GetAllPossibleLoot(true)
            if loot_table then
                local pos = target:GetPosition()
                for i, _ in pairs(loot_table) do
                    local loot = SpawnPrefab(i)
                    if loot then
                        loot.Transform:SetPosition(pos:Get())
                    end
                end
            end
            if self.inst.components.talker then
                self.inst.components.talker:Say("全都掉出来了！")
            end
            self:SetCooldown(prefab)
            return true
        end
        -- 15%概率：获得幸运金块
    elseif rand < 0.20 then
        local loot = SpawnPrefab("lucky_goldnugget")
        if loot and self.inst.components.inventory and loot.components.inventoryitem then
            self.inst.components.inventory:GiveItem(loot)
            if self.inst.components.talker then
                self.inst.components.talker:Say("摸到幸运金块！")
            end
            self:SetCooldown(prefab)
            return true
        end
        -- 50%概率：随机偷取一件掉落物
    elseif rand < 0.70 then
        if target.components.lootdropper then
            local loot_table = target.components.lootdropper:GenerateLoot()
            if loot_table and #loot_table > 0 then
                local idx = math.random(#loot_table)
                local loot_prefab = loot_table[idx]
                local loot = SpawnPrefab(loot_prefab)
                if loot then
                    if self.inst.components.inventory and loot.components.inventoryitem then
                        self.inst.components.inventory:GiveItem(loot)
                    else
                        local x, y, z = target.Transform:GetWorldPosition()
                        loot.Transform:SetPosition(x + math.random() * 2 - 1, y, z + math.random() * 2 - 1)
                    end
                    if self.inst.components.talker then
                        self.inst.components.talker:Say("拿来吧你！")
                    end
                    self:SetCooldown(prefab)
                    return true
                end
            end
        end
        -- 10%概率：怪物锁敌（优先判combat组件，否则归类到随机偷取一件物品）
    elseif rand < 0.80 then
        if target.components.combat then
            target.components.combat:SetTarget(self.inst)
            if self.inst.components.talker then
                self.inst.components.talker:Say("它盯上我了！")
            end
            self:SetCooldown(prefab)
            return true
        else
            -- 没有combat组件，归类到随机偷取一件物品
            if target.components.lootdropper then
                local loot_table = target.components.lootdropper:GenerateLoot()
                if loot_table and #loot_table > 0 then
                    local idx = math.random(#loot_table)
                    local loot_prefab = loot_table[idx]
                    local loot = SpawnPrefab(loot_prefab)
                    if loot then
                        if self.inst.components.inventory and loot.components.inventoryitem then
                            self.inst.components.inventory:GiveItem(loot)
                        else
                            local x, y, z = target.Transform:GetWorldPosition()
                            loot.Transform:SetPosition(x + math.random() * 2 - 1, y, z + math.random() * 2 - 1)
                        end
                        if self.inst.components.talker then
                            self.inst.components.talker:Say("拿来吧你！")
                        end
                        self:SetCooldown(prefab)
                        return true
                    end
                end
            end
        end
        -- 5%概率：怪物失去10%生命值
    elseif rand < 0.85 then
        if target.components.health then
            local lost = math.floor(target.components.health.maxhealth * 0.1)
            --目标扣血，自己回血
            target.components.health:DoDelta(-lost)
            self.inst.components.health:DoDelta(lost)
            if self.inst.components.talker then
                self.inst.components.talker:Say("偷走了它的生命！")
            end
            self:SetCooldown(prefab)
            return true
        end
        -- 1%概率：怪物直接死亡
    elseif rand < 0.86 then
        if target.components.health then
            target.components.health:Kill()
            if self.inst.components.talker then
                self.inst.components.talker:Say("一击必杀！")
            end
            self:SetCooldown(prefab)
            return true
        end
        -- 10%概率：角色恢复50点生命
    elseif rand < 0.96 then
        if self.inst.components.health then
            self.inst.components.health:DoDelta(50)
            if self.inst.components.talker then
                self.inst.components.talker:Say("感觉好多了！")
            end
            self:SetCooldown(prefab)
            return true
        end
        -- 4%概率：怪物血量翻倍
    else
        if target.components.health then
            target.components.health.maxhealth = target.components.health.maxhealth * 2
            target.components.health:SetMaxHealth(target.components.health.maxhealth)
            if self.inst.components.talker then
                self.inst.components.talker:Say("它变强了！")
            end
            self:SetCooldown(prefab)
            return true
        end
    end

    if self.inst.components.talker then
        self.inst.components.talker:Say("没有什么可偷的！")
    end
    return false
end

return stella_steal
