if not TUNING.MOD_STELLA.jianrong then
    local Utils = require("core_stella/managers/utils")
    local Constructor = require("core_stella/managers/constructor")
    Constructor.SetEnv(env)

    -- 哈姆雷特兼容

    AddPrefabPostInit("forest", function(inst)
        inst:AddComponent("stella_InteriorSpawner")
    end)
    AddPrefabPostInit("cave", function(inst)
        inst:AddComponent("stella_InteriorSpawner")
    end)


    require "components/map"
    local home = {}     --室内的中心坐标，由于地皮一定在中心
    local DIS = 28      --室内的最大半径
    local DIS_SQ = 28 * 28
    local lastHome = {} --缓冲，短时间内在一个房间附近求值的可能性较大
    -- 室内可放置建筑，物品不会掉入“水”中

    local function CheckPointBefore(self, x, y, z)
        if z >= 950 then --判断的基础，也许光判断z就行了，只要移除房子的时候删除附近的物品？
            -- 缓存
            if lastHome.home then
                if lastHome.home:IsValid() then
                    if VecUtil_DistSq(lastHome.pos[1], lastHome.pos[2], x, z) < DIS_SQ then
                        return { true }, true
                    end
                else
                    lastHome.home = nil
                    lastHome.pos = nil
                end
            end

            -- 缓存表
            for ent, pos in pairs(home) do
                if ent:IsValid() then
                    -- print(x, z, pos[1], pos[2], VecUtil_DistSq(pos[1], pos[2], x, z))
                    if VecUtil_DistSq(pos[1], pos[2], x, z) < DIS_SQ then
                        lastHome.home = ent
                        lastHome.pos = pos
                        return { true }, true
                    end
                else
                    home[ent] = nil
                end
            end

            -- 查找
            local ents = TheSim:FindEntities(x, 0, z, DIS, { "hamlet_housefloor" }) --查找地板
            if #ents > 0 then
                for _, ent in ipairs(ents) do
                    local ex, _, ez = ent.Transform:GetWorldPosition()
                    home[ent] = { ex, ez }
                    lastHome.home = ent
                    lastHome.pos = { ex, ez }
                end
                return { true }, true
            end
        end
    end

    local function GetTileCenterPointBefore(self, x, y, z)
        if z and z >= 950 then
            return { math.floor(x / 4) * 4 + 2, 0, math.floor(z / 4) * 4 + 2 }, true
        end
    end

    -- 根据components/deployable.lua判断需要覆盖的方法
    Utils.FnDecorator(Map, "IsAboveGroundAtPoint", CheckPointBefore)
    Utils.FnDecorator(Map, "IsPassableAtPoint", CheckPointBefore)
    Utils.FnDecorator(Map, "IsVisualGroundAtPoint", CheckPointBefore)
    Utils.FnDecorator(Map, "CanPlantAtPoint", CheckPointBefore) --允许房间里种植，不知道算不算超模
    Utils.FnDecorator(Map, "GetTileCenterPoint", GetTileCenterPointBefore)

    AddComponentPostInit("birdspawner", function(self)
        -- 室内不会生成鸟
        Utils.FnDecorator(self, "GetSpawnPoint", function(self, pt)
            return nil, pt.z >= 950
        end)
    end)


    -- 防雨

    local StopAmbientRainSound, StopTreeRainSound, StopUmbrellaRainSound, StopBarrierSound
    local _rainfx, _snowfx, _lunarhailfx
    local function WeatherClientOnUpdateBefore()
        if not ThePlayer or TheWorld.ismastersim then return end

        -- 只在客机执行，这里只改本地玩家视觉效果，实际效果在其他地方修改
        local _, _, z = ThePlayer.Transform:GetWorldPosition()
        if z > 950 then
            if StopAmbientRainSound then
                StopAmbientRainSound()
            end
            if StopTreeRainSound then
                StopTreeRainSound()
            end
            if StopUmbrellaRainSound then
                StopUmbrellaRainSound()
            end
            if StopBarrierSound then
                StopBarrierSound()
            end

            if _rainfx then
                _rainfx.particles_per_tick = 0
                _rainfx.splashes_per_tick = 0
            end
            if _lunarhailfx then
                _lunarhailfx.particles_per_tick = 0
                _lunarhailfx.splashes_per_tick = 0
            end
            if _snowfx then
                _snowfx.particles_per_tick = 0
            end

            return nil, true
        end
    end

    AddClassPostConstruct("components/weather", function(self)
        if TheWorld.ismastersim then
            Utils.FnDecorator(self, "OnUpdate", WeatherMasterOnUpdateBefore)
        else
            StopAmbientRainSound = Utils.ChainFindUpvalue(self.OnUpdate, "StopAmbientRainSound")
            StopTreeRainSound = Utils.ChainFindUpvalue(self.OnUpdate, "StopTreeRainSound")
            StopUmbrellaRainSound = Utils.ChainFindUpvalue(self.OnUpdate, "StopUmbrellaRainSound")
            StopBarrierSound = Utils.ChainFindUpvalue(self.OnUpdate, "StopBarrierSound")

            _rainfx = Utils.ChainFindUpvalue(self.OnPostInit, "_rainfx")
            _snowfx = Utils.ChainFindUpvalue(self.OnPostInit, "_snowfx")
            _lunarhailfx = Utils.ChainFindUpvalue(self.OnPostInit, "_lunarhailfx")
            -- _pollenfx = Utils.ChainFindUpvalue(self.OnPostInit, "_pollenfx") --应该不用管这个特效

            Utils.FnDecorator(self, "OnUpdate", WeatherClientOnUpdateBefore)
            self.LongUpdate = self.OnUpdate
        end
    end)
    ----------------------------------------------------------------------------------------------------
    --懒得找防寒隔热的组件了，直接覆盖onupdate更省事
    local function OnTemperatureUpdateBefore(self)
        if self.inst.ptribe_inHouse then
            local cur = self:GetCurrent()
            if cur > 30 then
                self:SetTemperature(self.current - 0.1)
            elseif cur < 20 then
                self:SetTemperature(self.current + 0.1)
            end

            return nil, true
        end
    end

    local function OnMoistureUpdateBefore(self)
        if self.inst.ptribe_inHouse then
            if self.moisture > 0 then
                self:DoDelta(-0.1)
            end
            return nil, true
        end
    end

    -- 客户端调整摄像机
    local function OnDirtyEventCameraStuff(inst)
        local val = inst.mynetvarCameraMode:value()

        if val == 1 then
            TheCamera.controllable = false
            TheCamera.cutscene = true
            TheCamera.headingtarget = 0
            TheCamera.distancetarget = 20
            TheCamera.targetoffset = Vector3(-2.3, 1.7, 0)
        elseif val == 3 then
            TheCamera:SetDefault()
            TheCamera:SetTarget(TheFocalPoint)
        elseif val == 4 then
            TheCamera.controllable = false
            TheCamera.cutscene = true
            TheCamera.headingtarget = 0
            TheCamera.distancetarget = 21.5
            TheCamera:SetTarget(GetClosestInstWithTag("hamlet_housefloor", inst, 30))
            TheCamera.targetoffset = Vector3(2, 1.5, 0)
        end
    end

    -- PlayFootstep函数使用，我需要玩家在室内走路时有声音，但是因为没有地皮，只能覆盖函数，这里使用木板地皮的声音
    local function GetCurrentTileTypeBefore(inst)
        local x, y, z = inst.Transform:GetWorldPosition()
        if z > 950 then
            return { WORLD_TILES.WOODFLOOR, GetTileInfo(WORLD_TILES.WOODFLOOR) }, true
        end
    end


    AddPlayerPostInit(function(inst)
        inst.mynetvarCameraMode = net_tinybyte(inst.GUID, "BakuStuffNetStuff", "DirtyEventCameraStuff")

        if not TheNet:IsDedicated() then
            inst:ListenForEvent("DirtyEventCameraStuff", OnDirtyEventCameraStuff)
        end

        if not TheWorld.ismastersim then return end

        if not inst.components.stella_ptribe_entnearby then
            inst:AddComponent("stella_ptribe_entnearby")
        end
        inst.components.stella_ptribe_entnearby:AddMark("ptribe_playerMark", {
            period = 5,
            maxDisSq = GetMaxDisSq,
            radius = TUNING.TRIBE_MAX_DIS,
            testFn = MarkTestFn
        })

        inst.ptribe_inHouse = false --是否在屋里，控制温度的变化
        Utils.FnDecorator(inst.components.temperature, "OnUpdate", OnTemperatureUpdateBefore)
        Utils.FnDecorator(inst.components.moisture, "OnUpdate", OnMoistureUpdateBefore)
        Utils.FnDecorator(inst, "GetCurrentTileType", GetCurrentTileTypeBefore)
    end)

    Utils.FnDecorator(ACTIONS.JUMPIN, "strfn", nil, function(retTab, act)
        if not next(retTab) and act.target then
            if act.target:HasTag("hamlet_houseexit") then
                return { "PTRIBE_LEAVE_HOME" } --离开
            elseif act.target:HasTag("hamlet_door") then
                return { "PTRIBE_ENTER_HOME" } --进入
            end
        end
        return retTab
    end)
end
