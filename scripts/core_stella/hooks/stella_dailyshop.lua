local json=require("json")
local BookRPC=require("core_stella/book_rpc")
STRINGS.NAMES.STELLA_TASK_SKIP_CARD="任务跳过卡"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.STELLA_TASK_SKIP_CARD="在旅途委托选择任意未领奖任务，消耗一张即可无条件完成。"
AddPrefabPostInit("stella",function(inst)
    if TheWorld.ismastersim then inst:AddComponent("stella_dailyshop")end
end)
AddModRPCHandler("stella_dailyshop","buy",BookRPC.Register("stella_dailyshop","buy",function(player,encoded)
    if not player or not player:IsValid() or not player:HasTag("stella")then return end
    if type(encoded)~="string" or #encoded>2048 then return end
    local shop=player.components.stella_dailyshop
    if not shop then return end
    local now=GetStaticTime()
    if shop._lastrequest and now-shop._lastrequest<.25 then return end
    shop._lastrequest=now
    local ok,request=pcall(json.decode,encoded)
    if ok and type(request)=="table"then return shop:Buy(request)end
end))
