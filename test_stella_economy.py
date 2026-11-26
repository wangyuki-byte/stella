"""Offline LuaJIT regression: python -I test_stella_economy.py [mod_directory].
Requires existing lupa (pip install lupa); does not launch DST or alter save files.
Runs the real economy, RPC, hooks and journal manager against deterministic DST
inventory/entity mocks, including failures, save/load and hostile arguments.
"""
from pathlib import Path
import sys
import zipfile
import re
try:
    from lupa.luajit21 import LuaRuntime
except ImportError:
    raise SystemExit("Install lupa with a LuaJIT 2.1 runtime: python -m pip install lupa")

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent
lua = LuaRuntime(unpack_returned_tuples=True)
lua.globals().MODROOT = str(ROOT).replace("\\", "/")

# Syntax-check the implementation in the game's Lua 5.1/LuaJIT dialect.
for relative in (
    "scripts/components/stella_economy.lua",
    "scripts/core_stella/data/economy.lua",
    "scripts/core_stella/economy_rpc.lua",
    "scripts/core_stella/hooks/stella_economy.lua",
    "scripts/core_stella/journal_questmanager.lua",
    "scripts/prefabs/stella_coins.lua",
):
    result = lua.eval("loadstring")(ROOT.joinpath(relative).read_text(encoding="utf-8"), relative)
    if isinstance(result, tuple):
        raise AssertionError(f"Lua syntax error: {relative}: {result[1]}")

lua.execute(r'''
package.path = MODROOT .. "/scripts/?.lua;" .. package.path
Class = function(constructor)
    local class = {}; class.__index = class
    return setmetatable(class, { __call = function(_, ...)
        local object = setmetatable({}, class); constructor(object, ...); return object
    end })
end
TUNING = { STACK_SIZE_SMALLITEM = 40, TOTAL_DAY_TIME = 480 }
STRINGS = { NAMES = {} }
local time, guid = 10, 100
GetTime = function() return time end
local function advance(seconds) time = time + seconds end
Prefabs = {}
local failures, entities, tests = {}, {}, 0
local function eq(a, b, name)
    assert(a == b, (name or "equality") .. ": expected " .. tostring(b) .. ", got " .. tostring(a))
end
local function check(name, fn)
    failures = {}; fn(); tests = tests + 1; print("PASS " .. name)
end
local function entity(prefab, tags)
    guid = guid + 1
    local inst = { prefab = prefab, GUID = guid, components = {}, tags = tags or {}, x = 0, z = 0, events = {} }
    entities[#entities + 1] = inst
    function inst:IsValid() return not self.removed end
    function inst:HasTag(tag) return self.tags[tag] == true end
    function inst:AddTag(tag) self.tags[tag] = true end
    function inst:IsInLimbo() return self.limbo == true end
    function inst:GetDistanceSqToInst(other) return (self.x - other.x)^2 + (self.z - other.z)^2 end
    function inst:PushEvent(event, data)
        for _, callback in ipairs(self.events[event] or {}) do callback(self, data) end
    end
    function inst:ListenForEvent(event, callback)
        self.events[event] = self.events[event] or {}; table.insert(self.events[event], callback)
    end
    function inst:Remove()
        if self.components.inventoryitem and self.components.inventoryitem.owner then
            self.components.inventoryitem:RemoveFromOwner(true)
        end
        self.removed = true
    end
    inst.Transform = { SetPosition = function(_, x, y, z) inst.x, inst.z = x, z end }
    return inst
end
local function item(prefab, n)
    local inst = entity(prefab)
    local invitem = { inst = inst }
    inst.components.inventoryitem = invitem
    function invitem:OnPutInInventory(owner) self.owner = owner; inst.limbo = true end
    function invitem:OnRemoved() self.owner = nil; inst.limbo = false end
    function invitem:RemoveFromOwner()
        local owner = self.owner
        if owner then
            local holder = owner.components.inventory or owner.components.container
            holder:RemoveItem(inst, true)
        end
    end
    if prefab ~= "axe" then
        local stack = { inst = inst, maxsize = 40, stacksize = n or 1 }
        inst.components.stackable = stack
        function stack:StackSize() return self.stacksize end
        function stack:SetStackSize(size)
            assert(size >= 1, "DST stack replica cannot encode a zero-sized stack")
            self.stacksize = size
            if failures.stack_once then failures.stack_once = nil; error("injected stack setter failure") end
        end
        function stack:SetIgnoreMaxSize(enabled)
            if enabled and not self.originalmaxsize then self.originalmaxsize, self.maxsize = self.maxsize, math.huge
            elseif not enabled and self.originalmaxsize then self.maxsize, self.originalmaxsize = self.originalmaxsize, nil end
        end
        function stack:CanStackWith(other) return self.inst.prefab == other.prefab end
    end
    if prefab == "berries" or prefab == "monstermeat" or prefab == "meatballs" then
        local perish = { perishremainingtime = 400 }
        inst.components.perishable = perish
        function perish:Dilute(n, remaining)
            self.perishremainingtime = (self.perishremainingtime * inst.components.stackable:StackSize() + n * remaining)
                / (inst.components.stackable:StackSize() + n)
        end
    end
    return inst
end
SpawnPrefab = function(prefab)
    if failures.spawn == prefab then return nil end
    if failures.spawn_after then
        failures.spawn_after = failures.spawn_after - 1
        if failures.spawn_after <= 0 then error("injected spawn error") end
    end
    return item(prefab)
end
local function inventory(owner, maximum, isbag)
    local holder = { inst = owner, maxslots = maximum, numslots = maximum, itemslots = {}, slots = {}, acceptsstacks = true }
    holder.slots = holder.itemslots
    function holder:GetActiveItem() return self.activeitem end
    function holder:SetActiveItem(inst) self.activeitem = inst end
    function holder:GetOverflowContainer() return self.backpack end
    function holder:CanTakeItemInSlot(inst, slot) return not self.blocked end
    function holder:RemoveItem(inst, wholestack, checkall, keepoverstacked)
        local stack = inst.components.stackable
        if isbag and self.infinitestacksize and stack then
            if keepoverstacked and stack.originalmaxsize and stack:StackSize() > stack.originalmaxsize then
                local split = SpawnPrefab(inst.prefab)
                stack:SetStackSize(stack:StackSize() - stack.originalmaxsize)
                split.components.stackable:SetStackSize(stack.originalmaxsize)
                return split
            end
            if not self.ignoreoverstacked and stack:StackSize() > (stack.originalmaxsize or stack.maxsize) then
                error("native Container removal would spawn and drop excess")
            end
            stack:SetIgnoreMaxSize(false)
        end
        if failures.remove_once then failures.remove_once = nil; error("injected removal error") end
        for slot, present in pairs(self.slots) do if present == inst then self.slots[slot] = nil end end
        if self.activeitem == inst then self.activeitem = nil end
        inst.components.inventoryitem:OnRemoved()
        return inst
    end
    function holder:GiveItem(inst, slot)
        if failures.give_once then
            failures.give_once = nil
            inst.limbo = false -- emulate GiveItem dropping its output instead of delivering it
            return false
        end
        if failures.give_throw then failures.give_throw = nil; error("injected delivery error") end
        if slot and not self.slots[slot] then
            self.slots[slot] = inst; inst.components.inventoryitem:OnPutInInventory(owner); return slot
        end
        return false
    end
    function holder:Has(prefab, n)
        local sum = 0
        for _, inst in pairs(self.slots) do
            if inst.prefab == prefab then sum = sum + (inst.components.stackable and inst.components.stackable:StackSize() or 1) end
        end
        return sum >= n, sum
    end
    function holder:ConsumeByName(prefab, n)
        for slot, inst in pairs(self.slots) do
            if n > 0 and inst.prefab == prefab then
                local size = inst.components.stackable:StackSize()
                local take = math.min(size, n); n = n - take
                if take == size then self:RemoveItem(inst, true); inst:Remove()
                else inst.components.stackable:SetStackSize(size - take) end
            end
        end
        assert(n == 0, "missing journal turn-in material")
    end
    if isbag then owner.components.container = holder else owner.components.inventory = holder end
    return holder
end
local function put(holder, slot, prefab, n)
    local inst = item(prefab, n); holder.slots[slot] = inst
    if holder.infinitestacksize then inst.components.stackable:SetIgnoreMaxSize(true) end
    inst.components.inventoryitem:OnPutInInventory(holder.inst); return inst
end
local function player(maximum, bagmax)
    local inst = entity("stella", { player = true, stella = true }); inst.userid = "KU_" .. inst.GUID
    inst.components.health = { IsDead = function() return false end }
    inventory(inst, maximum or 15)
    if bagmax then
        local bag = entity("backpack"); inventory(bag, bagmax, true)
        inst.components.inventory.backpack = bag.components.container
    end
    return inst
end
local function source(service)
    local inst = entity("stella_town_furniture", { stella_town_furniture = true })
    inst._town_service = service; return inst
end
local DATA = require("core_stella/data/economy")
for _, catalog in pairs(DATA.catalogs) do for _, product in ipairs(catalog) do Prefabs[product.prefab] = true end end
Prefabs.stella_coins = true
local Economy = require("components/stella_economy")
TheWorld = entity("forest"); TheWorld.ismastersim = true; TheWorld.state = { cycles = 5 }
local economy = Economy(TheWorld); TheWorld.components.stella_economy = economy
local function open(p, service)
    local panel = source(service); eq(economy:OpenService(p, service, panel), true); return panel
end
check("single currency and global no-arbitrage catalog", function()
    eq(DATA.CURRENCY_PREFAB, "stella_coins")
    local buys, sells = {}, {}
    for _, catalog in pairs(DATA.catalogs) do for _, product in ipairs(catalog) do
        assert(product.prefab ~= DATA.CURRENCY_PREFAB)
        if product.buy then buys[product.prefab] = math.min(buys[product.prefab] or math.huge, product.buy) end
        if product.sell then sells[product.prefab] = math.max(sells[product.prefab] or 0, product.sell) end
    end end
    for prefab, value in pairs(sells) do assert(not buys[prefab] or value < buys[prefab], prefab) end
end)
check("count main inventory backpack and cursor; exclude remote containers and duplicates", function()
    local p = player(2, 2); local inv = p.components.inventory
    local a = put(inv, 1, "stella_coins", 12); put(inv.backpack, 1, "stella_coins", 17)
    inv.activeitem = item("stella_coins", 4); inv.activeitem.components.inventoryitem:OnPutInInventory(p)
    local chest = entity("treasurechest"); inventory(chest, 10, true); put(chest.components.container, 1, "stella_coins", 99)
    inv.opencontainers = { [chest] = true }
    eq(economy:Balance(p), 33)
    inv.activeitem = a; eq(economy:Balance(p), 29)
    inv.backpack.slots[2] = a; eq(economy:Balance(p), 29)
end)
check("debit uses exact stacks across inventory backpack cursor", function()
    local p = player(2, 2); local inv = p.components.inventory
    put(inv, 1, "stella_coins", 5); put(inv.backpack, 1, "stella_coins", 8)
    inv.activeitem = item("stella_coins", 4); inv.activeitem.components.inventoryitem:OnPutInInventory(p)
    local ok, receipt = economy:TryDebit(p, 15); eq(ok, true); eq(economy:Balance(p), 2)
    eq(economy:Refund(p, receipt), true); eq(economy:Balance(p), 17)
    eq(economy:Refund(p, receipt), false); eq(economy:Refund(p, { amount = 999 }), false)
end)
check("overstacked backpack debit/rollback never spawns or drops excess", function()
    local p = player(1, 1); local inv = p.components.inventory
    inv.backpack.infinitestacksize = true
    local original = put(inv.backpack, 1, "stella_coins", 80)
    failures.spawn = "stella_coins"
    eq(economy:PayAtomic(p, 80, "rent", function() return false end), false)
    eq(economy:Balance(p), 80); eq(inv.backpack.slots[1], original)
    eq(original.components.stackable.maxsize, math.huge); eq(inv.backpack.ignoreoverstacked, nil)
    eq(economy:PayAtomic(p, 80, "rent", function() return true end), true)
    eq(economy:Balance(p), 0)
end)
check("malicious amount quantity product service and spoofed ownership rejected", function()
    local p = player(); put(p.components.inventory, 1, "stella_coins", 100)
    local s = open(p, "silk")
    for _, n in ipairs({ -1, 0, .5, 100, math.huge, 0/0, "1" }) do eq(economy:Buy(p, "silk", "silk", n, s), false) end
    for _, n in ipairs({ -1, 0, .5, math.huge, 0/0, "1", 10000 }) do
        eq(economy:Credit(p, n), false); eq(economy:TryDebit(p, n), false)
    end
    eq(economy:Buy(p, "silk", "stella_coins", 1, s), false)
    eq(economy:Buy(p, "tea", "fruit_drink", 1, s), false)
    eq(economy:Sell(p, "silk", "stella_coins", 1, s), false)
    local other = player(); p.components.inventory.slots[2] = item("stella_coins", 1000)
    p.components.inventory.slots[2].components.inventoryitem.owner = other
    eq(economy:Balance(p), 100)
end)
check("credit cap integers and no-space rollback without drops", function()
    local p = player(1); local inst = put(p.components.inventory, 1, "stella_coins", 40)
    eq(economy:Credit(p, 1), false); eq(economy:Balance(p), 40)
    inst.components.stackable.stacksize = DATA.MAX_BALANCE
    eq(economy:Credit(p, 1), false); eq(economy:Balance(p), DATA.MAX_BALANCE)
end)
check("buy only commits after merchandise fits including freed payment slot", function()
    local p = player(1); put(p.components.inventory, 1, "stella_coins", 8)
    local s = open(p, "silk"); eq(economy:Buy(p, "silk", "silk", 1, s), true)
    eq(economy:Balance(p), 0); eq(economy:Count(p, "silk"), 1)
    local q = player(1); local original = put(q.components.inventory, 1, "stella_coins", 10)
    local panel = open(q, "silk"); eq(economy:Buy(q, "silk", "silk", 1, panel), false)
    eq(economy:Balance(q), 10); eq(q.components.inventory.slots[1], original)
end)
check("missing prefab or SpawnPrefab failure never deducts coins", function()
    local p = player(); put(p.components.inventory, 1, "stella_coins", 40); local s = open(p, "silk")
    Prefabs.silk = nil; eq(economy:Buy(p, "silk", "silk", 1, s), false); Prefabs.silk = true
    failures.spawn = "silk"; eq(economy:Buy(p, "silk", "silk", 1, s), false)
    eq(economy:Balance(p), 40)
end)
check("failure after output preparation restores original coin stack and entity", function()
    local p = player(); local original = put(p.components.inventory, 1, "stella_coins", 40)
    local s = open(p, "silk"); failures.give_once = true
    eq(economy:Buy(p, "silk", "silk", 1, s), false)
    eq(economy:Balance(p), 40); eq(economy:Count(p, "silk"), 0); eq(p.components.inventory.slots[1], original)
end)
check("failure on second delivery rolls back first delivery and existing merged stacks", function()
    local p = player(5); put(p.components.inventory, 1, "stella_coins", 999)
    local original = put(p.components.inventory, 2, "silk", 39); local s = open(p, "silk")
    local inv, calls = p.components.inventory, 0; local give = inv.GiveItem
    inv.GiveItem = function(self, ...)
        calls = calls + 1; if calls == 2 then return false end; return give(self, ...)
    end
    eq(economy:Buy(p, "silk", "silk", 99, s), false)
    eq(economy:Balance(p), 999); eq(economy:Count(p, "silk"), 39)
    eq(original.components.stackable:StackSize(), 39)
end)
check("buy-sell roundtrip loses money and batch 99 succeeds", function()
    local p = player(10); put(p.components.inventory, 1, "stella_coins", 999)
    local s = open(p, "silk"); eq(economy:Buy(p, "silk", "silk", 99, s), true)
    eq(economy:Balance(p), 207); eq(economy:Count(p, "silk"), 99)
    eq(economy:Sell(p, "silk", "silk", 99, s), true)
    eq(economy:Balance(p), 405); eq(economy:Count(p, "silk"), 0)
end)
check("failed sale restores exact perishability material entity and coins", function()
    local p = player(2); local original = put(p.components.inventory, 1, "monstermeat", 10)
    original.components.perishable.perishremainingtime = 11
    local s = open(p, "silk"); failures.give_throw = true
    eq(economy:Sell(p, "silk", "monstermeat", 5, s), false)
    eq(economy:Count(p, "monstermeat"), 10); eq(economy:Balance(p), 0)
    eq(original.components.perishable.perishremainingtime, 11)
end)
check("atomic rent commit false/throw restores entities without spawning and calls rollback", function()
    local p = player(1); local original = put(p.components.inventory, 1, "stella_coins", 40)
    local state, rolled = 0, 0
    failures.spawn = "stella_coins"
    eq(economy:PayAtomic(p, 40, "rent", function() state = 1; return false end,
        function() state = 0; rolled = rolled + 1 end), false)
    eq(economy:Balance(p), 40); eq(p.components.inventory.slots[1], original); eq(state, 0); eq(rolled, 1)
    eq(economy:PayAtomic(p, 40, "rent", function() state = 2; error("rent failed") end,
        function() state = 0; rolled = rolled + 1 end), false)
    eq(economy:Balance(p), 40); eq(state, 0); eq(rolled, 2)
    eq(economy:PayAtomic(p, 40, "rent", function() state = 3; return true end), true)
    eq(economy:Balance(p), 0); eq(state, 3)
end)
check("atomic reentrant debit blocked and lock released after errors", function()
    local p = player(); put(p.components.inventory, 1, "stella_coins", 40)
    eq(economy:PayAtomic(p, 5, "rent", function() eq(economy:TryDebit(p, 1), false); return false end), false)
    eq(economy:Balance(p), 40); eq(economy:TryDebit(p, 1), true); eq(economy:Balance(p), 39)
end)
check("physical service and bound session required on every transaction", function()
    local p = player(); put(p.components.inventory, 1, "stella_coins", 40)
    local s = source("silk"); eq(economy:Buy(p, "silk", "silk", 1, s), false)
    eq(economy:OpenService(p, "silk", s), true); s.x = 7
    eq(economy:Buy(p, "silk", "silk", 1, s), false); s.x = 0
    local other = source("silk"); eq(economy:Buy(p, "silk", "silk", 1, other), false)
    advance(121); eq(economy:Buy(p, "silk", "silk", 1, s), false)
    eq(economy:OpenService(p, "silk", s), true); s.removed = true
    eq(economy:Buy(p, "silk", "silk", 1, s), false); eq(economy:Balance(p), 40)
end)
check("read-only backpack and ghost cannot transact", function()
    local p = player(1, 1); put(p.components.inventory.backpack, 1, "stella_coins", 40)
    p.components.inventory.backpack.readonlycontainer = true; eq(economy:Balance(p), 0)
    p.tags.playerghost = true; eq(economy:Credit(p, 1), false)
end)
local function monster(prefab, home)
    local inst = entity(prefab); inst.components.health = { IsDead = function() return true end }
    inst.components.combat = { IsAlly = function() return false end }
    if home then inst.components.homeseeker = { home = home } end
    return inst
end
check("final-death whitelist one reward per victim; no walls pets summons or environment", function()
    local p = player(); local v = monster("hound")
    eq(economy:RewardKill(v, p), true); eq(economy:RewardKill(v, p), false); eq(economy:Balance(p), 2)
    for _, prefab in ipairs({ "wall_stone", "pigman", "rabbit", "alterguardian_phase1", "alterguardian_phase2", "lavae" }) do
        eq(economy:RewardKill(monster(prefab), p), false)
    end
    local pet = monster("hound"); pet.tags.pet_hound = true; eq(economy:RewardKill(pet, p), false)
    local summon = monster("spider"); summon.summoned = true; eq(economy:RewardKill(summon, p), false)
    local follower = monster("spider"); follower._stella_economy_was_follower = true; eq(economy:RewardKill(follower, p), false)
    eq(economy:RewardKill(monster("hound"), nil), false)
    eq(economy:RewardKill(monster("hound"), monster("hound")), false)
    eq(economy:RewardKill(monster("hound", entity("warg")), p), false)
    local den = entity("spiderden"); den._stella_economy_playerbuilt = true
    eq(economy:RewardKill(monster("spider", den), p), false); eq(economy:Balance(p), 2)
end)
check("per-prefab daily and total threat budgets are bounded", function()
    local p = player()
    for _ = 1, DATA.KILL_PREFAB_DAILY_LIMIT do eq(economy:RewardKill(monster("spider"), p), true) end
    eq(economy:RewardKill(monster("spider"), p), false); eq(economy:Balance(p), 24)
    local bossplayer = player()
    for _ = 1, 3 do eq(economy:RewardKill(monster("dragonfly"), bossplayer), true) end
    eq(economy:RewardKill(monster("dragonfly"), bossplayer), false); eq(economy:Balance(bossplayer), 240)
    TheWorld.state.cycles = 6; eq(economy:RewardKill(monster("dragonfly"), bossplayer), true)
    TheWorld.state.cycles = 5
end)
-- Import the real hook and exercise saved player budgets/provenance/attribution.
local playerhooks, prefabhooks, serverhandlers, clienthandlers = {}, {}, {}, {}
AddPlayerPostInit = function(fn) playerhooks[#playerhooks + 1] = fn end
AddPrefabPostInit = function(prefab, fn) prefabhooks[prefab] = fn end
AddModRPCHandler = function(namespace, name, fn) serverhandlers[namespace .. "/" .. name] = fn end
AddClientModRPCHandler = function(namespace, name, fn) clienthandlers[namespace .. "/" .. name] = fn end
local sent = {}
package.preload.json = function() return {
    encode = function(snapshot) sent.snapshot = snapshot; return "encoded-snapshot" end,
    decode = function() return sent.snapshot end,
} end
SendModRPCToClient = function(rpc, userid, token, encoded, source) sent.userid, sent.token, sent.encoded, sent.source = userid, token, encoded, source end
GetClientModRPC = function(namespace, name) return namespace .. "/" .. name end
GetModRPC = GetClientModRPC
SendModRPCToServer = function(...) sent.server = {...} end
require("core_stella/hooks/stella_economy")
check("kill budget survives save/load and reconnect; other save data preserved", function()
    local p = player(); playerhooks[1](p)
    for _ = 1, 24 do eq(economy:RewardKill(monster("spider"), p), true) end
    local data = { original = "unchanged" }; p:OnSave(data); eq(data.original, "unchanged")
    local q = player(); playerhooks[1](q); q:OnLoad(data)
    eq(economy:RewardKill(monster("spider"), q), false)
    eq(q._stella_economy_killbudget.total, 24)
    q:OnLoad({ stella_economy_killbudget = { day = 5, total = 20, counts = { arbitrary = 999, spider = math.huge } } })
    eq(q._stella_economy_killbudget.counts.arbitrary, nil)
    eq(q._stella_economy_killbudget.counts.spider, nil)
end)
check("built nest and former follower provenance persist", function()
    local den = entity("spiderden"); prefabhooks.spiderden(den); den:PushEvent("onbuilt")
    local data = {}; den:OnSave(data); local loaded = entity("spiderden"); prefabhooks.spiderden(loaded); loaded:OnLoad(data)
    eq(loaded._stella_economy_playerbuilt, true)
    local v = monster("spider"); prefabhooks.spider(v); v:PushEvent("leaderchanged", { new = player() })
    local saved = {}; v:OnSave(saved); local w = monster("spider"); prefabhooks.spider(w); w:OnLoad(saved)
    eq(economy:RewardKill(w, player()), false)
end)
check("world death hook uses authoritative final afflicter; unrelated killed events pay nothing", function()
    prefabhooks.forest(TheWorld)
    local p = player(); local v = monster("hound")
    p:PushEvent("killed", { victim = v }); eq(economy:Balance(p), 0)
    TheWorld:PushEvent("entity_death", { inst = v, afflicter = p }); eq(economy:Balance(p), 2)
    TheWorld:PushEvent("entity_death", { inst = v, afflicter = p }); eq(economy:Balance(p), 2)
end)
check("physical fixture interaction sends private initial menu; receive token zero", function()
    local p = player(); local s = source("tea")
    eq(economy:OpenService(p, "tea", s), true)
    eq(sent.userid, p.userid); eq(sent.token, 0); eq(sent.snapshot.service, "tea")
    eq(sent.snapshot.success, true); assert(sent.snapshot.session)
    ThePlayer = p; local received = 0
    local remapped=source("tea");remapped.GUID=s.GUID+100000
    eq(sent.source,s)
    p:ListenForEvent("stella_economy_snapshot", function(_, data)
        eq(data.token, 0);eq(data.snapshot.source,remapped)
        assert(data.snapshot.source_guid~=remapped.GUID);received=received+1
    end)
    clienthandlers["stella_economy/snapshot"](0, "encoded-snapshot",remapped);eq(received,1)
    ThePlayer = nil
end)
check("same-room fixture validation prevents service RPC through a wall", function()
    local p = player(); local s = source("silk"); s._town_roomkey = "town:silk:front"
    put(p.components.inventory, 1, "stella_coins", 40)
    local permitted = false
    TheWorld.components.stella_townmanager = { CanUseFixture = function(_, fixture, who)
        eq(fixture, s); eq(who, p); return permitted
    end }
    eq(economy:OpenService(p, "silk", s), false)
    permitted = true; eq(economy:OpenService(p, "silk", s), true)
    permitted = false; eq(economy:Buy(p, "silk", "silk", 1, s), false); eq(economy:Balance(p), 40)
    TheWorld.components.stella_townmanager = nil
end)
check("RPC auth quantity whitelist replay rate limit and private snapshot", function()
    local handler = serverhandlers["stella_economy/request"]
    local p = player(); put(p.components.inventory, 1, "stella_coins", 40); local s = source("silk")
    handler(p, "open", s, "silk", "", 1, 1); eq(sent.userid, p.userid); eq(sent.snapshot.success, true)
    handler(p, "buy", s, "silk", "silk", 1, 2); eq(economy:Count(p, "silk"), 0)
    advance(.3); handler(p, "buy", s, "silk", "silk", 1, 2); eq(economy:Count(p, "silk"), 1)
    advance(.3); handler(p, "buy", s, "silk", "silk", 1, 2); eq(economy:Count(p, "silk"), 1)
    advance(.3); handler(p, "mint", s, "silk", "silk", 99, 3); eq(economy:Balance(p), 32)
    advance(.3); handler(p, "buy", s, "silk", "silk", .1, 3); eq(economy:Balance(p), 32)
    local q = player(); advance(.3); handler(q, "buy", s, "silk", "silk", 1, 1)
    eq(sent.userid, q.userid); eq(sent.snapshot.success, false)
end)
check("RPC rent binds inn service and delegates only valid duration and source", function()
    local p = player(); local s = source("inn"); local calls = 0
    TheWorld.components.stella_townmanager = {
        RentRoom = function(_, who, id, days, source)
            eq(who, p); eq(id, "town:inn:normal_1"); eq(days, 2); eq(source, s); calls = calls + 1; return true
        end,
        GetRentalSnapshot = function() return { { id = "normal_1", rent = 40 } } end,
    }
    local handler = serverhandlers["stella_economy/request"]
    handler(p, "open", s, "inn", "", 1, 1)
    advance(.3); handler(p, "rent", s, "inn", "town:inn:normal_1", 8, 2); eq(calls, 0)
    advance(.3); handler(p, "rent", s, "inn", "town:inn:normal_1", 2, 3); eq(calls, 1)
    advance(.3); s.x = 7; handler(p, "rent", s, "inn", "town:inn:normal_1", 2, 4); eq(calls, 1)
end)
-- Use the complete existing journal/task definitions, not a replacement manager.
local JournalData = require("core_stella/data/journal")
local Manager = require("core_stella/journal_questmanager")
local function journal(p)
    local j = { inst = p, luck = 100, corelia = 0, synced = 0, given = 0 }
    function j:IsAlive() return true end
    function j:QueueSync() self.synced = self.synced + 1 end
    function j:Reply(message, success) self.message = message; return success == true end
    function j:PrepareItems(items)
        if failures.journal_prepare then return nil end
        local output = {}; for _, entry in ipairs(items) do output[#output + 1] = item(entry[1], entry[2]) end
        return output
    end
    function j:GiveItems(items) self.given = self.given + #items; for _, inst in ipairs(items) do inst:Remove() end end
    function j:RestoreCorelia(n) self.corelia = self.corelia + n end
    return j
end
local function ready(manager, id)
    local q = manager:Definition(id); manager.published[id] = true; manager.quests[id].accepted = true
    manager.quests[id].progress = q.target
    for _, objective in ipairs(q.objectives or {}) do manager.facts[objective[1]] = objective[2] end
end
check("real task success rewards once; original luck/star/talent success preserved", function()
    local p = player(); local grants = 0; p.components.stella_talents = { Grant = function() grants = grants + 1 end }
    local j = journal(p); local m = Manager(j); ready(m, "story_01")
    eq(m:Claim("story_01"), true); eq(economy:Balance(p), 12); eq(j.luck, 112); eq(grants, 1)
    eq(m:Claim("story_01"), false); eq(economy:Balance(p), 12); eq(grants, 1)
    local saved = m:OnSave(); saved.version = 6
    local n = Manager(j); n:OnLoad(saved); eq(n:Claim("story_01"), false); eq(economy:Balance(p), 12)
    n:ResetAll(); ready(n, "story_01"); eq(n:Claim("story_01"), true); eq(economy:Balance(p), 12)
end)
check("old claimed tasks receive no back-pay even following task reset", function()
    local p = player(); local j = journal(p); local m = Manager(j)
    m:OnLoad({ version = 6, daily_day = 5, quests = { story_01 = { claimed = true, completions = 1 } } })
    eq(economy:Balance(p), 0); eq(m.economy_claims.story_01, true)
    m:ResetAll(); ready(m, "story_01"); eq(m:Claim("story_01"), true); eq(economy:Balance(p), 0)
end)
check("skip card completes original task but never grants copper", function()
    local p = player(); put(p.components.inventory, 1, "stella_task_skip_card", 2)
    local j = journal(p); local m = Manager(j)
    eq(m:Skip("story_01"), true); eq(economy:Balance(p), 0)
    eq(m:Skip("story_01"), false); eq(economy:Balance(p), 0)
    local _, cards = p.components.inventory:Has("stella_task_skip_card", 1); eq(cards, 1)
end)
check("failed copper/reward generation or inventory space preserves quest materials card and progress", function()
    local p = player(1); put(p.components.inventory, 1, "rocks", 40)
    local j = journal(p); local m = Manager(j); ready(m, "story_01")
    eq(m:Claim("story_01"), false); eq(m.quests.story_01.claimed, nil); eq(j.luck, 100); eq(j.given, 0)
    eq(m.economy_claims.story_01, nil); eq(m._claiming, nil)
    local q = player(); local k = journal(q); local n = Manager(k); ready(n, "story_01")
    failures.spawn = "stella_coins"; eq(n:Claim("story_01"), false); eq(economy:Balance(q), 0)
    failures.spawn = nil; failures.journal_prepare = true; eq(n:Claim("story_01"), false); eq(economy:Balance(q), 0)
end)
check("daily star contract tier once per world day, not per forced refresh; next day pays", function()
    local p = player(); local j = journal(p); local m = Manager(j)
    m.starcontract = { day = 5, id = "daily_1", amount = 3, claimed = false }
    ready(m, "daily_1"); eq(m:Claim("daily_1"), true); eq(economy:Balance(p), 32)
    m:RefreshDailyNow(); m.starcontract = { day = 5, id = "daily_1", amount = 3, claimed = false }
    m.quests.daily_1.claimed = false; ready(m, "daily_1")
    eq(m:Claim("daily_1"), true); eq(economy:Balance(p), 32)
    local saved = m:OnSave(); saved.version = 6; local n = Manager(j); n:OnLoad(saved)
    eq(n.economy_claims.daily_1, 5)
    TheWorld.state.cycles = 6; n:RefreshDailies(); n.starcontract = { day = 6, id = "daily_1", amount = 3, claimed = false }
    ready(n, "daily_1"); eq(n:Claim("daily_1"), true); eq(economy:Balance(p), 64)
    TheWorld.state.cycles = 5
end)
check("quest reward tiers match current definitions and all receipt keys remain bounded", function()
    eq(DATA.QuestReward(JournalData.quest_by_id.story_01), 12)
    eq(DATA.QuestReward(JournalData.quest_by_id.story_09), 24)
    eq(DATA.QuestReward(JournalData.quest_by_id.story_13), 40)
    eq(DATA.QuestReward(JournalData.quest_by_id.story_40), 80)
    local m = Manager(journal(player())); m:OnLoad({ version = 6, economy_claims = { injected = true, story_01 = -4, daily_1 = math.huge } })
    eq(m.economy_claims.injected, nil); eq(m.economy_claims.story_01, nil); eq(m.economy_claims.daily_1, nil)
end)
REGRESSION_TESTS = tests
''')

# Verify actual catalog existence without trusting the mock Prefabs registry.
data = lua.eval("require('core_stella/data/economy')")
dishes_source = ROOT.joinpath("scripts/core_stella/data/dishes.lua").read_text(encoding="utf-8")
mod_dishes = set(re.findall(r"dishes\.([a-zA-Z0-9_]+)\s*=", dishes_source))
game_bundle = ROOT.parent.parent.joinpath("data/databundles/scripts.zip")
with zipfile.ZipFile(game_bundle) as bundle:
    foods_source = bundle.read("scripts/preparedfoods.lua").decode("utf-8")
    basic_source = bundle.read("scripts/prefabs/stockitems.lua").decode("utf-8") if "scripts/prefabs/stockitems.lua" in bundle.namelist() else ""
    game_foods = set(re.findall(r"^\s*([a-zA-Z0-9_]+)\s*=\s*$", foods_source, re.M))
    prefab_text = "\n".join(bundle.read(path).decode("utf-8") for path in (
        "scripts/prefabs/rocks.lua", "scripts/prefabs/berries.lua", "scripts/prefabs/cutgrass.lua",
        "scripts/prefabs/twigs.lua", "scripts/prefabs/log.lua", "scripts/prefabs/rope.lua",
        "scripts/prefabs/silk.lua", "scripts/prefabs/beefalowool.lua", "scripts/prefabs/meats.lua",
        "scripts/prefabs/honey.lua", "scripts/prefabs/seeds.lua", "scripts/prefabs/stinger.lua",
        "scripts/prefabs/houndstooth.lua", "scripts/prefabs/veggies.lua",
        "scripts/prefabs/boards.lua", "scripts/prefabs/cutstone.lua", "scripts/prefabs/inv_rocks_ice.lua",
    ) if path in bundle.namelist())
    builtin_names = {"cutgrass", "twigs", "log", "rope", "silk", "beefalowool", "monstermeat", "honey", "seeds", "stinger", "houndstooth", "berries", "carrot", "rocks", "flint", "goldnugget", "boards", "cutstone", "ice"}
    for _, catalog in data["catalogs"].items():
        for _, product in catalog.items():
            prefab = product["prefab"]
            assert prefab in mod_dishes or prefab in game_foods or f"scripts/prefabs/{prefab}.lua" in bundle.namelist() or (
                prefab in builtin_names and re.search(r"[\"']" + re.escape(prefab) + r"[\"']", prefab_text)
            ) or ROOT.joinpath(f"scripts/prefabs/{prefab}.lua").exists(), f"Absent catalog prefab: {prefab}"
print(f"OK: {lua.globals().REGRESSION_TESTS} runtime cases; six LuaJIT syntax checks; every catalog prefab verified.")
