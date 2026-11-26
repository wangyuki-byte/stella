-- 打包组件类
local stella_pack = Class(function(self, inst)
    self.inst = inst
    self.canpackfn = nil
    self.item = nil
end)

function stella_pack:HasPackage()
    return self.item ~= nil
end

-- 设置自定义打包判断函数
function stella_pack:SetCanPackFn(fn)
    self.canpackfn = fn
end

-- 不能打包的物品列表
local cantpack = {
    ["multiplayer_portal"] = true,
}

-- 默认打包条件判断
function stella_pack:DefaultCanPackTest(target)
    -- 检查各种不能打包的标签和prefab
    if target and target:HasTag("soracantpack") then return false end
    if target and target:HasTag("cantpack") then return false end
    if cantpack[target.prefab] then return false end
    if target.prefab:match("_bell$") then return false end

    return target and
        not (target:HasTag("teleportato") or
            target:HasTag("player") or
            target:HasTag("nonpackable") or
            target:HasTag("companion") or
            target:HasTag("character"))
end

-- 综合判断是否可以打包
function stella_pack:CanPack(target)
    return self.inst:IsValid() and
        not self:HasPackage() and
        self:DefaultCanPackTest(target) and
        (not self.canpackfn or self.canpackfn(target, self.inst)) and
        not (target.components.container and target.components.container.openner) -- 目标容器未打开
end

-- 获取打包物品的显示名称
local function get_name(target)
    local name = target:GetDisplayName() or -- 获取显示名称
        (target.components.named and target.components.named.name)
    if not name or name == "MISSING NAME" then return "空的打包盒" end

    -- 添加形容词前缀
    local adj = target:GetAdjective()
    if adj then name = adj .. " " .. name end

    -- 如果是可堆叠物品，显示数量
    if target.components.stackable then
        local size = target.components.stackable:StackSize()
        if size > 1 then name = name .. " x" .. tostring(size) end
    end

    return name -- 返回最终名称
end

-- 打包目标物品
function stella_pack:Pack(target)
    local debugstring = target.entity:GetDebugString()
    local bank, build, anim = debugstring:match(
        "bank: (.+) build: (.+) anim: .+:(.+) Frame")

    if (not bank) or (bank:find("FROMNUM")) then bank = target.prefab end
    if (not build) or (build:find("FROMNUM")) then build = target.prefab end
    -- 处理皮肤物品的特殊情况
    if target.skinname and not Prefabs[target.prefab .. "_placer"] then
        local debuginst = SpawnPrefab(target.prefab)
        debugstring = debuginst.entity:GetDebugString()
        bank, build, anim = debugstring:match(
            "bank: (.+) build: (.+) anim: .+:(.+) Frame")
        debuginst:Remove()
    end

    -- 关闭目标的容器(如果打开)
    if target and target.components.container and target.components.container:IsOpen() then
        target.components.container:Close()
    end

    -- 保存打包数据
    self.item = {
        item = target:GetSaveRecord(),                  -- 物品保存记录
        irreplaceable = target:HasTag("irreplaceable"), -- 是否不可替代
        origin = TheWorld.meta.session_identifier,      -- 来源世界
        bank = bank or "",                              -- 动画bank
        build = build or "",                            -- 动画build
        anim = anim or "",                              -- 动画名称
        name = get_name(target)                         -- 显示名称
    }

    -- 同步给客户端
    self.inst.replica.stella_pack:SetPlacer(target.prefab, bank, build, anim)

    -- 处理传送门特殊情况
    if target.components.teleporter and target.components.teleporter.targetTeleporter then
        self.item.item2 = target.components.teleporter.targetTeleporter:GetSaveRecord()
        target.components.teleporter.targetTeleporter:Remove()
    end

    -- 设置打包工具的名称和描述
    if not self.inst.components.named then self.inst:AddComponent("named") end
    self.inst.components.named:SetName(self.item.name)
    self.inst.components.inspectable:SetDescription("这是" .. self.item.name)

    -- 移除原物品并标记为已打包
    target:Remove()
    self.inst:AddTag("pack_full")
    return true
end

-- 获取打包物品名称
function stella_pack:GetName() return self.item and self.item.name end

-- 解包物品
function stella_pack:Unpack(pos)
    inGamePlay = false -- 临时设置游戏状态为加载中

    if self.item and self.item.item then
        local v = self.item.item
        local item = SpawnSaveRecord(v) -- 从保存记录生成物品

        if item ~= nil and item:IsValid() then
            -- 设置物品位置
            if item.Physics ~= nil then
                item.Physics:Teleport(pos:Get())
            else
                item.Transform:SetPosition(pos:Get())
            end

            -- 如果是可拾取物品，触发掉落效果
            if item.components.inventoryitem ~= nil then
                item.components.inventoryitem:OnDropped(true, .5)
            end
        end

        -- 处理传送门特殊情况
        if self.item.item2 then
            local item2 = SpawnSaveRecord(self.item.item2)
            if item2 and item.components.teleporter and item2.components.teleporter then
                item2.components.teleporter:Target(item)
                item.components.teleporter:Target(item2)
            end
        end
    end

    inGamePlay = true -- 恢复游戏状态
end

-- 建筑解包(与普通解包相同)
function stella_pack:Unpackbuild(pos)
    self:Unpack(pos)
end

-- 保存数据
function stella_pack:OnSave()
    return self.item ~= nil and { item = self.item } or nil
end

-- 加载数据
function stella_pack:OnLoad(data)
    if data and data.item then
        self.item = data.item
        -- 恢复名称和描述
        if not self.inst.components.named then
            self.inst:AddComponent("named")
        end
        self.inst.components.named:SetName(self.item.name)
        self.inst.components.inspectable:SetDescription("这素" .. self.item.name)
        self.inst:AddTag("pack_full")
        -- 同步给客户端
        self.inst.replica.stella_pack:SetPlacer(self.item.item.prefab,
            self.item.bank, self.item.build,
            self.item.anim)
    end
end

return stella_pack
