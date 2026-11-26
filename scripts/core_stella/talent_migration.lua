-- 仅处理已删除物品的旧存档，不注册旧 prefab 或恢复仓储功能。
local M={}
function M.Record(saved)
    if type(saved)~="table" then return saved end
    if saved.prefab~="stella_star_vault" and saved.prefab~="stella_annihilation_prism"
        and saved.prefab~="stella_gem2" then return saved end
    local result={}
    for k,v in pairs(saved) do result[k]=v end
    result.skinname,result.skin_id,result.alt_skin_ids=nil,nil,nil
    result.data={inventoryitem=saved.data and saved.data.inventoryitem}
    if saved.prefab=="stella_star_vault" then
        local items={}
        local slots=saved.data and saved.data.container and saved.data.container.items or {}
        local keys={}
        for slot in pairs(slots) do keys[#keys+1]=slot end
        table.sort(keys)
        for _,slot in ipairs(keys) do items[#items+1]=M.Record(slots[slot]) end
        result.prefab="bundle"
        result.data.unwrappable={items=items}
    else
        result.prefab="stella_kuorong"
        result.data.stackable=saved.data and saved.data.stackable
    end
    return result
end

function M.SplitLegacyStack(stack)
    local inst=stack.inst
    if not inst:IsValid() then return end
    local inv=inst.components.inventoryitem
    local owner=inv and inv:GetGrandOwner()
    local pos=(owner and owner:IsValid() and owner or inst):GetPosition()
    while inst:IsValid() and stack:StackSize()>stack.maxsize do
        local item=stack:Get(stack.maxsize)
        if not item then break end
        item.Transform:SetPosition(pos:Get())
        if owner and owner:IsValid() and owner.components.inventory then
            owner.components.inventory:GiveItem(item,nil,pos)
        elseif item.components.inventoryitem then
            item.components.inventoryitem:OnDropped(true)
        end
    end
end
return M
