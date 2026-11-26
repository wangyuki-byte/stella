local assets_id = "stella_butterfly_fx"
local prefab_id = "stella_hat_fx"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
}


local prefabs =
{
    prefab_id,
}


local function stella_hat_fx()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddFollower()
    inst.entity:AddNetwork()
    inst:AddTag("FX")
    -- inst:AddComponent("colouraddersync")
    inst.Transform:SetEightFaced()
    -- inst.Transform:SetRotation(180)
    inst.AnimState:SetBank("stella_butterfly_fx")
    inst.AnimState:SetBuild("stella_butterfly_fx")
    inst.AnimState:PlayAnimation("idle", true)
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        -- inst.OnEntityReplicated = function(inst)
        --     local owner = inst.entity:GetParent()
        --     if owner ~= nil then
        --         local follow_symbol = owner.isplayer and owner.AnimState:BuildHasSymbol("headbase_hat") and
        --             "headbase_hat" or "swap_hat"
        --         local anims = { "idle_up", "idle_down", "idle_side" }
        --         inst.fx = {}
        --         local frame
        --         for i = 1, 3 do
        --             local fx = CreateEntity()
        --             fx.entity:AddTransform()
        --             fx.entity:AddAnimState()
        --             fx.entity:AddFollower()
        --             fx:AddTag("FX")
        --             fx.AnimState:SetBank("stella_butterfly_fx")
        --             fx.AnimState:SetBuild("stella_butterfly_fx")
        --             fx.AnimState:PlayAnimation(anims[i], true)
        --             fx.entity:SetParent(owner.entity)
        --             fx.Follower:FollowSymbol(owner.GUID, follow_symbol, nil, nil, nil, true, nil, i - 1)
        --             frame = frame or math.random(fx.AnimState:GetCurrentAnimationNumFrames()) - 1
        --             fx.AnimState:SetFrame(frame)
        --             -- fx.components.highlightchild:SetOwner(owner)
        --             table.insert(inst.fx, fx)
        --         end
        --     end
        -- end
        return inst
    end
    -- inst.AttachToOwner = function(inst, owner)
    --     inst.entity:SetParent(owner.entity)
    --     -- if owner.components.colouradder ~= nil then
    --     --     owner.components.colouradder:AttachChild(inst)
    --     -- end
    --     if not TheNet:IsDedicated() then
    --         local follow_symbol = owner.isplayer and owner.AnimState:BuildHasSymbol("headbase_hat") and "headbase_hat" or
    --             "swap_hat"
    --         local anims = { "idle_up", "idle_down", "idle_side" }
    --         inst.fx = {}
    --         local frame
    --         for i = 1, 3 do
    --             local fx = CreateEntity()
    --             fx.entity:AddTransform()
    --             fx.entity:AddAnimState()
    --             fx.entity:AddFollower()
    --             fx:AddTag("FX")
    --             fx.AnimState:SetBank("stella_butterfly_fx")
    --             fx.AnimState:SetBuild("stella_butterfly_fx")
    --             fx.AnimState:PlayAnimation(anims[i], true)
    --             fx.entity:SetParent(owner.entity)
    --             fx.Follower:FollowSymbol(owner.GUID, follow_symbol, nil, nil, nil, true, nil, i - 1)
    --             frame = frame or math.random(fx.AnimState:GetCurrentAnimationNumFrames()) - 1
    --             fx.AnimState:SetFrame(frame)
    --             -- fx.components.highlightchild:SetOwner(owner)
    --             table.insert(inst.fx, fx)
    --         end
    --     end
    -- end
    -- inst.persists = false
    return inst
end


return Prefab("common/inventory/" .. prefab_id, stella_hat_fx, assets, prefabs)
