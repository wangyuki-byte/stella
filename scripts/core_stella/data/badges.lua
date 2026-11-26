---@diagnostic disable: lowercase-global, undefined-global, trailing-space
local db = TUNING.MOD_STELLA.badge.stella_corelia
---@type data_badge[]
local data = {
    {
        animzipname = 'badge_stella_corelia',
        meter_color = { .79, .92, .91, 1 },
        meter_maxnum = db.max,
        badgeid = 'stella_corelia',
        pos = { -124, 35 },
        eventname = 'stella_corelia_val_change',
        eventfn = function(badge, owner)
            if owner and owner.replica.stella_corelia then
                local val = owner.replica.stella_corelia:GetVal() or 0
                local max = owner.replica.stella_corelia:GetMax() or 0
                badge:SetPercent(val, max)
                if (val / max) <= 0.25 then
                    badge:SetStage(1)
                end
                if (val / max) >= 0.25 and (val / max) < 0.5 then
                    badge:SetStage(2)
                end
                if (val / max) >= 0.5 and (val / max) < 0.75 then
                    badge:SetStage(3)
                end
                if (val / max) >= 0.75 then
                    badge:SetStage(4)
                end
            end
        end,
        owners = { "stella_basic" },
    },

    {
        animzipname = 'stella_corelia',
        meter_color = { 1, 1, 1, 1 },
        meter_maxnum = 300,
        badgeid = 'stella_corelia_skin',
        pos = { -124, 35 },
        eventname = 'stella_corelia_val_change',
        eventfn = function(badge, owner)
            if owner and owner.replica.stella_corelia then
                local val = owner.replica.stella_corelia:GetVal() or 0
                local max = owner.replica.stella_corelia:GetMax() or 0
                badge:SetPercent(val, max)
                if (val / max) <= 0.25 then
                    badge:SetStage(1)
                end
                if (val / max) >= 0.25 and (val / max) < 0.5 then
                    badge:SetStage(2)
                end
                if (val / max) >= 0.5 and (val / max) < 0.75 then
                    badge:SetStage(3)
                end
                if (val / max) >= 0.75 then
                    badge:SetStage(4)
                end
            end
        end,
        owners = { "stella_skin_fine" },
    }
}

return data
