-- Alpine Industries : tiny GUI helper library
-- Usage: local ui = require("alpine.ui")
local cfg = require("alpine.config")
local C = cfg.colors

local ui = {}

function ui.reset()
    term.setBackgroundColor(C.bg)
    term.setTextColor(C.fg)
    term.clear()
    term.setCursorPos(1, 1)
end

-- Write text centered on row y
function ui.center(y, text, fg, bg)
    local w = term.getSize()
    term.setCursorPos(math.max(1, math.floor((w - #text) / 2) + 1), y)
    term.setTextColor(fg or C.fg)
    term.setBackgroundColor(bg or C.bg)
    term.write(text)
end

-- Create a centered, 3-row-tall button at row y
function ui.button(label, y, opts)
    opts = opts or {}
    local w = term.getSize()
    local width = #label + 8
    local x1 = math.floor((w - width) / 2) + 1
    return {
        label = label, x1 = x1, x2 = x1 + width - 1, y1 = y, y2 = y + 2,
        bg = opts.bg or C.accent, fg = opts.fg or C.accentText,
    }
end

function ui.drawButton(b, pressed)
    local bg = pressed and C.pressed or b.bg
    term.setBackgroundColor(bg)
    term.setTextColor(b.fg)
    local width = b.x2 - b.x1 + 1
    for row = b.y1, b.y2 do
        term.setCursorPos(b.x1, row)
        term.write(string.rep(" ", width))
    end
    term.setCursorPos(b.x1 + math.floor((width - #b.label) / 2), b.y1 + 1)
    term.write(b.label)
    term.setBackgroundColor(C.bg)
    term.setTextColor(C.fg)
end

function ui.hit(b, x, y)
    return x >= b.x1 and x <= b.x2 and y >= b.y1 and y <= b.y2
end

-- Colored print for the CLI
function ui.print(color, text)
    local old = term.getTextColor()
    term.setTextColor(color or C.fg)
    print(text)
    term.setTextColor(old)
end

function ui.write(color, text)
    local old = term.getTextColor()
    term.setTextColor(color or C.fg)
    write(text)
    term.setTextColor(old)
end

-- Horizontal rule
function ui.rule(color)
    local w = term.getSize()
    ui.print(color or C.dim, string.rep("-", w))
end

return ui
