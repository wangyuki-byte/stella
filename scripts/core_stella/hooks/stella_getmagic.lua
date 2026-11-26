local function UnlockMagic(inst, recipename, say)
    if inst.components.builder and not inst.components.builder:KnowsRecipe(recipename) then
        inst.components.builder:UnlockRecipe(recipename)
        if inst.components.talker and say then
            inst.components.talker:Say(say)
        end
    end
end

local function OnStellaKill(inst, data)
    if not inst or not inst:IsValid() then return end
    if not data or not data.victim then return end

    local prefab = data.victim.prefab
    if prefab == "deerclops" then
        UnlockMagic(inst, "stella_winter", "我获得了冬季魔法的力量！")
    elseif prefab == "bearger" then
        UnlockMagic(inst, "stella_autumn", "我获得了秋季魔法的力量！")
    elseif prefab == "moose" then
        UnlockMagic(inst, "stella_spring", "我获得了春季魔法的力量！")
    elseif prefab == "antlion" then
        UnlockMagic(inst, "stella_summer", "我获得了夏季魔法的力量！")
    elseif prefab == "dragonfly" then
        UnlockMagic(inst, "stella_rockice", "我获得了召唤龙蝇的力量！")
    elseif prefab == "glommer" then
        UnlockMagic(inst, "stella_fullmoon", "我获得了满月魔法的力量！")
    elseif prefab == "shadow_knight" or prefab == "shadow_rook" or prefab == "shadow_bishop" then
        UnlockMagic(inst, "stella_newmoon", "我获得了新月魔法的力量！")
    end
end


local function OnStellaKill2(inst, data)
    if not inst or not inst:IsValid() then return end
    if not data or not data.victim then return end
    if data and data.victim then
        local weapon = inst.components.inventory and inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if weapon and weapon.components.stella_sword_killbonus then
            weapon.components.stella_sword_killbonus:OnParticipateKill(data.victim)
        end
    end
end

AddPlayerPostInit(function(inst)
    if inst.prefab == "stella" then
        inst:ListenForEvent("killed", OnStellaKill)
    end
    inst:ListenForEvent("killed", OnStellaKill2)
    inst:ListenForEvent("killed_stella_participate", OnStellaKill2)
end)

