-- [喵喵喵]: 万圆旧档添加系统 - 配置表模块 (2026-01-27)
-- 定义需要为旧存档添加的岛屿配置

---@class RetrofitIslandConfig
---@field id string 唯一标识符（用于标记和检测）
---@field layout_name string 静态布局名称
---@field area_size number 区域大小（瓦片）
---@field enabled boolean|nil 是否启用（默认 true）
---@field target_tiles number[] 目标地形类型列表
---@field placement_strategy "center"|"edge"|"random"|"nearest_land" 放置策略
---@field min_dist_from_land number|nil 距陆地最小距离（可选）
---@field max_dist_from_land number|nil 距陆地最大距离（可选）
---@field clear_entities boolean|nil 是否清除区域实体（默认 true）
---@field exclude_tags string[]|nil 清除时排除的标签
---@field room_id string|nil 自定义房间ID（可选，默认自动生成）
---@field topology_tags string[]|nil 拓扑标签
---@field check_fn (fun(): boolean)|nil 自定义前置检查函数（可选）
---@field silent boolean|nil 静默模式，不发送游戏内通知（默认 false）
---@field area string|nil 指定生成的世界（'forest'/'cave'）

-- 默认海洋瓦片类型
local OCEAN_TILES = {
    WORLD_TILES.OCEAN_SWELL,
    WORLD_TILES.OCEAN_ROUGH,
    WORLD_TILES.OCEAN_BRINEPOOL,
    WORLD_TILES.OCEAN_WATERLOG,
    WORLD_TILES.OCEAN_HAZARDOUS,
    WORLD_TILES.OCEAN_COASTAL,
}

-- 默认拓扑标签（海洋岛屿通用）
local DEFAULT_OCEAN_TAGS = { "RoadPoison", "nohunt", "nohasslers", "not_mainland" }

---@type RetrofitIslandConfig[]
local RetrofitConfigs = {
    -- 星之岛
    {
        id = "stella_land",
        layout_name = "stella_land",
        area_size = 36,
        enabled = true,
        target_tiles = OCEAN_TILES,
        placement_strategy = "center",
        clear_entities = true,
        exclude_tags = nil,
        room_id = nil, -- 自动生成为 "StellaRetrofit:StellaFruitIsland"
        topology_tags = DEFAULT_OCEAN_TAGS,
        check_fn = nil,
        silent = false,
        area = 'forest',
    },

    -- 示例：添加其他岛屿只需在此处追加配置
    -- {
    --     id = "AnotherIsland",
    --     layout_name = "AnotherIslandLayout",
    --     area_size = 20,
    --     enabled = true,
    --     target_tiles = OCEAN_TILES,
    --     placement_strategy = "edge",
    --     topology_tags = DEFAULT_OCEAN_TAGS,
    -- },
}

return {
    configs = RetrofitConfigs,
    OCEAN_TILES = OCEAN_TILES,
    DEFAULT_OCEAN_TAGS = DEFAULT_OCEAN_TAGS,
}
