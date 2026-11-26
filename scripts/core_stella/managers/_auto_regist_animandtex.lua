-- show
-- (必须)无需关心: 帮助其他框架载入材质和注册用的

-- 地皮
local data_tiles = require('core_stella/data/tiles')
for _, data in pairs(data_tiles) do
    table.insert(Assets,Asset("ANIM","anim/"..data.product_bank_build..".zip"))
    table.insert(Assets,Asset("ATLAS",data.dst_lan.atlas))
    RegisterInventoryItemAtlas(data.dst_lan.atlas,data.dst_lan.image)
end