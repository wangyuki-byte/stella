---@diagnostic disable: lowercase-global, undefined-global, trailing-space

---@type data_changeactionsg[]
local data = {
    {
        action = 'HARVEST',
        sg = 'doshortaction',
        testfn = function(doer)
            return doer and doer:HasTag("stella")
        end,
        testfn_client = function(doer)
            return doer and doer:HasTag("stella")
        end,
    },
    {
        action = 'BUILD',
        sg = 'doshortaction',
        testfn = function(doer)
            return doer and doer:HasTag("stella")
        end,
        testfn_client = function(doer)
            return doer and doer:HasTag("stella")
        end,
    },
}
return data
