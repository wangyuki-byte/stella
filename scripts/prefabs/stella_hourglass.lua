local assets = {
    Asset("ANIM", "anim/stella_hourglass.zip"),
    Asset("ATLAS", "images/inventoryimages/stella_hourglass.xml"),
    Asset("MINIMAP_IMAGE", "stella_hourglass"),
}

local function OnRightClick(inst, doer)
    local holder = inst.components.stella_hourglassholder
    if holder:HasShark() then
        -- 放出虎鲨
        local pos = doer:GetPosition()
        local shark = holder:ReleaseShark(pos, doer)
        if shark and doer.components.talker then
            doer.components.talker:Say("虎鲨出来啦！")
        end
    else
        -- 收回附近属于玩家的虎鲨
        if holder:TryStoreNearbyShark(doer, 20) then
            if doer.components.talker then
                doer.components.talker:Say("虎鲨被收进沙漏了！")
            end
        end
    end
end

-- 保存
local function OnSave(inst, data)
    data._hourglass_initialized = inst._hourglass_initialized
end

-- 读取
local function OnLoad(inst, data)
    if data and data._hourglass_initialized then
        inst._hourglass_initialized = data._hourglass_initialized
    end
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.entity:AddMiniMapEntity()

    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("stella_hourglass")
    inst.AnimState:SetBuild("stella_hourglass")
    inst.AnimState:PlayAnimation("idle")

    inst.MiniMapEntity:SetIcon("stella_hourglass.tex")

    inst:AddTag("stella_hourglass")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "stella_hourglass"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/stella_hourglass.xml"

    inst:AddComponent("stella_hourglassholder")

    -- 只在首次生成时初始化
    inst:DoTaskInTime(0, function()
        if not inst._hourglass_initialized then
            inst.components.stella_hourglassholder:InitDefault()
            inst._hourglass_initialized = true
        end
    end)

    inst:DoTaskInTime(0, function()
        if inst.components.stella_hourglassholder and inst.components.stella_hourglassholder.OnPostInit then
            inst.components.stella_hourglassholder:OnPostInit()
        end
    end)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    inst.OnRightClick = OnRightClick

    return inst
end

return Prefab("stella_hourglass", fn, assets)
