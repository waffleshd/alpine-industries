-- Alpine Industries : startup splash
-- Put this at the root of the computer (/startup.lua)
package.path = package.path .. ";/?.lua"

local cfg = require("alpine.config")
local ui  = require("alpine.ui")
local cli = require("alpine.cli")
local C   = cfg.colors

local id = multishell.launch({},"/rom/programs/shell.lua","/alpine/transmissions.lua")
multishell.setTitle(id,"Network")

local function draw()
    ui.reset()
    local _, h = term.getSize()

    -- Total content height decides vertical placement
    local showLogo = h >= 15
    local logoH = showLogo and #cfg.logo or 0
    local contentH = logoH + (showLogo and 1 or 0) + 2 + 1 + 3
    local y = math.max(1, math.floor((h - contentH) / 2) + 1)

    if showLogo then
        for _, line in ipairs(cfg.logo) do
            ui.center(y, line, C.accent)
            y = y + 1
        end
        y = y + 1
    end

    ui.center(y, cfg.company, C.fg);        y = y + 1
    ui.center(y, cfg.tagline, C.dim);       y = y + 2

    local btn = ui.button("START", y)
    ui.drawButton(btn)

    ui.center(math.min(h, y + 4), "Click START or press ENTER", C.dim)
    return btn
end

local function splash()
    local btn = draw()
    while true do
        local ev, a, b, c = os.pullEvent()
        if ev == "mouse_click" and ui.hit(btn, b, c) then
            ui.drawButton(btn, true)
            sleep(0.15)
            return
        elseif ev == "monitor_touch" and ui.hit(btn, b, c) then
            return
        elseif ev == "key" and a == keys.enter then
            ui.drawButton(btn, true)
            sleep(0.15)
            return
        elseif ev == "term_resize" then
            btn = draw()
        end
    end
end

splash()
cli.run()
