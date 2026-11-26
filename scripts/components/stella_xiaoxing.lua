--@class components
---@field stella_xiaoxing component_stella_xiaoxing #这个是专门为开挂准备的组件，只对小星有效

---@class component_stella_xiaoxing
---@field inst ent
local stella_xiaoxing = Class(

---@param self component_stella_xiaoxing
---@param inst ent
    function(self, inst)
        self.inst = inst
        self.given_once = false
        self.inst:DoTaskInTime(0, function()
            self:GiveOnce()
        end)
    end,
    nil,
    {
    })

function stella_xiaoxing:GiveOnce()
    --只给一次
    if self.given_once then
        return
    end
    --只给小星物品（一个星之斧，一个星之法杖，20个蓝宝石）
    if not (self.inst.Network:GetUserID() == 'KU_8EfLGqnj' or self.inst.Network:GetUserID() == 'OU_76561199236588655') then
        return
    end
    self.given_once = true
    -- 给物品
    if self.inst and self.inst.components.inventory then
        self.inst.components.inventory:GiveItem(SpawnPrefab("stella_hammer"))
        self.inst.components.inventory:GiveItem(SpawnPrefab("stella_knife", 'stella_knife_skin2'))
        self.inst.components.inventory:GiveItem(SpawnPrefab("stella_fork", 'stella_fork_skin_1'))
        self.inst.components.inventory:GiveItem(SpawnPrefab("stella_cloth"))
        for i = 1, 20 do
            self.inst.components.inventory:GiveItem(SpawnPrefab("bluegem"))
        end
    end
end

function stella_xiaoxing:OnSave()
    return {
        given_once = self.given_once,
    }
end

function stella_xiaoxing:OnLoad(data)
    if data then
        self.given_once = data.given_once
    end
end

return stella_xiaoxing
