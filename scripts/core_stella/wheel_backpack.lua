local WheelBackpack = {}

local function IsStellaWheel(owner, invobject)
    return invobject ~= nil and ((invobject == owner and owner:HasTag("stella"))
        or (type(invobject.prefab) == "string" and invobject.prefab:sub(1, 7) == "stella_"))
end

local function CanKeep(owner, container)
    if not owner:IsValid() or owner:HasTag("playerghost") or owner:HasTag("corpse")
        or not container:IsValid() then return false end
    local health = owner.replica.health
    if health and health:IsDead() then return false end
    local inventory = owner.replica.inventory
    local replica = container.replica.container
    if inventory == nil or replica == nil or not replica:IsOpenedBy(owner) then return false end
    for _, equipped in pairs(inventory:GetEquips()) do
        if equipped == container then return true end
    end
    return false
end

local function Pack(...)
    return { n = select("#", ...), ... }
end

function WheelBackpack.WrapOpen(open)
    return function(hud, invobject, ...)
        local owner = hud.owner
        if owner == nil or not IsStellaWheel(owner, invobject) then return open(hud, invobject, ...) end
        local protected = {}
        for container, widget in pairs(hud.controls.containers) do
            if container:HasTag("backpack") and widget.container == container and widget.isopen
                and widget:GetParent() == hud.controls.containerroot and CanKeep(owner, container) then
                local close = widget.Close
                protected[#protected + 1] = { widget = widget, close = close, container = container }
                -- Custom backpack types share the chest root, but wheel opening must not close their UI.
                widget.Close = function(self, ...)
                    if self.container ~= container or not CanKeep(owner, container) then
                        return close(self, ...)
                    end
                end
            end
        end
        local result = Pack(pcall(open, hud, invobject, ...))
        for _, record in ipairs(protected) do
            local widget = record.widget
            widget.Close = record.close
            if widget.isopen and widget.container == record.container and not CanKeep(owner, record.container) then
                widget:Close()
            end
        end
        if not result[1] then error(result[2], 0) end
        return unpack(result, 2, result.n)
    end
end

return WheelBackpack
