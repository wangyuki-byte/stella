-- 仅保存在本机的任务栏显示偏好，不依赖服务器任务快照或书本浏览位置。
local json = require("json")
local KEY = "stella_journal_hud_v1"
local M = {}
local visible, requested, changed = false, false, false
local listeners = {}

local function Notify()
    for callback in pairs(listeners) do callback(visible) end
end

local function Load()
    if requested then return end
    requested = true
    TheSim:GetPersistentString(KEY, function(success, raw)
        if changed or not success or type(raw) ~= "string" or raw == "" then return end
        local ok, saved = pcall(json.decode, raw)
        if ok and type(saved) == "table" and type(saved.tracker_visible) == "boolean" then
            visible = saved.tracker_visible
            Notify()
        end
    end)
end

function M.IsTrackerVisible()
    return visible
end

function M.SetTrackerVisible(value)
    visible, changed = value == true, true
    TheSim:SetPersistentString(KEY, json.encode({ tracker_visible = visible }), false)
    Notify()
end

function M.Watch(callback)
    listeners[callback] = true
    callback(visible)
    Load()
    return function() listeners[callback] = nil end
end

return M
