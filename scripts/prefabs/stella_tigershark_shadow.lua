---@diagnostic disable: undefined-global, lowercase-global
-- 虎鲨跳跃扑击时地上的影子，参考 1505270912 的 tigersharkshadow

local assets = {
    Asset("ANIM", "anim/tigershark_shadow.zip"),
}

local prefabs = {}

local easing = require("easing")

local MAX_SCALE = 1.5
local MIN_SCALE = 0.5

local function OnRemove(inst)
    if inst.sizeTask ~= nil then
        inst.sizeTask:Cancel()
        inst.sizeTask = nil
    end
end

local function SetUpScale(inst, start_scale, end_scale, scale_time, fade_type, ease_type)
    ease_type = ease_type or easing.inExpo
    local start_time = GetTime()
    inst.Transform:SetScale(start_scale, start_scale, start_scale)

    if inst.sizeTask ~= nil then
        inst.sizeTask:Cancel()
        inst.sizeTask = nil
    end

    inst.sizeTask = inst:DoPeriodicTask(FRAMES, function(inst)
        local scale = ease_type(GetTime() - start_time, start_scale, end_scale - start_scale, scale_time)
        inst.Transform:SetScale(scale, scale, scale)
    end)

    if fade_type == "OUT" then
        inst.AnimState:SetMultColour(0, 0, 0, 0.6)
        inst.components.colourtweener:StartTween({ 0, 0, 0, 0 }, scale_time)
    else
        inst.AnimState:SetMultColour(0, 0, 0, 0)
        inst.components.colourtweener:StartTween({ 0, 0, 0, 0.6 }, scale_time)
    end
end

--- 从天而降：影子由大变小，1.8 秒后自动消失
local function GroundFall(inst)
    SetUpScale(inst, MAX_SCALE, MIN_SCALE, 1.8, "IN")
    inst:DoTaskInTime(1.8, inst.Remove)
end

--- 从水里蹿上天：影子先由小变大（91 帧，跟 launch_up 动画对齐），再缩回去
local function WaterJump(inst)
    SetUpScale(inst, MIN_SCALE, MAX_SCALE, 91 * FRAMES)
    inst:DoTaskInTime(91 * FRAMES, function()
        SetUpScale(inst, MAX_SCALE, MIN_SCALE, FRAMES * 15, "OUT", easing.outExpo)
    end)
    inst:DoTaskInTime(106 * FRAMES, inst.Remove)
end

--- 水面落点：跟陆地同款，由大变小然后消失
local function WaterFall(inst)
    SetUpScale(inst, MAX_SCALE, MIN_SCALE, 1.8, "IN")
    inst:DoTaskInTime(1.8, inst.Remove)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("tigershark_shadow")
    inst.AnimState:SetBuild("tigershark_shadow")
    inst.AnimState:PlayAnimation("air", true)
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetLayer(LAYER_BACKGROUND)
    inst.AnimState:SetSortOrder(3)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("colourtweener")

    inst.GroundFall = GroundFall
    inst.WaterJump = WaterJump
    inst.WaterFall = WaterFall
    inst.OnRemoveEntity = OnRemove
    inst.persists = false

    return inst
end

return Prefab("stella_tigershark_shadow", fn, assets, prefabs)
