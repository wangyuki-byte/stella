local assets = {
    Asset("ANIM", "anim/stella_bbn.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_bbn.xml"),
}

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("stella_bbn")
    inst.AnimState:SetBuild("stella_bbn")
    inst.AnimState:PlayAnimation("idle")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_bbn.xml"
    return inst
end

-- 容器实体
local function containerfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst:AddTag("fridge")
    inst:AddTag("nocool")
    inst:AddTag("CLASSIFIED")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(inst)
            inst.replica.container:WidgetSetup("stella_bbn")
        end
        return inst
    end

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("stella_bbn")
    inst.components.container:EnableInfiniteStackSize(true)
    inst.components.container.skipopensnd = true
    inst.components.container.skipclosesnd = true
    inst.components.container.stay_open_on_hide = true

    inst:AddComponent("preserver")
    inst.components.preserver:SetPerishRateMultiplier(-10)

    inst:DoPeriodicTask(15, function()
        --耐久实际上超出了上限
        local container = inst.components.container
        if container then
            for k, v in pairs(container.slots) do
                if v.prefab == 'stella_book' then
                    return
                end
                -- 修复工具/武器
                if v and v.components.finiteuses then
                    local per = v.components.finiteuses:GetUses() + 1
                    v.components.finiteuses:SetUses(per)
                end
                -- 修复护甲
                if v and v.components.armor then
                    v.components.armor:Repair(50)
                end
                -- 添加燃料
                if v and v.components.fueled then
                    v.components.fueled.currentfuel = v.components.fueled.currentfuel + 30
                end
            end
        end
    end)

    return inst
end

return Prefab("stella_bbn", fn, assets),
    Prefab("stella_bbn_container", containerfn)
