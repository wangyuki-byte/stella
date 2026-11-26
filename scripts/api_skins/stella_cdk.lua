local skindata = require("skins_data/stella_skindata")
local skindata_steam = require("skins_data/stella_skindata_steam")
local thankyoupopup_ok, THANKYOUPOPUP = pcall(require, "screens/thankyoupopup")

local SKIN_CODE_MAP = skindata and skindata["SKIN_CODE_MAP"] or {}

local CODE_SKIN_MAP = {}
for skinname, code in pairs(SKIN_CODE_MAP) do
    CODE_SKIN_MAP[code] = skinname
end

local USER_SOURCE_CHARSET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-"
local USER_TARGET_CHARSET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
local BASE36_CHARSET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"

local CDK_SECRET = table.concat({ "Q9vM2sLp", "7Xk4Ra8N", "c3Hy6Wt5", "Df1Zu0Bj" })
local STORAGE_SECRET = table.concat({ "T6rK9pXa", "3Vn8Lm2Q", "w5Hs7Dc4", "Fy1Uz0Be" })
local PERSIST_KEY_SALT = table.concat({ "N4qJ7mZp", "2Wx8Cv5L", "s1Hr6Td3", "Bk9Fy0Ua" })
local LEGACY_AUTH_SECRET = "stella_skin_auth_v1_20260322"
local PERSIST_PREFIX = "y7_"
local LEGACY_PERSIST_PREFIX = "stella_skin_auth_v1_"
local PERSIST_VERSION = 2
local CDK_VERSION = "1"
local CDK_RANDOM_FIXED = "STELLA20260715" -- 固定随机兑换码
local CDK_BODY_LEN = 24
local RPC_NAMESPACE = "stella_skin_auth"
local RPC_NAME = "sync_dynamic_skins"

local local_auth_cache = {}
local server_synced_skins = {}

local SyncDynamicSkinDataToServer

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
    local start_at = 1
    while true do
        local found = string.find(charset, char, start_at, true)
        if found == nil then
            return nil
        end
        return found - 1
    end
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

local function HashText(text)
    local hash = 2166136261
    for i = 1, #text do
        hash = (hash * 16777619 + text:byte(i) + i * 17) % 4294967296
    end
    return hash
end

local function MakeChecksum(payload)
    return EncodeFixedWidth(HashText(CDK_SECRET .. payload .. string.reverse(CDK_SECRET)) % (36 ^ 6), BASE36_CHARSET, 6)
end

local function EncryptStringWithSecret(raw, secret)
    local encrypted = {}
    local secret_len = #secret
    for i = 1, #raw do
        local byte = raw:byte(i)
        local key = secret:byte(((i - 1) % secret_len) + 1)
        local mixed = bit.bxor((byte + (i * 17) % 256) % 256, key)
        encrypted[i] = string.format("%02X", mixed)
    end
    return table.concat(encrypted)
end

local function DecryptStringWithSecret(hex, secret)
    if type(hex) ~= "string" or #hex % 2 ~= 0 then
        error("invalid encrypted text")
    end

    local decrypted = {}
    local secret_len = #secret
    local index = 1
    for i = 1, #hex, 2 do
        local value = tonumber(hex:sub(i, i + 1), 16)
        if value == nil then
            error("invalid hex text")
        end
        local key = secret:byte(((index - 1) % secret_len) + 1)
        local unmixed = bit.bxor(value, key)
        decrypted[index] = string.char((unmixed - ((index * 17) % 256)) % 256)
        index = index + 1
    end
    return table.concat(decrypted)
end

local function EncryptString(raw)
    return EncryptStringWithSecret(raw, STORAGE_SECRET)
end

local function DecryptString(hex)
    return DecryptStringWithSecret(hex, STORAGE_SECRET)
end

local function DecryptLegacyString(hex)
    return DecryptStringWithSecret(hex, LEGACY_AUTH_SECRET)
end

local function IsDynamicSkinName(skinname)
    return SKIN_CODE_MAP[skinname] ~= nil
end

local function BuildPersistSuffix(userid)
    return EncodeFixedWidth(HashText(PERSIST_KEY_SALT .. userid .. string.reverse(PERSIST_KEY_SALT)) % (36 ^ 10),
        BASE36_CHARSET, 10)
end

local function GetPersistKey(userid)
    local suffix = userid ~= nil and BuildPersistSuffix(userid) or nil
    return suffix ~= nil and (PERSIST_PREFIX .. suffix) or nil
end

local function GetLegacyPersistKey(userid)
    return userid ~= nil and (LEGACY_PERSIST_PREFIX .. userid) or nil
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

local function HasLegacySkin(userid, skinname)
    local users = skindata[skinname]
    local steam_users = skindata_steam[skinname]
    if users ~= nil and userid ~= nil and users[userid] == true then
        return true
    end
    if steam_users ~= nil and userid ~= nil and steam_users[userid] == true then
        return true
    end
    return false
end

local function HasDynamicSkin(userid, skinname)
    local entry = userid ~= nil and local_auth_cache[userid] or nil
    return entry ~= nil and entry.skins[skinname] == true or false
end

local function CloneSkinSet(source)
    local copied = {}
    for skinname, enabled in pairs(source or {}) do
        if enabled then
            copied[skinname] = true
        end
    end
    return copied
end

local function UpdateServerMirror(userid, skins)
    if userid == nil then
        return
    end
    server_synced_skins[userid] = CloneSkinSet(skins)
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
        skins = SetToSortedList(entry.skins),
        serials = SetToSortedList(entry.serials),
    })
    TheSim:SetPersistentString(persist_key, EncryptString(raw), false, function() end)

    local legacy_key = GetLegacyPersistKey(userid)
    if legacy_key ~= nil then
        TheSim:ErasePersistentString(legacy_key)
    end
end


local function DecodeUserid(platform, encoded)
    local prefix = platform == "K" and "KU_" or platform == "O" and "OU_" or nil
    if prefix == nil or type(encoded) ~= "string" or #encoded ~= 10 then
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


local function ParseSkinCDK(cdk)
    local normalized = NormalizeCDK(cdk)
    -- 检查是否为固定随机兑换码
    if normalized == CDK_RANDOM_FIXED then
        return {
            serial = normalized,
            israndom = true,
        }
    end

    if #normalized ~= CDK_BODY_LEN then
        return nil, "CDK 长度不正确"
    end

    local payload = normalized:sub(1, 18)
    local checksum = normalized:sub(19, 24)
    if checksum ~= MakeChecksum(payload) then
        return nil, "CDK 校验失败"
    end

    local version = normalized:sub(1, 1)
    if version ~= CDK_VERSION then
        return nil, "CDK 版本不受支持"
    end

    local userid = DecodeUserid(normalized:sub(2, 2), normalized:sub(5, 14))
    if userid == nil then
        return nil, "无法解析 CDK 对应的玩家"
    end

    local code = normalized:sub(3, 4)
    local skinname = CODE_SKIN_MAP[code]
    if skinname == nil then
        return nil, "无法识别 CDK 对应的皮肤"
    end

    -- 支持全皮肤兑换码
    if skinname == "Allunlock" then
        return {
            serial = normalized,
            userid = userid,
            skinname = skinname,
            nonce = normalized:sub(15, 18),
            allskins = true,
        }
    end

    return {
        serial = normalized,
        userid = userid,
        skinname = skinname,
        nonce = normalized:sub(15, 18),
    }
end

local function GetCurrentUserid()
    return (ThePlayer and ThePlayer.userid) or (TheNet and TheNet.GetUserID and TheNet:GetUserID()) or nil
end

local function BuildSyncPayload(userid)
    local entry = local_auth_cache[userid]
    if entry == nil or not entry.loaded then
        return nil
    end
    return {
        userid = userid,
        skins = SetToSortedList(entry.skins),
    }
end

SyncDynamicSkinDataToServer = function(userid)
    if userid == nil or userid == "" then
        return
    end

    local entry = local_auth_cache[userid]
    if entry == nil or not entry.loaded then
        return
    end

    if TheWorld ~= nil and TheWorld.ismastersim then
        UpdateServerMirror(userid, entry.skins)
    end

    if TheNet ~= nil and not TheNet:IsDedicated() then
        local payload = BuildSyncPayload(userid)
        if payload ~= nil then
            SendModRPCToServer(GetModRPC(RPC_NAMESPACE, RPC_NAME), json.encode(payload))
        end
    end
end

local function TryDecodePersistPayload(userid, data, decrypt_fn)
    if data == nil or data == "" or decrypt_fn == nil then
        return nil
    end

    local ok_decrypt, raw = pcall(decrypt_fn, data)
    if not ok_decrypt or type(raw) ~= "string" then
        return nil
    end

    local ok_decode, payload = pcall(json.decode, raw)
    if ok_decode and type(payload) == "table" and payload.userid == userid then
        return payload
    end

    return nil
end

local function ApplyPersistPayload(entry, payload)
    entry.skins = BuildSet(payload.skins, IsDynamicSkinName)
    entry.serials = BuildSet(payload.serials)
end

local function FinalizeLocalSkinAuthLoad(userid, entry, payload, migrated)
    entry.loading = false
    entry.skins = {}
    entry.serials = {}

    if payload ~= nil then
        ApplyPersistPayload(entry, payload)
        if migrated then
            SaveLocalSkinAuth(userid)
        end
    end

    entry.loaded = true
    SyncDynamicSkinDataToServer(userid)
end

local function LoadLocalSkinAuth(userid, force)
    if userid == nil or userid == "" then
        return
    end

    local persist_key = GetPersistKey(userid)
    if persist_key == nil then
        return
    end

    local entry = EnsureLocalAuthEntry(userid)
    if entry.loading then
        return
    end
    if entry.loaded and not force then
        return
    end

    entry.loading = true
    if force then
        entry.loaded = false
        entry.skins = {}
        entry.serials = {}
    end

    TheSim:GetPersistentString(persist_key, function(success, data)
        if success and data ~= nil and data ~= "" then
            FinalizeLocalSkinAuthLoad(userid, entry, TryDecodePersistPayload(userid, data, DecryptString), false)
            return
        end

        local legacy_key = GetLegacyPersistKey(userid)
        if legacy_key == nil then
            FinalizeLocalSkinAuthLoad(userid, entry, nil, false)
            return
        end

        TheSim:GetPersistentString(legacy_key, function(legacy_success, legacy_data)
            local payload = nil
            if legacy_success and legacy_data ~= nil and legacy_data ~= "" then
                payload = TryDecodePersistPayload(userid, legacy_data, DecryptLegacyString)
            end
            FinalizeLocalSkinAuthLoad(userid, entry, payload, payload ~= nil)
        end)
    end)
end

local function EnsureLocalSkinAuthLoaded(userid)
    local entry = EnsureLocalAuthEntry(userid)
    if not entry.loaded and not entry.loading then
        LoadLocalSkinAuth(userid, false)
    end
    return entry
end

local function ClientHasSkin(skinname)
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

local function ServerHasSkin(_, userid, skinname)
    if HasLegacySkin(userid, skinname) then
        return true
    end

    local skins = server_synced_skins[userid]
    return skins ~= nil and skins[skinname] == true or false
end

local function GetSkinDisplayName(skinname)
    return (STRINGS.SKIN_NAMES and STRINGS.SKIN_NAMES[skinname]) or skinname
end

local function OpenSkinRewardPopup(skinname, message)
    if not thankyoupopup_ok or not TheFrontEnd or not skinname then
        return false
    end

    local show_skin = skinname
    if skinname == "Allunlock" then
        return true
    end

    local items = {
        {
            item = show_skin,
            item_id = 0,
            gifttype = "DEFAULT",
            message = message or (GetSkinDisplayName(skinname) .. " 已解锁"),
        }
    }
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

    local entry = EnsureLocalSkinAuthLoaded(userid)
    if not entry.loaded then
        return false, "本地皮肤数据正在加载，请稍后再试"
    end

    -- 随机兑换码逻辑
    if parsed.israndom then
        if entry.serials[parsed.serial] then
            return false, "这个随机兑换码已被使用过了"
        end
        -- 收集未拥有的皮肤
        local candidates = {}
        for skin, _ in pairs(SKIN_CODE_MAP) do
            if skin ~= "Allunlock" and not (HasLegacySkin(userid, skin) or entry.skins[skin]) then
                table.insert(candidates, skin)
            end
        end
        if #candidates == 0 then
            return false, "你已经拥有全部皮肤了"
        end
        -- 随机选一个
        local idx = math.random(1, #candidates)
        local skinname = candidates[idx]
        entry.skins[skinname] = true
        entry.serials[parsed.serial] = true
        SaveLocalSkinAuth(userid)
        SyncDynamicSkinDataToServer(userid)
        return true, GetSkinDisplayName(skinname) .. " 解锁成功", skinname
    end

    if parsed.userid ~= userid then
        return false, "当前玩家的 userid 与 CDK 不匹配"
    end

    -- 全皮肤兑换码
    if parsed.allskins then
        local unlocked = {}
        for skin, _ in pairs(SKIN_CODE_MAP) do
            if skin ~= "Allunlock" and not (HasLegacySkin(userid, skin) or entry.skins[skin]) then
                entry.skins[skin] = true
                table.insert(unlocked, skin)
            end
        end
        if #unlocked > 0 then
            SaveLocalSkinAuth(userid)
            SyncDynamicSkinDataToServer(userid)
            -- 依次弹窗每个新解锁皮肤
            local function show_next(index)
                if index > #unlocked then return end
                OpenSkinRewardPopup(unlocked[index])
                if index < #unlocked then
                    ThePlayer:DoTaskInTime(0.8, function() show_next(index + 1) end)
                end
            end
            show_next(1)
            return true, "全部皮肤解锁成功", "Allunlock"
        else
            return false, "你已经拥有全部皮肤了"
        end
    end

    if entry.serials[parsed.serial] then
        return false, "这个 CDK 已经兑换过了"
    end

    if HasLegacySkin(userid, parsed.skinname) or entry.skins[parsed.skinname] then
        entry.serials[parsed.serial] = true
        SaveLocalSkinAuth(userid)
        SyncDynamicSkinDataToServer(userid)
        return false, "你已经拥有这款皮肤了"
    end

    entry.skins[parsed.skinname] = true
    entry.serials[parsed.serial] = true
    SaveLocalSkinAuth(userid)
    SyncDynamicSkinDataToServer(userid)

    return true, GetSkinDisplayName(parsed.skinname) .. " 解锁成功", parsed.skinname
end

local function SubmitSkinCDK(cdk)
    local success, message, skinname = RedeemSkinCDK(cdk)
    if success then
        return true, message, OpenSkinRewardPopup(skinname, message)
    end
    return false, message, false
end

local function OpenSkinCDKPopup()
    if TheFrontEnd == nil or ThePlayer == nil then
        return
    end

    local WySkinCDKPopup = require "widget/wy_skin_cdk_popup"
    if not TheFrontEnd:GetOpenScreenOfType("WySkinCDKPopup") then
        TheFrontEnd:PushScreen(WySkinCDKPopup(SubmitSkinCDK))
    end
end

AddModRPCHandler(RPC_NAMESPACE, RPC_NAME, function(player, data_str)
    if type(data_str) ~= "string" or player == nil or player.userid == nil then
        return
    end

    local ok, payload = pcall(json.decode, data_str)
    if not ok or type(payload) ~= "table" or payload.userid ~= player.userid then
        return
    end

    server_synced_skins[player.userid] = BuildSet(payload.skins, IsDynamicSkinName)
end)

AddPlayerPostInit(function(inst)
    -- 不再在玩家离线时清除 server_synced_skins，避免授权信息丢失
    -- if TheWorld.ismastersim then
    --     inst:ListenForEvent("onremove", function(player)
    --         if player ~= nil and player.userid ~= nil then
    --             server_synced_skins[player.userid] = nil
    --         end
    --     end)
    -- end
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

            LoadLocalSkinAuth(userid, true)
        end

        inst:DoTaskInTime(1, TryLoadLocalAuth)
    end
end)

-- 选人界面打开时触发加载+同步，确保客户端确认前服务端已拿到最新状态
AddClassPostConstruct("widgets/redux/loadoutselect", function(self)
    if TheNet ~= nil and not TheNet:IsDedicated() then
        local userid = GetCurrentUserid()
        if userid ~= nil and userid ~= "" then
            local entry = local_auth_cache[userid]
            if entry ~= nil and entry.loaded then
                -- 数据已在内存，直接补发 RPC 确保服务端同步最新状态
                SyncDynamicSkinDataToServer(userid)
            else
                LoadLocalSkinAuth(userid)
            end
        end
    end
end)


require("core_stella/personal_settings").RegisterAction("skin_cdk", function()
    OpenSkinCDKPopup()
end)

function STELLA_CHECKSKIN(name)
    local id = TheNet:GetUserID()
    local ids = skindata[name]
    local all = skindata["Allunlock"]
    local steamids = skindata_steam[name]
    local steamall = skindata_steam["Allunlock"]
    if ClientHasSkin(name) then
        return true
    end
    if ids then
        for _, v in ipairs(ids) do
            if id == v then
                return true
            end
        end
    end
    if steamids then
        for _, v in ipairs(steamids) do
            if id == v then
                return true
            end
        end
    end
    if all then
        for _, v in ipairs(all) do
            if id == v then
                return true
            end
        end
    end
    if steamall then
        for _, v in ipairs(steamall) do
            if id == v then
                return true
            end
        end
    end
    return false
end
