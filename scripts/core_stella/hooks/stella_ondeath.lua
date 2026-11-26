local function FadeToWhiteWithAddColour(inst)
    local frames = 45
    local max = 1
    for i = 1, frames do
        inst:DoTaskInTime((i - 1) * FRAMES, function()
            local t = i / frames
            inst.AnimState:SetAddColour(max * t, max * t, max * t, 1)
        end)
    end
end

local Health = require "components/health"
local oldSetVal = Health.SetVal
function Health:SetVal(val, cause, afflicter)
    if self.inst:HasTag("player") then
        if self.inst and self.inst.if_save then
            if val <= 0 then
                self.currenthealth = 0
                self.inst.AnimState:Pause()
                self.inst.components.playercontroller:Enable(false)

                -- if self.inst.DynamicShadow then
                --     self.inst.DynamicShadow:Enable(false)
                -- end
                -- self.inst._eroding_away = true
                -- self.inst:StartThread(function()
                --     local fade = 0
                --     while fade < 1 do
                --         self.inst.AnimState:SetErosionParams(fade, 0, 1)
                --         fade = fade + 0.03
                --         Yield()
                --     end
                --     self.inst.AnimState:SetErosionParams(1, 0, 1)
                -- end)

                --设置动画播放速度
                -- self.inst.AnimState:SetDeltaTimeMultiplier(0.1)
                -- self.inst.AnimState:SetBloomEffectHandle(resolvefilepath("scripts/shader/stella_shader1.ksh"))
                -- self.inst.AnimState:SetFloatParams(0, 0, 0, 0)
                FadeToWhiteWithAddColour(self.inst)
                self.inst:DoTaskInTime(0.1, function(inst)
                    self.inst.AnimState:Resume()
                    -- inst.AnimState:ClearBloomEffectHandle()
                    self.inst.components.playercontroller:Enable(true)

                    local fx2 = SpawnPrefab("stella_butterfly_startlightfx")
                    fx2.entity:SetParent(self.inst.entity)
                    fx2.Transform:SetPosition(0, 0, -0.3)
                    fx2.AnimState:SetFinalOffset(-1)
                    self.inst.stella_butterfly_startlightfx = fx2

                    fx2:ListenForEvent("animover", function()
                        fx2:Remove()
                        self:SetPercent(1, nil, nil)
                        inst.AnimState:SetAddColour(0, 0, 0, 0)
                        if inst.components.stella_corelia then
                            inst.components.stella_corelia:SetVal(0)
                        end
                        local fx3 = SpawnPrefab('stella_starfx_particle')
                        fx3.entity:SetParent(self.inst.entity)
                        fx3.Transform:SetPosition(0, 0, 0)
                        self.inst.stella_star_particle = fx3

                        local fx1 = SpawnPrefab("stella_butterfly_qingjunwusi")
                        fx1.entity:SetParent(self.inst.entity)
                        fx1.Transform:SetPosition(0, 0, 0)
                        self.inst.stella_butterfly_backtome = fx1

                        fx1:ListenForEvent("animover", function()
                            fx1:Remove()
                            fx3:Remove()
                        end)
                    end)
                    -- self.inst:DoTaskInTime(0.5, function()
                    --     self.inst:StartThread(function()
                    --         local fade = 1
                    --         while fade > 0 do
                    --             self.inst.AnimState:SetErosionParams(fade, 0, 1)
                    --             fade = fade - 0.03
                    --             Yield()
                    --         end
                    --         self.inst.AnimState:SetErosionParams(0, 0, 1)
                    --     end)

                    -- end)
                end)
                return
            end
        end
    end
    return oldSetVal(self, val, cause, afflicter)
end
