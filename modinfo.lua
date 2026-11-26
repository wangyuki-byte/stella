---@diagnostic disable: lowercase-global, undefined-global
local LANGS = {
    zh = {
        name = '星璃',
        description = '模组交流反馈群：950737470',
        config = {
            { '语言' },
            { 'stella_lang', '语言', '语言', 'cn', {
                { '简体中文', 'cn' }, { 'English', 'en' },
            } },
            { '地形设置' },
            { 'stella_island', '星之岛', '是否生成星之岛', false, {
                { '不生成', false }, { '生成', true },
            } },
            { 'stella_playerspawn', '玩家出生点', '玩家的出生位置', false, {
                { '绚丽之门', false }, { '星之岛(仅星璃)', 'stella' }, { '星之岛(全部玩家)', 'player' },
            } },
            { 'stella_cave', '地下小地形', '决定一下地下要不要生成小地形', true, {
                { '开启', true }, { '关闭', false },
            } },
            { '物品与通用设置' },
            { 'stella_equip', '兼容部分五格', '星羽流纱,九龙神皇恺等出现在五格的位置', 1, {
                { '服装栏', 1 }, { '护甲栏', 2 },
            } },
            { 'stella_cat_light', '漂浮猫猫发光', '漂浮猫猫是否会发光', true, {
                { '是', true }, { '否', false },
            } },
            { 'stella_copy', '复制药水', '禁用复制药水', false, {
                { '是', true }, { '否', false },
            } },
            { 'stella_pack2', '打包纸', '禁用打包纸', false, {
                { '是', true }, { '否', false },
            } },
            { 'stella_bbn2', '百宝囊', '禁用百宝囊', false, {
                { '是', true }, { '否', false },
            } },
            { 'stella_autocook', '烹饪锅自动做饭', '开启后魔法召唤出的烹饪锅会自动随机做饭,这个选项不会影响电饭煲', false, {
                { '开启', true }, { '关闭', false },
            } },
            { 'stella_backpack_ui', '背包大小', '例如2x8x3代表2列8行3页', 3, {
                { '2x8x1', 1 }, { '2x8x2', 2 }, { '2x8x3', 3 }, { '2x8x5', 5 }, { '2x8x10', 10 },
                { '2x8x100（移动仓库，真有人选这个吗）', 100 },
            } },
            { 'stella_buling', '布灵布灵的特效', '开启后所有人的配方上都会有闪烁特效', false, {
                { '开启', true }, { '关闭', false },
            } },
            { 'stella_legion', '棱镜', '开启后紫藤花树能自动为子圭垄，子圭奇型岩，子圭育等补充能量,', true, {
                { '开启', true }, { '关闭', false },
            } },
            { 'stella_book', '预言之书', '预言之书能否捡起地上掉落的物品', false, {
                { '开启', true }, { '关闭', false },
            } },
            { 'stella_bigandsmall', '变大变小', '使用星之斧/星辉法杖将玩家变大变小', true, {
                { '开启', true }, { '关闭', false },
            } },
            { 'stella_chester', '自动收集物资', '开启后兔兔宝箱会自动收集全图物资', false, {
                { '开启', true }, { '关闭', false },
            } },
            { 'stella_icebox', '星星罐自动制冰', '开启后星星罐会自动制冰', true, {
                { '开启', true }, { '关闭', false },
            } },
            { '开发者模式' },
            { 'stella_kaifa', '别开', '别开', false, {
                { '关闭', false }, { '开启', true },
            } },
            { 'stella_kaifa_2', '极小模式', '别开', false, {
                { '关闭', false }, { '开启', true },
            } },
        },
    },
    en = {
        name = 'Stella',
        description = 'Mod feedback group: 950737470',
        config = {
            { 'Language' },
            { 'stella_lang', 'Language', 'Select language', 'en', {
                { 'Simplified Chinese', 'cn' }, { 'English', 'en' },
            } },
            { 'Terrain Settings' },
            { 'stella_island', 'Stella Island', 'Whether to generate Stella Island', false, {
                { 'Do not generate', false }, { 'Do generate', true },
            } },
            { 'stella_playerspawn', 'Player Spawn Point', 'Player spawn location', false, {
                { 'Colorful Gate', false }, { 'Stella Island (Stella only)', 'stella' }, { 'Stella Island (All players)', 'player' },
            } },
            { 'stella_cave', 'Cave Mini Terrain', 'Whether to generate cave mini terrain', true, {
                { 'Enable', true }, { 'Disable', false },
            } },
            { 'Item and General Settings' },
            { 'stella_equip', 'Partially compatible with 5-slot equipment',
                'Star Feather Flowing Yarn, Nine Dragons Emperor Kai, etc. appear in the 5-slot equipment position', 1, {
                { 'Clothing Slot', 1 }, { 'Armor Slot', 2 },
            } },
            { 'stella_cat_light', 'Floating Cat Glow', 'Whether the floating cat will glow', true, {
                { 'Yes', true }, { 'No', false },
            } },
            { 'stella_copy', 'Copy Potion and Packing Paper', 'Disable the function of copying potion and packing paper', false, {
                { 'Yes', true }, { 'No', false },
            } },
            { 'stella_pack2', 'Packing Paper', 'Disable packing paper', false, {
                { 'Yes', true }, { 'No', false },
            } },
            { 'stella_bbn2', 'Bag of Holding', 'Disable Bag of Holding', false, {
                { 'Yes', true }, { 'No', false },
            } },
            { 'stella_autocook', 'Auto Cooking Pot',
                'Enable for magically summoned cooking pots to auto cook random dishes, this option does not affect rice cookers', false, {
                { 'Enable', true }, { 'Disable', false },
            } },
            { 'stella_backpack_ui', 'Backpack Size', 'e.g. 2x8x3 means 2 columns, 8 rows, 3 pages', 3, {
                { '2x8x1',                                                 1 }, { '2x8x2', 2 }, { '2x8x3', 3 }, { '2x8x5', 5 }, { '2x8x10', 10 },
                { '2x8x100 (Mobile warehouse, would anyone choose this?)', 100 },
            } },
            { 'stella_buling', 'Sparkling Effect', 'Enable sparkling effect on all players\' recipes', false, {
                { 'Enable', true }, { 'Disable', false },
            } },
            { 'stella_legion', 'Prism',
                'Enable Wisteria Trees to automatically supply energy to Stalkers, Stalker Stones, Stalker Nurseries, etc.', true, {
                { 'Enable', true }, { 'Disable', false },
            } },
            { 'stella_book', 'Prophecy Book', 'Whether the Prophecy Book can pick up items dropped on the ground', false, {
                { 'Enable', true }, { 'Disable', false },
            } },
            { 'stella_bigandsmall', 'Grow/Shrink', 'Use the Star Axe/Star Staff to make the player bigger or smaller', true, {
                { 'Enable', true }, { 'Disable', false },
            } },
            { 'stella_chester', 'Auto Collect Resources', 'Enable for Rabbit Chest to auto collect resources', false, {
                { 'Enable', true }, { 'Disable', false },
            } },
            { 'stella_icebox', 'Stella Jar Auto Ice Making', 'Enable for Stella Jar to auto make ice', true, {
                { 'Enable', true }, { 'Disable', false },
            } },
            { 'Developer Mode' },
            { 'stella_kaifa', 'Don\'t open', 'Silly, don\'t open this', false, {
                { 'Disable', false }, { 'Enable', true },
            } },
            { 'stella_kaifa_2', 'Minimal Mode', 'Don\'t open this', false, {
                { '关闭', false }, { '开启', true },
            } },
        },
    },
}
local cur = (locale == 'zh' or locale == 'zhr') and 'zh' or 'en'
version = '1.9.4'
author = '小星'
forumthread = ''
api_version = 10
priority = -99999
dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
all_clients_require_mod = true
server_filter_tags = { 'stella', '星璃', 'OC', '原创角色' }
icon_atlas = 'modicon.xml'
icon = 'modicon.tex'
name = LANGS[cur].name
description = LANGS[cur].description
local config = LANGS[cur].config
configuration_options = {}
for i = 1, #config do
    local entry = config[i]
    local choices = entry[5] or {}
    local options = {}
    for k = 1, #choices do
        local option = choices[k]
        options[k] = { description = option[1], data = option[2] }
    end
    configuration_options[i] = {
        name = entry[1],
        label = entry[2],
        hover = entry[3] or '',
        default = entry[4] or false,
        options = #options > 0 and options or { { description = '', data = false } },
    }
end
