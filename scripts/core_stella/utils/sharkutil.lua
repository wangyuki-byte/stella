---@diagnostic disable: undefined-global, lowercase-global
-- 虎鲨宠物通用工具
-- 目标只有一个：虎鲨只打怪物，绝对不会伤害玩家、玩家的随从和玩家的建筑。

local SharkUtil = {}

-- 永远不碰的东西
local NEVER_TAGS = {
    "player",
    "playerghost",
    "playercontrolled",
    "companion",
    "structure",
    "INLIMBO",
    "NOCLICK",
    "FX",
    "DECOR",
}

-- 只打带这些标签的东西
local MONSTER_TAGS = {
    "monster",
    "hostile",
    "epic",
}

local function HasAnyTagOf(inst, tags)
    for i = 1, #tags do
        if inst:HasTag(tags[i]) then
            return true
        end
    end
    return false
end

--- 拿虎鲨的主人（优先 stella_owner，其次 follower.leader）
function SharkUtil.GetOwner(inst)
    local owner = inst.stella_owner
    if owner ~= nil and owner:IsValid() then
        return owner
    end
    local follower = inst.components.follower
    local leader = follower ~= nil and follower.leader or nil
    if leader ~= nil and leader:IsValid() then
        return leader
    end
    return nil
end

-- 只记主人的砍树任务，不重发 finishedwork，避免触发手持工具的额外掉落。
function SharkUtil.OnFinishedWork(inst, data)
    if not data or data.action ~= ACTIONS.CHOP or not data.target or not data.target.prefab then
        return
    end
    local owner = SharkUtil.GetOwner(inst)
    local journal = owner and owner:HasTag("player") and owner.components.stella_journal
    if journal then
        journal:Record("chop", 1, data.target.prefab)
    end
end

function SharkUtil.IsMonster(guy)
    return guy ~= nil and guy:IsValid() and HasAnyTagOf(guy, MONSTER_TAGS)
end

--- 虎鲨可以打的目标：必须是怪物，且不是玩家 / 主人 / 主人的其他随从 / 同类
function SharkUtil.IsValidPrey(inst, guy)
    if guy == nil or not guy:IsValid() or guy == inst then
        return false
    end
    if HasAnyTagOf(guy, NEVER_TAGS) then
        return false
    end
    if guy.prefab == "stella_tigershark" or guy.prefab == "stella_sharkitten" then
        return false
    end

    local owner = SharkUtil.GetOwner(inst)
    if owner ~= nil then
        if guy == owner then
            return false
        end
        -- 主人的其他随从（猪人、猫、小飞龙……）也不打
        if guy.components.follower ~= nil and guy.components.follower.leader == owner then
            return false
        end
    end

    if guy.components.combat == nil or guy.components.health == nil then
        return false
    end

    return SharkUtil.IsMonster(guy)
end

--- 把虎鲨的 combat 改造成"只对怪物有效"
--- SetTarget / CanTarget / DoAttack 三层都兜住，保证任何调用路径都伤不到玩家
function SharkUtil.ApplyMonsterOnlyCombat(inst)
    local combat = inst.components.combat
    if combat == nil or inst._stella_monster_only then
        return
    end
    inst._stella_monster_only = true

    local old_CanTarget = combat.CanTarget
    combat.CanTarget = function(self, target)
        return SharkUtil.IsValidPrey(inst, target) and old_CanTarget(self, target)
    end

    local old_SetTarget = combat.SetTarget
    combat.SetTarget = function(self, target)
        if target ~= nil and not SharkUtil.IsValidPrey(inst, target) then
            return
        end
        return old_SetTarget(self, target)
    end

    -- 最后一道保险：伤害真正落下去之前再挡一次（地面震荡走的就是 DoAttack）
    local old_DoAttack = combat.DoAttack
    combat.DoAttack = function(self, target, ...)
        if not SharkUtil.IsValidPrey(inst, target or self.target) then
            return
        end
        return old_DoAttack(self, target, ...)
    end

    combat:SetRetargetFunction(1, function(inst)
        -- 优先打主人正在打的目标
        local owner = SharkUtil.GetOwner(inst)
        if owner ~= nil and owner.components.combat ~= nil then
            local target = owner.components.combat.target
            if SharkUtil.IsValidPrey(inst, target) and inst.components.combat:CanTarget(target) then
                return target
            end
        end
        -- 然后自己找附近的怪物
        return FindEntity(
            inst,
            16,
            function(guy)
                return SharkUtil.IsValidPrey(inst, guy) and inst.components.combat:CanTarget(guy)
            end,
            { "_combat" },
            { "player", "playerghost", "playercontrolled", "INLIMBO" }
        )
    end)

    combat:SetKeepTargetFunction(function(inst, target)
        return SharkUtil.IsValidPrey(inst, target)
    end)
end

--------------------------------------------------------------------------
-- 落地践踏：只采天然的树和石头
-- 绝对不碰玩家的建筑、箱子、墙、田地等等
--------------------------------------------------------------------------

local FARM_MUST_TAGS = { "_workable" }
local FARM_NO_TAGS = { "INLIMBO", "NOCLICK", "player", "playerghost", "playercontrolled", "structure", "companion" }

local function IsNaturalResource(ent)
    return ent:HasTag("tree") or ent:HasTag("boulder") or ent:HasTag("rock")
end

--- 落地时把半径内的天然树/石头顺手采了（对玩家只有好处，没有坏处）
function SharkUtil.StompHarvest(inst, radius)
    if inst.Transform == nil then
        return
    end
    radius = radius or 8
    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, radius, FARM_MUST_TAGS, FARM_NO_TAGS)
    for _, ent in ipairs(ents) do
        if ent:IsValid() and IsNaturalResource(ent) then
            local workable = ent.components.workable
            if workable ~= nil and workable:CanBeWorked() then
                workable:WorkedBy(inst, 1)
            end
        end
    end
end

--------------------------------------------------------------------------
-- 水陆形态切换
--
-- 参考 1505270912 里虎鲨的 MakeWater / MakeGround / OnWaterChange：
--   * 在海里  -> SGstella_tigershark_water + tigershark_water_build + aquatic 标签 + 关掉影子
--   * 在陆上  -> SGstella_tigershark_ground + tigershark_ground_build + 去掉 aquatic + 打开影子
-- 参考 mod 是挂 tiletracker 组件做的；这里改成低频轮询，少依赖一个组件，逻辑也更好读。
-- 切换统一走 UpdateWaterForm，状态机里不再自己换 SG（中途换 SG 容易把当前状态搞坏）。
--------------------------------------------------------------------------

local WATER_BUILD = "tigershark_water_build"
local WATER_RIPPLES_BUILD = "tigershark_water_ripples_build"
local GROUND_BUILD = "tigershark_ground_build"
local WATER_STATEGRAPH = "SGstella_tigershark_water"
local GROUND_STATEGRAPH = "SGstella_tigershark_ground"

local OCEAN_TILE_NAMES = {
    "OCEAN_SWELL",
    "OCEAN_COASTAL",
    "OCEAN_COASTAL_SHORE",
    "OCEAN_ROUGH",
    "OCEAN_BRINEPOOL",
    "OCEAN_BRINEPOOL_SHORE",
    "OCEAN_WATERLOG",
    "OCEAN_HAZARDOUS",
}

--- 脚底下是不是海
function SharkUtil.IsOnOcean(inst)
    if inst.Transform == nil or TheWorld == nil or TheWorld.Map == nil then
        return false
    end
    local map = TheWorld.Map
    local x, y, z = inst.Transform:GetWorldPosition()
    local tile = map:GetTile(map:GetTileCoordsAtPoint(x, y, z))
    for i = 1, #OCEAN_TILE_NAMES do
        if tile == GROUND[OCEAN_TILE_NAMES[i]] then
            return true
        end
    end
    return false
end

--- 切成水中形态
function SharkUtil.MakeWaterForm(inst)
    if inst._stella_aquatic then
        return
    end
    inst._stella_aquatic = true
    inst:AddTag("aquatic")
    inst.AnimState:SetBuild(WATER_BUILD)
    inst.AnimState:AddOverrideBuild(WATER_RIPPLES_BUILD)
    if inst.DynamicShadow ~= nil then
        inst.DynamicShadow:Enable(false)
    end
    inst.CanFly = false
    inst:ClearStateGraph()
    inst:SetStateGraph(WATER_STATEGRAPH)
end

--- 切回陆地形态
function SharkUtil.MakeGroundForm(inst)
    if inst._stella_aquatic == false then
        return
    end
    inst._stella_aquatic = false
    inst:RemoveTag("aquatic")
    -- 不摘掉 ripple 的 override build 的话，上岸以后身上还会一直带着那层水花
    inst.AnimState:ClearOverrideBuild(WATER_RIPPLES_BUILD)
    inst.AnimState:SetBuild(GROUND_BUILD)
    if inst.DynamicShadow ~= nil then
        inst.DynamicShadow:Enable(true)
    end
    inst.CanFly = false
    inst:ClearStateGraph()
    inst:SetStateGraph(GROUND_STATEGRAPH)
end

--- 按脚下地皮把形态切对。低频调用即可（虎鲨 prefab 里挂了 0.5 秒的轮询）
function SharkUtil.UpdateWaterForm(inst)
    if inst.sg == nil or inst.AnimState == nil or inst._stella_aquatic == nil then
        return
    end
    -- 扑击 / 忙的时候先不动，免得把正在播的动作打断、或者在半空换形态
    if inst.sg:HasStateTag("specialattack") or inst.sg:HasStateTag("busy") then
        return
    end
    local _, y = inst.Transform:GetWorldPosition()
    if y > 1 then
        return
    end

    local want_water = SharkUtil.IsOnOcean(inst)
    if want_water == inst._stella_aquatic then
        return
    end
    if want_water then
        SharkUtil.MakeWaterForm(inst)
    else
        SharkUtil.MakeGroundForm(inst)
    end
end

return SharkUtil
