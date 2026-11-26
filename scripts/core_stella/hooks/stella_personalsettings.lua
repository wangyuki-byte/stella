local DATA=require("core_stella/data/personal_settings")
local Client=require("core_stella/personal_settings")
local json=require("json")
local BookRPC=require("core_stella/book_rpc")

AddModRPCHandler("stella_personalsettings","profile",BookRPC.Register("stella_personalsettings","profile",function(player,encoded)
    if not player or not player:IsValid() or player.prefab~="stella" or type(encoded)~="string" or #encoded>4096 then return end
    local component=player.components.stella_personalsettings
    if not component then return end
    local now=GetStaticTime()
    if component.last_request and now-component.last_request<.1 then return end
    component.last_request=now
    local ok,profile=pcall(json.decode,encoded)
    if ok then component:ReceiveProfile(profile) end
end))
AddClientModRPCHandler("stella_personalsettings","request",function()
    Client.Load(function() Client.Sync() end)
end)
AddClientModRPCHandler("stella_personalsettings","state",function(encoded,message)
    if type(encoded)~="string" or #encoded>4096 then return end
    local ok,values=pcall(json.decode,encoded)
    if ok then Client.Accept(values,message) end
end)

local function RecipeOptions(builder)
    local oldknows=builder.KnowsRecipe
    builder.KnowsRecipe=function(self,recipe,...)
        if DATA.AllowsRecipe(self.inst,recipe) then return true end
        return oldknows(self,recipe,...)
    end
    local oldlearn=builder.CanLearn
    builder.CanLearn=function(self,recipe,...)
        if DATA.AllowsRecipe(self.inst,recipe) then return true end
        return oldlearn(self,recipe,...)
    end
end
AddComponentPostInit("builder",RecipeOptions)
AddClassPostConstruct("components/builder_replica",RecipeOptions)

AddPrefabPostInit("stella",function(inst)
    for _,method in ipairs({"IsFreezing","IsOverheating"}) do
        local old=inst[method]
        inst[method]=function(player,...)
            if DATA.Get(player,"temp") then return false end
            return old(player,...)
        end
    end
    for _,method in ipairs({"IsFreezingEffectBlocked","IsOverheatingEffectBlocked"}) do
        local old=inst[method]
        inst[method]=function(player,...)
            return DATA.Get(player,"temp") or (old and old(player,...)) or false
        end
    end
    inst:ListenForEvent("stella_personalsettings_dirty",function(player)
        player:PushEvent("updateiceover");player:PushEvent("updateheatover")
    end)
    if TheWorld.ismastersim then
        local health=inst.components.health
        local olddelta=health.DoDelta
        health.DoDelta=function(self,amount,overtime,cause,...)
            if amount<0 and (cause=="cold" or cause=="hot") and DATA.Get(inst,"temp") then return 0 end
            return olddelta(self,amount,overtime,cause,...)
        end
    end
    if not TheNet:IsDedicated() then
        inst:ListenForEvent("playeractivated",function(player)
            if player==ThePlayer then Client.Load(function() Client.Sync() end) end
        end)
    end
end)

if not TheNet:IsDedicated() then
    local Templates=require("widgets/redux/templates")
    local old=Templates.MakeStartingInventoryWidget
    Templates.MakeStartingInventoryWidget=function(character,...)
        Client.RefreshStartingDisplay()
        local root=old(character,...)
        local change=root.ChangeCharacter
        root.ChangeCharacter=function(self,value)
            self._stella_character=value
            return change(self,value)
        end
        root._stella_character=character
        local function refresh()
            if root.inst:IsValid() and type(root._stella_character)=="string" and string.lower(root._stella_character)=="stella" then
                root:ChangeCharacter("stella")
            end
        end
        local unwatch=Client.Watch(refresh)
        root.inst:ListenForEvent("onremove",unwatch)
        Client.Load(refresh)
        return root
    end
    AddClassPostConstruct("widgets/redux/loadoutselect",function() Client.Load() end)
    Client.Load()
end
