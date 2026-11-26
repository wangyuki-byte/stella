-- [喵喵喵]: 重构万圆私有皮肤授权，兼容旧白名单并支持本地 CDK 兑换 (2026-03-22)

local thankyoupopup_ok, THANKYOUPOPUP = pcall(require, "screens/thankyoupopup")

local PRIVATE_SKIN_USERIDS = {
    ["wy_skin_hutao"] = {
        ["KU_uerQFAn9"] = true,
        -- ["KU_iJIpcOpb"] = true,
        ["KU_J9MSP8TG"] = true,
        ["KU_tapJIe9B"] = true,
        ["KU_dsu8_vlg"] = true,
        ["KU_ppJa2Ikw"] = true,
        ["KU_sCPtaXAM"] = true,
        ["KU_LFj7od9q"] = true,
        ["KU_ricDZGZf"] = true,
        ["KU_zDb_qqr9"] = true,
        ["KU_8EfLGq3p"] = true,
        ["KU_j8Lyu7P3"] = true,
        ["KU_Ri7YaovZ"] = true,
        ["KU_MGx2yTfB"] = true,
        ["KU_OkaLrjX5"] = true,
        ["KU_HLLJ0d6a"] = true,
        ["KU_3RvV9J_0"] = true,
        ["KU_yeLZLGiL"] = true,
        ["KU_SADiEpuB"] = true,
    },
    ["wanyuan_table_purple"] = {
        ["KU_uerQFAn9"] = true,
        ["KU_iJIpcOpb"] = true,
        ["KU_dsu8_vlg"] = true,
        ["KU_OkaLrjX5"] = true,
        ["KU_HLLJ0d6a"] = true,
        ["KU_3RvV9J_0"] = true,
        ["KU_j8Lyu7P3"] = true,
    },
    ["wanyuan_table_pink"] = {
        ["KU_uerQFAn9"] = true,
        ["KU_iJIpcOpb"] = true,
        ["KU_dsu8_vlg"] = true,
        ["KU_OkaLrjX5"] = true,
        ["KU_HLLJ0d6a"] = true,
        ["KU_3RvV9J_0"] = true,
        ["KU_j8Lyu7P3"] = true,
    },
    ["wanyuan_table_yellow"] = {
        ["KU_uerQFAn9"] = true,
        ["KU_iJIpcOpb"] = true,
        ["KU_dsu8_vlg"] = true,
        ["KU_OkaLrjX5"] = true,
        ["KU_HLLJ0d6a"] = true,
        ["KU_3RvV9J_0"] = true,
        ["KU_j8Lyu7P3"] = true,
    },
    ["wanyuan_love_staff_skin_xin"] = {
        ["KU_uerQFAn9"] = true,
        -- ["KU_iJIpcOpb"] = true,
    },
}

-- [喵喵喵]: v2 CDK 改为 grant code，可映射单皮肤或多皮肤礼包 (2026-03-26)
local GRANT_SKIN_MAP = {
    AA = { "wy_skin_hutao" },
    AB = { "wanyuan_table_purple" },
    AC = { "wanyuan_table_pink" },
    AD = { "wanyuan_table_yellow" },
    AE = { "wanyuan_love_staff_skin_xin" },
    AF = { "wanyuan_table_purple", "wanyuan_table_pink", "wanyuan_table_yellow" },
}

local USER_SOURCE_CHARSET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-"
local USER_TARGET_CHARSET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
local BASE36_CHARSET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local UINT32_MOD = 4294967296
local UINT32_BASE = 65536

local CDK_SECRET = table.concat({ "Pm8Qv4Lx", "7Hr2Na6T", "c5Ky9Wd3", "Zj1Uf0Bs" })
local STORAGE_SECRET = table.concat({ "R7mK2pXa", "4Vn9Ld3Q", "w6Hs8Dc5", "Fy2Uz1Be" })
local PERSIST_KEY_SALT = table.concat({ "N5qJ8mZp", "3Wx9Cv6L", "s2Hr7Td4", "Bk0Fy1Ua" })
local PERSIST_PREFIX = "y8_"
local SERVER_PERSIST_KEY = "y8s_all_players"
local PERSIST_VERSION = 3
local SERVER_PERSIST_VERSION = 2
local PERSIST_NONCE_LEN = 4
local PERSIST_MAC_LEN = 10
local PERSIST_BLOB_VERSION = "2"
local CDK_VERSION = "2"
local GRANT_CODE_LEN = 2
local ENCODED_USERID_LEN = 10
local CDK_NONCE_LEN = 4
local CDK_PAYLOAD_LEN = 1 + 1 + GRANT_CODE_LEN + ENCODED_USERID_LEN + CDK_NONCE_LEN
local CDK_CHECKSUM_LEN = 8
local CDK_BODY_LEN = CDK_PAYLOAD_LEN + CDK_CHECKSUM_LEN
local RPC_NAMESPACE = "wanyuan_skin_auth"
local RPC_NAME = "sync_dynamic_skins"

local local_auth_cache = {}
local server_auth_cache = {
    loaded = false,
    loading = false,
    players = {},
}
local pending_skin_requests = {}

local SyncDynamicSkinDataToServer, ParseSkinCDK, ApplyServerSerials, LoadServerSkinAuthStore, ServerHasSkin

local function BuildSet(list, validator)
    local result = {}
    if type(list) ~= "table" then
        return result
    end
    for _, value in ipairs(list) do
        if type(value) == "string" and (validator == nil or validator(value)) then
            result[value] = true
        end
    end
    return result
end

local function SetToSortedList(set)
    local list = {}
    for key, enabled in pairs(set or {}) do
        if enabled then
            table.insert(list, key)
        end
    end
    table.sort(list)
    return list
end

local function FindCharIndex(charset, char)
    local found = string.find(charset, char, 1, true)
    return found ~= nil and found - 1 or nil
end

local function EncodeFixedWidth(num, charset, width)
    local base = #charset
    local chars = {}
    for i = width, 1, -1 do
        local digit = num % base
        num = math.floor(num / base)
        chars[i] = charset:sub(digit + 1, digit + 1)
    end
    if num ~= 0 then
        return nil
    end
    return table.concat(chars)
end

local function DecodeFixedWidth(text, charset)
    local base = #charset
    local value = 0
    for i = 1, #text do
        local digit = FindCharIndex(charset, text:sub(i, i))
        if digit == nil then
            return nil
        end
        value = value * base + digit
    end
    return value
end

local function DecodeRadixText(text, source_charset, target_charset, width)
    local value = DecodeFixedWidth(text, source_charset)
    if value == nil then
        return nil
    end

    local base = #target_charset
    local chars = {}
    for i = width, 1, -1 do
        local digit = value % base
        value = math.floor(value / base)
        chars[i] = target_charset:sub(digit + 1, digit + 1)
    end

    if value ~= 0 then
        return nil
    end

    return table.concat(chars)
end

local function MulMod32(a, b)
    local a_lo = a % UINT32_BASE
    local a_hi = math.floor(a / UINT32_BASE)
    local b_lo = b % UINT32_BASE
    local b_hi = math.floor(b / UINT32_BASE)
    local lo = a_lo * b_lo
    local mid = a_hi * b_lo + a_lo * b_hi
    return (lo + (mid % UINT32_BASE) * UINT32_BASE) % UINT32_MOD
end

local function HashText(text)
    local hash1 = 2166136261
    local hash2 = 2246822519
    local len = #text
    for i = 1, len do
        local byte = text:byte(i)
        hash1 = (MulMod32(bit.bxor(hash1, byte + i * 17), 16777619) + i * 131) % UINT32_MOD
        hash2 = (MulMod32(bit.bxor(hash2, byte + (len - i + 1) * 29), 2246822519) + i * 197) % UINT32_MOD
    end
    return (hash1 * 65537 + hash2) % 1099511627776
end

local function MakeChecksum(payload)
    local checksum_input = table.concat({ CDK_SECRET, payload, string.reverse(payload), CDK_SECRET:sub(5) }, "|")
    return EncodeFixedWidth(HashText(checksum_input) % ((#USER_TARGET_CHARSET) ^ CDK_CHECKSUM_LEN), USER_TARGET_CHARSET,
        CDK_CHECKSUM_LEN)
end

local function MakePersistMac(secret, nonce, raw)
    local mac_input = table.concat({ secret, nonce, raw, string.reverse(raw), PERSIST_KEY_SALT }, "|")
    return EncodeFixedWidth(HashText(mac_input) % ((#USER_TARGET_CHARSET) ^ PERSIST_MAC_LEN), USER_TARGET_CHARSET,
        PERSIST_MAC_LEN)
end

local function GenerateToken(charset, width)
    local chars = {}
    for i = 1, width do
        local index = math.random(#charset)
        chars[i] = charset:sub(index, index)
    end
    return table.concat(chars)
end

local function EncryptStringWithSecret(raw, secret)
    local nonce = GenerateToken(USER_TARGET_CHARSET, PERSIST_NONCE_LEN)
    local encrypted = {}
    local secret_len = #secret
    local nonce_len = #nonce
    for i = 1, #raw do
        local byte = raw:byte(i)
        local secret_byte = secret:byte(((i - 1) % secret_len) + 1)
        local nonce_byte = nonce:byte(((i - 1) % nonce_len) + 1)
        local mixed = bit.bxor(byte, (secret_byte + nonce_byte + i * 37) % 256)
        encrypted[i] = string.format("%02X", (mixed + ((i * 19 + nonce_byte) % 256)) % 256)
    end
    return table.concat({ PERSIST_BLOB_VERSION, nonce, MakePersistMac(secret, nonce, raw), table.concat(encrypted) },
        ":")
end

-- [喵喵喵]: 本地持久化升级为带 nonce + 完整性校验的 v2 blob，避免直接信任旧明文/弱混淆结果 (2026-03-26)
local function DecryptStringWithSecret(blob, secret)
    local version, nonce, mac, hex = string.match(blob or "", "^([^:]+):([^:]+):([^:]+):(.+)$")
    if version ~= PERSIST_BLOB_VERSION or type(nonce) ~= "string" or #nonce ~= PERSIST_NONCE_LEN or type(mac) ~= "string" or #mac ~= PERSIST_MAC_LEN or type(hex) ~= "string" or #hex % 2 ~= 0 then
        error("invalid encrypted text")
    end

    local decrypted = {}
    local secret_len = #secret
    local nonce_len = #nonce
    local index = 1
    for i = 1, #hex, 2 do
        local value = tonumber(hex:sub(i, i + 1), 16)
        if value == nil then
            error("invalid hex text")
        end
        local nonce_byte = nonce:byte(((index - 1) % nonce_len) + 1)
        local unmixed = (value - ((index * 19 + nonce_byte) % 256)) % 256
        local secret_byte = secret:byte(((index - 1) % secret_len) + 1)
        decrypted[index] = string.char(bit.bxor(unmixed, (secret_byte + nonce_byte + index * 37) % 256))
        index = index + 1
    end

    local raw = table.concat(decrypted)
    if MakePersistMac(secret, nonce, raw) ~= mac then
        error("persist auth tampered")
    end
    return raw
end

local function EncryptString(raw)
    return EncryptStringWithSecret(raw, STORAGE_SECRET)
end

local function DecryptString(blob)
    return DecryptStringWithSecret(blob, STORAGE_SECRET)
end

local function GetGrantSkins(grant_code)
    local skinnames = GRANT_SKIN_MAP[grant_code]
    return skinnames ~= nil and skinnames or nil
end

local function BuildPersistSuffix(userid)
    return EncodeFixedWidth(HashText(PERSIST_KEY_SALT .. userid .. string.reverse(PERSIST_KEY_SALT)) % (36 ^ 10),
        BASE36_CHARSET, 10)
end

local function GetPersistKey(userid)
    local suffix = userid ~= nil and BuildPersistSuffix(userid) or nil
    return suffix ~= nil and (PERSIST_PREFIX .. suffix) or nil
end

local function EnsureLocalAuthEntry(userid)
    local entry = local_auth_cache[userid]
    if entry == nil then
        entry = {
            loaded = false,
            loading = false,
            skins = {},
            serials = {},
        }
        local_auth_cache[userid] = entry
    end
    return entry
end

local function EnsureServerAuthEntry(userid)
    local entry = server_auth_cache.players[userid]
    if entry == nil then
        entry = {
            serials = {},
            skins = {},
        }
        server_auth_cache.players[userid] = entry
    end
    return entry
end

local function HasLegacySkin(userid, skinname)
    local users = PRIVATE_SKIN_USERIDS[skinname]
    return users ~= nil and userid ~= nil and users[userid] == true or false
end

local function HasDynamicSkin(userid, skinname)
    local entry = userid ~= nil and local_auth_cache[userid] or nil
    return entry ~= nil and entry.skins[skinname] == true or false
end

local function RebuildSkinSetFromSerials(serials)
    local skins = {}
    for serial in pairs(serials or {}) do
        local parsed = ParseSkinCDK(serial)
        if parsed ~= nil then
            for _, skinname in ipairs(parsed.skins) do
                skins[skinname] = true
            end
        end
    end
    return skins
end

local function SaveLocalSkinAuth(userid)
    local persist_key = GetPersistKey(userid)
    if persist_key == nil then
        return
    end

    local entry = EnsureLocalAuthEntry(userid)
    local raw = json.encode({
        version = PERSIST_VERSION,
        userid = userid,
        serials = SetToSortedList(entry.serials),
    })
    TheSim:SetPersistentString(persist_key, EncryptString(raw), false, function() end)
end

local function DecodeUserid(platform, encoded)
    local prefix = platform == "K" and "KU_" or platform == "O" and "OU_" or nil
    if prefix == nil or type(encoded) ~= "string" or #encoded ~= ENCODED_USERID_LEN then
        return nil
    end

    local suffix = DecodeRadixText(encoded, USER_TARGET_CHARSET, USER_SOURCE_CHARSET, 8)
    if suffix == nil then
        return nil
    end

    return prefix .. suffix
end

local function NormalizeCDK(cdk)
    if type(cdk) ~= "string" then
        return ""
    end
    return string.upper((cdk:gsub("[%s%-]", "")))
end

ParseSkinCDK = function(cdk)
    local normalized = NormalizeCDK(cdk)
    if #normalized ~= CDK_BODY_LEN then
        return nil, "CDK 长度不正确"
    end

    local payload = normalized:sub(1, CDK_PAYLOAD_LEN)
    local checksum = normalized:sub(CDK_PAYLOAD_LEN + 1)
    if checksum ~= MakeChecksum(payload) then
        return nil, "CDK 校验失败"
    end

    local version = normalized:sub(1, 1)
    if version ~= CDK_VERSION then
        return nil, "CDK 版本不受支持"
    end

    local platform = normalized:sub(2, 2)
    local grant_code = normalized:sub(3, 2 + GRANT_CODE_LEN)
    local userid = DecodeUserid(platform, normalized:sub(3 + GRANT_CODE_LEN, 2 + GRANT_CODE_LEN + ENCODED_USERID_LEN))
    if userid == nil then
        return nil, "无法解析 CDK 对应的玩家"
    end

    local skinnames = GetGrantSkins(grant_code)
    if skinnames == nil then
        return nil, "无法识别 CDK 对应的礼包"
    end

    return {
        serial = normalized,
        userid = userid,
        grant_code = grant_code,
        skins = skinnames,
        nonce = normalized:sub(3 + GRANT_CODE_LEN + ENCODED_USERID_LEN, CDK_PAYLOAD_LEN),
    }
end

local function GetCurrentUserid()
    return (ThePlayer and ThePlayer.userid) or (TheNet and TheNet.GetUserID and TheNet:GetUserID()) or nil
end

local function RecordPendingRequestedSkin(userid, prefab_name, skin_base)
    if userid == nil or prefab_name == nil then
        return
    end

    local default_skin = prefab_name .. "_none"
    if type(skin_base) == "string" and skin_base ~= "" and skin_base ~= default_skin then
        pending_skin_requests[userid] = skin_base
    else
        pending_skin_requests[userid] = nil
    end
end

-- [喵喵喵]: 服务端只按大厅真实选择的皮肤做延迟应用，不再猜测可用皮肤 (2026-03-27)
local function TryApplyPendingRequestedSkin(player)
    local desired_skin = player and pending_skin_requests[player.userid] or nil
    if player == nil then
        return
    end
    if desired_skin == nil or desired_skin == "" then
        return
    end
    if player.components.skinner == nil then
        return
    end
    local current = player.components.skinner.skin_name
    if current ~= nil and current ~= "" and current ~= player.prefab .. "_none" then
        return
    end
    local has_skin = ServerHasSkin(nil, player.userid, desired_skin)
    if not has_skin then
        return
    end
    player.components.skinner:SetSkinName(desired_skin)
    player.components.skinner:SetSkinMode("normal_skin")
    pending_skin_requests[player.userid] = nil
end

local function BuildSyncPayload(userid)
    local entry = local_auth_cache[userid]
    if entry == nil or not entry.loaded then
        return nil
    end

    return {
        userid = userid,
        serials = SetToSortedList(entry.serials),
    }
end

SyncDynamicSkinDataToServer = function(userid)
    if userid == nil or userid == "" then
        return false
    end

    local entry = local_auth_cache[userid]
    if entry == nil or not entry.loaded then
        return false
    end

    if TheWorld ~= nil and TheWorld.ismastersim then
        ApplyServerSerials(userid, entry.serials, "host", { merge = true, save = true })
        if ThePlayer ~= nil then
            TryApplyPendingRequestedSkin(ThePlayer)
        end
        return true
    end

    if TheNet ~= nil and not TheNet:IsDedicated() and ThePlayer ~= nil then
        local payload = BuildSyncPayload(userid)
        if payload ~= nil then
            SendModRPCToServer(GetModRPC(RPC_NAMESPACE, RPC_NAME), json.encode(payload))
            return true
        end
    end

    return false
end

local function TryDecodePersistPayload(userid, data, decrypt_fn, expected_version)
    if data == nil or data == "" or decrypt_fn == nil then
        return nil
    end

    local ok_decrypt, raw = pcall(decrypt_fn, data)
    if not ok_decrypt or type(raw) ~= "string" then
        return nil
    end

    local ok_decode, payload = pcall(json.decode, raw)
    if not ok_decode or type(payload) ~= "table" or payload.version ~= expected_version then
        return nil
    end
    if userid ~= nil and payload.userid ~= userid then
        return nil
    end

    return payload
end

local function ApplyPersistPayload(entry, payload)
    entry.serials = BuildSet(payload.serials)
    entry.skins = RebuildSkinSetFromSerials(entry.serials)
end

local function BuildServerPersistPayload()
    local players = {}
    for userid, entry in pairs(server_auth_cache.players) do
        players[userid] = {
            serials = SetToSortedList(entry.serials),
        }
    end
    return {
        version = SERVER_PERSIST_VERSION,
        players = players,
    }
end

local function ApplyServerPersistPayload(payload)
    if type(payload.players) ~= "table" then
        return
    end

    local current_players = server_auth_cache.players
    server_auth_cache.players = {}

    for userid, player_data in pairs(payload.players) do
        if type(userid) == "string" and type(player_data) == "table" then
            local loaded_serials = BuildSet(player_data.serials)
            local current_entry = current_players[userid]
            local merged_serials = current_entry ~= nil
                and MergeSerialSets(loaded_serials, current_entry.serials)
                or loaded_serials
            local entry = EnsureServerAuthEntry(userid)
            entry.serials = merged_serials
            entry.skins = RebuildSkinSetFromSerials(merged_serials)
            current_players[userid] = nil
        end
    end

    for userid, entry in pairs(current_players) do
        local next_entry = EnsureServerAuthEntry(userid)
        next_entry.serials = MergeSerialSets({}, entry.serials)
        next_entry.skins = RebuildSkinSetFromSerials(next_entry.serials)
    end
end

local function SaveServerSkinAuthStore()
    local raw = json.encode(BuildServerPersistPayload())
    TheSim:SetPersistentString(SERVER_PERSIST_KEY, EncryptString(raw), false, function() end)
end

local function FinalizeLocalSkinAuthLoad(userid, entry, payload)
    entry.loading = false
    if payload ~= nil then
        ApplyPersistPayload(entry, payload)
    else
        entry.skins = {}
        entry.serials = {}
    end
    entry.loaded = true
    SyncDynamicSkinDataToServer(userid)
end

local function LoadLocalSkinAuth(userid)
    if userid == nil or userid == "" then
        return
    end

    local persist_key = GetPersistKey(userid)
    if persist_key == nil then
        return
    end

    local entry = EnsureLocalAuthEntry(userid)
    if entry.loading or entry.loaded then
        return
    end

    entry.loading = true

    TheSim:GetPersistentString(persist_key, function(success, data)
        local payload = nil
        if success and data ~= nil and data ~= "" then
            payload = TryDecodePersistPayload(userid, data, DecryptString, PERSIST_VERSION)
        end
        FinalizeLocalSkinAuthLoad(userid, entry, payload)
    end)
end

local function FinalizeServerSkinAuthStoreLoad(payload)
    server_auth_cache.loading = false
    if payload ~= nil then
        ApplyServerPersistPayload(payload)
    end
    server_auth_cache.loaded = true

    if AllPlayers ~= nil then
        for _, player in ipairs(AllPlayers) do
            TryApplyPendingRequestedSkin(player)
        end
    end
end

LoadServerSkinAuthStore = function()
    if server_auth_cache.loading or server_auth_cache.loaded then
        return
    end

    server_auth_cache.loading = true
    TheSim:GetPersistentString(SERVER_PERSIST_KEY, function(success, data)
        local payload = nil
        if success and data ~= nil and data ~= "" then
            payload = TryDecodePersistPayload(nil, data, DecryptString, SERVER_PERSIST_VERSION)
            if payload ~= nil and payload.version ~= SERVER_PERSIST_VERSION then
                payload = nil
            end
        end
        FinalizeServerSkinAuthStoreLoad(payload)
    end)
end

EnsureLocalSkinAuthLoaded = function(userid)
    local entry = EnsureLocalAuthEntry(userid)
    if not entry.loaded and not entry.loading then
        LoadLocalSkinAuth(userid)
    end
    return entry
end

local function EnsureServerSkinAuthStoreLoaded()
    if not server_auth_cache.loaded and not server_auth_cache.loading then
        LoadServerSkinAuthStore()
    end
    return server_auth_cache
end

local function BuildValidatedSerialSet(userid, serials)
    local valid_serials = {}
    for serial in pairs(BuildSet(serials)) do
        local parsed = ParseSkinCDK(serial)
        if parsed ~= nil and parsed.userid == userid then
            valid_serials[parsed.serial] = true
        end
    end
    return valid_serials
end

local function MergeSerialSets(base_serials, extra_serials)
    local merged = {}
    for serial in pairs(base_serials or {}) do
        merged[serial] = true
    end
    for serial in pairs(extra_serials or {}) do
        merged[serial] = true
    end
    return merged
end

local function AreSetsEqual(a, b)
    for key in pairs(a or {}) do
        if not b or not b[key] then
            return false
        end
    end
    for key in pairs(b or {}) do
        if not a or not a[key] then
            return false
        end
    end
    return true
end

ApplyServerSerials = function(userid, serials, _source, opts)
    if userid == nil or userid == "" then
        return
    end

    EnsureServerSkinAuthStoreLoaded()

    local entry = EnsureServerAuthEntry(userid)
    local valid_serials = BuildValidatedSerialSet(userid, serials)
    local should_merge = opts == nil or opts.merge ~= false
    local next_serials = should_merge and MergeSerialSets(entry.serials, valid_serials) or valid_serials
    local changed = not AreSetsEqual(entry.serials, next_serials)

    entry.serials = next_serials
    entry.skins = RebuildSkinSetFromSerials(next_serials)

    if changed and (opts == nil or opts.save ~= false) then
        SaveServerSkinAuthStore()
    end

    if AllPlayers ~= nil then
        for _, player in ipairs(AllPlayers) do
            if player.userid == userid then
                TryApplyPendingRequestedSkin(player)
                break
            end
        end
    end
end

local function ClientHasSkin(_, skinname)
    local userid = GetCurrentUserid()
    if userid == nil then
        return false, 0
    end

    EnsureLocalSkinAuthLoaded(userid)

    if HasLegacySkin(userid, skinname) or HasDynamicSkin(userid, skinname) then
        return true, 0
    end
    return false, 0
end

ServerHasSkin = function(_, userid, skinname)
    if HasLegacySkin(userid, skinname) then
        return true
    end

    EnsureServerSkinAuthStoreLoaded()

    local entry = server_auth_cache.players[userid]
    local skins = entry and entry.skins or nil
    return skins ~= nil and skins[skinname] == true or false
end

local function GetSkinDisplayName(skinname)
    return (STRINGS.SKIN_NAMES and STRINGS.SKIN_NAMES[skinname]) or skinname
end

local function OpenSkinRewardPopup(skinnames, message)
    if not thankyoupopup_ok or not TheFrontEnd or type(skinnames) ~= "table" or #skinnames <= 0 then
        return false
    end

    local items = {}
    for _, skinname in ipairs(skinnames) do
        table.insert(items, {
            item = skinname,
            item_id = 0,
            gifttype = "DEFAULT",
            message = message or (GetSkinDisplayName(skinname) .. " 已解锁"),
        })
    end

    TheFrontEnd:PushScreen(THANKYOUPOPUP(items))
    return true
end

local function RedeemSkinCDK(cdk)
    local userid = GetCurrentUserid()
    if userid == nil or userid == "" then
        return false, "当前玩家 ID 尚未初始化"
    end

    local parsed, err = ParseSkinCDK(cdk)
    if parsed == nil then
        return false, err
    end

    if parsed.userid ~= userid then
        return false, "当前玩家的 userid 与 CDK 不匹配"
    end

    local entry = EnsureLocalSkinAuthLoaded(userid)
    if not entry.loaded then
        return false, "本地皮肤数据正在加载，请稍后再试"
    end

    if entry.serials[parsed.serial] then
        return false, "这个 CDK 已经兑换过了"
    end

    local unlocked = {}
    for _, skinname in ipairs(parsed.skins) do
        if not HasLegacySkin(userid, skinname) and not entry.skins[skinname] then
            entry.skins[skinname] = true
            table.insert(unlocked, skinname)
        end
    end

    entry.serials[parsed.serial] = true
    SaveLocalSkinAuth(userid)
    SyncDynamicSkinDataToServer(userid)

    if #unlocked == 0 then
        return false, "该礼包内容已全部拥有"
    end

    if #unlocked == 1 then
        return true, GetSkinDisplayName(unlocked[1]) .. " 解锁成功", unlocked
    end

    return true, string.format("礼包解锁成功，共获得 %d 款皮肤", #unlocked), unlocked
end

local function SubmitSkinCDK(cdk)
    local success, message, skinnames = RedeemSkinCDK(cdk)
    if success then
        return true, message, OpenSkinRewardPopup(skinnames, message)
    end
    return false, message, false
end

local function OpenSkinCDKPopup()
    if TheFrontEnd == nil or ThePlayer == nil then
        return
    end

    local WySkinCDKPopup = require "widgets/wy_skin_cdk_popup"
    if not TheFrontEnd:GetOpenScreenOfType("WySkinCDKPopup") then
        TheFrontEnd:PushScreen(WySkinCDKPopup(SubmitSkinCDK))
    end
end

local function RegisterItemSkinAssets(skinname, extra_anim_names)
    table.insert(Assets, Asset("ANIM", "anim/" .. skinname .. ".zip"))

    for _, anim_name in ipairs(extra_anim_names or {}) do
        table.insert(Assets, Asset("ANIM", "anim/" .. anim_name .. ".zip"))
    end

    local atlas = "images/inventoryimages/" .. skinname .. ".xml"
    table.insert(Assets, Asset("ATLAS", atlas))
    table.insert(Assets, Asset("ATLAS_BUILD", atlas, 256))
    table.insert(Assets, Asset("IMAGE", "images/inventoryimages/" .. skinname .. ".tex"))
end

AddModRPCHandler(RPC_NAMESPACE, RPC_NAME, function(player, data_str)
    if type(data_str) ~= "string" or player == nil or player.userid == nil then
        return
    end

    local ok, payload = pcall(json.decode, data_str)
    if not ok or type(payload) ~= "table" or payload.userid ~= player.userid then
        return
    end

    ApplyServerSerials(player.userid, payload.serials, "rpc", { merge = true, save = true })
    TryApplyPendingRequestedSkin(player)
end)

-- [喵喵喵]: 选人界面打开时只预热本地授权数据与 serials 同步，不再承担真实皮肤选择来源 (2026-03-27)
AddClassPostConstruct("widgets/redux/loadoutselect", function(_self)
    if TheNet ~= nil and not TheNet:IsDedicated() then
        local userid = GetCurrentUserid()
        if userid ~= nil and userid ~= "" then
            local entry = local_auth_cache[userid]
            if entry ~= nil and entry.loaded then
                SyncDynamicSkinDataToServer(userid)
            else
                LoadLocalSkinAuth(userid)
            end
        end
    end
end)

AddPlayerPostInit(function(inst)
    -- [喵喵喵]: 服务端路径——玩家生成后按真实 lobby 选择尝试延迟应用皮肤 (2026-03-27)
    if TheWorld ~= nil and TheWorld.ismastersim then
        inst:DoTaskInTime(0, function()
            EnsureServerSkinAuthStoreLoaded()
            TryApplyPendingRequestedSkin(inst)
        end)
        inst:DoTaskInTime(1, function()
            TryApplyPendingRequestedSkin(inst)
        end)
    end

    -- [喵喵喵]: 客户端路径——setowner 触发后立即同步自己的 CDK 数据给服务端 (2026-03-27)
    if TheNet ~= nil and not TheNet:IsDedicated() then
        local function TryLoadLocalAuth(player)
            if player ~= ThePlayer then
                return
            end

            local userid = GetCurrentUserid()
            if userid == nil or userid == "" then
                player:DoTaskInTime(1, TryLoadLocalAuth)
                return
            end

            local entry = EnsureLocalAuthEntry(userid)
            if entry.loaded then
                SyncDynamicSkinDataToServer(userid)
                return
            elseif entry.loading then
                player:DoTaskInTime(1, TryLoadLocalAuth)
                return
            end
            LoadLocalSkinAuth(userid)
        end

        inst:ListenForEvent("setowner", function()
            inst:DoTaskInTime(0, function()
                TryLoadLocalAuth(inst)
            end)
        end)
    end
end)

require("core_stella/personal_settings").RegisterAction("legacy_skin_cdk", function()
    OpenSkinCDKPopup()
end)

table.insert(Assets, Asset("ANIM", "anim/wy_skin_hutao.zip"))
table.insert(Assets, Asset("SOUNDPACKAGE", "sound/hutao_voices.fev"))
table.insert(Assets, Asset("SOUND", "sound/hutao_voices.fsb"))

local function onkilled(inst, data)
    if data and data.victim ~= nil and inst.SoundEmitter and math.random() > .3 then
        inst:DoTaskInTime(1.5, function()
            inst.SoundEmitter:PlaySound("hutao_voices/hutao_voices/killed")
        end)
    end
end

local function on_ms_respawnedfromghost(inst)
    if inst and inst.SoundEmitter then
        inst.SoundEmitter:PlaySound("hutao_voices/hutao_voices/hutao_fuhuo_fex")
    end
end

-- [喵喵喵]: 直接包裹官方 spawn 校验入口，确保首次进服时能记录到这次请求的 skin_base (2026-03-27)
local _ValidateSpawnPrefabRequest = ValidateSpawnPrefabRequest
GLOBAL.ValidateSpawnPrefabRequest = function(user_id, prefab_name, skin_base, clothing_body, clothing_hand, clothing_legs,
                                             clothing_feet, allow_seamlessswap_characters)
    if TheWorld ~= nil and TheWorld.ismastersim then
        RecordPendingRequestedSkin(user_id, prefab_name, skin_base)
    end
    return _ValidateSpawnPrefabRequest(user_id, prefab_name, skin_base, clothing_body, clothing_hand, clothing_legs,
        clothing_feet, allow_seamlessswap_characters)
end

-- [喵喵喵]: 服务端只记录玩家在大厅中的真实角色皮肤选择，并在生成后尝试补套 (2026-03-27)
AddSimPostInit(function()
    if TheWorld == nil or not TheWorld.ismastersim then
        return
    end

    LoadServerSkinAuthStore()

    TheWorld:ListenForEvent("ms_playerleft", function(_world, player)
        if player ~= nil and player.userid ~= nil then
            pending_skin_requests[player.userid] = nil
        end
    end)

    TheWorld:ListenForEvent("ms_newplayercharacterspawned", function(_world, data)
        local player = data and data.player or nil
        if player ~= nil then
            player:DoTaskInTime(0, function(inst)
                TryApplyPendingRequestedSkin(inst)
            end)
        end
    end)
end)

AddSimPostInit(function()
    Wanyuan_API.MakeCharacterSkin("wanyuan", "wy_skin_hutao", {
        name = "胡桃大王",
        des = "胡桃大王",
        quotes = "胡桃大王",
        rarity = "胡桃大王",
        rarityorder = 2,
        raritycorlor = { 189 / 255, 73 / 255, 73 / 255, 1 },
        skins = { normal_skin = "wy_skin_hutao", ghost_skin = "ghost_wanyuan_build" },
        skin_tags = { "HUTAO", "wanyuan", "CHARACTER" },
        build_name_override = "wy_skin_hutao",
        share_bigportrait_name = "wanyuan_none",
        checkfn = ClientHasSkin,
        checkclientfn = ServerHasSkin,
        init_fn = function(inst)
            inst.talker_path_override = "hutao_voices/"
            inst.soundsname = "hutao_voices"
            inst:ListenForEvent("killed", onkilled)
            inst:ListenForEvent("ms_respawnedfromghost", on_ms_respawnedfromghost)
        end,
        clear_fn = function(inst)
            inst.soundname = "wendy"
            inst:RemoveEventCallback("killed", onkilled)
            inst:RemoveEventCallback("ms_respawnedfromghost", on_ms_respawnedfromghost)
        end,
    })
end)

RegisterItemSkinAssets("wanyuan_table_purple")
RegisterItemSkinAssets("wanyuan_table_pink")
RegisterItemSkinAssets("wanyuan_table_yellow")

Wanyuan_API.MakeItemSkin("wanyuan_table", "wanyuan_table_purple", {
    name = "紫色桌子",
    rarity = "雅致",
    raritycorlor = { 147 / 255, 112 / 255, 219 / 255, 1 },
    build = "wanyuan_table_purple",
    bank = "wanyuan_table",
    atlas = "images/inventoryimages/wanyuan_table_purple.xml",
    image = "wanyuan_table_purple",
    checkfn = ClientHasSkin,
    checkclientfn = ServerHasSkin,
})

Wanyuan_API.MakeItemSkin("wanyuan_table", "wanyuan_table_pink", {
    name = "粉色桌子",
    rarity = "浪漫",
    raritycorlor = { 255 / 255, 182 / 255, 193 / 255, 1 },
    build = "wanyuan_table_pink",
    bank = "wanyuan_table",
    atlas = "images/inventoryimages/wanyuan_table_pink.xml",
    image = "wanyuan_table_pink",
    checkfn = ClientHasSkin,
    checkclientfn = ServerHasSkin,
})

Wanyuan_API.MakeItemSkin("wanyuan_table", "wanyuan_table_yellow", {
    name = "黄色桌子",
    rarity = "明媚",
    raritycorlor = { 255 / 255, 223 / 255, 0 / 255, 1 },
    build = "wanyuan_table_yellow",
    bank = "wanyuan_table",
    atlas = "images/inventoryimages/wanyuan_table_yellow.xml",
    image = "wanyuan_table_yellow",
    checkfn = ClientHasSkin,
    checkclientfn = ServerHasSkin,
})

RegisterItemSkinAssets("wanyuan_love_staff_skin_xin", { "swap_wanyuan_love_staff_skin_xin" })

Wanyuan_API.MakeItemSkin("wanyuan_love_staff", "wanyuan_love_staff_skin_xin", {
    name = "心愿无暇",
    rarity = "Elegant",
    build = "wanyuan_love_staff_skin_xin",
    atlas = "images/inventoryimages/wanyuan_love_staff_skin_xin.xml",
    image = "wanyuan_love_staff_skin_xin",
    checkfn = ClientHasSkin,
    checkclientfn = ServerHasSkin,
})
