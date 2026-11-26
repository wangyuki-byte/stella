---@diagnostic disable: lowercase-global, undefined-global, trailing-space

local Particle = require("core_stella/api/particle")



local data = {
    {
        prefab = "stella_corelia_particle",
        is_mod_texture = true,
        texture = "fx/stella_corelia.tex",
        texture_num_col = 1,
        texture_num_row = 1,
        enable_envelope_colour = true,
        enable_envelope_scale = true,
        envelope_colour = {
            { { 0, { 1, 1, 1, 1 } }, { 0.7, { 1, 1, 1, 0.95 } }, { 1, { 1, 1, 1, 0 } } }
        },
        envelope_scale = {
            Particle:genLerpEnvelopeScale(1, 0.7, 0.1),
        },
        custom_every_particle_style = false,
        custom_every_particle_style_use_same_envelope = true,
        custom_every_particle_style_false = {
            rotationstatus = true,
            maxnum = 3000,
            life = 1.8, -- 存活时间
            blendmode = BLENDMODE.AlphaBlended,
            enable_ground_physics = false,
            sort_offset = 0, -- 渲染排序偏移
            sort_order = 1,  -- 渲染排序顺序（1可让粒子显示在人物图层上方）
            enablebloompass = true,
            acceleration = { 0, 0.001, 0 },
            dragcoefficient = 0.05,
        },
        emitter_type = {
            type = "delay",
            delay = 0.8,
        },
        emit_when_spawn = true,
        emit_fn = function(inst)
            local count = 5
            local radius = 0.6
            local py = 0.05
            local vy = 0.1
            local emit_num = math.random(1, 3)
            local indices = {}
            while #indices < emit_num do
                local idx = math.random(1, count)
                local already = false
                for _, v in ipairs(indices) do
                    if v == idx then
                        already = true
                        break
                    end
                end
                if not already then
                    table.insert(indices, idx)
                end
            end
            for _, i in ipairs(indices) do
                local angle = ((i - 1) / count) * (2 * math.pi)
                angle = angle + (math.random() - 0.5) * 0.4
                local px = math.cos(angle) * (radius + (math.random() - 0.5) * 0.1)
                local pz = math.sin(angle) * (radius + (math.random() - 0.5) * 0.1)
                local py_offset = py + (math.random() - 0.5) * 0.05
                local vy_offset = vy + (math.random() - 0.8) * 0.03
                inst:DoTaskInTime(1, function()
                    Particle:emitParticle(inst, 0, 1.2, 0, 0, 0, 0, function()
                        return px, py_offset, pz, 0, vy_offset, 0
                    end)
                end)
            end
        end,
    },

    {
        prefab = "stella_starfx_particle",
        is_mod_texture = true,
        texture = "fx/stella_starfx.tex",
        texture_num_col = 1,
        texture_num_row = 1,
        enable_envelope_colour = true,
        enable_envelope_scale = true,
        envelope_colour = {
            { { 0, { 1, 1, 1, 1 } }, { 0.7, { 1, 1, 1, 0.95 } }, { 1, { 1, 1, 1, 0 } } }
        },
        envelope_scale = {
            Particle:genLerpEnvelopeScale(0.3, 0.2, 0.1),
        },
        custom_every_particle_style = false,
        custom_every_particle_style_use_same_envelope = true,
        custom_every_particle_style_false = {
            rotationstatus = true,
            maxnum = 5000,
            life = 55 * FRAMES, -- 约1.166秒
            blendmode = BLENDMODE.AlphaBlended,
            enable_ground_physics = false,
            sort_offset = 0,
            sort_order = 1,
            enablebloompass = true,
            acceleration = { 0, 0, 0 }, -- 无加速度
            dragcoefficient = 0,
        },
        emitter_type = {
            type = "once", -- 立即生成
        },
        emit_when_spawn = true,
        emit_fn = function(inst)
            local count = 35 -- 控制密度
            local min_radius = 0.4
            local max_radius = 0.7
            for i = 1, count do
                local angle = math.random() * 2 * math.pi
                local radius = min_radius + math.random() * (max_radius - min_radius)
                local px = 4.8 * math.cos(angle) * radius
                local pz = 4.8 * math.sin(angle) * radius
                local py = 2 + (math.random() - 0.5) * 2.8
                Particle:emitParticle(inst, 0, 35 * FRAMES, 0, 0, 0, 0, function()
                    local t = math.random() * 2 * math.pi
                    return px + math.sin(t) * 1, py + math.cos(t) * 1, pz + math.sin(t * 1.3) * 1, 0, 0, 0
                end)
            end
        end,
    },
}

return unpack(Particle:MakeParticles(data))
