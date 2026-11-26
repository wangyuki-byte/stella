local NativeStartCooking = require("components/stewer").StartCooking
local AutoCook = {}

local function IsCook(player)
    return player ~= nil and player:IsValid() and player:HasTag("player")
        and not player:HasTag("playerghost") and player.components.health ~= nil
        and not player.components.health:IsDead() and player.components.inventory ~= nil
end

function AutoCook.Remember(pot, player)
    if IsCook(player) and type(player.userid) == "string" then
        pot._stella_autocook_userid = player.userid
    end
end

function AutoCook.Attach(pot, player)
    AutoCook.Remember(pot, player)
    if pot._stella_autocook_attached then return end
    pot._stella_autocook_attached = true
    pot:ListenForEvent("onbuilt", function(inst, data) AutoCook.Remember(inst, data and data.builder) end)
    pot:ListenForEvent("onopen", function(inst, data) AutoCook.Remember(inst, data and data.doer) end)
    local save, load = pot.OnSave, pot.OnLoad
    pot.OnSave = function(inst, data, ...)
        data.stella_autocook_userid = inst._stella_autocook_userid
        if save then return save(inst, data, ...) end
    end
    pot.OnLoad = function(inst, data, ...)
        if data and type(data.stella_autocook_userid) == "string" then
            inst._stella_autocook_userid = data.stella_autocook_userid
        end
        if load then return load(inst, data, ...) end
    end
end

function AutoCook.Start(pot)
    local stewer = pot.components.stewer
    if pot:HasTag("burnt") or stewer == nil or stewer:IsCooking() or stewer:IsDone() or not stewer:CanCook() then
        return false
    end
    for _, player in ipairs(AllPlayers) do
        if player.userid == pot._stella_autocook_userid and IsCook(player) then
            stewer:StartCooking(player)
            return stewer:IsCooking()
        end
    end
    -- Autonomous batches skip player-only instance hooks, but use the live vanilla cooking state machine.
    NativeStartCooking(stewer, nil)
    return stewer:IsCooking()
end

local function Pack(...)
    return { n = select("#", ...), ... }
end

function AutoCook.WrapPlayerCooking(start)
    return function(stewer, doer, ...)
        if doer == nil then return NativeStartCooking(stewer, nil) end
        if stewer.inst._stella_autocook_attached then AutoCook.Remember(stewer.inst, doer) end
        local multiplier = stewer.cooktimemult
        if doer:HasTag("stella") then stewer.cooktimemult = multiplier / 5 end
        local result = Pack(pcall(start, stewer, doer, ...))
        stewer.cooktimemult = multiplier
        if not result[1] then error(result[2], 0) end
        return unpack(result, 2, result.n)
    end
end

return AutoCook
