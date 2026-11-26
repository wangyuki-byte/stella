---@class components
---@field stella_hat_skin_manager component_stella_hat_skin_manager

-- local function on_val(self, value)
-- self.inst.replica.stella_hat_skin_manager:SetVal(value)
-- end

local function RemoveBodyFx(owner, fx_index)
    if owner[fx_index] ~= nil then
        owner[fx_index]:Remove()
        owner[fx_index] = nil
    end
end

local function ClearHatVisual(owner)
    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:ClearOverrideSymbol("headbase_hat")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAIR_HAT")
    owner.AnimState:Show("HAIR_NOHAT")
    owner.AnimState:Show("HAIR")
    if owner:HasTag("player") then
        owner.AnimState:Show("HEAD")
        owner.AnimState:Hide("HEAD_HAT")
        owner.AnimState:Hide("HEAD_HAT_NOHELM")
        owner.AnimState:Hide("HEAD_HAT_HELM")
    end
end

---@class component_stella_hat_skin_manager: component_base
---@field inst ent
local stella_hat_skin_manager = Class(

---@param self component_stella_hat_skin_manager
---@param inst ent
    function(self, inst)
        self.inst = inst
        -- self.val = 0
    end,
    nil,
    {
        -- val = on_val,
    })

function stella_hat_skin_manager:OnSave()
    return {
        -- val = self.val
    }
end

function stella_hat_skin_manager:OnLoad(data)
    -- self.val = data.val or 0
end

---检查帽子皮肤解锁条件：牛毛>=25，仙人掌花>=25，防雨>=100%
---@return boolean
---@nodiscard
function stella_hat_skin_manager:IsTradeUnlockReady()
    local comps = self.inst.components
    local trader = comps and comps.stella_trader or nil
    local waterproofer = comps and comps.waterproofer or nil
    if trader == nil or waterproofer == nil then
        return false
    end

    local ok_wool, beefalowool_num = pcall(trader.GetCurrentNum, trader, "beefalowool")
    local ok_cactus, cactus_flower_num = pcall(trader.GetCurrentNum, trader, "cactus_flower")
    if not ok_wool or not ok_cactus then
        return false
    end

    local waterproof = waterproofer.GetEffectiveness and waterproofer:GetEffectiveness() or 0
    return (beefalowool_num or 0) >= 25
        and (cactus_flower_num or 0) >= 25
        and (waterproof or 0) >= 1
end

---穿上装备
---@param owner ent 装备的拥有者
function stella_hat_skin_manager:Equip(owner)
    -- 先清理一次，避免昼夜刷新/状态切换导致特效叠加
    RemoveBodyFx(owner, "stella_hat_skin_1_plus_fx_front")
    RemoveBodyFx(owner, "stella_hat_skin_1_plus_fx_back")
    RemoveBodyFx(owner, "stella_hat_skin_1_plus_fx_side")
    ClearHatVisual(owner)
    local fx_1 = SpawnPrefab("stella_hat_skin_1_plus_fx")
    fx_1:AddBodyFx(owner, "stella_hat_skin_1_plus_fx_front", "idle_front", 0, 130, 0)
    local fx_2 = SpawnPrefab("stella_hat_skin_1_plus_fx")
    fx_2:AddBodyFx(owner, "stella_hat_skin_1_plus_fx_back", "idle_back", 0, 120, 1)
    local fx_3 = SpawnPrefab("stella_hat_skin_1_plus_fx")
    fx_3:AddBodyFx(owner, "stella_hat_skin_1_plus_fx_side", "idle_side", -110, 130, 0)
    -- if self:IsTradeUnlockReady() then

    -- else
    -- owner.AnimState:OverrideSymbol("swap_hat", self.inst["pifu"], 'swap_hat')
    -- owner.AnimState:Show("HAT")
    -- owner.AnimState:Hide("HAIR_HAT")
    -- owner.AnimState:Show("HAIR_NOHAT")
    -- owner.AnimState:Show("HAIR")
    -- owner.AnimState:Show("HEAD")
    -- owner.AnimState:Hide("HEAD_HAT")
    -- owner.AnimState:Hide("HEAD_HAT_NOHELM")
    -- owner.AnimState:Hide("HEAD_HAT_HELM")
    -- end
end

---脱下装备
---@param owner ent 装备的拥有者
function stella_hat_skin_manager:UnEquip(owner)
    -- 卸下时不看当前条件，直接清理所有可能残留状态
    RemoveBodyFx(owner, "stella_hat_skin_1_plus_fx_front")
    RemoveBodyFx(owner, "stella_hat_skin_1_plus_fx_back")
    RemoveBodyFx(owner, "stella_hat_skin_1_plus_fx_side")
    ClearHatVisual(owner)
end

return stella_hat_skin_manager
