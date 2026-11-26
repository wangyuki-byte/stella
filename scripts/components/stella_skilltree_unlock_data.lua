local stella_skilltree_unlock_data = Class(function(self, inst)
    self.inst = inst

    -- 计数器
    self.harvest_count = 0
    self.pick_count = 0
    self.craft_count = 0
    self.corelia_full_times = 0
    self.corelia_over50_time = 0
    self.beehoney_count = 0
    self.plant_seed_count = 0
    self.friend_animal_count = 0
    self.lunar_collect = 0
    self.shadow_collect = 0
    self.night_survive = 0

    -- 已解锁技能表
    self.unlocked = {}

    -- 监听事件
    inst:ListenForEvent("harvested", function(inst, data)
        self.harvest_count = self.harvest_count + 1
        if self.harvest_count >= 1 then
            self:_unlock("stella_troch_1") -- 疾风收获
        end
    end)

    inst:ListenForEvent("picksomething", function(inst, data)
        if data and data.object and (data.object.prefab == "grass" or data.object.prefab == "sapling" or data.object.prefab == "berrybush" or data.object.prefab == "berrybush2") then
            self.pick_count = self.pick_count + 1
            if self.pick_count >= 1 then
                self:_unlock("stella_troch_2") -- 灵巧采撷
            end
        end
    end)

    inst:ListenForEvent("builditem", function(inst, data)
        self.craft_count = self.craft_count + 1
        if self.craft_count >= 1 then
            self:_unlock("stella_troch_3") -- 匠心速造
        end
    end)

    -- 星源>50%累计时间
    inst:DoPeriodicTask(5, function()
        local corelia = inst.components.stella_corelia
        if corelia and corelia.max > 0 and corelia:GetVal() / corelia.max > 0.5 then
            self.corelia_over50_time = self.corelia_over50_time + 5
            if self.corelia_over50_time >= 60 then
                self:_unlock("stella_troch_4") -- 星源过载
            end
        end
    end)

    -- 星源满累计次数
    inst:ListenForEvent("stella_corelia_val_change", function(inst)
        local corelia = inst.components.stella_corelia
        if corelia and corelia:IsMax() then
            self.corelia_full_times = self.corelia_full_times + 1
            if self.corelia_full_times >= 10 then
                self:_unlock("stella_troch_5") -- 星之祝福
            end
        end
    end)

    -- 星源累计消耗
    inst:ListenForEvent("stella_corelia_val_change", function(inst)
        local corelia = inst.components.stella_corelia
        if corelia then
            if not self.last_corelia then self.last_corelia = corelia:GetVal() end
            local delta = self.last_corelia - corelia:GetVal()
            if delta > 0 then
                self.corelia_consume = (self.corelia_consume or 0) + delta
                if self.corelia_consume >= 50 then
                    self:_unlock("stella_troch_6") -- 星源涌动
                end
            end
            self.last_corelia = corelia:GetVal()
        end
    end)

    -- 收获蜂蜜
    inst:ListenForEvent("harvested", function(inst, data)
        if data and data.object and data.object.prefab == "beebox" then
            self.beehoney_count = self.beehoney_count + 1
            if self.beehoney_count >= 5 then
                self:_unlock("stella_troch_7") -- 植物亲和
            end
        end
    end)

    -- 种植种子
    inst:ListenForEvent("plantseed", function(inst, data)
        self.plant_seed_count = self.plant_seed_count + 1
        if self.plant_seed_count >= 10 then
            self:_unlock("stella_troch_8") -- 大地播种
        end
    end)

    -- 捡起兔子/鸟
    inst:ListenForEvent("onpickup", function(inst, data)
        if data and data.object and (data.object.prefab == "rabbit" or data.object.prefab == "crow" or data.object.prefab == "robin" or data.object.prefab == "robin_winter") then
            self.friend_animal_count = self.friend_animal_count + 1
            if self.friend_animal_count >= 5 then
                self:_unlock("stella_troch_9") -- 自然之友
            end
        end
    end)

    -- 月岩采集
    inst:ListenForEvent("picksomething", function(inst, data)
        if data and data.object and data.object.prefab == "moonrocknugget" then
            self.lunar_collect = self.lunar_collect + 1
            if self.lunar_collect >= 5 then
                self:_unlock("stella_althemy_1") -- 月淬琉璃
            end
        end
    end)

    -- 芦苇采集
    inst:ListenForEvent("picksomething", function(inst, data)
        if data and data.object and data.object.prefab == "reeds" then
            self.shadow_collect = self.shadow_collect + 1
            if self.shadow_collect >= 10 then
                self:_unlock("stella_althemy_4") -- 暗沼织影
            end
        end
    end)

    -- 夜晚存活
    inst:ListenForEvent("nighttime", function(inst)
        self.night_survive = self.night_survive + 1
        if self.night_survive >= 10 then
            self:_unlock("stella_ability_2") -- 星辉庇佑
        end
    end)

    -- 叶肉/亮茄采集
    inst:ListenForEvent("picksomething", function(inst, data)
        if data and data.object and (data.object.prefab == "bulb_plant" or data.object.prefab == "lightbulb") then
            self.leafmeat_collect = (self.leafmeat_collect or 0) + 1
            if self.leafmeat_collect >= 10 then
                self:_unlock("stella_althemy_2") -- 叶肉凝甲
            end
        end
    end)

    -- 玻璃碎片采集
    inst:ListenForEvent("picksomething", function(inst, data)
        if data and data.object and data.object.prefab == "moonglass" then
            self.moonglass_collect = (self.moonglass_collect or 0) + 1
            if self.moonglass_collect >= 10 then
                self:_unlock("stella_althemy_3") -- 辉光熔铸
            end
        end
    end)

    -- 获得暗影布
    inst:ListenForEvent("gotnewitem", function(inst, data)
        if data and data.item and data.item.prefab == "shadowfabric" then
            self.shadowfabric_count = (self.shadowfabric_count or 0) + 1
            if self.shadowfabric_count >= 5 then
                self:_unlock("stella_althemy_5") -- 绝望锻石
            end
        end
    end)

    -- 获得噩梦燃料
    inst:ListenForEvent("gotnewitem", function(inst, data)
        if data and data.item and data.item.prefab == "nightmarefuel" then
            self.nightmarefuel_count = (self.nightmarefuel_count or 0) + 1
            if self.nightmarefuel_count >= 10 then
                self:_unlock("stella_althemy_6") -- 梦魇凝惧
            end
        end
    end)

    -- 累计奔跑距离
    inst:DoPeriodicTask(1, function()
        if inst.Physics and inst.sg and inst.sg:HasStateTag("moving") then
            self.run_distance = (self.run_distance or 0) + 4 -- 估算每秒4米
            if self.run_distance >= 1000 then
                self:_unlock("stella_ability_1")             -- 步履生风
            end
        end
    end)

    -- 制作配方种类
    inst:ListenForEvent("builditem", function(inst, data)
        if data and data.recipe then
            self.craft_recipes = self.craft_recipes or {}
            self.craft_recipes[data.recipe] = true
            if table.count(self.craft_recipes) >= 20 then
                self:_unlock("stella_ability_3") -- 永恒工艺
            end
        end
    end)

    -- 制作矮星/极光
    inst:ListenForEvent("builditem", function(inst, data)
        if data and data.recipe and (data.recipe == "ministar" or data.recipe == "aurora") then
            self.star_craft = self.star_craft or {}
            self.star_craft[data.recipe] = true
            if self.unlocked["stella_ability_3"] and self.star_craft["ministar"] and self.star_craft["aurora"] then
                self:_unlock("stella_ability_4") -- 星辰解析
            end
        end
    end)

    -- 击杀织影者
    inst:ListenForEvent("killed", function(inst, data)
        if data and data.victim and data.victim.prefab == "stalker" then
            self:_unlock("stella_affinity_shadow")
        end
    end)

    -- 击杀天体英雄
    inst:ListenForEvent("killed", function(inst, data)
        if data and data.victim and data.victim.prefab == "alterguardian_phase3" then
            self:_unlock("stella_affinity_lunar")
        end
    end)
end)

function stella_skilltree_unlock_data:_unlock(skillname)
    if self.inst.components.skilltreeupdater then
        self.inst.components.skilltreeupdater:ActivateSkill(skillname, "stella", false)
        self.inst.components.skilltreeupdater:AddSkillXP(9999999)
    end
end

function stella_skilltree_unlock_data:OnSave()
    return {
        harvest_count = self.harvest_count,
        pick_count = self.pick_count,
        craft_count = self.craft_count,
        corelia_full_times = self.corelia_full_times,
        corelia_over50_time = self.corelia_over50_time,
        beehoney_count = self.beehoney_count,
        plant_seed_count = self.plant_seed_count,
        friend_animal_count = self.friend_animal_count,
        lunar_collect = self.lunar_collect,
        shadow_collect = self.shadow_collect,
        night_survive = self.night_survive,
        unlocked = self.unlocked,
        leafmeat_collect = self.leafmeat_collect,
        moonglass_collect = self.moonglass_collect,
        shadowfabric_count = self.shadowfabric_count,
        nightmarefuel_count = self.nightmarefuel_count,
        run_distance = self.run_distance,
        craft_recipes = self.craft_recipes,
        star_craft = self.star_craft,
    }
end

function stella_skilltree_unlock_data:OnLoad(data)
    if data then
        for k, v in pairs(data) do
            self[k] = v
        end
    end
end

return stella_skilltree_unlock_data
