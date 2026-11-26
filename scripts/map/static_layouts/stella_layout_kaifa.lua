return {
  version = "1.1",
  luaversion = "5.1",
  orientation = "orthogonal",
  width = 16, --最大边界值，扩大两倍
  height = 16, --最大边界值，扩大两倍，保持正方形
  tilewidth = 64,  --像素点，推荐64
  tileheight = 64, --像素点，推荐64
  properties = {},
  tilesets = {
    {
      name = "tiles",
      firstgid = 1,
      tilewidth = 64,   --像素点，推荐64
      tileheight = 64,  --像素点，推荐64
      spacing = 0,
      margin = 0,
      image = "../../../../tools/tiled/dont_starve/tiles.png",
      imagewidth = 512,   --不要动
      imageheight = 384,  --不要动
      properties = {},
      tiles = {}
    }
  },
  layers = {
    {
      type = "tilelayer",
      name = "BG_TILES",
      x = 0,
      y = 0,
      width = 16,  --最大边界值
      height = 16, --最大边界值
      visible = true,
      opacity = 1,
      properties = {},
      encoding = "lua",
      data = {
        -- 16x16 全部填充为6
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,44,44
      }
    },
    {
      type = "objectgroup",
      name = "FG_OBJECTS",
      visible = true,
      opacity = 1,
      properties = {},
      objects = {
        {
          name = "传送门",
          type = "multiplayer_portal",  --传送门
          shape = "rectangle",
          x = 512,    --横坐标，扩大两倍（原256*2）
          y = 512,    --纵坐标，扩大两倍
          width = 0,
          height = 0,
          visible = true,
          properties = {}
        },
        {
          name = "刷新点",
          type = "spawnpoint_master",  --刷新点
          shape = "rectangle",
          x = 512,    --横坐标，扩大两倍
          y = 512,    --纵坐标，扩大两倍
          width = 0,
          height = 0,
          visible = true,
          properties = {}
        },
        {
          name = "玫瑰",
          type = "flower_rose",  --致查理
          shape = "rectangle",
          x = 512,    --横坐标，扩大两倍
          y = 512,    --纵坐标，扩大两倍
          width = 0,
          height = 0,
          visible = true,
          properties = {}
        }
      }
    }
  }
}