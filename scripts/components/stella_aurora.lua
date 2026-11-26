---@class components
---@field stella_aurora component_stella_aurora

-- 星璃的暗影着色器: 常驻挂在身上的整套 anim 着色器。
-- 效果常驻, 没有状态要存, 所以这里只有个挂载点 —— 真正的画面在 core_stella/hooks/stella_shader.lua。
-- 那边认人用人物自带的 stella tag (common_postinit 加的那个), 不另外加 tag。

---@class component_stella_aurora
---@field inst ent
local stella_aurora = Class(function(self, inst)
    self.inst = inst
end)

return stella_aurora
