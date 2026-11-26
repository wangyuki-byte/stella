--修改玩家出生点
AddComponentPostInit("playerspawner", function(self)
    --设置里没开启，直接返回
    if not TUNING.MOD_STELLA.playerspawn then
        return
    end
    --获取一下配置值
    local player_tag = TUNING.MOD_STELLA.playerspawn
    local Old_SpawnAtLocation = self.SpawnAtLocation
    function self:SpawnAtLocation(inst, player, x, y, z, isloading, ...)
        local stella_maodian = nil
        --有指定tag的玩家才从这出生
        if not isloading and player:HasTag(player_tag) then
            --找一下锚点的位置
            stella_maodian = TheSim:FindFirstEntityWithTag("stella_maodian")
            if stella_maodian ~= nil then
                --设定出生位置为锚点
                x, y, z = stella_maodian.Transform:GetWorldPosition()
            end
        end
        Old_SpawnAtLocation(self, inst, player, x, y, z, isloading, ...)
        --如果没搞定，强制给玩家传送过去
        if stella_maodian ~= nil then
            player.Transform:SetPosition(x, y, z)
        end
    end
end)
