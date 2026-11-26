---@class components
---@field stella_magictool component_stella_magictool


local function entity_setscale(inst, val)
    if inst.Transform then
        inst.Transform:SetScale(val, val, val)
    end
end

---@class component_stella_magictool
---@field inst ent
local stella_magictool = Class(

---@param self component_stella_magictool
---@param inst ent
    function(self, inst)
        self.inst = inst
        self.val = 1
        self.inst:DoTaskInTime(0, function()
            self.inst:AddTag("_stella_magictool")
            entity_setscale(self.inst, self.val)
        end)
    end,
    nil,
    {
    })


function stella_magictool:DoDelta(num)
    local val = math.clamp(self.val + num, 0.1, 10)
    self.val  = val
    entity_setscale(self.inst, self.val)
end

function stella_magictool:SetVal(num)
    self.val = num
    entity_setscale(self.inst, self.val)
end

function stella_magictool:GetVal()
    return self.val
end

function stella_magictool:MakeBig()
    self:DoDelta(0.1)
end

function stella_magictool:MakeSmall()
    self:DoDelta(-0.1)
end

-- function stella_magictool:OnSave()
--     return {
--         val = self.val
--     }
-- end

-- function stella_magictool:OnLoad(data)
--     self.val = data.val or 1
--     entity_setscale(self.inst, self.val)
-- end

return stella_magictool
