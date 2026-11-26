---@diagnostic disable: undefined-global, lowercase-global
-- 虎鲨跟随保障组件
--
-- 原版宠物（阿比盖尔 / 小沃比）是怎么做的：
--   1. inst.components.follower:KeepLeaderOnAttacked()
--      —— 原版 follower 组件里有个 onattacked：只要"攻击者就是自己的 leader"就 SetLeader(nil)。
--         所以玩家误伤一下宠物，宠物就永远不跟了。沃比和阿比盖尔都用这句把这个回调摘掉。
--         ★ 虎鲨之前漏了这一句，这就是"玩家打一下就不跟随"的主因。
--   2. followermemory 组件：记住主人的 userid，主人重登之后自动认回来。
--
-- 这里做一个等价的组件，另外加一个看门狗，把"其他情况"也一起兜住：
-- 主人下线 / 换图 / 掉线重连 / 被打死又复活 / 被别的代码 SetLeader(nil)，都会自动认回主人。

local CHECK_PERIOD = 3      -- 看门狗间隔（秒）
local REUNITE_RANGE = 60    -- 没有记录主人时（比如刚生成），多大范围内找 stella

local SharkFollow = Class(function(self, inst)
    self.inst = inst
    self.owner_userid = nil
    self.owner_prefab = nil
    self.task = nil

    if inst.components.follower ~= nil then
        -- ★ 关键的一行，原版沃比/阿比盖尔都有，虎鲨不能少
        inst.components.follower:KeepLeaderOnAttacked()
    end

    inst:ListenForEvent("leaderchanged", function(inst, data)
        self:OnLeaderChanged(data ~= nil and data.new or nil)
    end)

    self.task = inst:DoPeriodicTask(CHECK_PERIOD, function() self:EnsureLeader() end)
end)

function SharkFollow:OnLeaderChanged(leader)
    if leader ~= nil and leader:IsValid() and leader:HasTag("player") then
        self.owner_userid = leader.userid
        self.owner_prefab = leader.prefab
        self.inst.stella_owner = leader
    end
end

--- 主动认主
function SharkFollow:SetOwner(player)
    if player == nil or not player:IsValid() then
        return
    end
    self.owner_userid = player.userid
    self.owner_prefab = player.prefab
    self.inst.stella_owner = player
    if self.inst.components.follower ~= nil then
        self.inst.components.follower:SetLeader(player)
    end
end

local function FindRememberedOwner(self)
    if self.owner_userid == nil then
        return nil
    end
    for _, v in ipairs(AllPlayers) do
        if v.userid == self.owner_userid and v:IsValid() and not v:IsInLimbo() then
            return v
        end
    end
    return nil
end

local function FindNearbyOwner(self)
    local x, y, z = self.inst.Transform:GetWorldPosition()
    local best, bestdist
    for _, v in ipairs(AllPlayers) do
        if v.prefab == "stella" and v:IsValid() and not v:IsInLimbo() and not v:HasTag("playerghost") then
            local d = v:GetDistanceSqToPoint(x, y, z)
            if best == nil or d < bestdist then
                best, bestdist = v, d
            end
        end
    end
    if best ~= nil and bestdist <= REUNITE_RANGE * REUNITE_RANGE then
        return best
    end
    return nil
end

function SharkFollow:EnsureLeader()
    if self.inst.components.follower == nil then
        return
    end

    local leader = self.inst.components.follower.leader
    if leader ~= nil and leader:IsValid() then
        self.inst.stella_owner = leader
        return
    end

    -- 主人丢了：先找记录里的主人（重登 / 上下地回来都能认回），找不到再就近认一个 stella
    local owner = FindRememberedOwner(self) or FindNearbyOwner(self)
    if owner ~= nil then
        self:SetOwner(owner)
    end
end

function SharkFollow:OnSave()
    if self.owner_userid == nil then
        return nil
    end
    return {
        owner_userid = self.owner_userid,
        owner_prefab = self.owner_prefab,
    }
end

function SharkFollow:OnLoad(data)
    if data ~= nil then
        self.owner_userid = data.owner_userid
        self.owner_prefab = data.owner_prefab
    end
end

function SharkFollow:OnRemoveFromEntity()
    if self.task ~= nil then
        self.task:Cancel()
        self.task = nil
    end
end

return SharkFollow
