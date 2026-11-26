local json = require("json")
local BookRPC = {}
local handlers, pending = {}, {}
local sequence = 0

function BookRPC.Register(namespace, name, fn)
    handlers[namespace] = handlers[namespace] or {}
    handlers[namespace][name] = fn
    return fn
end

local function Refresh(player)
    local journal = player.components.stella_journal
    if journal then journal:Sync() end
    player:PushEvent("stella_book_action")
end

function BookRPC.Acknowledge(token, accepted)
    local request = pending[token]
    if not request then return end
    pending[token] = nil
    if request.timeout then request.timeout:Cancel() end
    if request.screen and not request.screen._closed then
        request.screen:FinishBookRequest(token, accepted == false and "请求未完成，请稍后重试。" or nil)
    end
end

function BookRPC.Detach(screen)
    local tokens = {}
    for token, request in pairs(pending) do
        if request.screen == screen then tokens[#tokens + 1] = token end
    end
    for _, token in ipairs(tokens) do BookRPC.Acknowledge(token, false) end
end

function BookRPC.Send(namespace, name, ...)
    local player = ThePlayer
    if not player or not player:IsValid() then return false end
    local handler = handlers[namespace] and handlers[namespace][name]
    if TheWorld and TheWorld.ismastersim and handler then
        local result = handler(player, ...)
        Refresh(player)
        return result
    end
    local args = { n = select("#", ...), values = { ... } }
    local encoded = json.encode(args)
    if args.n > 8 or #encoded > 8192 then return false end
    sequence = sequence + 1
    local token = tostring(player.GUID) .. ":" .. tostring(GetStaticTime()) .. ":" .. tostring(sequence)
    local screen = player.HUD and player.HUD.stella_wiki
    if screen and not screen._closed then screen:BeginBookRequest(token) else screen = nil end
    local request = { screen = screen }
    pending[token] = request
    request.timeout = player:DoStaticTaskInTime(8, function() BookRPC.Acknowledge(token, false) end)
    SendModRPCToServer(GetModRPC("stella_book", "request"), namespace, name, token, encoded)
    return true
end

function BookRPC.HandleRequest(player, namespace, name, token, encoded)
    if not player or not player:IsValid() or not player:HasTag("stella") or not player.userid then return end
    if type(namespace) ~= "string" or #namespace > 48 or type(name) ~= "string" or #name > 48
        or type(token) ~= "string" or #token > 96 or type(encoded) ~= "string" or #encoded > 8192 then return end
    local handler = handlers[namespace] and handlers[namespace][name]
    local ok, args = pcall(json.decode, encoded)
    local valid = handler and ok and type(args) == "table" and type(args.values) == "table"
        and type(args.n) == "number" and args.n >= 0 and args.n <= 8 and args.n == math.floor(args.n)
    if valid then
        for i = 1, args.n do
            local value = args.values[i]
            local kind = type(value)
            if kind ~= "nil" and kind ~= "boolean" and kind ~= "string" and kind ~= "number"
                or kind == "number" and (value ~= value or math.abs(value) == math.huge) then valid = false; break end
        end
    end
    if valid then
        local seen = player._stella_book_requests
        if not seen then seen = { order = {}, tokens = {} }; player._stella_book_requests = seen end
        if not seen.tokens[token] then
            seen.tokens[token] = true
            seen.order[#seen.order + 1] = token
            if #seen.order > 32 then seen.tokens[table.remove(seen.order, 1)] = nil end
            handler(player, unpack(args.values, 1, args.n))
            Refresh(player)
        end
    end
    SendModRPCToClient(GetClientModRPC("stella_book", "ack"), player.userid, token, valid == true)
end

return BookRPC
