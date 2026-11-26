AddClientModRPCHandler("stella", "stella_showmap", function(x, z, sound)
    local tx, ty, tz = x, 0, z
    local player = ThePlayer
    if player ~= nil and player.HUD ~= nil then
        player:DoTaskInTime(0, function()
            if sound and TheFocalPoint.entity:GetParent() == player then
                TheFocalPoint.SoundEmitter:PlaySound("dontstarve/HUD/Together_HUD/learn_map")
            end
            player.HUD.controls:ShowMap(Vector3(tx, ty, tz))
        end)
    end
end)

local STELLA_TP_ACTION = Action({ rmb = true, do_not_locomote = true, map_action = true, map_works_on_unexplored = true })

STELLA_TP_ACTION.id = 'ACTION_STELLA_TP_SCROLL_MAP'
STELLA_TP_ACTION.str = '传送'
STELLA_TP_ACTION.fn = function(act)
    if not act or not act.doer or not act.pos then
        return false
    end

    local doer = act.doer
    local item = doer._stella_tp_scroll_item or act.invobject
    if not (item and item:IsValid() and item.prefab == "stella_tp_scroll") then
        return false
    end
    local pos = act.pos:GetPosition()
    item:PushEvent("stella_spawn_portal", { doer = doer, pos = act.pos:GetPosition() })
    doer.Transform:SetPosition(pos.x, pos.y, pos.z)
    -- if doer._PostActivateHandshakeState_Server ~= POSTACTIVATEHANDSHAKE.READY then
    --     return
    -- end
    -- if doer.player_classified ~= nil then
    --     doer.player_classified.MapExplorer:RevealArea(pos:Get())
    -- end
    if item.components.stackable then
        item.components.stackable:Get(1):Remove()
    else
        item:Remove()
    end

    doer._stella_tp_scroll_item = nil
    doer:RemoveTag("stella_tp_scroll_map")

    return true
end
STELLA_TP_ACTION.closes_map = true

AddAction(STELLA_TP_ACTION)

AddStategraphActionHandler('wilson', ActionHandler(ACTIONS.ACTION_STELLA_TP_SCROLL_MAP))
AddStategraphActionHandler('wilson_client', ActionHandler(ACTIONS.ACTION_STELLA_TP_SCROLL_MAP))

local STELLA_ACTIONS_MAP_REMAP = {}
STELLA_ACTIONS_MAP_REMAP[STELLA_TP_ACTION.code] = function(act, targetpos)
    local doer = act.doer
    if doer and doer:HasTag("stella_tp_scroll_map") then
        return BufferedAction(doer, nil, ACTIONS.ACTION_STELLA_TP_SCROLL_MAP, nil, targetpos)
    end
end

AddComponentPostInit('playercontroller', function(self)
    if self._stella_tp_hooked then return end
    self._stella_tp_hooked = true

    local old_GetMapActions = self.GetMapActions
    local old_OnMapAction = self.OnMapAction

    self.GetMapActions = function(this, position, maptarget, ...)
        local LMBaction, RMBaction = old_GetMapActions(this, position, maptarget, ...)
        if this.inst:HasTag("stella_tp_scroll_map") then
            local act = BufferedAction(this.inst, nil, ACTIONS.ACTION_STELLA_TP_SCROLL_MAP)
            local px, py, pz = position:Get()
            if STELLA_ACTIONS_MAP_REMAP[ACTIONS.ACTION_STELLA_TP_SCROLL_MAP.code] then
                RMBaction = STELLA_ACTIONS_MAP_REMAP[ACTIONS.ACTION_STELLA_TP_SCROLL_MAP.code](act, Vector3(px, py, pz))
            end
        end
        return LMBaction, RMBaction
    end

    self.OnMapAction = function(this, actioncode, position, maptarget, ...)
        local act = MOD_ACTIONS_BY_ACTION_CODE[ACTIONS.ACTION_STELLA_TP_SCROLL_MAP.mod_name]
            and MOD_ACTIONS_BY_ACTION_CODE[ACTIONS.ACTION_STELLA_TP_SCROLL_MAP.mod_name][actioncode]
        if act and act.map_action and this.inst:HasTag("stella_tp_scroll_map") then
            if this.ismastersim then
                local LMBaction, RMBaction = this:GetMapActions(position, maptarget)
                if act.rmb then
                    if RMBaction then
                        this.locomotor:PushAction(RMBaction, true)
                    end
                else
                    if LMBaction then
                        this.locomotor:PushAction(LMBaction, true)
                    end
                end
            elseif this.locomotor == nil then
                SendRPCToServer(RPC.DoActionOnMap, actioncode, position.x, position.z)
            elseif this:CanLocomote() then
                local _, RMBaction = this:GetMapActions(position, maptarget)
                if RMBaction then
                    RMBaction.preview_cb = function()
                        SendRPCToServer(RPC.DoActionOnMap, actioncode, position.x, position.z)
                    end
                    this.locomotor:PreviewAction(RMBaction, true)
                end
            end
            return
        end
        return old_OnMapAction(this, actioncode, position, maptarget, ...)
    end
end)
