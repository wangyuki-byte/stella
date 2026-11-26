-- 这个组件是为hook event服务的,不要看我

---@class components
---@field event_trigger_stella component_event_trigger_stella

local function on_event_name(self, value)
    self.inst.replica.event_trigger_stella:SetEventName(value)
end

local function on_type(self, value)
    self.inst.replica.event_trigger_stella:SetType(value)
end

local function on_trigger(self, value)
    self.inst.replica.event_trigger_stella:Trigger(value)
end

-- local function on_val(self, value)
    -- self.inst.replica.event_trigger_stella:SetVal(value)
-- end

---@class component_event_trigger_stella
---@field inst ent
---@field trigger boolean
---@field event_name string
---@field type string
local event_trigger_stella = Class(
---@param self component_event_trigger_stella
---@param inst ent
function(self, inst)
    self.inst = inst
    -- self.val = 0
    self.trigger = true
    self.event_name = ''
    self.type = ''
end,
nil,
{
    -- val = on_val,
    event_name = on_event_name,
    type = on_type,
    trigger = on_trigger,
})

---comment
---@param event eventID
---@param type string
function event_trigger_stella:Push(event,type)
    self.event_name = event
    self.type = type
    self.trigger = not self.trigger
end

return event_trigger_stella