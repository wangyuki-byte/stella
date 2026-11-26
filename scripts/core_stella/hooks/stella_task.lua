local obj_layout = require("map/object_layout")

local function AddSquareTopology(topology, left, top, size, room_id, tags)
    local index = #topology.ids + 1
    topology.ids[index] = room_id
    topology.story_depths[index] = 0

    local node = {}
    node.area = size * size
    node.c = 1
    node.cent = { left + (size / 2), top + (size / 2) }
    node.neighbours = {}
    node.poly = {
        { left,        top },
        { left + size, top },
        { left + size, top + size },
        { left,        top + size }
    }
    node.tags = tags
    node.type = NODE_TYPE.Default
    node.x = node.cent[1]
    node.y = node.cent[2]
    node.validedges = {}

    topology.nodes[index] = node
    return index
end

local function AddTileNodeIdsForArea(world_map, node_index, left, top, size)
    for x = left, left + size do
        for y = top, top + size do
            world_map:SetTileNodeId(x, y, node_index)
        end
    end
end

local function IsOceanTile(tile)
    return tile == WORLD_TILES.OCEAN_SWELL
        or tile == WORLD_TILES.OCEAN_ROUGH
        or tile == WORLD_TILES.OCEAN_BRINEPOOL
        or tile == WORLD_TILES.OCEAN_WATERLOG
        or tile == WORLD_TILES.OCEAN_HAZARDOUS
        or tile == WORLD_TILES.OCEAN_COASTAL
end

local function StellaRetrofitting_StellaLand(world_map, savedata)
    local layout_name = "stella_land" -- 你的静态布局名
    local area_size = 36              -- 与 stella_land.lua 的 width/height 保持一致

    local topology = savedata.map.topology
    local map_width = savedata.map.width
    local map_height = savedata.map.height
    local entities = savedata.ents
    local generated = savedata.map.generated

    local add_fn = {
        fn = function(prefab, points_x, points_y, current_pos_idx, entitiesOut, width, height, prefab_list, prefab_data,
                      rand_offset)
            local x = (points_x[current_pos_idx] - width / 2.0) * TILE_SCALE
            local y = (points_y[current_pos_idx] - height / 2.0) * TILE_SCALE
            x = math.floor(x * 100) / 100.0
            y = math.floor(y * 100) / 100.0
            entitiesOut[prefab] = entitiesOut[prefab] or {}
            local save_data = { x = x, z = y }
            if prefab_data then
                if prefab_data.data then
                    save_data["data"] = type(prefab_data.data) == "function" and prefab_data.data() or prefab_data.data
                end
                if prefab_data.id then
                    save_data["id"] = prefab_data.id
                end
                if prefab_data.scenario then
                    save_data["scenario"] = prefab_data.scenario
                end
            end
            table.insert(entitiesOut[prefab], save_data)
        end,
        args = { entitiesOut = entities, width = map_width, height = map_height, rand_offset = false, debug_prefab_list = nil }
    }

    local function is_ocean_area(_left, _top, tile_size)
        for x = 0, tile_size - 1 do
            for y = 0, tile_size - 1 do
                if not IsOceanTile(world_map:GetTile(_left + x, _top + y)) then
                    return false
                end
            end
        end
        return true
    end

    local function TryToAddLayout(name)
        local layout = obj_layout.LayoutForDefinition(name)
        local tile_size = layout and #layout.ground or area_size

        local candidates = {}
        local num_steps = math.floor((map_width - tile_size) / tile_size)
        for x = 0, num_steps do
            for y = 0, num_steps do
                local left = 8 + (x > 0 and ((x * math.floor(map_width / num_steps)) - tile_size - 16) or 0)
                local top  = 8 + (y > 0 and ((y * math.floor(map_height / num_steps)) - tile_size - 16) or 0)
                if is_ocean_area(left, top, tile_size) then
                    table.insert(candidates, { top = top, left = left })
                end
            end
        end
        -- print("缘缘222")
        if #candidates > 0 then
            -- 选最靠近地图中心的一个
            table.sort(candidates, function(a, b)
                local da = (a.left - map_width / 2) ^ 2 + (a.top - map_height / 2) ^ 2
                local db = (b.left - map_width / 2) ^ 2 + (b.top - map_height / 2) ^ 2
                return da < db
            end)
            local top, left = candidates[1].top, candidates[1].left

            -- 插入静态布局
            obj_layout.Place({ left, top }, name, add_fn, nil, world_map)

            -- 拓扑节点和 tile id
            local ROOM_ID = "StellaRetrofit:0:stella_land"
            local tags = { "stellaisland", "not_mainland" }
            local topology_node_index = AddSquareTopology(topology,
                left * TILE_SCALE - (map_width * 0.5 * TILE_SCALE),
                top * TILE_SCALE - (map_height * 0.5 * TILE_SCALE),
                tile_size * TILE_SCALE, ROOM_ID, tags)
            AddTileNodeIdsForArea(world_map, topology_node_index, left + 1, top + 1, tile_size - 1)
            print(string.format(
                "[StellaMod] Retrofitting - Successfully added stella_land layout (size=%d) into the world.", tile_size))
            return true
        end
        return false
    end

    local success = TryToAddLayout(layout_name)
    if not success then
        print("[StellaMod] Retrofitting - FAILED! Could not find anywhere to add the stella_land layout.")
    end
end

return {
    StellaRetrofitting_StellaLand = StellaRetrofitting_StellaLand,
}
