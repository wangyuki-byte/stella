---@class replica_components
---@field event_trigger_stella replica_event_trigger_stella

---@class replica_event_trigger_stella
---@field inst ent
---@field event_name netvar
---@field type netvar
---@field trigger netvar
local event_trigger_stella = Class(
---@param self replica_event_trigger_stella
---@param inst ent
function(self, inst)
    self.inst = inst
    self.event_name = net_string(inst.GUID, "event_trigger_stella.event_name")
    self.type = net_string(inst.GUID, "event_trigger_stella.type")
    self.trigger = net_bool(inst.GUID, "event_trigger_stella.trigger",'event_trigger_stella_triggered')
end)

function event_trigger_stella:SetEventName(event_name)
    self.event_name:set(event_name)
end

function event_trigger_stella:GetEventName()
    return self.event_name:value()
end

function event_trigger_stella:SetType(type)
    self.type:set(type)
end

function event_trigger_stella:GetType()
    return self.type:value()
end

function event_trigger_stella:Trigger(value)
    return self.trigger:set(value)
end

return event_trigger_stella