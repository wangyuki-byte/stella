local json = require("json")
local BookRPC = require("core_stella/book_rpc")
local TALENTS = require("core_stella/data/talents")
local function TalentSettingsChanged(before, after)
    if before == nil or after == nil then return before ~= after end
    if before.mode ~= after.mode then return true end
    for _, id in ipairs(TALENTS.order) do
        if (before.unlocked[id] == true) ~= (after.unlocked[id] == true)
            or (before.locked[id] == true) ~= (after.locked[id] == true) then return true end
    end
    for _, id in ipairs(TALENTS.recipe_order) do
        if (before.recipes[id] == true) ~= (after.recipes[id] == true) then return true end
    end
    return false
end
local CHUNK_BYTES, MAX_CHUNKS = 2048, 64
local function integer(n, maximum)
    return type(n) == "number" and n == math.floor(n) and n >= 1 and n <= maximum
end

local Replica = Class(function(self, inst)
    self.inst = inst
    self._version, self._received, self._acked = 0, 0, 0
    self._task = inst:DoStaticPeriodicTask(.5, function()
        if TheWorld.ismastersim then
            self:SendSnapshot()
        elseif inst == ThePlayer then
            local now = GetStaticTime()
            if now - (self._last_ready or -5) >= 5 then
                self._last_ready = now
                SendModRPCToServer(GetModRPC("stella_journal", "snapshot_ready"), self._received)
            end
        end
    end, 0)
end)

function Replica:SetSnapshot(state)
    if not TheWorld.ismastersim then return false end
    local encoded = json.encode(state)
    if #encoded > CHUNK_BYTES * MAX_CHUNKS then
        if not self._oversized then print("[stella] journal snapshot exceeds bounded RPC budget") end
        self._oversized = true
        return false
    end
    self._oversized = nil
    if encoded ~= self._encoded then
        self._encoded, self._state = encoded, state
        self._version = self._version + 1
        if self.inst == ThePlayer then self.inst:PushEvent("stella_journal_dirty") end
    end
    self:SendSnapshot()
    return true
end

function Replica:SetReady(received)
    if not TheWorld.ismastersim or received ~= 0 and not integer(received, self._version) then return end
    self._ready = true
    if self._transfer and self._transfer.version == received then
        self._acked, self._transfer = received, nil
    elseif received < self._acked then
        self._acked, self._transfer = received, nil
    end
    self:SendSnapshot()
end

function Replica:SendSnapshot()
    if not self._ready or not self._encoded or self.inst == ThePlayer or not self.inst.userid then return end
    local now = GetStaticTime()
    if self._transfer then
        if now - self._last_sent < 2 then return end
    elseif self._acked == self._version then
        return
    elseif now - (self._last_sent or -1) < .5 then
        return
    else
        self._transfer = { version = self._version, encoded = self._encoded }
    end
    local transfer = self._transfer
    local count = math.ceil(#transfer.encoded / CHUNK_BYTES)
    self._last_sent = now
    for index = 1, count do
        SendModRPCToClient(GetClientModRPC("stella_journal", "snapshot_chunk"), self.inst.userid,
            transfer.version, index, count, transfer.encoded:sub((index - 1) * CHUNK_BYTES + 1, index * CHUNK_BYTES))
    end
end

function Replica:AckSnapshot(version)
    if not TheWorld.ismastersim or not self._transfer or version ~= self._transfer.version then return end
    self._acked, self._transfer = version, nil
    self:SendSnapshot()
end

function Replica:ReceiveChunk(version, index, count, payload)
    if TheWorld.ismastersim or self.inst ~= ThePlayer or not integer(version, 2147483647)
        or not integer(count, MAX_CHUNKS) or not integer(index, count)
        or type(payload) ~= "string" or #payload == 0 or #payload > CHUNK_BYTES then return false end
    if version <= self._received then
        if version == self._received then
            SendModRPCToServer(GetModRPC("stella_journal", "snapshot_ack"), version)
        end
        return false
    end
    local receiving = self._receiving
    if receiving and version < receiving.version then return false end
    if not receiving or version > receiving.version then
        receiving = { version = version, count = count, chunks = {}, size = 0, received = 0 }
        self._receiving = receiving
    elseif receiving.count ~= count then
        return false
    end
    if receiving.chunks[index] then return receiving.chunks[index] == payload end
    receiving.chunks[index] = payload
    receiving.size, receiving.received = receiving.size + #payload, receiving.received + 1
    if receiving.received < count then return true end
    local encoded = table.concat(receiving.chunks)
    local ok, state = pcall(json.decode, encoded)
    self._receiving = nil
    if not ok or type(state) ~= "table" or type(state.quests) ~= "table" then return false end
    local refreshcrafting = TalentSettingsChanged(self._state and self._state.talents, state.talents)
    self._encoded, self._state, self._received = encoded, state, version
    self.inst:PushEvent("stella_journal_dirty")
    if refreshcrafting then self.inst:PushEvent("refreshcrafting") end
    SendModRPCToServer(GetModRPC("stella_journal", "snapshot_ack"), version)
    return true
end

function Replica:GetSnapshot()
    return self._state
end

function Replica:CollectNotices()
    local state = self:GetSnapshot()
    local notices = {}
    for _, notice in ipairs(state and state.notices or {}) do
        if notice[1] > (self._notice_sequence or 0) then
            notices[#notices + 1] = notice
            self._notice_sequence = notice[1]
        end
    end
    local now = GetStaticTime()
    if state and state.notices and #state.notices > 0 and self._notice_sequence
        and (#notices > 0 or now - (self._last_notice_ack or -2) >= 2) then
        self._last_notice_ack = now
        if TheWorld.ismastersim then
            BookRPC.Send("stella_journal", "notice_ack", self._notice_sequence)
        else
            SendModRPCToServer(GetModRPC("stella_journal", "notice_ack"), self._notice_sequence)
        end
    end
    return notices
end

function Replica:OnRemoveFromEntity()
    if self._task then self._task:Cancel(); self._task = nil end
    self._transfer, self._receiving, self._state, self._encoded = nil, nil, nil, nil
end

return Replica
