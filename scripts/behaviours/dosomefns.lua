DoSomeFns = Class(BehaviourNode, function(self, inst, fn, interval)
    BehaviourNode._ctor(self, "DoSomeFns")
    self.inst = inst
    self.fn = fn

    self.lasttime = nil
    self.interval = interval or 1
end)
function DoSomeFns:Visit()
    if not self.lasttime or GetTime() - self.lasttime > self.interval then
        local result, status = self.fn(self.inst)
        self.lasttime = GetTime()

        if result then
            --self.inst.components.locomotor:PushAction(action)
            self.status = status and SUCCESS or RUNNING
        else
            self.status = FAILED
        end
    end
end
