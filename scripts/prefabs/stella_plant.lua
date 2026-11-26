local function makeplant(prefabname)
    local assets =
    {
        Asset("ANIM", "anim/" .. prefabname .. ".zip"),
        Asset("ATLAS", "images/inventoryimages/" .. prefabname .. ".xml"),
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

        inst:AddTag("plant")

        MakeInventoryFloatable(inst, "med", nil, 0.75)

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("inspectable")
        inst:AddComponent("stella_jinghua")
        inst:AddComponent("lootdropper")
        inst:AddComponent("workable")
        inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
        inst.components.workable:SetWorkLeft(3)
        inst.components.workable:SetOnFinishCallback(function(inst, worker)
            inst.components.lootdropper:DropLoot()
            inst:Remove()
        end)

        return inst
    end

    return Prefab(prefabname, fn, assets)
end


return makeplant("stella_flower_1"),
    makeplant("stella_flower_2"),
    MakePlacer("stella_flower_1_placer", "stella_flower_1", "stella_flower_1", "idle"),
    MakePlacer("stella_flower_2_placer", "stella_flower_2", "stella_flower_2", "idle")
