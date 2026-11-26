local function makeplant(prefabname)
    local assets =
    {
        Asset("ANIM", "anim/" .. prefabname .. ".zip"),
    }

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddMiniMapEntity()
        inst.entity:AddNetwork()
        inst.entity:AddSoundEmitter()

        inst.AnimState:SetBank(prefabname)
        inst.AnimState:SetBuild(prefabname)
        inst.AnimState:PlayAnimation("idle", true)

        MakeInventoryFloatable(inst, "med", nil, 0.75)

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("inspectable")
        -- inst:AddComponent("lootdropper")
        -- inst:AddComponent("workable")
        -- inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
        -- inst.components.workable:SetWorkLeft(3)
        -- inst.components.workable:SetOnFinishCallback(function(inst, worker)
        --     inst.components.lootdropper:DropLoot()
        --     inst:Remove()
        -- end)

        return inst
    end

    return Prefab(prefabname, fn, assets)
end


return makeplant("stella_xingli_1"),
    makeplant("stella_xingli_2"),
    makeplant("stella_xingli_3"),
    makeplant("stella_xingli_4"),
    makeplant("stella_xingli_5"),
    makeplant("stella_xingli_6"),
    makeplant("stella_xingli_7"),
    makeplant("stella_xingli_8"),
    makeplant("stella_xingli_9")
