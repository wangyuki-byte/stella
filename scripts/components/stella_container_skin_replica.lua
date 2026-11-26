---@class replica_components
---@field stella_container_skin replica_stella_container_skin

---@class replica_stella_container_skin
---@field inst ent
---@field skin netvar
local stella_container_skin = Class(

---@param self replica_stella_container_skin
---@param inst ent
    function(self, inst)
        self.inst = inst
        self.skin = net_string(inst.GUID, "stella_container_skin.skin", 'stella_container_skin_skin_change')
    end)


function stella_container_skin:SetSkinName(skin)
    self.skin:set(skin)
end

function stella_container_skin:GetSkinName()
    return self.skin:value()
end

return stella_container_skin
