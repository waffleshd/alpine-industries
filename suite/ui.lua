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

local function splitLine(line, width)
    local segments = type(line) == "table" and line or {
        { text = tostring(line), color = C.fg },
    }
    local text = {}
    local starts = {}
    local total = 0
    for _, segment in ipairs(segments) do
        local value = tostring(segment.text or "")
        starts[#starts + 1] = {
            first = total + 1,
            last = total + #value,
            text = value,
            color = segment.color or C.fg,
        }
        text[#text + 1] = value
        total = total + #value
    end

    local combined = table.concat(text)
    if combined == "" then return { {} } end

    local result = {}
    local first = 1
    while first <= #combined do
        local last = math.min(first + width - 1, #combined)
        if last < #combined then
            local space = combined:sub(first, last):match(".*()%s")
            if space and space > 0 then last = first + space - 1 end
        end

        local row = {}
        for _, segment in ipairs(starts) do
            local overlapFirst = math.max(first, segment.first)
            local overlapLast = math.min(last, segment.last)
            if overlapFirst <= overlapLast then
                row[#row + 1] = {
                    text = segment.text:sub(
                        overlapFirst - segment.first + 1,
                        overlapLast - segment.first + 1
                    ),
                    color = segment.color,
                }
            end
        end
        result[#result + 1] = row
        first = last + 1
        while combined:sub(first, first):match("%s") do first = first + 1 end
    end
    return result
end

local function drawLine(line, row, width)
    term.setBackgroundColor(C.bg)
    term.setCursorPos(1, row)
    term.clearLine()
    local segments = line
    if type(line) ~= "table" then
        segments = { { text = tostring(line), color = C.fg } }
    end
    for _, segment in ipairs(segments) do
        term.setTextColor(segment.color or C.fg)
        term.write(segment.text or "")
    end
    term.setTextColor(C.fg)
end

local function drawPage(lines, offset, height, width)
    term.setBackgroundColor(C.bg)
    term.setTextColor(C.fg)
    term.clear()
    for row = 1, height - 1 do
        local line = lines[offset + row]
        if line then drawLine(line, row, width) end
    end

    local last = math.min(offset + height - 1, #lines)
    local footer = string.format(
        "Lines %d-%d/%d | Up/Down PgUp/PgDn Home/End Q",
        offset + 1, last, #lines
    )
    term.setBackgroundColor(C.bg)
    term.setTextColor(C.dim)
    term.setCursorPos(1, height)
    term.clearLine()
    term.write(footer:sub(1, width))
    term.setTextColor(C.fg)
end

-- Display lines and allow scrolling when they do not fit on screen.
function ui.page(lines)
    local width, height = term.getSize()
    local function wrapLines(lineWidth)
        local wrapped = {}
        for _, line in ipairs(lines) do
            local rows = splitLine(line, lineWidth)
            for _, row in ipairs(rows) do wrapped[#wrapped + 1] = row end
        end
        return wrapped
    end
    local wrapped = wrapLines(width)

    local _, cursorY = term.getCursorPos()
    local available = height - cursorY + 1
    if #wrapped <= available then
        for _, line in ipairs(wrapped) do
            for _, segment in ipairs(line) do
                term.setTextColor(segment.color or C.fg)
                term.write(segment.text or "")
            end
            print()
        end
        term.setTextColor(C.fg)
        return
    end

    local offset = 0
    local function redraw()
        local newWidth
        newWidth, height = term.getSize()
        if newWidth ~= width then
            width = newWidth
            wrapped = wrapLines(width)
        end
        offset = math.min(offset, math.max(0, #wrapped - (height - 1)))
        drawPage(wrapped, offset, height, width)
    end
    redraw()

    while true do
        local event, value = os.pullEvent()
        local nextOffset = offset
        if event == "key" then
            if value == keys.q or value == keys.escape or value == keys.enter then
                break
            elseif value == keys.up then
                nextOffset = math.max(0, offset - 1)
            elseif value == keys.down then
                nextOffset = math.min(#wrapped - (height - 1), offset + 1)
            elseif value == keys.pageUp then
                nextOffset = math.max(0, offset - (height - 1))
            elseif value == keys.pageDown then
                nextOffset = math.min(#wrapped - (height - 1), offset + (height - 1))
            elseif value == keys.home then
                nextOffset = 0
            elseif value == keys["end"] then
                nextOffset = #wrapped - (height - 1)
            end
        elseif event == "mouse_scroll" then
            nextOffset = math.max(0, math.min(
                #wrapped - (height - 1),
                offset + value
            ))
        elseif event == "term_resize" then
            redraw()
            nextOffset = offset
        end

        if nextOffset ~= offset then
            if nextOffset == offset + 1 then
                term.scroll(1)
                drawLine(wrapped[nextOffset + height - 1], height - 1, width)
                local last = math.min(nextOffset + height - 1, #wrapped)
                term.setBackgroundColor(C.bg)
                term.setTextColor(C.dim)
                term.setCursorPos(1, height)
                term.clearLine()
                term.write(string.format(
                    "Lines %d-%d/%d | Up/Down PgUp/PgDn Home/End Q",
                    nextOffset + 1, last, #wrapped
                ):sub(1, width))
                term.setTextColor(C.fg)
            else
                offset = nextOffset
                redraw()
            end
            offset = nextOffset
        end
    end

    term.setTextColor(C.fg)
    term.setBackgroundColor(C.bg)
    term.setCursorPos(1, height)
    term.clearLine()
end

-- Horizontal rule
function ui.rule(color)
    local w = term.getSize()
    ui.print(color or C.dim, string.rep("-", w))
end

return ui
