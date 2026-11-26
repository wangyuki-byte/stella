local json=require("json")
local DATA=require("core_stella/data/personal_settings")
local M={profile={keys=DATA.Defaults("keys"),starting=DATA.Defaults("starting"),character=DATA.Defaults("character")},watchers={},actions={}}
local globals=rawget(_G,"GLOBAL") or _G
local names={"TAB","ENTER","ESCAPE","SPACE","BACKSPACE","LEFT","RIGHT","UP","DOWN","HOME","END","PAGEUP","PAGEDOWN","INSERT","DELETE","MINUS","EQUALS","LEFTBRACKET","RIGHTBRACKET","BACKSLASH","SEMICOLON","PERIOD","SLASH","TILDE","CAPSLOCK","PAUSE","PRINT","LALT","RALT","LCTRL","RCTRL","LSHIFT","RSHIFT","ALT","CTRL","SHIFT","KP_PERIOD","KP_DIVIDE","KP_MULTIPLY","KP_MINUS","KP_PLUS","KP_ENTER","KP_EQUALS"}
for i=0,9 do names[#names+1]=tostring(i);names[#names+1]="KP_"..i end
for i=1,24 do names[#names+1]="F"..i end
for i=65,90 do names[#names+1]=string.char(i) end
M.codes,M.tokens={},{}
for _,name in ipairs(names) do
    local token="KEY_"..name;local code=rawget(globals,token)
    if type(code)=="number" then M.codes[token]=code;M.tokens[code]=M.tokens[code] or token end
end
function M.Canonical(token)
    if token=="" then return "" end
    if type(token)~="string" then return nil end
    token=string.upper(token)
    if M.codes[token] then return token end
    if M.codes["KEY_"..token] then return "KEY_"..token end
    local code=tonumber(token:match("^KEYCODE_(%d+)$"))
    if code and code>0 and code<65536 then return M.tokens[code] or "KEYCODE_"..code end
    code=tonumber(token:match("^MOUSE_(%d+)$"))
    if code and (code==1002 or code==1005 or code==1006) then return "MOUSE_"..code end
end
function M.KeyCode(token)
    return M.codes[token] or type(token)=="string" and tonumber(token:match("^KEYCODE_(%d+)$")) or nil
end
function M.KeyLabel(token)
    if not token or token=="" then return "未绑定" end
    local labels={KEY_LEFTBRACKET="[",KEY_RIGHTBRACKET="]",KEY_ESCAPE="Esc",KEY_ALT="Alt",KEY_CTRL="Ctrl",KEY_SHIFT="Shift",KEY_SPACE="空格",KEY_BACKSPACE="退格",MOUSE_1002="鼠标中键",MOUSE_1005="鼠标侧键4",MOUSE_1006="鼠标侧键5"}
    return labels[token] or token:gsub("^KEY_",""):gsub("^KEYCODE_","键码 ")
end
function M.GetKey(id) return M.profile.keys[id] end
function M.IsKey(id,key) return M.KeyCode(M.GetKey(id))==key end
function M.IsDown(id)
    local token=M.GetKey(id)
    if not token or token=="" or not TheInput then return false end
    local mouse=tonumber(token:match("^MOUSE_(%d+)$"))
    return mouse and TheInput:IsMouseDown(mouse) or (not mouse and M.KeyCode(token) and TheInput:IsKeyDown(M.KeyCode(token))) or false
end
local function notify()
    for callback in pairs(M.watchers) do callback() end
end
function M.Watch(callback)
    M.watchers[callback]=true
    return function() M.watchers[callback]=nil end
end
local function userid()
    if not TheNet or TheNet:IsDedicated() then return nil end
    local id=TheNet:GetUserID()
    return type(id)=="string" and id~="" and id or nil
end
function M.RefreshStartingDisplay()
    if TUNING.GAMEMODE_STARTING_ITEMS and TUNING.GAMEMODE_STARTING_ITEMS.DEFAULT then
        TUNING.GAMEMODE_STARTING_ITEMS.DEFAULT.STELLA=DATA.StartingItems(M.profile.starting)
    end
end
function M.Load(callback)
    M.InstallInput()
    local id=userid()
    if not id then return false end
    if M.userid~=id then
        M.userid=id;M.loaded=false;M.loading=false;M.callbacks={}
        M.profile={keys=DATA.Defaults("keys"),starting=DATA.Defaults("starting"),character=DATA.Defaults("character")}
    end
    if M.loaded then if callback then callback() end;return true end
    if callback then M.callbacks[#M.callbacks+1]=callback end
    if M.loading then return false end
    M.loading=true
    TheSim:GetPersistentString("stella_personal_settings_"..id,function(success,encoded)
        if M.userid~=id then return end
        if success and type(encoded)=="string" and #encoded<=12000 then
            local ok,saved=pcall(json.decode,encoded)
            if ok and type(saved)=="table" then
                M.profile.starting=DATA.Validate("starting",saved.starting) or DATA.Defaults("starting")
                M.profile.character=DATA.Validate("character",saved.character) or DATA.Defaults("character")
                local used={}
                if type(saved.keys)=="table" then
                    for _,def in ipairs(DATA.keys) do
                        local token=M.Canonical(saved.keys[def.id])
                        if token and (token=="" or not used[token]) then M.profile.keys[def.id]=token;used[token]=true
                        else M.profile.keys[def.id]="" end
                    end
                    for _,def in ipairs(DATA.keys) do
                        if saved.keys[def.id]==nil and not used[def.default] then M.profile.keys[def.id]=def.default;used[def.default]=true end
                    end
                end
            end
        end
        M.loaded=true;M.loading=false;M.RefreshStartingDisplay();notify()
        local callbacks=M.callbacks;M.callbacks={}
        for _,fn in ipairs(callbacks) do fn() end
    end)
    return false
end
function M.Save()
    if not M.loaded or M.userid~=userid() then return false end
    TheSim:SetPersistentString("stella_personal_settings_"..M.userid,json.encode(M.profile),false)
    M.RefreshStartingDisplay();notify();return true
end
function M.SetKey(id,token)
    if not M.loaded then return false,"设置尚未载入。" end
    if not DATA.keys_by_id[id] then return false,"未知操作。" end
    token=M.Canonical(token)
    if token==nil then return false,"此按键不能绑定。" end
    if token~="" then
        for _,def in ipairs(DATA.keys) do
            if def.id~=id and M.profile.keys[def.id]==token then return false,"已被「"..def.name.."」使用。" end
        end
    end
    M.profile.keys[id]=token;M.Save();return true,"按键已保存到本机。"
end
function M.ResetKeys()
    if not M.loaded then return false end
    M.profile.keys=DATA.Defaults("keys");return M.Save()
end
function M.Set(kind,id,value)
    if not M.loaded or not DATA.ValidValue(kind,id,value) then return false end
    M.profile[kind][id]=value;M.Save()
    if kind=="character" then M.Sync() end
    return true
end
function M.Reset(kind)
    if not M.loaded or (kind~="character" and kind~="starting") then return false end
    M.profile[kind]=DATA.Defaults(kind);M.Save()
    if kind=="character" then M.Sync() end
    return true
end
function M.Sync()
    local player=ThePlayer
    if not M.loaded or not player or not player:IsValid() or not player:HasTag("stella") then return false end
    if M.syncowner~=player then
        if M.synctask then M.synctask:Cancel();M.synctask=nil end
        M.syncowner=player
        player:ListenForEvent("onremove",function()
            if M.syncowner==player then M.syncowner=nil;M.synctask=nil end
        end)
    end
    if M.synctask then return true end
    M.synctask=player:DoStaticTaskInTime(.15,function()
        M.synctask=nil
        if player==ThePlayer and player:IsValid() and M.userid==userid() then
            require("core_stella/book_rpc").Send("stella_personalsettings","profile",json.encode({starting=M.profile.starting,character=M.profile.character}))
        end
    end)
    return true
end
function M.Accept(character,message)
    local values=DATA.Validate("character",character)
    if values and ThePlayer then
        ThePlayer._stella_personalsettings=values
        ThePlayer:PushEvent("stella_personalsettings_dirty")
        ThePlayer:PushEvent("refreshcrafting")
    end
    M.message=message;notify()
end
function M.RegisterAction(id,fn)
    assert(DATA.keys_by_id[id],id);M.actions[id]=fn;M.InstallInput();M.Load()
end
function M.BeginCapture(callback) M.capture=callback end
function M.CancelCapture() M.capture=nil end
function M.IsCapturing() return M.capture~=nil end
function M.BlocksControls()
    return M.capture~=nil or (M.capture_block_until and GetStaticTime()<M.capture_block_until) or false
end
function M.HandleInput(token,down)
    if M.capture then
        if down then
            local callback=M.capture;M.capture=nil;M.swallow=token
            M.capture_block_until=GetStaticTime()+.15
            if token=="KEY_ESCAPE" then callback(nil)
            elseif token=="KEY_BACKSPACE" then callback("")
            else callback(token) end
        end
        return
    end
    if M.swallow==token then
        M.capture_block_until=GetStaticTime()+.15
        if not down then M.swallow=nil end
        return
    end
    local screen=TheFrontEnd and TheFrontEnd:GetActiveScreen()
    local player=ThePlayer
    if not screen or screen.name~="HUD" or (screen.IsEditing and screen:IsEditing())
        or not player or not player:IsValid() then return end
    for _,def in ipairs(DATA.keys) do
        if def.trigger~="hold" and def.trigger~="screen" and M.profile.keys[def.id]==token
            and down==(def.trigger=="down") then
            local action=M.actions[def.id];if action then action(player) end
            return
        end
    end
end
function M.InstallInput()
    if M.installed or not TheNet or TheNet:IsDedicated() or not TheInput then return end
    M.installed=true
    TheInput:AddKeyHandler(function(key,down)
        M.HandleInput(M.tokens[key] or ("KEYCODE_"..tostring(key)),down)
    end)
    TheInput:AddMouseButtonHandler(function(button,down)
        if button==1002 or button==1005 or button==1006 then M.HandleInput("MOUSE_"..button,down) end
    end)
end
return M
