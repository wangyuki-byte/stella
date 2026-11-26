local writeables = require("writeables")

local layouttable = {
    prompt = "", -- Unused
    animbank = "ui_board_5x3",
    animbuild = "ui_board_5x3",
    menuoffset = Vector3(6, -70, 0),

    cancelbtn = {
        text = '取消',
        cb = nil,
        control = CONTROL_CANCEL
    },
    acceptbtn = {
        text = '接受',
        cb = nil,
        control = CONTROL_ACCEPT
    },
}

writeables.AddLayout("stella_cat_entity", layouttable)
writeables.AddLayout("stella_cat_entity_2", layouttable)


