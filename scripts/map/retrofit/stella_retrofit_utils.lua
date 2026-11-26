-- [喵喵喵]: 万圆旧档添加系统 - 工具函数模块 (2026-01-27)
-- 提供地形检测、位置搜索、实体操作、拓扑操作等底层工具函数

local obj_layout = require("map/object_layout")

local Utils = {}

-- ============================================================================
-- 地形检测
-- ============================================================================

---检查瓦片是否为目标地形
---@param tile number 瓦片类型
---@param target_tiles number[] 目标地形列表
---@return boolean
function Utils.IsTargetTile(tile, target_tiles)
    for _, target in ipairs(target_tiles) do
        if tile == target then
            return true
        end
    end
    return false
end

---检查指定区域是否全部为目标地形
---@param world_map any 世界地图对象
---@param left number 左边界（瓦片坐标）
---@param top number 上边界（瓦片坐标）
---@param size number 区域大小（瓦片）
---@param target_tiles number[] 目标地形列表
---@return boolean
function Utils.IsAreaAllTargetTiles(world_map, left, top, size, target_tiles)
    for x = 0, size - 1 do
        for y = 0, size - 1 do
            local tile = world_map:GetTile(left + x, top + y)
            if not Utils.IsTargetTile(tile, target_tiles) then
                return false
            end
        end
    end
    return true
end

-- ============================================================================
-- 位置搜索
-- ============================================================================

---计算位置到地图中心的距离平方
---@param left number 左边界
---@param top number 上边界
---@param size number 区域大小
---@param map_width number 地图宽度
---@param map_height number 地图高度
---@return number distance_squared
local function DistanceToCenterSquared(left, top, size, map_width, map_height)
    local center_x = left + size / 2
    local center_y = top + size / 2
    local map_center_x = map_width / 2
    local map_center_y = map_height / 2
    return (center_x - map_center_x) ^ 2 + (center_y - map_center_y) ^ 2
end

---计算位置到地图边缘的最小距离
---@param left number 左边界
---@param top number 上边界
---@param size number 区域大小
---@param map_width number 地图宽度
---@param map_height number 地图高度
---@return number min_distance
local function DistanceToEdge(left, top, size, map_width, map_height)
    local center_x = left + size / 2
    local center_y = top + size / 2
    local dist_left = center_x
    local dist_right = map_width - center_x
    local dist_top = center_y
    local dist_bottom = map_height - center_y
    return math.min(dist_left, dist_right, dist_top, dist_bottom)
end

---搜索所有符合条件的候选位置
---@param world_map any 世界地图对象
---@param map_width number 地图宽度
---@param map_height number 地图高度
---@param area_size number 区域大小
---@param target_tiles number[] 目标地形列表
---@return table[] candidates 候选位置列表 {{left=, top=}, ...}
function Utils.FindCandidatePositions(world_map, map_width, map_height, area_size, target_tiles)
    local candidates = {}
    local step = math.max(8, math.floor(area_size / 2)) -- 搜索步长
    local margin = 8 -- 边缘安全边距

    for x = margin, map_width - area_size - margin, step do
        for y = margin, map_height - area_size - margin, step do
            if Utils.IsAreaAllTargetTiles(world_map, x, y, area_size, target_tiles) then
                table.insert(candidates, { left = x, top = y })
            end
        end
    end

    return candidates
end

---根据策略选择最佳位置
---@param candidates table[] 候选位置列表
---@param strategy "center"|"edge"|"random"|"nearest_land" 放置策略
---@param map_width number 地图宽度
---@param map_height number 地图高度
---@param area_size number 区域大小
---@return table|nil best 最佳位置 {left=, top=}
function Utils.SelectBestPosition(candidates, strategy, map_width, map_height, area_size)
    if #candidates == 0 then
        return nil
    end

    if strategy == "random" then
        return candidates[math.random(1, #candidates)]
    end

    if strategy == "center" then
        table.sort(candidates, function(a, b)
            local da = DistanceToCenterSquared(a.left, a.top, area_size, map_width, map_height)
            local db = DistanceToCenterSquared(b.left, b.top, area_size, map_width, map_height)
            return da < db -- 距离中心越近越好
        end)
        return candidates[1]
    end

    if strategy == "edge" then
        table.sort(candidates, function(a, b)
            local da = DistanceToEdge(a.left, a.top, area_size, map_width, map_height)
            local db = DistanceToEdge(b.left, b.top, area_size, map_width, map_height)
            return da < db -- 距离边缘越近越好
        end)
        return candidates[1]
    end

    if strategy == "nearest_land" then
        -- nearest_land 策略：选择最靠近中心的位置（简化实现，因为陆地通常在中心）
        -- 完整实现需要检测最近的非目标地形瓦片
        table.sort(candidates, function(a, b)
            local da = DistanceToCenterSquared(a.left, a.top, area_size, map_width, map_height)
            local db = DistanceToCenterSquared(b.left, b.top, area_size, map_width, map_height)
            return da < db
        end)
        return candidates[1]
    end

    -- 默认返回第一个
    return candidates[1]
end

-- ============================================================================
-- 实体操作
-- ============================================================================

---清除指定区域内的实体
---@param center_x number 中心X坐标（世界坐标）
---@param center_z number 中心Z坐标（世界坐标）
---@param radius number 清除半径
---@param exclude_tags string[]|nil 排除的标签
---@return number removed_count 移除的实体数量
function Utils.ClearEntitiesInArea(center_x, center_z, radius, exclude_tags)
    local base_exclude = { "INLIMBO", "player", "FX", "irreplaceable" }

    -- 合并自定义排除标签
    if exclude_tags then
        for _, tag in ipairs(exclude_tags) do
            table.insert(base_exclude, tag)
        end
    end

    local ents = TheSim:FindEntities(center_x, 0, center_z, radius, nil, base_exclude)
    local removed_count = 0

    for _, ent in ipairs(ents) do
        if ent and ent:IsValid() then
            ent:Remove()
            removed_count = removed_count + 1
        end
    end

    return removed_count
end

---动态生成布局中的实体到世界
---@param entities_data table 实体数据表 {prefab_name = {{x=, z=}, ...}}
---@return number spawned_count 生成的实体数量
function Utils.SpawnEntitiesFromData(entities_data)
    local spawned_count = 0

    for prefab_name, positions in pairs(entities_data) do
        for _, pos_data in ipairs(positions) do
            local inst = SpawnPrefab(prefab_name)
            if inst then
                inst.Transform:SetPosition(pos_data.x, 0, pos_data.z)

                -- 处理额外数据
                if pos_data.data and inst.OnLoadPostPass then
                    inst:OnLoadPostPass(nil, { data = pos_data.data })
                end

                spawned_count = spawned_count + 1
            else
                print(string.format("[StellaRetrofit] 警告：无法生成实体 %s", prefab_name))
            end
        end
    end

    return spawned_count
end

-- ============================================================================
-- 拓扑操作
-- ============================================================================

---添加方形拓扑节点
---@param topology table 拓扑数据
---@param left number 左边界（世界坐标）
---@param top number 上边界（世界坐标）
---@param size number 区域大小（世界坐标）
---@param room_id string 房间ID
---@param tags string[] 标签列表
---@return number topology_node_index 拓扑节点索引
function Utils.AddSquareTopology(topology, left, top, size, room_id, tags)
    local index = #topology.ids + 1
    topology.ids[index] = room_id
    topology.story_depths[index] = 0

    local node = {
        area = size * size,
        c = 1,
        cent = { left + (size / 2), top + (size / 2) },
        neighbours = {},
        poly = {
            { left,        top },
            { left + size, top },
            { left + size, top + size },
            { left,        top + size }
        },
        tags = tags or {},
        type = NODE_TYPE and NODE_TYPE.Default or 0,
        x = left + (size / 2),
        y = top + (size / 2),
        validedges = {}
    }

    topology.nodes[index] = node
    return index
end

---为区域添加瓦片节点ID
---@param world_map any 世界地图对象
---@param node_index number 拓扑节点索引
---@param left number 左边界（瓦片坐标）
---@param top number 上边界（瓦片坐标）
---@param size number 区域大小（瓦片）
function Utils.AddTileNodeIdsForArea(world_map, node_index, left, top, size)
    for x = left, left + size do
        for y = top, top + size do
            world_map:SetTileNodeId(x, y, node_index)
        end
    end
end

-- ============================================================================
-- 布局放置
-- ============================================================================

---放置静态布局并收集实体数据
---@param world_map any 世界地图对象
---@param layout_name string 布局名称
---@param left number 左边界（瓦片坐标）
---@param top number 上边界（瓦片坐标）
---@param map_width number 地图宽度
---@param map_height number 地图高度
---@return table entities_out 收集到的实体数据
function Utils.PlaceLayoutAndCollectEntities(world_map, layout_name, left, top, map_width, map_height)
    local entities_out = {}

    local add_fn = {
        fn = function(prefab, points_x, points_y, current_pos_idx, entitiesOut, width, height, prefab_list, prefab_data, rand_offset)
            local x = (points_x[current_pos_idx] - width / 2.0) * TILE_SCALE
            local y = (points_y[current_pos_idx] - height / 2.0) * TILE_SCALE
            x = math.floor(x * 100) / 100.0
            y = math.floor(y * 100) / 100.0

            entitiesOut[prefab] = entitiesOut[prefab] or {}
            local save_data = { x = x, z = y }

            if prefab_data then
                if prefab_data.data then
                    save_data.data = type(prefab_data.data) == "function" and prefab_data.data() or prefab_data.data
                end
                if prefab_data.id then
                    save_data.id = prefab_data.id
                end
                if prefab_data.scenario then
                    save_data.scenario = prefab_data.scenario
                end
            end

            table.insert(entitiesOut[prefab], save_data)
        end,
        args = {
            entitiesOut = entities_out,
            width = map_width,
            height = map_height,
            rand_offset = false,
            debug_prefab_list = nil
        }
    }

    obj_layout.Place({ left, top }, layout_name, add_fn, nil, world_map)

    return entities_out
end

return Utils
