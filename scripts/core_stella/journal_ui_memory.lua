-- 本地客户端的书本浏览位置；与服务器任务进度分开保存。
local json = require("json")
local KEY = "stella_book_ui_state_v1"
local M = {}
local memory, ready, requested, changed = {}, false, false, false
local callbacks = {}

local function copy(value)
    local ok, result = pcall(json.decode, json.encode(value))
    return ok and type(result) == "table" and result or {}
end

function M.Load(callback)
    if ready then if callback then callback(copy(memory)) end; return end
    if callback then callbacks[#callbacks + 1] = callback end
    if requested then return end
    requested = true
    TheSim:GetPersistentString(KEY, function(success, raw)
        if not changed and success and type(raw) == "string" and raw ~= "" then
            local ok, value = pcall(json.decode, raw)
            if ok and type(value) == "table" then memory = value end
        end
        ready = true
        local waiting = callbacks
        callbacks = {}
        for _, fn in ipairs(waiting) do fn(copy(memory)) end
    end)
end

function M.Save(state)
    memory, changed, ready = copy(state), true, true
    TheSim:SetPersistentString(KEY, json.encode(memory), false)
end

return M
