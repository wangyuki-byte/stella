local Layout = {
    VERSION = 4,
    HALF_X = 11, HALF_Z = 17,
    SPACING = 80, MIN_BASE_Z = 2400,
    WALL_HEIGHT = 11,
    ART_BRIGHTNESS = .88,
    ROOMS = {
        { key = "parlour", name = "玫瑰客厅", half_x = 10, half_z = 16,
          neighbours = {2,3}, decor = {
            {style="couch",x=-1,z=-6}, {style="tea_table",x=2,z=-6},
            {style="plant_stand",x=-5,z=11}, {style="wall_picture",x=-8.9,z=4},
            {style="hanging_planter",x=-8.9,z=12},
          }, basics = {{prefab="pottedfern",x=4,z=11}} },
        { key = "bedroom", name = "星月卧室", half_x = 9, half_z = 14,
          neighbours = {1,4}, decor = {
            {style="rose_bed",x=1,z=8.5}, {style="vanity",x=-2,z=-10},
            {style="wardrobe",x=-5,z=-1}, {style="wall_picture",x=-7.9,z=4},
            {style="hanging_planter",x=-7.9,z=11}, {style="couch",x=3,z=-7},
          }, basics = {} },
        { key = "kitchen", name = "草莓厨房", half_x = 9, half_z = 15,
          neighbours = {1,5}, decor = {
            {style="cabinet",x=-5,z=-10}, {style="storage_shelf",x=-5,z=2.5},
            {style="tea_table",x=3,z=7}, {style="hanging_planter",x=-7.9,z=11},
          }, basics = {{prefab="stella_cookpot",x=-1,z=-10,key="stella_cookpot"},
            {prefab="icebox",x=-5,z=-2.5,legacy_slot=3}} },
        { key = "garden", name = "玻璃花房", half_x = 10, half_z = 15,
          neighbours = {2,6}, decor = {
            {style="plant_stand",x=-4,z=-10}, {style="roses",x=1,z=-10},
            {style="tea_table",x=1,z=2}, {style="hanging_planter",x=-8.9,z=0},
          }, basics = {{prefab="pottedfern",x=-4,z=10},{prefab="pottedfern",x=4,z=10}} },
        { key = "storage", name = "蜜桃储藏间", half_x = 11, half_z = 17,
          neighbours = {3,7}, decor = {
            {style="storage_shelf",x=-6,z=-11.5}, {style="storage_shelf",x=-6,z=12},
            {style="wall_picture",x=-9.9,z=4},
          }, basics = {} },
        { key = "laboratory", name = "薄荷研究室", half_x = 10, half_z = 16,
          neighbours = {4,7}, decor = {
            {style="lab_cabinet",x=-6,z=-11}, {style="telescope",x=-4,z=10},
            {style="writing_desk",x=1,z=8}, {style="wall_picture",x=-8.9,z=4},
          }, basics = {{prefab="researchlab2",x=2,z=-6,legacy_slot=2},
            {prefab="researchlab4",x=2,z=2,legacy_slot=3}} },
        { key = "library", name = "酒红书房", half_x = 9, half_z = 15,
          neighbours = {5,6}, decor = {
            {style="bookshelf",x=-5,z=-10}, {style="bookshelf",x=-5,z=2.5},
            {style="writing_desk",x=1,z=8}, {style="couch",x=3,z=-7},
            {style="tea_table",x=5,z=-7}, {style="wall_picture",x=-7.9,z=4},
          }, basics = {{prefab="pottedfern",x=5,z=11}} },
    },
}
for _, x in ipairs({-2,2,6}) do
    for _, z in ipairs({-12,-6,6,12}) do
        table.insert(Layout.ROOMS[5].basics,{prefab="dragonflychest",x=x,z=z})
    end
end
for i, room in ipairs(Layout.ROOMS) do
    room.spawn = {x=3,z=0}
    room.panel = {x=-room.half_x+.8,z=-room.half_z+3.8}
    room.doors = {{x=-room.half_x+.85,z=-room.half_z*.4},
        {x=-room.half_x+.85,z=room.half_z*.5},{x=room.half_x-3.4,z=0}}
    room.chandelier = {style=(i==2 or i==6) and "star_lamp" or "chandelier",x=-2,z=0}
end
Layout.ROOMS_PER_HOUSE = #Layout.ROOMS
Layout.RADIUS = math.sqrt(Layout.HALF_X^2+Layout.HALF_Z^2)
Layout.QUERY_RADIUS = Layout.RADIUS+4

function Layout.Size(index)
    local room=Layout.ROOMS[index]
    return room and room.half_x or Layout.HALF_X, room and room.half_z or Layout.HALF_Z
end
function Layout.Contains(cx,cz,x,z,margin,index)
    if type(x)~="number" or type(z)~="number" or x~=x or z~=z then return false end
    local hx,hz=Layout.Size(index)
    return math.abs(x-cx)<=hx-(margin or 0) and math.abs(z-cz)<=hz-(margin or 0)
end
function Layout.GetDoorTarget(index,slot)
    return slot==3 and 0 or Layout.ROOMS[index].neighbours[slot]
end
function Layout.GetRoomPosition(_,index,base_z)
    return (index-1)*Layout.SPACING-3*Layout.SPACING, base_z or Layout.MIN_BASE_Z
end
function Layout.Camera(aspect,index)
    local hx,hz=Layout.Size(index)
    local pitch=40
    local angle=pitch*math.pi/180
    local s,c=math.sin(angle),math.cos(angle)
    local distance=math.max(36,hz*2.6)
    local oy=4
    -- Frame past the front edge; fitting all four corners leaves a letterbox.
    local depth=distance-c*hx+s*oy
    local tangent=(s*hx+c*oy)/(depth*1.06)
    return {distance=distance,pitch=pitch,fov=math.atan(tangent)*360/math.pi,offset_y=oy}
end
return Layout
