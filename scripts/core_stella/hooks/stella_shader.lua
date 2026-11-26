---@diagnostic disable: lowercase-global, undefined-global, trailing-space, inject-field

-- 星璃的暗影着色器: 把 scripts/shader/stella_aurora.ksh 挂到她身上 (常驻)。
--
-- 这是一整套 anim 着色器, 不是叠在身上的特效层, 所以挂/摘就是换 AnimState 的默认句柄。
-- 只管星璃: 判据是人物自带的 stella tag (common_postinit 加的), 不另外加 tag。
-- 谁在看谁自己算, 服务端不管画面。

local SHADER = 'scripts/shader/stella_aurora.ksh'
local CHECK_PERIOD = 0.5

local shader_path = nil -- 解不出来记 false, 免得反复找

---@return string|nil
local function GetShaderPath()
    if shader_path == nil then
        shader_path = resolvefilepath_soft(SHADER) or false
    end
    return shader_path or nil
end

---鬼和尸体身上不挂着色器
---@param inst ent
---@return boolean
local function CanShow(inst)
    return inst:IsValid()
        and inst.AnimState ~= nil
        and not inst:HasTag('playerghost')
        and not inst:HasTag('death')
end

---@param inst ent
local function RefreshShader(inst)
    if not inst:IsValid() or inst.AnimState == nil then
        return
    end

    -- 文件没打包进来 (或者压根没编出来) 就退回原版, 别把人卡在全黑上
    local path = GetShaderPath()
    local want = path ~= nil and inst:HasTag('stella') and CanShow(inst)

    if inst._stella_aurora_on == want then
        return
    end
    inst._stella_aurora_on = want

    if path ~= nil and want then
        inst.AnimState:SetDefaultEffectHandle(path)
    else
        inst.AnimState:ClearDefaultEffectHandle()
    end
end

AddPlayerPostInit(function(inst)
    -- 专用服务器没有画面: AnimState 是个空壳, 挂了也没人看
    if inst.AnimState == nil or TheNet:IsDedicated() then
        return
    end

    -- tag 随实体同步, 建人物那会儿可能还没到, 所以交给轮询去等
    inst:DoTaskInTime(0, RefreshShader)
    inst:DoPeriodicTask(CHECK_PERIOD, RefreshShader)
end)
