--[[
    星辉石矿（stella_xinghui）自动再生

    原方案用原生 desolationspawner 注册矿石，实测无效，原因：
      1. desolationspawner 只跟踪世界生成时固化的 generated.densities 里的 prefab，
         旧档没有该 prefab 的密度数据 -> 永不触发；
      2. 其 TestForRegrow 要求落点可通过 Map:CanPlantAtPoint，而矿石分布在 ROCKY
         等 hard=true 的硬地面上，落点检查必然失败（原生石树靠 SKIP_PLANT_CHECK
         白名单跳过，该表是模块级 local，mod 无法扩展）；
      3. searchtags 会阻止落点 50 半径内已有同种矿石时再生。
    故改为自定义 stella_regrowth 组件（scripts/components/stella_regrowth.lua）：
    矿石被采时记录坐标，间隔后原位/附近重新长出，不受地皮种植限制。
]]

TUNING.STELLA_KUANG_REGROWTH_TIME = 8 * TUNING.TOTAL_DAY_TIME -- 8 天

-- 把再生组件挂到世界（地表 & 洞穴）
local world_prefabs = { "forest", "cave" }
for _, worldprefab in ipairs(world_prefabs) do
    AddPrefabPostInit(worldprefab, function(inst)
        if not TheWorld.ismastersim then
            return
        end
        if inst.components.stella_regrowth == nil then
            inst:AddComponent("stella_regrowth")
        end
        inst.components.stella_regrowth:SetRegrowthForType(
            "stella_xinghui",                  -- 被采/被移除的 prefab
            TUNING.STELLA_KUANG_REGROWTH_TIME, -- 再生间隔
            "stella_xinghui",                  -- 重新长出的 prefab
            { jitterradius = 12 }              -- 原位被占时，附近 12 单位内抖动找点
        )
    end)
end
