
-- hook 特殊内容
local old_fn = {}
local special_list = {
    MiniMap = {
        Offset = function(...)
            if SetBigAndSmall then SetBigAndSmall() end --等待全局函数的创建
            return old_fn.MiniMap.Offset(...)
        end,
    },
}

-- 调用原函数
function InvOldFn(name, key, ...)
    -- print(name, key, ...)
    return old_fn[name] and old_fn[name][key] and old_fn[name][key](...) or nil
end

-- 获取对象
function GetOld(name)
    return old_fn[name]
end

-- 添加新的特殊hook内容
function AddNewList(name, list)
    if special_list[name] == nil then
        special_list[name] = type(list) == "table" and list or nil
    else
        for key, fn in pairs(list or {}) do
            special_list[name][key] = type(fn) == "function" and fn or special_list[name][key]
        end
    end
end

-- hook还是还原 
function HookAndRestore(isRestore, name, keys)
    print("执行特殊的hook", name)
    if keys and name == nil then return end
    local duixian = name and {} or special_list

    if keys then
        duixian[name] = {}
        for _, key in ipairs(keys or {}) do
            duixian[name][key] = special_list[name][key]
        end
    elseif name then
        duixian[name] = special_list[name]
    end

    for name, data in pairs(duixian) do
        local global_variable = rawget(_G, name)
        if global_variable then
            local fns = {}
            if type(global_variable) == "table" then
                fns = global_variable
            elseif type(global_variable) == "userdata" then
                fns = getmetatable(global_variable).__index
            end
            for key, fn in pairs(data or {}) do
                if fns[key] then
                    if old_fn[name] == nil then
                        old_fn[name] = {}
                    end
                    if not isRestore then 
                        -- 没有hook的才执行
                        if old_fn[name][key] == nil then
                            old_fn[name][key] = fns[key]
                            fns[key] =  fn
                        end
                    else
                        fns[key] = old_fn[name][key] or fns[key]
                        old_fn[name][key] = nil
                    end
                end
            end
        end
    end
end

if rawget(GLOBAL, "PostProcessor") == nil then
    local old_AddPostProcessor = Entity.AddPostProcessor
    function Entity:AddPostProcessor()
        GLOBAL.PostProcessor = old_AddPostProcessor(self)
        local PostProcessor__index = getmetatable(PostProcessor).__index
        AddNewList("PostProcessor", {
            -- 覆盖一下 不然原版的时候标记实体和其他实体重叠时，重叠部分会比较明显
            SetBloomSamplerParams = function(self, sampler_size, size_x, size_w, sampler_colour_mode, ...)
                if sampler_size == SamplerSizes.Relative then -- Increase the resolution of the bloom sampler
                    size_x = 1
                    size_w = 1
                end
                sampler_colour_mode = SamplerColourMode.RGBA
                return GetOld("PostProcessor").SetBloomSamplerParams(self, sampler_size, size_x, size_w, sampler_colour_mode, ...)
            end
        })
        HookAndRestore(nil, "PostProcessor") 

        require("postprocesseffects")
        if rawget(GLOBAL, "BuildColourCubeShader") ~= nil then
            local old_BuildColourCubeShader = GLOBAL.BuildColourCubeShader
            GLOBAL.BuildColourCubeShader = function()
                print("aaa==== hook 成功了啊")
                HookAndRestore()
                old_BuildColourCubeShader()
                -- 执行完成就恢复 没人会调用第二次吧
                GLOBAL.BuildColourCubeShader = old_BuildColourCubeShader
            end
        end

        return GLOBAL.PostProcessor
    end
end
