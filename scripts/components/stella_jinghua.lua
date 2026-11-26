---@class components
---@field stella_jinghua component_stella_jinghua

local function on_val(self, value)
    self.inst.replica.stella_jinghua:SetVal(value)
end

---@class component_stella_jinghua
---@field inst ent
local stella_jinghua = Class(
    function(self, inst)
        self.inst = inst
        self.val = 1
        self.max_val = 3
        self.task = inst:DoPeriodicTask(60, function() self:GainJinghua() end)
    end,
    nil,
    { val = on_val, }
)

function stella_jinghua:GainJinghua()
    if self.val < self.max_val then
        self.val = self.val + 1
    end
end

function stella_jinghua:HasJinghua()
    return self.val > 0
end

function stella_jinghua:Harvest(doer)
    if self.val > 0 and doer and doer.components and doer.components.inventory then
        for i = 1, self.val do
            local loot = SpawnPrefab("stella_jinghua")
            if loot then
                doer.components.inventory:GiveItem(loot)
            end
        end
        self.val = 0
        return true
    end
    return false
end

function stella_jinghua:OnSave()
    return {
        val = self.val
    }
end

function stella_jinghua:OnLoad(data)
    self.val = data and data.val or 0
end

return stella_jinghua
