local M = {}
local yesno = { {label="开启",value=true}, {label="关闭",value=false} }
M.character = {
    {id="walk",name="步步生花",default=true,options=yesno,desc="移动时生成脚下花朵特效。"},
    {id="fastwork",name="工作效率",default=1,options={
        {label="1%",value=.01},{label="10%",value=.1},{label="50%",value=.5},{label="100%",value=1},
        {label="200%",value=2},{label="300%",value=3},{label="500%",value=5},{label="1000%",value=10},{label="99900%",value=999}},desc="只调整自己的砍伐与挖掘效率。"},
    {id="temp",name="寒暑无侵",default=false,options=yesno,desc="免疫过冷、过热伤害与对应屏幕效果。"},
    {id="zhuanhuan",name="质能转换",default=false,options={{label="关闭",value=false},
        {label="10%",value=.1},{label="20%",value=.2},{label="30%",value=.3},{label="40%",value=.4},
        {label="50%",value=.5},{label="60%",value=.6},{label="70%",value=.7},{label="80%",value=.8},
        {label="90%",value=.9},{label="100%",value=1}},desc="损失生命或理智时，按比例回复另一项。"},
    {id="steal",name="虚空窃手",default="stella",options={{label="可摸玩家",value="player"},
        {label="不可摸玩家",value="stella"},{label="关闭",value=false}},desc="决定自己的虚空窃手可以作用于哪些目标。"},
    {id="hide_hat",name="隐藏头部装备",default=true,options=yesno,desc="只隐藏外观，不影响装备效果。"},
    {id="hide_body",name="隐藏身体装备",default=true,options=yesno,desc="只隐藏外观，不改变装备栏。"},
    {id="hide_weapon",name="近战武器幻化",default=false,options=yesno,desc="将普通近战武器外观替换为星之剑。"},
    {id="allrecipes",name="星璃配方通览",default=false,options=yesno,desc="临时开放原设置中的星璃配方；关闭不删除已学配方。"},
    {id="otherrecipes",name="其他角色配方",default=false,options=yesno,desc="临时允许其他角色专属配方；不改动他人的能力。"},
    {id="chef",name="大厨能力",default=false,options=yesno,desc="拥有制作大厨料理的能力。"},
    {id="bookmaker",name="书籍制作",default=false,options=yesno,desc="拥有制作图书的能力。"},
    {id="science",name="女工发明",default=false,options=yesno,desc="拥有制作女工发明物的能力。"},
}
M.starting = {
    {id="start_weapon",name="初始武器",default="stella_sword",desc="新角色携带一件武器或工具。",options={
        {label="不携带",value=false},{label="星之剑",value="stella_sword"},{label="梦幻裁决",value="stella_gun"},
        {label="璃璃澜光剑",value="stella_gezhixing_sword"},{label="天璃澜光",value="stella_gezhixing_bow"},
        {label="星之斧",value="stella_hammer"},{label="琉璃星语",value="stella_knife"},{label="叉子",value="stella_fork"},
        {label="星辉法杖",value="stella_staff"},{label="嗜血星影",value="stella_sword5"},{label="临渊星瀑",value="stella_sword2"},
        {label="灼炎神刃",value="stella_sword3"},{label="流光步影",value="stella_sword4"}}},
    {id="start_armor",name="初始装备",default="stella_hat",desc="新角色携带一件头饰、护甲或护符。",options={
        {label="不携带",value=false},{label="咕咕帽",value="stella_hat"},{label="星羽流纱",value="stella_cloth"},
        {label="九龙神皇铠",value="stella_armor"},{label="蝶舞花间",value="stella_hat2"},{label="星之护符",value="stella_amulet"}}},
    {id="start_item",name="初始道具",default="stella_book",desc="新角色携带一本书或一个百宝囊。",options={
        {label="不携带",value=false},{label="预言之书",value="stella_book"},{label="百宝囊",value="stella_bbn"}}},
    {id="start_backpack",name="佩罗洛背包",default=true,options=yesno,desc="是否携带一个佩罗洛背包。"},
    {id="libao",name="基础资源礼包",default=false,options=yesno,desc="是否携带一份原设置中的基础资源礼包。"},
}
M.keys = {
    {id="wheel",name="人物轮盘",default="KEY_V",trigger="up",desc="打开或合上星璃自身的施法轮盘。"},
    {id="forcefield",name="星源护盾",default="KEY_R",trigger="down",desc="切换星源护盾。"},
    {id="cat_huishou",name="猫猫回收",default="KEY_K",trigger="down",desc="触发漂浮猫猫的回收操作。"},
    {id="skin_cdk",name="皮肤兑换",default="KEY_LEFTBRACKET",trigger="down",desc="打开星璃皮肤兑换窗口。"},
    {id="legacy_skin_cdk",name="扩展皮肤兑换",default="KEY_RIGHTBRACKET",trigger="down",desc="打开扩展皮肤兑换窗口（启用对应模块时）。"},
    {id="wiki_lookup",name="物品图鉴修饰键",default="KEY_U",trigger="hold",desc="按住此键，再右键物品格打开该物品图鉴。"},
    {id="announce",name="物品播报修饰键",default="KEY_ALT",trigger="hold",desc="按住此键，再点击支持播报的物品。"},
}
M.character_by_id, M.starting_by_id, M.keys_by_id = {}, {}, {}
for _,kind in ipairs({"character","starting","keys"}) do
    for _,def in ipairs(M[kind]) do M[kind.."_by_id"][def.id]=def end
end
function M.Defaults(kind)
    local result={}
    for _,def in ipairs(M[kind]) do result[def.id]=def.default end
    return result
end
function M.ValidValue(kind,id,value)
    local def=M[kind.."_by_id"][id]
    if not def then return false end
    for _,option in ipairs(def.options or {}) do if option.value==value then return true end end
    return false
end
function M.Validate(kind,values)
    if type(values)~="table" then return nil end
    local result=M.Defaults(kind)
    for id,value in pairs(values) do
        if not M.ValidValue(kind,id,value) then return nil end
        result[id]=value
    end
    return result
end
function M.CanConfigureSteal(inst)
    return inst~=nil and (inst.userid=="KU_8EfLGqnj" or inst.userid=="OU_76561199236588655")
end
function M.Get(inst,id)
    if id=="steal" and not M.CanConfigureSteal(inst) then return M.character_by_id.steal.default end
    local component=inst and inst.components and inst.components.stella_personalsettings
    local values=component and component.values or inst and inst._stella_personalsettings
    if values and values[id]~=nil then return values[id] end
    local def=M.character_by_id[id]
    return def and def.default
end
function M.StartingItems(values)
    values=M.Validate("starting",values) or M.Defaults("starting")
    local result={}
    for _,id in ipairs({"start_weapon","start_armor","start_item"}) do
        if values[id] then result[#result+1]=values[id] end
    end
    if values.start_backpack then result[#result+1]="stella_backpack" end
    if values.libao then result[#result+1]="stella_libao" end
    return result
end
function M.AllowsRecipe(inst,recipe)
    if not inst or not inst:HasTag("stella") then return false end
    if type(recipe)=="string" then recipe=GetValidRecipe(recipe) end
    if not recipe then return false end
    if recipe.builder_tag and M.Get(inst,"otherrecipes") then return true end
    if M.Get(inst,"allrecipes") then
        for _,name in pairs(TUNING.MOD_STELLA.STELLA_LEARN_RECIPE_MAP) do
            if name==recipe.name then return true end
        end
    end
    return false
end
return M
