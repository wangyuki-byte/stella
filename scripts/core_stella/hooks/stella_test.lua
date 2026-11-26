-- require "skinsutils"

-- local ItemIsCurrency = function(item)
--     return item.item == ""
-- end

-- local GetThankYouBuild = function(item)
--     if ItemIsCurrency(item) then
--         local currency = item.currency
--         if currency == "SPOOLS" then
--             return "spool"
--         elseif currency == "BOLTS" then
--             return "bolt_of_cloth"
--         elseif currency == "KLEI_POINTS" then
--             return "kleipoints"
--         end
--     else
--         return GetBuildForItem(item.item)
--     end
-- end

-- local _old_ThankYouPopup = nil
-- local _old_ThankYouPopup_ChangeGift = nil
-- local _old_ThankYouPopup_OpenGift = nil
-- AddSimPostInit(function()
--     local ThankYouPopup = require("screens/thankyoupopup")
--     if ThankYouPopup and ThankYouPopup.ChangeGift and not _old_ThankYouPopup_ChangeGift then
--         _old_ThankYouPopup_ChangeGift = ThankYouPopup.ChangeGift
--         function ThankYouPopup:ChangeGift(offset)
--             print("【皮肤弹窗调试】ChangeGift 被调用，offset:", offset, "当前item:", self.current_item,
--                 self.items and self.items[self.current_item] and self.items[self.current_item].item)
--             local build = GetThankYouBuild(self.items[self.current_item])
--             print("真正的build1:", build)
--             self.spawn_portal:GetAnimState():OverrideSkinSymbol("SWAP_ICON", build, "SWAP_ICON")
--             return _old_ThankYouPopup_ChangeGift(self, offset)
--         end
--     end
--     if ThankYouPopup and ThankYouPopup.OpenGift and not _old_ThankYouPopup_OpenGift then
--         _old_ThankYouPopup_OpenGift = ThankYouPopup.OpenGift
--         function ThankYouPopup:OpenGift()
--             print("【皮肤弹窗调试】OpenGift 被调用，当前item:", self.current_item,
--                 self.items and self.items[self.current_item] and self.items[self.current_item].item)
--             return _old_ThankYouPopup_OpenGift(self)
--         end
--     end
-- end)


-- AddComponentPostInit("areaaware", function(self)
-- 	local old_UpdatePosition = self.UpdatePosition
-- 	function self:UpdatePosition(x, y, z)
-- 		if self.inst and self.inst.components.temperature then
-- 			local area = self:GetCurrentArea()
-- 			SUGAR_stella:declare(area)
-- 			if area then
--                 SUGAR_stella:declare(area)
-- 				SUGAR_stella:declare(area.id)
-- 			end
-- 		end
-- 		return old_UpdatePosition(self, x, y, z)
-- 	end
-- end)


-- local id = TheSim:GetUsersName()

-- print("用户id", id)

-- local id1 = TheNet:GetLocalUserName()

-- print("本地用户id", id1)

-- local id2 = TheNet:GetUserID()

-- print("用户id2", id2)

--inst.Network:GetUserID() 可获取指定玩家实体的userid

-- TheSim:GetUsersName() --返回当前主机的id
-- TheNet:GetLocalUserName() --获取本地用户名
-- TheNet:GetUserID()        --在线模式下返回科雷id，离线模式下返回OU_steamid
-- inst.Network:GetUserID()  --可获取指定玩家实体的userid/在线模式下返回科雷id，离线模式下返回OU_steamid

-- 用于记录 AnimState 到 Entity 的映射
-- local map = {
-- }



-- 	print("hook成功")
-- 	print("111", self.bufferedaction, self.bufferedaction and self.bufferedaction.target)
-- 	if self.bufferedaction and self.bufferedaction.target and self.bufferedaction.target:IsValid() then
-- 		local old_IsNear = self.IsNear
-- 		self.IsNear = function(_, otherinst, dist)
-- 			return old_IsNear(self, otherinst, 10)
-- 		end
-- 		local ret = old_PerformBufferedAction(self, ...)
-- 		self.IsNear = old_IsNear
-- 		return ret
-- 	else
-- 		return old_PerformBufferedAction(self, ...)
-- 	end
-- end
-- 	local OldIsValidAction = inst.CanDoAction
-- 	inst.CanDoAction = function(self, action)
-- 		if action and action.distance and action.distance < 10 then
-- 			action.distance = 10
-- 		end
-- 		return OldIsValidAction(self, action)
-- 	end

-- 	local old_IsNear = inst.IsNear
-- 	inst.IsNear = function(self, otherinst, dist)
-- 		-- 只要有距离判断，强制用10
-- 		return old_IsNear(self, otherinst, 10)
-- 	end
-- end)


-- AddPrefabPostInitAny(function(inst)
-- 	local anim = inst.AnimState
-- 	if anim then
-- 		map[anim] = inst
-- 	end
-- end)

-- local old_OverrideSkinSymbol = GLOBAL.AnimState.OverrideSkinSymbol
-- function GLOBAL.AnimState:OverrideSkinSymbol(oldsymbol, skin_build, newsymbol)
-- 	local inst = map[self]
-- 	if inst then
-- 		print("我我哦我我", skin_build)
-- 	end
-- 	return old_OverrideSkinSymbol(oldsymbol, skin_build, newsymbol)
-- end

-- 1K06-HSJ9-FTXL-RDJG-5PRX-0I28
