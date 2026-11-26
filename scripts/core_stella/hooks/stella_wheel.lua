local WheelBackpack = require("core_stella/wheel_backpack")
AddClassPostConstruct("screens/playerhud", function(self)
    self.OpenSpellWheel = WheelBackpack.WrapOpen(self.OpenSpellWheel)
end)
-- 绕过判断，让玩家自带轮盘
AddComponentPostInit("aoetargeting", function(self)
    local old_StartTargeting = self.StartTargeting
    function self:StartTargeting()
        if self.inst:HasTag("stella") and self.inst.components.reticule == nil then
            local owner = ThePlayer
            if owner and owner.components and owner.components.playercontroller then
                self.inst:DoTaskInTime(0, function()
                    if not (owner and owner.components and owner.components.playercontroller) then return end
                    if not (self.inst and self.inst:HasTag("stella")) then return end
                    if self.inst.components.reticule == nil then
                        self.inst:AddComponent("reticule")
                    end
                    for k, v in pairs(self.reticule) do self.inst.components.reticule[k] = v end
                    if owner and owner.components and owner.components.playercontroller and self.inst then
                        owner.components.playercontroller:RefreshReticule(self.inst)
                    end
                end)
            end
            return
        end
        old_StartTargeting(self)
    end
end)

local function GetUpValue(func, name)
    local i = 1
    while true do
        local n, v = debug.getupvalue(func, i)
        if nil == n then break end
        if name == n then return v end
        i = i + 1
    end
end
local COMPONENT_ACTIONS = GetUpValue(EntityScript.CollectActions, "COMPONENT_ACTIONS")

local old_aoespell_action = COMPONENT_ACTIONS.POINT.aoespell
COMPONENT_ACTIONS.POINT.aoespell = function(inst, doer, pos, actions, right, target)
    if right and doer.HUD and doer.components.playercontroller and doer.components.playercontroller:IsAOETargeting() and
        inst:HasTag("stella") then
        local alwayspassable, allowwater, deployradius, allowriding
        local aoetargeting = inst.components.aoetargeting
        if aoetargeting ~= nil then
            if not aoetargeting:IsEnabled() then return end
            alwayspassable = aoetargeting.alwaysvalid
            allowwater = aoetargeting.allowwater
            deployradius = aoetargeting.deployradius
            allowriding = aoetargeting.allowriding
        end

        local isriding = not allowriding and doer.replica.rider ~= nil and doer.replica.rider:IsRiding()

        if not isriding and TheWorld.Map:CanCastAtPoint(pos, alwayspassable, allowwater, deployradius) then
            table.insert(actions, ACTIONS.CASTAOE)
        end
    else
        return old_aoespell_action(inst, doer, pos, actions, right, target)
    end
end

local old_spellbook_action = COMPONENT_ACTIONS.SCENE.spellbook
COMPONENT_ACTIONS.SCENE.spellbook = function(inst, doer, actions, right)
    if right and inst.replica.inventoryitem == nil then
        if doer.HUD and doer.HUD:GetCurrentOpenSpellBook() == inst then
            table.insert(actions, ACTIONS.CLOSESPELLBOOK)
        elseif inst:HasTag("stella") then
            return
        end
        old_spellbook_action(inst, doer, actions, right)
    end
end

-- AddComponentAction("POINT", "aoespell", function(inst, doer, pos, actions, right, target)
--     if right and doer.HUD and doer.components.playercontroller and doer.components.playercontroller:IsAoETargeting() and
--         inst:HasTag("stella") then
--         local alwayspassable, allowwater, deployradius, allowriding

--         local aoetargeting = inst.components.aoetargeting
--         if aoetargeting ~= nil then
--             if not aoetargeting:IsEnabled() then return end
--             alwayspassable = aoetargeting.alwaysvalid
--             allowwater = aoetargeting.allowwater
--             deployradius = aoetargeting.deployradius
--             allowriding = aoetargeting.allowriding
--         end
--         local isriding = not allowriding and doer.replica.rider ~= nil and doer.replica.rider:IsRiding()
--         if not isriding and TheWorld.Map:CanCastAtPoint(pos, alwayspassable, allowwater, deployradius) then
--             table.insert(actions, ACTIONS.CASTAOE)
--         end
--     end
-- end)

-- AddComponentAction("SCENE", "spellbook", function(inst, doer, actions, right)
--     if right and inst.replica.inventoryitem == nil then
--         if doer.HUD and doer.HUD:GetCurrentOpenSpellBook() == inst then
--             table.insert(actions, ACTIONS.CLOSESPELLBOOK)
--         end
--     end
-- end)

AddClassPostConstruct("components/playercontroller", function(self)
    local old_OnRemoteLeftClick = self.OnRemoteLeftClick
    function self:OnRemoteLeftClick(actioncode, position, target, isreleased, controlmodscode, noforce,
                                    mod_name, spellbook, spell_id)
        if self.ismastersim and self:IsEnabled() and self.handler == nil and spellbook and spellbook:HasTag("stella") then
            self.inst.components.combat:SetTarget(nil)

            self.remote_controls[CONTROL_PRIMARY] = 0
            self:DecodeControlMods(controlmodscode)
            SetClientRequestedAction(actioncode, mod_name)
            local lmb, rmb
            if spellbook ~= nil then
                if spellbook.components.spellbook ~= nil and
                    spellbook.components.spellbook:SelectSpell(spell_id) then
                    lmb, rmb = self.inst.components.playeractionpicker:DoGetMouseActions(position, target, spellbook)
                end
            elseif spell_id == nil then
                lmb, rmb = self.inst.components.playeractionpicker:DoGetMouseActions(position, target)
            end
            local dblclickact
            if CanEntitySeeTarget(self.inst, self.inst) then
                dblclickact = self.inst.components.playeractionpicker:GetDoubleClickActions(position)[1]
            end

            ClearClientRequestedAction()
            if isreleased then self.remote_controls[CONTROL_PRIMARY] = nil end
            self:ClearControlMods()
            lmb = (actioncode == ACTIONS.LOOKAT.code and (lmb == nil or lmb.action == ACTIONS.WALKTO) and mod_name ==
                    nil and BufferedAction(self.inst, target, ACTIONS.LOOKAT, nil, position)) or
                (lmb == nil and actioncode == ACTIONS.WALKTO.code and mod_name == nil and
                    BufferedAction(self.inst, nil, ACTIONS.WALKTO, nil, position)) or
                (lmb ~= nil and lmb.action.code == actioncode and lmb.action.mod_name == mod_name and lmb) or
                (rmb ~= nil and rmb.action.code == actioncode and rmb.action.mod_name == mod_name and rmb) or
                (dblclickact and dblclickact.action.code == actioncode and dblclickact.action.mod_name == mod_name and
                    dblclickact) or nil

            if lmb ~= nil then
                if lmb.action.canforce and not noforce then
                    lmb:SetActionPoint(self:GetRemotePredictPosition() or self.inst:GetPosition())
                    lmb.forced = true
                end
                self:DoAction(lmb, spellbook)
                if dblclickact and lmb ~= dblclickact and self.locomotor.bufferedaction == lmb and
                    self:GetRemoteDirectVector() then
                    self.locomotor:Clear()
                end
            end
        else
            old_OnRemoteLeftClick(self, actioncode, position, target, isreleased, controlmodscode, noforce, mod_name,
                spellbook, spell_id)
        end
    end
end)

require("core_stella/personal_settings").RegisterAction("wheel", function(player)
    if player:HasTag("stella") then
        if player.HUD and player.HUD:GetCurrentOpenSpellBook() == player then
            player.HUD:CloseSpellWheel()
        elseif player.components.spellbook:ShouldOpen(player) then
            player.components.spellbook:OpenSpellBook(player)
        end
    end
end)

-- 修改施法动作
local function Stella_AOE(sg)
    local old_castaoe = sg.actionhandlers[ACTIONS.CASTAOE].deststate
    sg.actionhandlers[ACTIONS.CASTAOE].deststate = function(inst, action)
        if action.invobject ~= nil and action.invobject:HasTag("stella") then return 'veryquickcastspell' end
        return old_castaoe(inst, action)
    end
end
AddStategraphPostInit('wilson', Stella_AOE)
AddStategraphPostInit('wilson_client', Stella_AOE)
