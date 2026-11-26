local Personal=require("core_stella/personal_settings")
local API={}
function API:ApplyKey(data)
    for _,definition in ipairs(data) do
        local v=definition
        local full_id=string.upper(v.namespace)..string.upper(v.skillid)
        local skill_name=v.namespace.."_"..v.skillid
        local flag="using_"..skill_name
        if v.fn then
            if v.skill_template_type=="none" then
                AddModRPCHandler(v.namespace,full_id,v.fn)
            elseif v.skill_template_type=="active_with_builtinCD" then
                local config=v.skill_template_active_with_builtinCD
                AddModRPCHandler(v.namespace,full_id,function(player,...)
                    if player[flag] then
                        player[flag]=false
                        if config.fn_when_skill_deactivated then config.fn_when_skill_deactivated(player) end
                        if config.cd and not player["taskintime_cancel_skill_cd_"..skill_name] then
                            player["taskintime_cancel_skill_cd_"..skill_name]=player:DoTaskInTime(config.cd,function()
                                if config.fn_when_cooldown then config.fn_when_cooldown(player) end
                                player["taskintime_cancel_skill_cd_"..skill_name]=nil
                            end)
                        end
                    elseif not player["taskintime_cancel_skill_cd_"..skill_name] then
                        player[flag]=true;v.fn(player,...)
                    end
                end)
            elseif v.skill_template_type=="normal_with_CD" then
                local config=v.skill_template_normal_with_CD
                AddModRPCHandler(v.namespace,full_id,function(player,...)
                    if player["taskintime_cancel_skill_cd_"..skill_name] then return end
                    player[flag]=true;v.fn(player,...);player[flag]=false
                    if config.cd then
                        player["taskintime_cancel_skill_cd_"..skill_name]=player:DoTaskInTime(config.cd,function()
                            if config.fn_when_cooldown then config.fn_when_cooldown(player) end
                            player["taskintime_cancel_skill_cd_"..skill_name]=nil
                        end)
                    end
                end)
            end
        end
        Personal.RegisterAction(v.hotkey,function(player)
            if v.avatar then
                local allowed=false
                for _,prefab in ipairs(v.avatar) do if player.prefab==prefab then allowed=true;break end end
                if not allowed then return end
            end
            if v.client_fn_before then v.client_fn_before(player) end
            if v.fn then
                if v.client_rpc_data then SendModRPCToServer(GetModRPC(v.namespace,full_id),v.client_rpc_data(player))
                else SendModRPCToServer(GetModRPC(v.namespace,full_id)) end
            end
            if v.client_fn_after then v.client_fn_after(player) end
        end)
    end
end
function API:main(data) self:ApplyKey(data) end
return API
