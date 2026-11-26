require "prefabutil"

-- stella_pack组件类定义
local stella_pack = Class(function(self, inst)
    self.inst = inst
    -- 创建网络字符串用于同步放置器信息
    self.placerstring = net_string(inst.GUID, "stella_pack.placerstring", "stella_placerstringdirty")
    -- 监听放置器信息更新事件
    inst:ListenForEvent("stella_placerstringdirty", function() self:ondirty() end)
end)

-- 设置放置器参数
-- @param prefab 预制体名称
-- @param bank 动画库
-- @param build 构建名称
-- @param anim 动画名称
function stella_pack:SetPlacer(prefab, bank, build, anim)
    -- 将放置器参数编码为JSON字符串
    local suc, str = pcall(json.encode, {
        prefab = prefab,
        bank = bank,
        build = build,
        anim = anim,
    })
    if suc then
        self.placerstring:set(str)
    end
end

-- 处理放置器信息更新
function stella_pack:ondirty()
    local str = self.placerstring:value()
    -- 解码JSON字符串获取放置器参数
    local suc, tb = pcall(json.decode, str)
    if suc and tb.prefab and tb.bank and tb.build and tb.anim then
        -- 检查是否存在标准放置器
        if Prefabs[tb.prefab .. "_placer"] then
            self.inst.overridedeployplacername = tb.prefab .. "_placer"
            return
        end
        -- 生成自定义放置器名称
        local helpname = string.format("soraplacer_%s_%s_%s", tb.bank, tb.build, tb.anim):lower()
        -- 处理特殊标记
        if helpname:find("fromnum") then
            self.inst.overridedeployplacername = nil
        end
        -- 检查是否存在已注册的自定义放置器
        if Prefabs[helpname] then
            self.inst.overridedeployplacername = helpname
            return
        end
        -- 创建并注册新的放置器
        local newplacer = MakePlacer(helpname, tb.bank, tb.build, tb.anim)
        RegisterPrefabs(newplacer)
        TheSim:LoadPrefabs({ helpname })
        self.inst.overridedeployplacername = helpname
        return
    end
end

return stella_pack
