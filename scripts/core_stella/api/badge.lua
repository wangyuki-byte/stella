---@diagnostic disable: lowercase-global, undefined-global, trailing-space
---@diagnostic disable: return-type-mismatch, inject-field, undefined-field, need-check-nil

-- exported/custom_status_meter_01
-- ├── bg 背景(可自行更换)
-- ├── frame_circle badge相框的基础样式
-- ├── level *勿动(计量条)
-- ├── power_stage 用于增加badge相框的样式,可自行添加,s1为基础样式
-- └── custom_status_meter.scml animzipname

-- 一般来说,badge显示的肯定是和prefab有关的某个属性,所以一般会写一个组件,用于处理这个属性,以及一个客机组件,用于同步badge显示的数值

local Badge = require "widgets/badge"
local UIAnim = require "widgets/uianim"

---@class api_badge # badge API
local dst_lan = {}

---badge widget
---@param animzipname string
---@param meter_color RGBA
---@param meter_maxnum number
---@param nobackgroud boolean|nil # 没有背景,默认有
---@return class
---@private
function dst_lan:Widget(animzipname, meter_color, meter_maxnum, nobackgroud)
    local animpack = animzipname -- anim.zip name, so that it can be shared

    local WidgetPower = Class(Badge, function(self, owner, art)
        Badge._ctor(self, art, owner, meter_color, nil, nil, nil, true)
        self.anim:GetAnimState():SetBuild(animpack)
        self.anim:GetAnimState():SetMultColour(unpack(meter_color))
        if self.circleframe ~= nil then
            self.circleframe:GetAnimState():Hide("frame")
        else
            self.anim:GetAnimState():Hide("frame")
        end

        self.circleframe2 = self.underNumber:AddChild(UIAnim())
        self.circleframe2:GetAnimState():SetBank(animpack)
        self.circleframe2:GetAnimState():SetBuild(animpack)
        self.circleframe2:GetAnimState():PlayAnimation("frame")
        self.circleframe2:GetAnimState():AnimateWhilePaused(false)

        self.sanityarrow = self.underNumber:AddChild(UIAnim())
        self.sanityarrow:GetAnimState():SetBank("sanity_arrow")
        self.sanityarrow:GetAnimState():SetBuild("sanity_arrow")
        self.sanityarrow:GetAnimState():PlayAnimation("neutral")
        self.sanityarrow:SetClickable(false)
        self.sanityarrow:GetAnimState():AnimateWhilePaused(false)

        self.meter_maxnum = meter_maxnum

        self.backing:GetAnimState():SetBank(animpack)
        self.backing:GetAnimState():SetBuild(animpack)
        self.backing:GetAnimState():PlayAnimation("bg")
        if nobackgroud then
            self.backing:GetAnimState():SetMultColour(0, 0, 0, 0)
        end
        self:SetStage(1)
        self:StartUpdating()

        self:SetPercent(0, meter_maxnum)
    end)

    function WidgetPower:SetPercent(val, max, penaltypercent) -- val is 0~1
        val = val or 0
        max = max or self.meter_maxnum
        Badge.SetPercent(self, val / max, max)
    end

    function WidgetPower:SetStage(stage)
        self.circleframe2:GetAnimState():PlayAnimation("s" .. tostring(stage))
    end

    function WidgetPower:OnUpdate(dt)
        if TheNet:IsServerPaused() then return end
        if self.owner and self.owner.replica and self.owner.replica.stella_corelia then
            local cur = self.owner.replica.stella_corelia:GetVal()
            local max = self.owner.replica.stella_corelia:GetMax()
            self:SetPercent(cur, max)
        end
    end

    return WidgetPower
end

local function HasAnyTag(owner, tags)
    if not tags then return true end
    for _, tag in ipairs(tags) do
        if owner:HasTag(tag) then
            return true
        end
    end
    return false
end

---生成badge
---@param params data_badge[]
---@private
function dst_lan:UI(params)
    for _, param in pairs(params) do
        table.insert(Assets, Asset("ANIM", "anim/" .. param.animzipname .. ".zip"))
        local WidgetPower = self:Widget(param.animzipname, param.meter_color, param.meter_maxnum, param.nobackgroud)
        AddClassPostConstruct('widgets/statusdisplays', function(self)
            self.inst:DoTaskInTime(0.1, function()
                if self.owner:HasTag("player")
                    and self.owner.prefab
                    and HasAnyTag(self.owner, param.owners)
                then
                    self[param.badgeid] = self:AddChild(WidgetPower(self.owner))
                    self[param.badgeid]:SetPosition(unpack(param.pos))
                    self.inst:ListenForEvent(param.eventname, function()
                        param.eventfn(self[param.badgeid], self.owner)
                    end, self.owner)
                    -- -- 监听死亡，隐藏
                    -- self.inst:ListenForEvent("death", function()
                    --     self[param.badgeid]:Hide()
                    -- end, self.owner)
                    -- -- 监听复活，显示
                    -- self.inst:ListenForEvent("respawnfromghost", function()
                    --     self[param.badgeid]:Show()
                    -- end, self.owner)
                end
            end)
        end)
    end
end

---main
---@param params data_badge[]
function dst_lan:main(params)
    self:UI(params)
end

return dst_lan
