local assets = {

}

local function OnActivate(inst, doer)
    if doer:HasTag("player") then
        ProfileStatsSet("wormhole_used", true)
        AwardPlayerAchievement("wormhole_used", doer)

        local other = inst.components.teleporter.targetTeleporter
        if other ~= nil then
            DeleteCloseEntsWithTag({ "WORM_DANGER" }, other, 15)
        end

        if doer.components.talker ~= nil then
            doer.components.talker:ShutUp()
        end
        if doer.components.sanity ~= nil and not doer:HasTag("nowormholesanityloss") then
            doer.components.sanity:DoDelta(-TUNING.SANITY_MED)
        end
    elseif inst.SoundEmitter ~= nil then
        inst.SoundEmitter:PlaySound("dontstarve/common/teleportworm/swallow")
    end
end

local function OnActivateByOther(inst, source, doer)
    if inst.components.timer:TimerExists("disappear") then
        inst.components.timer:SetTimeLeft("disappear", 10)
    else
        inst.components.timer:StartTimer("disappear", 10)
    end
end

local function onaccept(inst, giver, item)
    inst.components.inventory:DropItem(item)
    inst.components.teleporter:Activate(item)
end

local function StartTravelSound(inst, doer)
    -- 可选：传送音效
end

local function kill_portal(inst)
    if inst:IsValid() then
        inst.AnimState:PlayAnimation("close")
        inst:ListenForEvent("animover", inst.Remove)
        inst:DoTaskInTime(1, inst.Remove)
        inst._kill_portal_ing = true
    end
end

local function ontimer(inst, data)
    if data.name == "disappear" then
        if not inst._kill_portal_ing then
            kill_portal(inst)
        end
    end
end

local function force_kill(inst)
    if not inst._kill_portal_ing then
        kill_portal(inst)
    end
end

local function commonfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.entity:AddPhysics()
    inst.Physics:ClearCollisionMask()
    inst.Physics:SetSphere(1)


    inst.AnimState:SetBank("pocketwatch_portal_fx")
    inst.AnimState:SetBuild("pocketwatch_portal_fx")

    -- inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    -- inst.AnimState:SetLayer(LAYER_BACKGROUND)
    -- inst.AnimState:SetSortOrder(-1)

    inst:AddTag("trader")
    inst:AddTag("alltrader")
    inst:AddTag("antlion_sinkhole_blocker")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst.components.inspectable:RecordViews()

    inst:AddComponent("teleporter")
    inst.components.teleporter.onActivate = OnActivate
    inst.components.teleporter.onActivateByOther = OnActivateByOther
    inst.components.teleporter.offset = 0
    inst:ListenForEvent("starttravelsound", StartTravelSound)

    inst:AddComponent("inventory")

    inst:AddComponent("trader")
    inst.components.trader.acceptnontradable = true
    inst.components.trader.onaccept = onaccept
    inst.components.trader.deleteitemonaccept = false

    inst:AddComponent("timer")
    inst.components.timer:StartTimer("disappear", 10)
    inst:ListenForEvent("timerdone", ontimer)

    inst:ListenForEvent("force_kill", force_kill)

    inst.persists = false
    return inst
end

local function stella_portal_entrance()
    local inst = commonfn()
    inst.AnimState:PlayAnimation("portal_entrance_pre")
    inst.AnimState:PushAnimation("portal_entrance_loop", true)
    if not TheWorld.ismastersim then
        return inst
    end
    return inst
end

local function stella_portal_exit()
    local inst = commonfn()
    inst.AnimState:PlayAnimation("portal_entrance_pre")
    inst.AnimState:PushAnimation("portal_entrance_loop", true)
    if not TheWorld.ismastersim then
        return inst
    end
    return inst
end

return Prefab("stella_portal_entrance", stella_portal_entrance, assets),
    Prefab("stella_portal_exit", stella_portal_exit, assets)
