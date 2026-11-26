TUNING.SKILL_THRESHOLDS = {
    1, -- 1, --1
    1, -- 8, --2
    1, -- 8, --1
    1, -- 8, --1
    1, --10, --1
    1, --10, --1
    1, --10, --7
    1, --10, --8
    1, --10, --9
    1, --12, --10
    1, --12, --11
    1, -- 12, --12
    1, --11, --11
    1, -- 11, --11
    1, -- 11, --11
    1, -- 18, --11
    1, -- 18, --17
    1, -- 18, --18
    1, -- 18, --19
    1, -- 18, --20
    1, -- 18, --21
    1, -- 18, --22
}

-- TUNING.FIXME_DO_NOT_USE_FOR_MODS_NEW_MAX_XP_VALUE = 110


local BuildSkillsData = require("prefabs/skilltree_stella")
local defs = require "prefabs/skilltree_defs"
local data = BuildSkillsData(defs.FN)
for k, v in pairs(data.SKILLS) do
    -- 技能树⽤到的图标名，定义在技能树⽂件的icon变量⾥了
    if v.icon then
        table.insert(Assets, Asset("ATLAS", "images/skilltree/" .. v.icon ..
            ".xml"))
        RegisterSkilltreeIconsAtlas("images/skilltree/" .. v.icon .. ".xml",
            v.icon .. ".tex")
    end
end
defs.CreateSkillTreeFor("stella", data.SKILLS)
defs.SKILLTREE_ORDERS["stella"] = data.ORDERS
-- 技能树⽤到的背景图
table.insert(Assets, Asset("ATLAS", "images/skilltree/stella_background.xml"))
RegisterSkilltreeBGForCharacter("images/skilltree/stella_background.xml",
    "stella")


-- -- 不让玩家加点
-- AddClassPostConstruct('widgets/redux/skilltreewidget', function(self, ...)
--     if self.target and self.target == 'stella' then
--         if self.root.infopanel.activatebutton then
--             self.root.infopanel.activatebutton.Show = function(...)
--                 return self.root.infopanel.activatebutton:Hide()
--             end
--         end
--     end
-- end)

-- --管理技能树的组件
-- AddPrefabPostInit("stella", function(inst)
--     if not TheWorld.ismastersim then return end
--     if not inst.components.stella_skilltree_unlock_data then
--         inst:AddComponent("stella_skilltree_unlock_data")
--     end
-- end)
