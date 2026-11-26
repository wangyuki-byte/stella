-- Native 2026 DST SITON/sittable and SLEEPIN/sleepingbag; no custom player art.
-- The independent prefabs own their components, netvars and cleanup. This hook
-- only extends stock action/state routing, preserving every other prefab.
local function CanUse(target, doer, purpose)
    if target == nil or not target:HasTag("stella_decor") then return true end
    return target:IsValid() and doer ~= nil and not doer:HasTag("playerghost")
end

for _, name in ipairs({"SITON", "SLEEPIN", "STORE", "RUMMAGE", "ACTIVATE"}) do
    local action = ACTIONS[name]
    if action ~= nil then
        local old = action.fn
        action.fn = function(act)
            local target = act.target or (name == "SLEEPIN" and act.invobject) or nil
            if not CanUse(target, act.doer, name == "STORE" and "store" or nil) then return false, "RESTRICTED" end
            return old(act)
        end
    end
end


local function PosePoint(target, p)
    local x, y, z = target.Transform:GetWorldPosition()
    local a = target.Transform:GetRotation() * DEGREES
    return x + p[1] * math.cos(a) + p[3] * math.sin(a), y + p[2],
        z - p[1] * math.sin(a) + p[3] * math.cos(a)
end

for _, name in ipairs({"wilson", "wilson_client"}) do
    AddStategraphPostInit(name, function(sg)
        local handler = sg.actionhandlers[ACTIONS.SLEEPIN]
        if handler ~= nil then
            local dest = handler.deststate
            handler.deststate = function(inst, action)
                local target = action.target
                if target ~= nil and target:HasTag("stella_furniture_bed") then
                    if not CanUse(target, inst) then return nil end
                    return "bedroll" -- visible stock lying/sleeping, not the tent's hidden-player state
                end
                return type(dest) == "function" and dest(inst, action) or dest
            end
        end
        if not TheWorld.ismastersim then return end
        local sitting = sg.states.sitting
        if sitting ~= nil then
            local enter, exit = sitting.onenter, sitting.onexit
            sitting.onenter = function(inst, data)
                enter(inst, data)
                local chair = inst.sg.statemem.chair
                if inst.sg.currentstate.name == "sitting" and chair ~= nil and chair._stella_seat_offset ~= nil then
                    local _, y = chair.Transform:GetWorldPosition()
                    inst.sg.statemem.stella_seat_ground_y = y
                    inst.Physics:Teleport(PosePoint(chair, chair._stella_seat_offset))
                end
            end
            sitting.onexit = function(inst)
                local y = inst.sg.statemem.stella_seat_ground_y
                if y ~= nil then
                    local chair = inst.sg.statemem.chair
                    local x, _, z = inst.Transform:GetWorldPosition()
                    if chair ~= nil and chair:IsValid() then x, _, z = chair.Transform:GetWorldPosition() end
                    -- Stock onexit detects exact chair-center occupancy and chooses
                    -- a passable landing point; preserve that native exit contract.
                    inst.Physics:Teleport(x, y, z)
                end
                if exit ~= nil then exit(inst) end
            end
        end
        local bedroll = sg.states.bedroll
        if bedroll ~= nil then
            local enter, exit = bedroll.onenter, bedroll.onexit
            bedroll.onenter = function(inst, ...)
                local buffered = inst:GetBufferedAction()
                local target = buffered ~= nil and buffered.target or nil
                if target ~= nil and target:HasTag("stella_furniture_bed") then
                    if not CanUse(target, inst) or target:HasTag("hassleeper") then
                        inst:ClearBufferedAction()
                        inst.sg:GoToState("idle")
                        return
                    end
                end
                enter(inst, ...)
                if inst.sg.currentstate.name == "bedroll" and target ~= nil and target:HasTag("stella_furniture_bed") then
                    inst.sg.statemem.stella_bed = target
                    inst.sg.statemem.stella_bed_origin = {inst.Transform:GetWorldPosition()}
                end
            end
            local queue = bedroll.events.animqueueover
            if queue ~= nil then
                local fn = queue.fn
                queue.fn = function(inst, data)
                    local bed = inst.sg.statemem.stella_bed
                    if bed ~= nil and (not bed:IsValid() or not CanUse(bed, inst)
                        or (bed.components.sleepingbag ~= nil and bed.components.sleepingbag:InUse()
                            and bed.components.sleepingbag.sleeper ~= inst)) then
                        inst:ClearBufferedAction() -- native event takes the wakeup branch
                    end
                    fn(inst, data)
                    if bed ~= nil and inst.sg.currentstate.name == "bedroll" then
                        if inst.sleepingbag == bed then
                            inst.sg.statemem.stella_bed_physics = true
                            inst.Physics:SetActive(false)
                            inst.Physics:Teleport(PosePoint(bed, bed._stella_bed_offset))
                            inst.Transform:SetRotation(bed.Transform:GetRotation())
                        elseif inst.sg:HasStateTag("sleeping") then
                            -- Native bedroll ignores PerformBufferedAction's return.
                            -- A racing/denied SLEEPIN must not leave a fake sleeping player.
                            inst.sg.statemem.iswaking = true
                            inst.sg:GoToState("wakeup")
                        end
                    end
                end
            end
            bedroll.onexit = function(inst)
                local origin = inst.sg.statemem.stella_bed_origin
                if inst.sg.statemem.stella_bed_physics then inst.Physics:SetActive(true) end
                if origin ~= nil then inst.Physics:Teleport(origin[1], origin[2], origin[3]) end
                if exit ~= nil then exit(inst) end
            end
        end
    end)
end
