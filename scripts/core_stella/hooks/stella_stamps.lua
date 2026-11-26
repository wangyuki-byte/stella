-- 若想添加自定义的表情包, 只需要将这个文件拷到modmain中, 进行填表即可
-- 既可以是动画也可以是静态图的, 填表注意二选一



---@class av_stamp_member
---@field IIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIII nil # 使用动画stamp
---@field zipname string|nil # 使用动画stamp: 资源包名
---@field bank string|nil # 使用动画stamp: 该stamp的bank
---@field build string|nil # 使用动画stamp: 该stamp的build, 注意 我的动画的贴图大小 大约是 160x160 的 作为参考, 不宜过大
---@field anim string|nil # 使用动画stamp: 该stamp的动画
---@field y_offset number|nil # 使用动画stamp: 该stamp的y偏移, 若为nil则使用默认值: -400
---@field scale number|nil # 使用动画stamp: 该stamp的缩放, 若为nil则使用默认值: 1.5
---@field IIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIII nil # 使用贴图stamp
---@field rep_xml string|nil # 使用贴图stamp: 该stamp的xml, 使用 贴图 替代 动画, 二选一
---@field rep_tex string|nil # 使用贴图stamp: 该stamp的tex
---@field rep_yoffset number|nil # 使用贴图stamp: 该stamp的y偏移, 若为nil则使用默认值: 100
---@field rep_scale number|nil # 使用贴图stamp: 该stamp的缩放, 若为nil则使用默认值: .7
---@field IIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIII nil #
---@field remove_when_done_or_after_time true|number # 动画完成或循环播放到超时后移除, 如果是静态贴图, 这里必须填数字
---@field soundpath string|nil # 音效路径, 若为nil则不播放音效
---@field soundvolume number|nil # 音效音量, 若为nil则使用默认音量
---@field btn_xml string # 在选择表情界面的 按钮xml , 必须是 64x64
---@field btn_tex string # 在选择表情界面的 按钮贴图
---@field btn_hint string # 在选择表情界面的 按钮提示

---@class av_stamp_page
---@field xml string # 该分类的按钮, 必须是 64x64
---@field tex string #
---@field page_hint string # 该分类的提示
---@field members av_stamp_member[]

---@type table<string,av_stamp_page>
local MAIN_DATA = {
    -- 示例⬇️
    -- mujica2 = {
    --     xml = 'images/stamps/pageicon/mujica2.xml',
    --     tex ='mujica2.tex',
    --     page_hint = '夜奏未终',
    --     members = {
    --         {
    --             zipname = 'fx_mujica2_1',
    --             bank = 'fx_mujica2_1',
    --             build = 'fx_mujica2_1',
    --             anim = 'idle',
    --             remove_when_done_or_after_time = 3,
    --             btn_xml = 'images/stamps/thumbnails/av_stamp_thumbnail_mujica2.xml',
    --             btn_tex = 'mujica2_1_thumbnail.tex',
    --             btn_hint = 'cool'
    --         },
    --     }
    -- },


    mujica2 = {
        xml = 'images/stamps/pageicon/mujica2.xml',
        tex = 'mujica2.tex',
        page_hint = '夜奏未终 动态',
        members = {
        }
    },
    mujica1 = {
        xml = 'images/stamps/pageicon/mujica1.xml',
        tex = 'mujica1.tex',
        page_hint = '夜奏未终 静态',
        members = {
        }
    },
    mygo1 = {
        xml = 'images/stamps/pageicon/mygo1.xml',
        tex = 'mygo1.tex',
        page_hint = 'mygo收藏集其一',
        members = {
        }
    },
}

---------------------------------------------------------------------------------
-- 这个表是我为了少写点东西 弄得临时表 !!!!不用管, 直接填上面的表就行了
local _custom = {
    mujica2 = {
        [1] = {
            use_anim_or_tex = true,
            btn_hint = 'cool',
        },
        [2] = {
            use_anim_or_tex = true,
            btn_hint = '淋湿了',
        },
        [3] = {
            use_anim_or_tex = true,
            btn_hint = '神降临',
        },
        [4] = {
            use_anim_or_tex = true,
            btn_hint = '再吃一个',
        },
        [5] = {
            use_anim_or_tex = true,
            btn_hint = '退勤',
        },
        [6] = {
            use_anim_or_tex = true,
            btn_hint = '咋舌',
        },
        [7] = {
            use_anim_or_tex = true,
            btn_hint = '喝饮料',
        },
        [8] = {
            use_anim_or_tex = true,
            btn_hint = '嘻嘻喵',
        },
        [9] = {
            use_anim_or_tex = true,
            btn_hint = '实现了',
        },
        [10] = {
            use_anim_or_tex = true,
            btn_hint = '干得好',
        },
        [11] = {
            use_anim_or_tex = true,
            btn_hint = '想要信赖',
        },
        [12] = {
            use_anim_or_tex = true,
            btn_hint = '憋不住了',
        },
        [13] = {
            use_anim_or_tex = true,
            btn_hint = '感动大哭',
        },
        [14] = {
            use_anim_or_tex = true,
            btn_hint = '打call',
        },
        [15] = {
            use_anim_or_tex = true,
            btn_hint = '拜托了喵',
        },
        [16] = {
            use_anim_or_tex = true,
            btn_hint = '捂嘴笑',
        },
        [17] = {
            use_anim_or_tex = true,
            btn_hint = '摘面具',
        },
        [18] = {
            use_anim_or_tex = true,
            btn_hint = '撒娇',
        },
        [19] = {
            use_anim_or_tex = true,
            btn_hint = '晚上好喵',
        },
        [20] = {
            use_anim_or_tex = true,
            btn_hint = '浇黄瓜',
        },
    },
    mygo1 = {
        [1] = {
            use_anim_or_tex = true,
            btn_hint = 'TGW',
        },
        [2] = {
            use_anim_or_tex = true,
            btn_hint = 'emo',
        },
        [3] = {
            use_anim_or_tex = true,
            btn_hint = 'rua猫',
        },
        [4] = {
            use_anim_or_tex = true,
            btn_hint = '傲娇',
        },
        [5] = {
            use_anim_or_tex = true,
            btn_hint = '再见',
        },
        [6] = {
            use_anim_or_tex = true,
            btn_hint = '剪切',
        },
        [7] = {
            use_anim_or_tex = true,
            btn_hint = '哈？',
        },
        [8] = {
            use_anim_or_tex = true,
            btn_hint = '微笑',
        },
        [9] = {
            use_anim_or_tex = true,
            btn_hint = '思考',
        },
        [10] = {
            use_anim_or_tex = true,
            btn_hint = '探头',
        },
        [11] = {
            use_anim_or_tex = true,
            btn_hint = '握手',
        },
        [12] = {
            use_anim_or_tex = true,
            btn_hint = '比心',
        },
        [13] = {
            use_anim_or_tex = true,
            btn_hint = '泣',
        },
        [14] = {
            use_anim_or_tex = true,
            btn_hint = '玩头发',
        },
        [15] = {
            use_anim_or_tex = true,
            btn_hint = '生气',
        },
        [16] = {
            use_anim_or_tex = true,
            btn_hint = '瞪',
        },
        [17] = {
            use_anim_or_tex = true,
            btn_hint = '观察',
        },
        [18] = {
            use_anim_or_tex = true,
            btn_hint = '谢谢大家',
        },
        [19] = {
            use_anim_or_tex = true,
            btn_hint = '逃跑',
        },
        [20] = {
            use_anim_or_tex = true,
            btn_hint = '鼓掌',
        },
    },
    mujica1 = {
        [1] = {
            use_anim_or_tex = false,
            btn_hint = '对健康不好',
        },
        [2] = {
            use_anim_or_tex = false,
            btn_hint = '思考',
        },
        [3] = {
            use_anim_or_tex = false,
            btn_hint = '闭目养神',
        },
        [4] = {
            use_anim_or_tex = false,
            btn_hint = '也挺好',
        },
        [5] = {
            use_anim_or_tex = false,
            btn_hint = '哭唧唧',
        },
        [6] = {
            use_anim_or_tex = false,
            btn_hint = '出轨吗?',
        },
        [7] = {
            use_anim_or_tex = false,
            btn_hint = '举手',
        },
        [8] = {
            use_anim_or_tex = false,
            btn_hint = '一次买够',
        },
        [9] = {
            use_anim_or_tex = false,
            btn_hint = '哇~',
        },
        [10] = {
            use_anim_or_tex = false,
            btn_hint = '不可以偷看哦',
        },
        [11] = {
            use_anim_or_tex = false,
            btn_hint = '事到如今,小睦已经死了这种话,根本说不出来啊',
        },
        [12] = {
            use_anim_or_tex = false,
            btn_hint = '不可以',
        },
        [13] = {
            use_anim_or_tex = false,
            btn_hint = '失去高光',
        },
        [14] = {
            use_anim_or_tex = false,
            btn_hint = '可恶',
        },
        [15] = {
            use_anim_or_tex = false,
            btn_hint = 'mortis思考',
        },
        [16] = {
            use_anim_or_tex = false,
            btn_hint = '不是',
        },
        [17] = {
            use_anim_or_tex = false,
            btn_hint = '嘟嘴',
        },
        [18] = {
            use_anim_or_tex = false,
            btn_hint = '耶',
        },
        [19] = {
            use_anim_or_tex = false,
            btn_hint = '阳光开朗睦头人',
        },
        [20] = {
            use_anim_or_tex = false,
            btn_hint = '哇啊~',
        },
    }
}


for k, tbl in pairs(_custom) do
    for i, v in ipairs(tbl) do
        if v.use_anim_or_tex then
            MAIN_DATA[k].members[i] = {
                zipname = 'fx_' .. k .. '_' .. i,
                bank = 'fx_' .. k .. '_' .. i,
                build = 'fx_' .. k .. '_' .. i,
                anim = 'idle',
                remove_when_done_or_after_time = 3,
                btn_xml = 'images/stamps/thumbnails/av_stamp_thumbnail_' .. k .. '.xml',
                btn_tex = k .. '_' .. i .. '_thumbnail.tex',
                btn_hint = v.btn_hint
            }
        else
            MAIN_DATA[k].members[i] = {
                rep_xml = 'images/stamps/members/av_stamp_member_' .. k .. '.xml',
                rep_tex = k .. '_' .. i .. '.tex',
                remove_when_done_or_after_time = 3,
                btn_xml = 'images/stamps/thumbnails/av_stamp_thumbnail_' .. k .. '.xml',
                btn_tex = k .. '_' .. i .. '_thumbnail.tex',
                btn_hint = v.btn_hint
            }
        end
    end
end
---------------------------------------------------------------------------------





if Assets == nil then Assets = {} end
local map_page_xml = {}
for _, page in pairs(MAIN_DATA) do
    map_page_xml[page.xml] = true
    local map_zip = {}
    local map_xml = {}
    for _, m in pairs(page.members) do
        -- table.insert(Assets,Asset("ANIM","anim/path.zip"))
        if m.zipname then
            map_zip[m.zipname] = true
        else
            map_xml[m.rep_xml] = true
        end
        map_xml[m.btn_xml] = true
    end
    for k, _ in pairs(map_zip) do
        table.insert(Assets, Asset("ANIM", "anim/" .. k .. ".zip"))
    end
    for k, _ in pairs(map_xml) do
        table.insert(Assets, Asset("ATLAS", k))
    end
end
for k, _ in pairs(map_page_xml) do
    table.insert(Assets, Asset("ATLAS", k))
end


AddSimPostInit(function()
    TheWorld:DoTaskInTime(0, function()
        local src_data = require('core_stella/data/stamps')
        for k, v in pairs(MAIN_DATA) do
            src_data[k] = v
        end
    end)
end)
