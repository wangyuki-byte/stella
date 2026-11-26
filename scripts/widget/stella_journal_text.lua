-- 使用当前游戏字体的实际宽度折行，不能用字号估算汉字宽度。
local Text = require("widgets/text")
local M = {}

function M.Measure(parent, font, size)
    local measure = parent:AddChild(Text(font, size, ""))
    measure:SetClickable(false)
    measure:Hide()
    return measure
end

function M.Wrap(str, width, measure)
    local lines = {}
    for line in ((str or "") .. "\n"):gmatch("(.-)\n") do
        local current, i, split_end = "", 1, 0
        while i <= #line do
            local b = line:byte(i)
            local bytes = b < 128 and 1 or b < 224 and 2 or b < 240 and 3 or 4
            local word = b < 128 and i > split_end and line:sub(i):match("^[%w%%./]+") or nil
            local token = word or line:sub(i, i + bytes - 1)
            measure:SetString(token)
            if word and measure:GetRegionSize() > width then
                split_end = i + #word - 1
                token = line:sub(i, i)
            end
            measure:SetString(current .. token)
            if current ~= "" and measure:GetRegionSize() > width then
                lines[#lines + 1], current = current, ""
            end
            current = current .. token
            i = i + #token
        end
        lines[#lines + 1] = current
    end
    return table.concat(lines, "\n")
end

return M
