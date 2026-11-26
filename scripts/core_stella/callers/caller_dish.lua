---@diagnostic disable: lowercase-global, undefined-global, trailing-space

local modid = 'stella'

local data = _require('core_' .. modid .. '/data/dishes')

API.DISH:AddIngredientValues({ 'fx_stella_orange' }, { fruit = 1 })

API.DISH:AddIngredientValues({ 'fx_stella_orange_cooked' }, { fruit = 1 })

API.DISH:AddIngredientValues({ 'stella_coffee_fruit' }, { coffee = 1 })

API.DISH:AddIngredientValues({ 'stella_rose_flower' }, { flower = 1 , fruit = 0.5})

API.DISH:main(data)
