local stella_item_receiver = Class(function(self, inst)
    inst:AddTag("stella_item_receiver")
    self.inst = inst
    self.receiverd_prefab = {}
    self.receiverd_num = {}
    self.receiverd_fn = {}
end)

function stella_item_receiver:AddItemTrigger(prefab, fn, maxnum, per_require_num)
    self.receiverd_fn[prefab] = fn
    self.receiverd_prefab[prefab] = { maxnum = maxnum, per_require_num = per_require_num }
    self.receiverd_num[prefab] = 0
end

function stella_item_receiver:CanReceiveItem_client(item)
    local prefab = item.prefab
    if self.receiverd_prefab[prefab] then
        return true
    end
end

function stella_item_receiver:CanReceiveItem(item)
    local prefab = item.prefab
    if self.receiverd_prefab[prefab]
        and (self.receiverd_num[prefab] < self.receiverd_prefab[prefab].maxnum or self.receiverd_prefab[prefab].maxnum == -1)
        and (not self.receiverd_prefab[prefab].per_require_num
            or item.components.stackable and item.components.stackable:StackSize() >= self.receiverd_prefab[prefab].per_require_num)
    then
        return true
    end
end

function stella_item_receiver:ConsumeReceiveItem(item)
    local prefab = item.prefab
    local per_require_num = self.receiverd_prefab[prefab].per_require_num
    if item.components.stackable then
        if per_require_num then
            item.components.stackable:Get(per_require_num):Remove()
        else
            item.components.stackable:Get():Remove()
        end
    else
        item:Remove()
    end
end

function stella_item_receiver:ReceiveItem(item)
    local prefab = item.prefab
    if self:CanReceiveItem(item) then
        self.receiverd_num[prefab] = (self.receiverd_num[prefab] or 0) + 1
        if self.receiverd_fn[prefab] then
            self.receiverd_fn[prefab](self.inst, item, self.receiverd_num[prefab], prefab)
        end
        self:ConsumeReceiveItem(item)
        return true
    end
end

function stella_item_receiver:OnSave()
    return {
        receiverd_num = self.receiverd_num,
    }
end

function stella_item_receiver:OnLoad(data)
    if data and data.receiverd_num then
        for k, num in pairs(data.receiverd_num) do
            if self.receiverd_num[k] then
                self.receiverd_num[k] = num
            end
            if self.receiverd_fn[k] and num ~= 0 then
                for i = 1, num do
                    self.receiverd_fn[k](self.inst, nil, i, k)
                end
            end
        end
    end
end

return stella_item_receiver
