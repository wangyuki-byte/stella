---@class components
---@field stella_container_skin component_stella_container_skin

local function on_skin(self, value)
    self.inst.replica.stella_container_skin:SetSkinName(value)
end

---@class component_stella_container_skin: component_base
---@field inst ent
---@field skin string #皮肤名字
local stella_container_skin = Class(

---@param self component_stella_container_skin
---@param inst ent
    function(self, inst)
        self.inst = inst
        self.skin = 'normal'
    end,
    nil,
    {
        skin = on_skin
    })

function stella_container_skin:OnSave()
    return {
        skin = self.skin
    }
end

function stella_container_skin:OnLoad(data)
    self.skin = data.skin
end

---设置皮肤名字
---@param skin string 皮肤名字
function stella_container_skin:SetSkinName(skin)
    self.skin = skin
end

return stella_container_skin
