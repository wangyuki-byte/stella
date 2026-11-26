-- 人物技能轮盘：组件校验天赋启用状态、消耗和冷却。
local DATA=require("core_stella/data/talents")
local M={}
local RETICULE_FIELDS={"reticuleprefab","pingprefab","targetfn","mousetargetfn","updatepositionfn",
    "mouseenabled","ease","twinstickmode","twinstickrange"}
function M.RestoreTargeting(inst)
    local targeting=inst.components.aoetargeting
    local saved=targeting and targeting._stella_starfall_previous
    if not saved then return end
    targeting:SetRange(saved.range);targeting:SetAllowRiding(saved.allowriding)
    for _,key in ipairs(RETICULE_FIELDS) do targeting.reticule[key]=saved.reticule[key] end
    targeting._stella_starfall_previous=nil
end
local function Target(inst)
    if ThePlayer and ThePlayer.components.playercontroller then
        ThePlayer.components.playercontroller:StartAOETargetingUsing(inst)
    end
end
function M.Starfall()
    return {
        label="天穹歼星",atlas="images/wheel/stella_talent_starfall.xml",
        normal="stella_talent_starfall.tex",widget_scale=1,
        checkenabled=function(user)
            return DATA.Has(user,"starfall") and not user:HasTag("playerghost")
                and not (user.replica.rider and user.replica.rider:IsRiding())
        end,
        onselect=function(inst)
            inst.components.spellbook:SetSpellName("天穹歼星")
            inst.components.spellbook:SetSpellAction(nil)
            local targeting=inst.components.aoetargeting
            if not targeting._stella_starfall_previous then
                local reticule={}
                for _,key in ipairs(RETICULE_FIELDS) do reticule[key]=targeting.reticule[key] end
                targeting._stella_starfall_previous={range=targeting.range,allowriding=targeting.allowriding,reticule=reticule}
            end
            targeting:SetAllowRiding(false)
            targeting:SetDeployRadius(0);targeting:SetRange(40);targeting:SetShouldRepeatCastFn(nil)
            targeting.reticule.reticuleprefab="reticuleaoe"
            targeting.reticule.pingprefab="reticuleaoeping"
            targeting.reticule.targetfn=function()
                return ThePlayer and Vector3(ThePlayer.entity:LocalToWorldSpace(12,0,0)) or nil
            end
            targeting.reticule.mousetargetfn=nil;targeting.reticule.updatepositionfn=nil
            targeting.reticule.mouseenabled=true;targeting.reticule.ease=true
            targeting.reticule.twinstickmode=1;targeting.reticule.twinstickrange=12
            if TheWorld.ismastersim then targeting:SetTargetFX(nil);inst.components.spellbook:SetSpellFn(nil) end
            if inst.components.aoespell then inst.components.aoespell:SetSpellFn(function(_,doer,pos)
                if doer~=inst then return false end
                local talents=doer.components.stella_talents
                return talents and talents:CastStarfall(pos) or false
            end) end
        end,
        execute=Target,
    }
end
return M
