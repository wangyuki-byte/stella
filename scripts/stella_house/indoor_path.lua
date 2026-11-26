local IndoorPath = {}
local DIRECTIONS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local function SegmentClear(a, b, obstacles, escape)
    local dx, dz = b.x - a.x, b.z - a.z
    local lengthsq = dx * dx + dz * dz
    for _, obstacle in ipairs(obstacles) do
        local ax, az = a.x - obstacle.x, a.z - obstacle.z
        local radiusq = obstacle.radius * obstacle.radius
        if escape and ax * ax + az * az < radiusq then
            -- A completed interaction can leave the actor inside the pathfinding clearance, but never permit an inward escape.
            if ax * dx + az * dz < -0.000001 then return false end
        else
            local t = lengthsq > 0 and math.max(0, math.min(1, -(ax * dx + az * dz) / lengthsq)) or 0
            local ox, oz = ax + dx * t, az + dz * t
            if ox * ox + oz * oz < radiusq then return false end
        end
    end
    return true
end

function IndoorPath.Route(room, actor, target, startx, startz, endx, endz, layout)
    local cx, _, cz = room.Transform:GetWorldPosition()
    local margin = actor:GetPhysicsRadius(.35) + .2
    if not layout.Contains(cx, cz, endx, endz, margin, room._stella_roomindex) then
        return nil
    end
    local obstacles = {}
    for _, ent in ipairs(TheSim:FindEntities(cx, 0, cz, layout.QUERY_RADIUS, nil, { "FX", "INLIMBO", "NOCLICK", "NOBLOCK" })) do
        if ent ~= actor and ent ~= target and ent.Physics ~= nil
            and not ent:HasTag("stella_house_portal")
            and (ent:HasTag("structure") or ent:HasTag("wall")
                or ent:HasTag("stella_house_decor") or ent:HasTag("tree")) then
            local x, _, z = ent.Transform:GetWorldPosition()
            obstacles[#obstacles + 1] = { x = x, z = z, radius = ent:GetPhysicsRadius(0) + margin }
        end
    end
    local first, last = { x = startx, y = 0, z = startz }, { x = endx, y = 0, z = endz }
    if SegmentClear(first, last, obstacles, true) then
        return { first, last }
    end
    local function Key(x, z) return tostring(x) .. ":" .. tostring(z) end
    local sx, sz = math.floor(startx - cx + .5), math.floor(startz - cz + .5)
    local queue, seen = {}, {}
    for x = sx - 2, sx + 2 do
        for z = sz - 2, sz + 2 do
            local point = { x = cx + x, z = cz + z }
            local distance = (point.x - startx) ^ 2 + (point.z - startz) ^ 2
            if distance <= 6.25 and layout.Contains(cx, cz, point.x, point.z, margin, room._stella_roomindex)
                and SegmentClear(point, point, obstacles) and SegmentClear(first, point, obstacles, true) then
                local node = { x = x, z = z, distance = distance }
                queue[#queue + 1] = node
                seen[Key(x, z)] = node
            end
        end
    end
    table.sort(queue, function(a, b) return a.distance < b.distance end)
    local head, found = 1, nil
    while head <= #queue do
        local node = queue[head]
        head = head + 1
        if SegmentClear({ x = cx + node.x, z = cz + node.z }, last, obstacles) then
            found = node
            break
        end
        for _, direction in ipairs(DIRECTIONS) do
            local x, z = node.x + direction[1], node.z + direction[2]
            local key = Key(x, z)
            if seen[key] == nil and layout.Contains(cx, cz, cx + x, cz + z, margin, room._stella_roomindex) then
                local a, b = { x = cx + node.x, z = cz + node.z }, { x = cx + x, z = cz + z }
                if SegmentClear(a, b, obstacles) then
                    local nextnode = { x = x, z = z, parent = node }
                    seen[key] = nextnode
                    queue[#queue + 1] = nextnode
                end
            end
        end
    end
    if found == nil then return nil end
    local reverse = {}
    while found ~= nil do
        reverse[#reverse + 1] = { x = cx + found.x, y = 0, z = cz + found.z }
        found = found.parent
    end
    local raw = { first }
    for i = #reverse, 1, -1 do raw[#raw + 1] = reverse[i] end
    raw[#raw + 1] = last
    local steps, i = { first }, 1
    while i < #raw do
        local nextindex = i + 1
        for j = #raw, i + 1, -1 do
            if SegmentClear(raw[i], raw[j], obstacles, i == 1) then
                nextindex = j
                break
            end
        end
        if not SegmentClear(raw[i], raw[nextindex], obstacles, i == 1) then return nil end
        steps[#steps + 1] = raw[nextindex]
        i = nextindex
    end
    return steps
end

function IndoorPath.Install(locomotor, findroom, layout)
    local oldfind, oldupdate = locomotor.FindPath, locomotor.OnUpdate
    locomotor.FindPath = function(self, ...)
        if self.dest == nil or not self.dest:IsValid() then
            self._stella_indoorpath = nil
            return oldfind(self, ...)
        end
        local x, _, z = self.inst.Transform:GetWorldPosition()
        local ex, _, ez = self.dest:GetPoint()
        local room = findroom(x, z)
        if room == nil or room ~= findroom(ex, ez) then
            self._stella_indoorpath = nil
            return oldfind(self, ...)
        end
        self:ResetPath()
        self.lastdesttile = nil
        local steps = self.inst:HasTag("playerghost")
            and { { x = x, y = 0, z = z }, { x = ex, y = 0, z = ez } }
            or IndoorPath.Route(room, self.inst, self.dest.inst, x, z, ex, ez, layout)
        self._stella_indoorpath = { room = room, x = ex, z = ez, time = GetTime() }
        if steps == nil then
            self._stella_indoorpath = nil
            local action = self.bufferedaction
            self:Stop()
            if action ~= nil then action:Fail() end
            return
        end
        if #steps > 2 then self.path = { steps = steps, currentstep = 2 } end
    end
    locomotor.OnUpdate = function(self, dt, arrive_check_only, ...)
        local route = self._stella_indoorpath
        if route ~= nil and self.dest ~= nil and self.dest:IsValid() and not arrive_check_only then
            local x, _, z = self.dest:GetPoint()
            if (x - route.x) ^ 2 + (z - route.z) ^ 2 > .25 or GetTime() - route.time > .75 then
                self:FindPath()
            end
        end
        return oldupdate(self, dt, arrive_check_only, ...)
    end
end

return IndoorPath
