local prefab_id = "stella_god"
local assets_id = "stella_god"

local assets =
{
    Asset("ANIM", "anim/" .. assets_id .. ".zip"),
}

local prefabs =
{
    prefab_id,
}

local function HealNearbyPlayers(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local players = TheSim:FindEntities(x, y, z, 5, { "player" })
    for _, player in ipairs(players) do
        if player.components.health and not player.components.health:IsDead() then
            local missing = player.components.health.maxhealth - player.components.health.currenthealth
            if missing > 0 and inst.stored_health > 0 then
                local heal = math.min(missing, inst.stored_health)
                player.components.health:DoDelta(heal)
                inst.stored_health = inst.stored_health - heal
            end
        end
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(assets_id)
    inst.AnimState:SetBuild(assets_id)
    inst.AnimState:PlayAnimation("idle", true)
    inst.Transform:SetScale(1.5, 1.5, 1.5)

    MakeInventoryFloatable(inst, "med", nil, 0.75)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.stored_health = 100000

    inst:AddComponent("inspectable")

    -- inst:AddComponent("workable")
    -- inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    -- inst.components.workable:SetWorkLeft(99)

    inst:DoPeriodicTask(1, function()
        if inst.stored_health < 100000 then
            inst.stored_health = math.min(inst.stored_health + 10, 100000)
        end
        HealNearbyPlayers(inst)
    end)

    -- inst:AddComponent("named")

    return inst
end

return Prefab("common/inventory/" .. prefab_id, fn, assets, prefabs)
