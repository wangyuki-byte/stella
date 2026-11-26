---@diagnostic disable: lowercase-global, undefined-global, trailing-space

-- 跳进传送门那 4 秒的原版黑屏, 换成一段全屏的隧道着色器。
--
-- 黑屏是引擎画的 (只认 player_classified 上的 fadetime / isfadein 两个 netvar,
-- Lua 侧一个监听者都没有), 所以要换掉它只能从**服务端**下手:
-- components/teleporter.lua 的 ReceivePlayer 里 ScreenFade(false) 瞬间刷黑、
-- oncameraarrive 里 ScreenFade(true, 2) 再淡回来 —— 把这两次调用吞掉,
-- 客机那边自己铺一层 UI 图层。netvar 挂在传送者自己身上, 所以只影响他自己的屏幕。
--
-- 原版 ReceivePlayer 的其余部分一行没动: SnapCamera 必须留着 (不然人一传送,
-- 镜头会横跨整张地图飘过去), ondoerarrive / PushDoneTeleporting 照跑。

local modid = 'stella'
local RPC_NAME = 'stella_portal_fx'
local SHADER_PATH = 'scripts/shader/stella_portal_travel.ksh'

local DEFAULT_DURATION = 4 -- 跟 Teleporter.travelarrivetime 的默认值一致
local FADE_TIME = 1.5      -- 末尾这 1.5 秒淡出, 对齐原版第 3 秒开始淡回画面的节奏

---有 HUD 的才是本机的玩家 (主机自己就有一份), 远端玩家的 HUD 永远是 nil
---@param player ent
---@param duration number
local function ShowPortalFX(player, duration)
    local hud = player ~= nil and player.HUD or nil
    if hud ~= nil and hud.stella_portal_fx ~= nil then
        hud.stella_portal_fx:Play(duration)
    end
end

-------------------------------------------------------------------------------
-- 服务端: 把传送期间的 ScreenFade 吞掉, 并叫客机放效果
-------------------------------------------------------------------------------

---@param doer ent
---@param duration number
local function SuppressScreenFade(doer, duration)
    local screenfade = doer.ScreenFade
    if screenfade == nil then
        return
    end

    local noop = function() end
    doer.ScreenFade = noop
    doer:DoTaskInTime(duration, function()
        -- 这期间要是被别的东西换过, 就别抢回来了
        if doer.ScreenFade == noop then
            doer.ScreenFade = screenfade
        end
    end)
end

---@param inst ent
local function OnPortalPostInit(inst)
    local teleporter = inst.components.teleporter
    if teleporter == nil then
        return
    end

    -- 包在实例上, 类上的原实现先抓在手里照调
    local VanillaReceivePlayer = teleporter.ReceivePlayer
    teleporter.ReceivePlayer = function(self, doer, source, skiptime)
        if doer ~= nil and doer:HasTag('player') and doer.userid ~= nil then
            SuppressScreenFade(doer, self.travelarrivetime)
            ShowPortalFX(doer, self.travelarrivetime) -- 主机直接放, 别指望 RPC 绕回自己
            SendModRPCToClient(GetClientModRPC(modid, RPC_NAME), doer.userid, self.travelarrivetime)
        end
        return VanillaReceivePlayer(self, doer, source, skiptime)
    end
end

AddPrefabPostInit('stella_portal_entrance', OnPortalPostInit)
AddPrefabPostInit('stella_portal_exit', OnPortalPostInit)

-------------------------------------------------------------------------------
-- 客机: 全屏一层 Image, 画面全由着色器出
-------------------------------------------------------------------------------

local Widget = require 'widgets/widget'
local Image = require 'widgets/image'

---@class widget_stella_portal_fx : widget_widget
---@field img widget_image
---@field duration number
---@field time number
local StellaPortalFX = Class(Widget, function(self)
    Widget._ctor(self, 'StellaPortalFX')
    self:SetClickable(false)

    self.duration = DEFAULT_DURATION
    self.time = 0

    -- 底图故意染黑: 万一着色器没挂上, 退回原版 ui.ksh 画出来就是一块纯黑 (原版黑屏那样)
    self.img = self:AddChild(Image('images/global.xml', 'square.tex'))
    self.img:SetTint(0, 0, 0, 1)
    self.img:SetHAnchor(ANCHOR_MIDDLE)
    self.img:SetVAnchor(ANCHOR_MIDDLE)
    self.img:SetScaleMode(SCALEMODE_FILLSCREEN)
    self.img:SetClickable(false)

    -- SetEffect 吃的是 Asset 里那个逻辑路径 (引擎自己拿去 mod 目录里拼), 别先 resolvefilepath：
    -- 这个调用一旦失败就是 imagenode.cpp 里一句 assert 崩客户端, Lua 拦不住, 所以先确认这份
    -- ksh 在资源清单里再挂
    if resolvefilepath_soft(SHADER_PATH) ~= nil then
        self.img:SetEffect(SHADER_PATH)
    end

    self:Hide()
end)

---@param duration number|nil 盖住屏幕的时长, 不传就按原版那 4 秒
function StellaPortalFX:Play(duration)
    self.duration = duration or DEFAULT_DURATION
    self.time = 0
    self:Show()
    self:MoveToFront() -- 别被 HUD 的其他层压住
    self:StartUpdating()
    self:OnUpdate(0)
end

function StellaPortalFX:OnUpdate(dt)
    self.time = self.time + dt

    local fade = math.clamp((self.duration - self.time) / FADE_TIME, 0, 1)

    -- AlphaRange 这俩数跟 alpha 无关, 纯粹借 uniform 把分辨率递进着色器 (原版 moonstorm 也这么干)
    local w, h = TheSim:GetWindowSize()
    self.img:SetAlphaRange(w, h)
    self.img:SetEffectParams(self.time, 0, 0, fade)
    -- 着色器出画面时根本不理这个 tint; 它只在这份 ksh 没挂上的时候管用 (见上面那个 SetTint)
    self.img:SetTint(0, 0, 0, fade)

    if self.time >= self.duration then
        self:Hide()
        self:StopUpdating()
    end
end

AddClassPostConstruct('screens/playerhud', function(self)
    if TheNet:IsDedicated() then
        return
    end
    -- 挂在 HUD 上而不是 over_root: over_root 会被 PlayerHud:CreateOverlays 整个清空
    self.stella_portal_fx = self:AddChild(StellaPortalFX())
end)

AddClientModRPCHandler(modid, RPC_NAME, function(duration)
    ShowPortalFX(ThePlayer, duration)
end)
