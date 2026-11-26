local function HasStellaLand()
    if TheWorld and TheWorld.topology and TheWorld.topology.ids then
        for _, id in ipairs(TheWorld.topology.ids) do
            if type(id) == "string" and (string.find(id, "stella_land") or string.find(id, "stella task")) then
                return true
            end
        end
    end
    return false
end
local function TryRetrofitStellaTask()
    if HasStellaLand() then
        return
    end
    if not TUNING.MOD_STELLA.island then
        return
    end
    if TheWorld and TheWorld.ismastersim and TheWorld.topology then
        local stella_retrofit = require("core_stella/hooks/stella_task")
        if stella_retrofit and stella_retrofit.StellaRetrofitting_StellaLand then
            local world_map = TheWorld.Map
            local savedata = {
                map = {
                    topology = deepcopy(TheWorld.topology),
                    width = TheWorld.Map:GetSize(),
                    height = TheWorld.Map:GetSize(),
                    generated = {
                        densities = {},
                    },
                },
                ents = {},
            }
            stella_retrofit.StellaRetrofitting_StellaLand(world_map, savedata)
        end
    end
end

AddSimPostInit(function()
    TryRetrofitStellaTask()
end)
