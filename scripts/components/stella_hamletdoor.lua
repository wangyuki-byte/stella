local function OnRemove(inst)
    if inst.components.stella_HamletDoor.centerPos then
        TheWorld.components.interiorspawner:OnHouseDestroy(inst, nil, true)
    end
end

local function OnDoorChange(self, centerPos)
    if centerPos then
        if not self.inst:HasTag("hamlet_door") then
            self.inst:AddTag("hamlet_door")
        end
    else
        self.inst:RemoveTag("hamlet_door")
    end
end

---室内数据
local stella_HamletDoor = Class(function(self, inst)
    self.inst = inst

    self.centerPos = nil --室内中心位置

    -- 这里只写移除事件，锤毁不是监听事件，在预制体里单独处理
    self.inst:ListenForEvent("onremove", OnRemove)
end, nil, {
    centerPos = OnDoorChange
})

function stella_HamletDoor:SetCenterPos(pos)
    self.centerPos = pos
end

function stella_HamletDoor:OnSave()
    -- 不要把 Vector3 类实例（带元表）直接写进存档，只存 x/z 数值
    local cp = self.centerPos
    return {
        cx = cp and cp.x or nil,
        cz = cp and cp.z or nil,
        hamlet_door = self.inst:HasTag("hamlet_door") or nil
    }
end

function stella_HamletDoor:OnLoad(data)
    if not data then return end

    if data.cx ~= nil then
        self.centerPos = Vector3(data.cx, 0, data.cz)
    elseif data.centerPos ~= nil then
        -- 兼容旧存档（旧版本直接存了 Vector3/坐标表）
        self.centerPos = Vector3(data.centerPos.x, 0, data.centerPos.z)
    end
    if data.hamlet_door then
        self.inst:AddTag("hamlet_door")
    end
end

return stella_HamletDoor
