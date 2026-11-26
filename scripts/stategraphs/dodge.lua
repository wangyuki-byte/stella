local TOTAL_FRAMES = 12

local timelines = {}

for i = 1, TOTAL_FRAMES do
    table.insert(timelines, TimeEvent(i * FRAMES, function(inst)
        if inst._dodge_start and inst._dodge_end then
            local percent = i / TOTAL_FRAMES
            -- 丝滑插值，二次ease-out
            percent = 1 - (1 - percent) * (1 - percent)
            local sx, sz = inst._dodge_start.x, inst._dodge_start.z
            local ex, ez = inst._dodge_end.x, inst._dodge_end.z
            local new_x = sx + (ex - sx) * percent
            local new_z = sz + (ez - sz) * percent
            inst.Transform:SetPosition(new_x, 0, new_z)
        end
    end))
end

table.insert(timelines, TimeEvent((TOTAL_FRAMES + 1) * FRAMES, function(inst)
    -- 终点特效
    -- if inst._dodge_end then
    --     local fx = SpawnPrefab("groundpound_fx")
    --     if fx then
    --         fx.Transform:SetPosition(inst._dodge_end.x, 0, inst._dodge_end.z)
    --     end
    -- end
    inst:PerformBufferedAction()
end))

AddStategraphState('wilson',
    State {
        name = "dodge",
        tags = { "busy", "evade", "no_stun", "canrotate" },
        onenter = function(inst, data)
            -- 记录起点和终点
            local buffaction = inst:GetBufferedAction()
            if buffaction and buffaction.pos then
                local x, y, z = buffaction:GetActionPoint():Get()
                local sx, _, sz = inst:GetPosition():Get()
                inst._dodge_start = { x = sx, z = sz }
                inst._dodge_end = { x = x, z = z }
                inst:ForceFacePoint(x, y, z)
            else
                inst._dodge_start = nil
                inst._dodge_end = nil
            end

            inst.AnimState:PlayAnimation("slide_pre")
            inst.AnimState:PushAnimation("slide_loop")
            -- inst.SoundEmitter:PlaySound("dontstarve_DLC003/characters/wheeler/slide")
            inst.sg:SetTimeout(0.5)
            inst.components.locomotor:Stop()
            inst.components.locomotor:EnableGroundSpeedMultiplier(false)
            inst.was_invincible = inst.components.health.invincible
            inst.components.health:SetInvincible(true)
            inst.last_dodge_time = GetTime()
        end,

        timeline = timelines,

        ontimeout = function(inst)
            inst.sg:GoToState("dodge_pst")
        end,

        onexit = function(inst)
            inst.components.locomotor:EnableGroundSpeedMultiplier(true)
            inst.Physics:ClearMotorVelOverride()
            inst.components.locomotor:Stop()
            inst.components.locomotor:SetBufferedAction(nil)
            if not inst.was_invincible then
                inst.components.health:SetInvincible(false)
            end
            inst.was_invincible = nil
            inst._dodge_start = nil
            inst._dodge_end = nil
        end,
    }
)

AddStategraphState('wilson',
    State {
        name = "dodge_pst",
        tags = { "evade", "no_stun" },
        onenter = function(inst)
            inst.AnimState:PlayAnimation("slide_pst")
        end,
        events = {
            EventHandler("animover", function(inst)
                inst.sg:GoToState("idle")
            end),
        }
    }
)
