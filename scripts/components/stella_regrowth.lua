--[[
    stella_regrowth —— 自定义"被采资源再生"组件（挂载在 TheWorld 上）

    为什么不用原生 desolationspawner？
    原生 desolationspawner 只用于"树类"再生：
      1. 只在世界生成时固化的 generated.densities 里有该 prefab 的区域才会再生（旧档无效）；
      2. TestForRegrow 要求落点可通过 Map:CanPlantAtPoint，而矿石长在 ROCKY 等
         hard=true 的硬地面上，必然失败（原生 tree_rock 靠 SKIP_PLANT_CHECK 白名单跳过，mod 无法访问）；
      3. searchtags 会阻止落点 50 半径内已有同种资源时再生。
    本组件改为"记录被采坐标 -> 间隔后原位/附近重新长出"，不做地皮种植限制。

    用法：
      -- 1. 在添加组件后注册可再生类型
      TheWorld.components.stella_regrowth:SetRegrowthForType(
          "stella_xinghui",                 -- 被采集/移除的 prefab
          TUNING.STELLA_KUANG_REGROWTH_TIME,-- 再生间隔（游戏秒）
          "stella_xinghui",                 -- 重新长出的 prefab
          { jitterradius = 12 }             -- 可选：原位被占时，附近抖动搜索半径
      )
      -- 2. 资源被采/被移除时登记
      TheWorld.components.stella_regrowth:RequestRegrowth("stella_xinghui", inst:GetPosition())

    计时受世界设置"再生(Regrowth)"影响（TUNING.REGROWTH_TIME_MULTIPLIER），
    设置为 Never 时与其他再生系统一致地完全停摆。待再生列表会随世界存档保存/读取。
]]

local UPDATE_PERIOD   = 31   -- 与原生各再生系统错开，避免同一帧更新
local EXCLUDE_RADIUS  = 3    -- 落点周围必须有空（不叠在别的东西上）
local BASE_RADIUS     = 20   -- 落点附近不能有基地/墙
local BLOCKER_TAGS    = { "structure", "wall" }
local RETRY_MULT      = 0.25 -- 落点失败后，按再生间隔的 1/4 重试
local MAX_ATTEMPTS    = 6    -- 原位不可用时，最多尝试抖动的点数

return Class(function(self, inst)

    assert(TheWorld.ismastersim, "stella_regrowth should not exist on client")

    self.inst = inst

    local _regrowthdata  = {}  -- [prefab] = { product, regrowtime, timemult, jitterradius }
    local _internaltimes = {}  -- [prefab] = 累计内部时间
    local _lists         = {}  -- [prefab] = { timer, ... }  timer = { product, regrowtime, position }

    local function AppendTimer(prefab, timer)
        if _lists[prefab] == nil then
            _lists[prefab] = {}
        end
        table.insert(_lists[prefab], timer)
    end

    local function CanGrowHere(x, y, z, prefab)
        -- 落点不能太密集
        if #TheSim:FindEntities(x, y, z, EXCLUDE_RADIUS) > 0 then
            return false
        end
        -- 附近不能有基地/墙
        if #TheSim:FindEntities(x, y, z, BASE_RADIUS, nil, nil, BLOCKER_TAGS) > 0 then
            return false
        end
        -- 不能在路上
        if RoadManager ~= nil and RoadManager:IsOnRoad(x, 0, z) then
            return false
        end
        -- 落点必须可放置（可通行陆地，不碰水/虚空）
        if not TheWorld.Map:CanPlacePrefabFilteredAtPoint(x, y, z, prefab) then
            return false
        end
        return true
    end

    local function TrySpawnAt(x, y, z, prefab, product)
        if CanGrowHere(x, y, z, prefab) then
            local instance = SpawnPrefab(product)
            if instance ~= nil then
                instance.Transform:SetPosition(x, y, z)
                return true
            end
        end
        return false
    end

    local function DoRegrowth(prefab, timer)
        local data = _regrowthdata[prefab]
        if data == nil then
            return true -- 类型已被反注册，直接丢弃该计时
        end

        local px, py, pz = timer.position:Get()

        -- 优先原位，失败再在附近抖动找点
        if TrySpawnAt(px, py, pz, prefab, data.product) then
            return true
        end
        for _ = 1, MAX_ATTEMPTS do
            local theta  = math.random() * TWOPI
            local radius = math.random() * (data.jitterradius or 20)
            if TrySpawnAt(px + radius * math.cos(theta), py, pz - radius * math.sin(theta), prefab, data.product) then
                return true
            end
        end
        return false
    end

    ---------------------------------------------------------------------------
    -- 公开接口
    ---------------------------------------------------------------------------

    -- 注册一个可再生资源类型
    function self:SetRegrowthForType(prefab, regrowtime, product, opts)
        opts = opts or {}
        _regrowthdata[prefab] =
        {
            product       = product or prefab,
            regrowtime    = regrowtime,
            timemult      = opts.timemult or (function() return 1 end),
            jitterradius  = opts.jitterradius,
        }
        if _internaltimes[prefab] == nil then
            _internaltimes[prefab] = 0
        end
    end

    -- 资源被采/被移除时调用，登记一次重生
    function self:RequestRegrowth(prefab, position)
        local data = _regrowthdata[prefab]
        if data == nil then
            print("stella_regrowth: unknown prefab '" .. tostring(prefab) .. "', call SetRegrowthForType first")
            return
        end
        AppendTimer(prefab,
        {
            product    = data.product,
            regrowtime = _internaltimes[prefab] + data.regrowtime,
            position   = position or inst:GetPosition(),
        })
    end

    ---------------------------------------------------------------------------
    -- 更新
    ---------------------------------------------------------------------------

    function self:LongUpdate(dt)
        for prefab, data in pairs(_regrowthdata) do
            local timemult = data.timemult()
            if timemult > 0 then
                _internaltimes[prefab] = _internaltimes[prefab] + dt * TUNING.REGROWTH_TIME_MULTIPLIER * timemult

                local list = _lists[prefab]
                if list ~= nil and #list > 0 then
                    local pending = {}
                    for _, timer in ipairs(list) do
                        if timer.regrowtime > _internaltimes[prefab] then
                            -- 还没到时间，留到下一轮
                            table.insert(pending, timer)
                        elseif DoRegrowth(prefab, timer) then
                            -- 再生成功，丢弃该计时
                        else
                            -- 落点暂时被占，按间隔 1/4 重试
                            timer.regrowtime = _internaltimes[prefab] + data.regrowtime * RETRY_MULT
                            table.insert(pending, timer)
                        end
                    end
                    _lists[prefab] = pending
                end
            end
            -- timemult == 0（如季节禁止/世界设置 Never）时不计时，与其他再生系统保持一致
        end
    end

    inst:DoPeriodicTask(UPDATE_PERIOD, function() self:LongUpdate(UPDATE_PERIOD) end)

    ---------------------------------------------------------------------------
    -- 存档
    ---------------------------------------------------------------------------

    function self:OnSave()
        local timers = {}
        for prefab, list in pairs(_lists) do
            if list ~= nil and #list > 0 then
                timers[prefab] = {}
                for _, t in ipairs(list) do
                    table.insert(timers[prefab],
                    {
                        product    = t.product,
                        regrowtime = t.regrowtime - _internaltimes[prefab],
                        x = t.position.x,
                        y = t.position.y,
                        z = t.position.z,
                    })
                end
            end
        end
        return (next(timers) ~= nil) and { timers = timers } or nil
    end

    function self:OnLoad(data)
        if data == nil or data.timers == nil then
            return
        end
        for prefab, list in pairs(data.timers) do
            if _regrowthdata[prefab] ~= nil and _internaltimes[prefab] ~= nil then
                for _, t in ipairs(list) do
                    AppendTimer(prefab,
                    {
                        product    = t.product,
                        regrowtime = _internaltimes[prefab] + t.regrowtime,
                        position   = Point(t.x, t.y, t.z),
                    })
                end
            end
        end
    end

    ---------------------------------------------------------------------------
    -- 调试
    ---------------------------------------------------------------------------

    function self:GetDebugString()
        local parts = {}
        for prefab, data in pairs(_regrowthdata) do
            table.insert(parts, string.format("%s: %d pending (%.0fs elapsed)",
                prefab, #(_lists[prefab] or {}), _internaltimes[prefab]))
        end
        return table.concat(parts, ", ")
    end

end)
