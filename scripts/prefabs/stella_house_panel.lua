local Layout=require("stella_house/layout")
local assets={Asset("ANIM","anim/stella_house_interior.zip")}
local function fn()
    local inst=CreateEntity()
    inst.entity:AddTransform();inst.entity:AddAnimState();inst.entity:AddNetwork()
    inst:AddTag("NOBLOCK");inst:AddTag("stella_house_panel");inst:AddTag("stella_house_portal")
    inst.AnimState:SetBank("stella_house_interior");inst.AnimState:SetBuild("stella_house_interior")
    inst.AnimState:PlayAnimation("panel",true)
    inst.AnimState:SetMultColour(Layout.ART_BRIGHTNESS,Layout.ART_BRIGHTNESS,Layout.ART_BRIGHTNESS,1)
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst:AddComponent("inspectable");inst:AddComponent("stella_houseportal")
    inst.Configure=function(ent,index)
        ent._stella_houseid=1;ent._stella_roomindex=index
        ent.components.stella_houseportal:Configure(1,index,0)
    end
    inst.OnSave=function(ent,data) data.room=ent._stella_roomindex;data.slot=ent._stella_slot end
    inst.OnLoad=function(ent,data)
        if data then ent:Configure(data.room);ent._stella_slot=data.slot end
    end
    return inst
end
return Prefab("stella_house_panel",fn,assets)
