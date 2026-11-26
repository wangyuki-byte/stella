local M = {}
M.list = {
    {id="damage",name="伤害增幅",max=5},
    {id="critical_rate",name="幸运一击率",max=1},
    {id="critical_damage",name="幸运一击伤害",max=15},
    {id="speed",name="移动速度加成",max=2},
    {id="defense",name="防御增幅",max=1},
    {id="corelia",name="星源上限增加",max=1000,flat=true},
    {id="health",name="血量增幅",max=9},
    {id="hunger",name="饥饿增幅",max=9},
    {id="sanity",name="理智增幅",max=9},
}
M.by_id = {}
for _,a in ipairs(M.list) do M.by_id[a.id]=a end
function M.Format(affix)
    if not affix then return "空词条" end
    local a=M.by_id[affix[1]]
    if not a then return "空词条" end
    return a.name.." +"..(a.flat and tostring(math.floor(affix[2])) or string.format("%.1f%%",affix[2]*100))
end
function M.Copy(affixes)
    local result={}
    for i,a in ipairs(affixes or {}) do result[i]={a[1],a[2]} end
    return result
end
function M.Valid(affixes)
    if type(affixes)~="table" or #affixes~=5 then return false end
    local seen={}
    for i=1,5 do
        local a=affixes[i]
        local def=type(a)=="table" and M.by_id[a[1]]
        if not def or seen[a[1]] or type(a[2])~="number" or a[2]~=a[2] or a[2]<0 or a[2]>def.max then return false end
        seen[a[1]]=true
    end
    return true
end
function M.Roll(current,locks)
    local result,used={},{}
    for i=1,5 do if locks[i] and current[i] then result[i]={current[i][1],current[i][2]};used[current[i][1]]=true end end
    for i=1,5 do if not result[i] then
        local pool={}
        for _,a in ipairs(M.list) do if not used[a.id] then pool[#pool+1]=a end end
        local a=pool[math.random(#pool)]
        -- 类型等概率且不重复；立方分布让接近上限的数值逐渐稀有。
        local value=(math.random(0,1000000)/1000000)^3*a.max
        local precision=a.flat and 1 or 1000
        value=math.floor(value*precision+.5)/precision
        result[i]={a.id,value};used[a.id]=true
    end end
    return result
end
return M
