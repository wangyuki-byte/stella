-- [喵喵喵]: 万圆旧档添加系统 - 核心引擎模块 (2026-01-27)
-- 协调整体流程：检测、添加、标记、通知

local Config = require("map/retrofit/stella_retrofit_config")
local Utils = require("map/retrofit/stella_retrofit_utils")

local Stella_Engine = {}

-- ============================================================================
-- 常量定义
-- ============================================================================

local PERSISTDATA_KEY = "stella_retrofitted_islands" -- 标记表的键名
local NOTIFY_DELAY = 5                               -- 通知延迟秒数
local LOG_PREFIX = "[StellaRetrofit]"

-- ============================================================================
-- 日志函数
-- ============================================================================

---打印日志
---@param message string
local function Log(message)
    print(string.format("%s %s", LOG_PREFIX, message))
end

---打印警告
---@param message string
local function LogWarn(message)
    print(string.format("%s [警告] %s", LOG_PREFIX, message))
end

-- ============================================================================
-- 检测函数
-- ============================================================================

---获取已标记的岛屿列表
---@return table<string, boolean> 已标记的岛屿ID表
local function GetRetrofittedMarks()
    if TheWorld and TheWorld.topology and TheWorld.topology.persistdata then
        return TheWorld.topology.persistdata[PERSISTDATA_KEY] or {}
    end
    return {}
end

---检查岛屿是否已标记为已添加
---@param id string 岛屿ID
---@return boolean
function Stella_Engine.IsRetrofitMarked(id)
    local marks = GetRetrofittedMarks()
    return marks[id] == true
end

---检查岛屿是否存在于 topology 中
---@param id string 岛屿ID
---@param layout_name string 布局名称
---@return boolean
function Stella_Engine.HasIslandInTopology(id, layout_name)
    if not TheWorld or not TheWorld.topology or not TheWorld.topology.ids then
        return false
    end

    for _, topo_id in ipairs(TheWorld.topology.ids) do
        if type(topo_id) == "string" then
            -- print("我是拓扑ID：" .. topo_id)
            -- 匹配岛屿ID或布局名称
            if string.find(topo_id, id) or string.find(topo_id, layout_name) then
                -- print("是事实")
                return true
            end
        end
    end

    return false
end

---双重检测：判断岛屿是否需要添加
---@param config RetrofitIslandConfig
---@return boolean needs_retrofit
---@return string|nil skip_reason 跳过原因
function Stella_Engine.NeedsRetrofit(config)
    -- 检查是否已标记
    if Stella_Engine.IsRetrofitMarked(config.id) then
        return false, "已标记为已添加"
    end

    -- 检查是否已存在于 topology
    if Stella_Engine.HasIslandInTopology(config.id, config.layout_name) then
        return false, "已存在于世界"
    end

    return true, nil
end

-- ============================================================================
-- 标记函数
-- ============================================================================

---标记岛屿为已添加
---@param id string 岛屿ID
function Stella_Engine.MarkRetrofitDone(id)
    if not TheWorld or not TheWorld.ismastersim or not TheWorld.topology then
        LogWarn("无法标记：非主机或 topology 不存在")
        return
    end

    if not TheWorld.topology.persistdata then
        TheWorld.topology.persistdata = {}
    end

    if not TheWorld.topology.persistdata[PERSISTDATA_KEY] then
        TheWorld.topology.persistdata[PERSISTDATA_KEY] = {}
    end

    TheWorld.topology.persistdata[PERSISTDATA_KEY][id] = true
    Log(string.format("岛屿 [%s] 已标记，下次加载将跳过", id))
end

-- ============================================================================
-- 通知函数
-- ============================================================================

---发送游戏内通知
---@param message string 消息内容
---@param is_success boolean 是否成功
---@param silent boolean|nil 是否静默
function Stella_Engine.NotifyPlayer(message, is_success, silent)
    if silent then
        return
    end

    if not TheWorld then
        return
    end

    TheWorld:DoTaskInTime(NOTIFY_DELAY, function()
        if TheNet and TheNet.Announce then
            local prefix = is_success and "[星璃Mod]" or "[星璃Mod 警告]"
            TheNet:Announce(string.format("%s %s", prefix, message))
        end
    end)
end

-- ============================================================================
-- 核心添加逻辑
-- ============================================================================

---尝试添加单个岛屿
---@param config RetrofitIslandConfig
---@return boolean success
---@return string|nil error_msg
function Stella_Engine.TryAddIsland(config)
    if not TheWorld or not TheWorld.ismastersim or not TheWorld.topology then
        return false, "非主机或世界未初始化"
    end

    local world_map = TheWorld.Map
    if not world_map then
        return false, "地图对象不存在"
    end

    local map_width, map_height = world_map:GetSize()
    if not map_width or map_width <= 0 then
        return false, "无法获取地图大小"
    end

    -- 搜索候选位置
    local candidates = Utils.FindCandidatePositions(
        world_map,
        map_width,
        map_height,
        config.area_size,
        config.target_tiles
    )

    if #candidates == 0 then
        return false, "未找到合适的位置"
    end

    -- 选择最佳位置
    local best = Utils.SelectBestPosition(
        candidates,
        config.placement_strategy or "center",
        map_width,
        map_height,
        config.area_size
    )

    if not best then
        return false, "位置选择失败"
    end

    local left, top = best.left, best.top
    local tile_size = config.area_size

    -- 计算世界坐标
    local center_x = (left + tile_size / 2 - map_width / 2) * TILE_SCALE
    local center_z = (top + tile_size / 2 - map_height / 2) * TILE_SCALE

    -- 清除区域内实体
    if config.clear_entities ~= false then
        local clear_radius = (tile_size / 2) * TILE_SCALE + 10
        local removed = Utils.ClearEntitiesInArea(center_x, center_z, clear_radius, config.exclude_tags)
        Log(string.format("清除区域内实体：%d 个", removed))
    end

    -- 放置静态布局
    local entities_data = Utils.PlaceLayoutAndCollectEntities(
        world_map,
        config.layout_name,
        left,
        top,
        map_width,
        map_height
    )

    -- 动态生成实体
    local spawned = Utils.SpawnEntitiesFromData(entities_data)
    Log(string.format("动态生成实体：%d 个", spawned))

    -- 添加拓扑节点
    local room_id = config.room_id or string.format("StellaRetrofit:%s", config.id)
    local tags = config.topology_tags or {}

    local topo_index = Utils.AddSquareTopology(
        TheWorld.topology,
        left * TILE_SCALE - (map_width * 0.5 * TILE_SCALE),
        top * TILE_SCALE - (map_height * 0.5 * TILE_SCALE),
        tile_size * TILE_SCALE,
        room_id,
        tags
    )

    Utils.AddTileNodeIdsForArea(world_map, topo_index, left + 1, top + 1, tile_size - 1)

    Log(string.format(
        "岛屿 [%s] 添加成功 (size=%d, left=%d, top=%d)",
        config.id, tile_size, left, top
    ))

    return true, nil
end

-- ============================================================================
-- 主入口
-- ============================================================================

---处理单个岛屿的旧档添加
---@param config RetrofitIslandConfig
local function ProcessSingleRetrofit(config)
    -- 检查是否启用
    if config.enabled == false then
        Log(string.format("岛屿 [%s] 未启用，跳过", config.id))
        return
    end

    -- 执行自定义前置检查
    if config.check_fn and not config.check_fn() then
        Log(string.format("岛屿 [%s] 前置检查未通过，跳过", config.id))
        return
    end

    -- 双重检测
    local needs, skip_reason = Stella_Engine.NeedsRetrofit(config)
    if not needs then
        Log(string.format("岛屿 [%s] %s，跳过", config.id, skip_reason or "无需添加"))
        -- 如果已存在于 topology 但未标记，补充标记
        if skip_reason == "已存在于世界" and not Stella_Engine.IsRetrofitMarked(config.id) then
            Stella_Engine.MarkRetrofitDone(config.id)
        end
        return
    end

    -- 尝试添加
    local success, error_msg = Stella_Engine.TryAddIsland(config)
    if success then
        Stella_Engine.MarkRetrofitDone(config.id)
        Stella_Engine.NotifyPlayer(
            string.format("%s 已添加到世界", config.id),
            true,
            config.silent
        )
    else
        LogWarn(string.format("岛屿 [%s] 添加失败：%s", config.id, error_msg or "未知错误"))
        Stella_Engine.NotifyPlayer(
            string.format("%s 添加失败：%s", config.id, error_msg or "未知错误"),
            false,
            config.silent
        )
    end
end

---处理所有岛屿的旧档添加
---@param configs RetrofitIslandConfig[]|nil 配置列表（可选，默认使用模块配置）
function Stella_Engine.ProcessAllRetrofits(configs)
    configs = configs or Config.configs

    if not configs or #configs == 0 then
        Log("无岛屿配置，跳过处理")
        return
    end

    Log(string.format("开始处理旧档添加，共 %d 个岛屿配置", #configs))

    for _, config in ipairs(configs) do
        ProcessSingleRetrofit(config)
    end

    Log("旧档添加处理完成")
end

-- ============================================================================
-- 初始化钩子
-- ============================================================================

-- 在世界初始化后执行
AddSimPostInit(function()
    -- 仅主机执行
    if TheWorld and TheWorld.ismastersim and (TheWorld:HasTag("forest") or TheWorld.worldprefab == "forest") then
        Stella_Engine.ProcessAllRetrofits()
    end
end)

return Stella_Engine
