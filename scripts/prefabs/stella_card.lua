local assets = {
    Asset("ANIM", "anim/stella_card.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_card.xml"),
    Asset("IMAGE", "images/inventoryimages/stella_card.tex"),
}

local function OnCardUse(inst, doer)
    if doer and doer:IsValid() and TUNING.MOD_STELLA and TUNING.MOD_STELLA.CARD_EVENTS then
        -- 全屏特效
        local fx = SpawnPrefab("planar_damage_fx")
        if fx and doer then
            fx.Transform:SetPosition(doer.Transform:GetWorldPosition())
        end

        -- 随机抽取一个事件
        local events = TUNING.MOD_STELLA.CARD_EVENTS

        -- 概率抽取
        local r = math.random()
        local acc = 0
        local event = nil
        for _, v in ipairs(events) do
            acc = acc + (v.chance or 0)
            if r <= acc then
                event = v
                break
            end
        end
        if not event then
            event = events[#events]
        end

        if event.giveitem and event.giveitem ~= "" then
            local item = SpawnPrefab(event.giveitem)
            if item then
                if item.components.inventoryitem then
                    doer.components.inventory:GiveItem(item)
                else
                    -- 生成在玩家脚下
                    local x, y, z = doer.Transform:GetWorldPosition()
                    item.Transform:SetPosition(x, y, z)
                end
                if doer.components.talker then
                    doer:DoTaskInTime(TheSim:GetTickTime() * 2, function()
                        if doer.components.talker then
                            doer.components.talker:Say(event.msg or "抽到了物品！")
                        end
                    end)
                end
            end
        elseif event.fn then
            event.fn(inst, doer)
            if event.msg and doer.components.talker then
                doer:DoTaskInTime(TheSim:GetTickTime() * 2, function()
                    if doer.components.talker then
                        doer.components.talker:Say(event.msg)
                    end
                end)
            end
        elseif event.msg then
            if doer.components.talker then
                doer:DoTaskInTime(TheSim:GetTickTime() * 2, function()
                    if doer.components.talker then
                        doer.components.talker:Say(event.msg)
                    end
                end)
            end
        end
    end
    -- 堆叠处理：只消耗一张
    if inst.components.stackable and inst.components.stackable:StackSize() > 1 then
        inst.components.stackable:Get(1):Remove()
    else
        inst:Remove()
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("stella_card")
    inst.AnimState:SetBuild("stella_card")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("stella_card")

    if not TheWorld.ismastersim then
        return inst
    end

    inst.entity:SetPristine()

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_card.xml"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst.OnCardUse = OnCardUse

    return inst
end

return Prefab("stella_card", fn, assets)
