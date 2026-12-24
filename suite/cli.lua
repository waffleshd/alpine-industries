-- Alpine Industries : custom CLI
local cfg      = require("alpine.config")
local ui       = require("alpine.ui")
local programs = require("alpine.programs")
local completion = require("cc.completion")
local C = cfg.colors

local cli = {}

local function findProgram(name)
    for _, p in ipairs(programs) do
        if p.name == name then return p end
    end
end

local function programNames()
    local t = {}
    for _, p in ipairs(programs) do t[#t + 1] = p.name end
    return t
end

local function isInstalled(p) return fs.exists(p.path) end

----------------------------------------------------------------
-- Commands: each handler receives a list of args.
-- Return "exit" to leave the CLI.
----------------------------------------------------------------
local commands = {}
local order = {} -- keeps `help` output ordered

local function add(name, help, fn)
    commands[name] = { help = help, fn = fn }
    order[#order + 1] = name
end

add("help", "Show this list of commands", function()
    local lines = {
        { { text = "Available commands:", color = C.accent } },
    }
    for _, name in ipairs(order) do
        lines[#lines + 1] = {
            { text = string.format("  %-10s", name), color = C.warn },
            { text = commands[name].help, color = C.fg },
        }
    end
    ui.page(lines)
end)

add("programs", "List all Alpine programs", function()
    local lines = {
        { { text = "Alpine programs:", color = C.accent } },
    }
    for _, p in ipairs(programs) do
        local installed = isInstalled(p)
        local status = installed and "[installed] " or "[not installed] "
        local statusColor = installed and C.good or C.dim
        lines[#lines + 1] = {
            { text = string.format("  %-10s", p.name), color = C.warn },
            { text = status, color = statusColor },
        }
        lines[#lines + 1] = {
            { text = "             " .. p.description, color = C.dim },
        }
    end
    ui.page(lines)
end)

add("install", "install <program> - download a program", function(args)
    local p = findProgram(args[1] or "")
    if not p then return ui.print(C.bad, "Usage: install <program>   (see `programs`)") end
    if not http then return ui.print(C.bad, "HTTP is disabled on this server.") end

    ui.print(C.fg, "Downloading " .. p.name .. "...")
    local res, err = http.get(p.url)
    if not res then return ui.print(C.bad, "Download failed: " .. tostring(err)) end
    local body = res.readAll()
    res.close()

    fs.makeDir(fs.getDir(p.path))
    local f = fs.open(p.path, "w")
    f.write(body)
    f.close()
    ui.print(C.good, "Installed " .. p.name .. ". Type `run " .. p.name .. "` to start it.")
end)

add("update", "update <program> - re-download a program", function(args)
    commands.install.fn(args)
end)

add("remove", "remove <program> - delete a program", function(args)
    local p = findProgram(args[1] or "")
    if not p then return ui.print(C.bad, "Usage: remove <program>") end
    if not isInstalled(p) then return ui.print(C.warn, p.name .. " isn't installed.") end
    fs.delete(p.path)
    ui.print(C.good, "Removed " .. p.name .. ".")
end)

add("run", "run <program> [args] - launch a program", function(args)
    local p = findProgram(args[1] or "")
    if not p then return ui.print(C.bad, "Usage: run <program>   (see `programs`)") end
    if not isInstalled(p) then
        return ui.print(C.warn, p.name .. " isn't installed. Try: install " .. p.name)
    end
    local ok = shell.run(p.path, table.unpack(args, 2))
    if not ok then ui.print(C.bad, p.name .. " exited with an error.") end
end)

add("master", "Open the master computer manager", function()
    local file = fs.open("/alpine/data/master", "r")
    if not file then return ui.print(C.bad, "Master ID is not configured.") end
    local masterID = tonumber(file.readAll())
    file.close()
    if masterID ~= os.getComputerID() then
        return ui.print(C.bad, "The master manager is only available on the master computer.")
    end
    if not fs.exists("/alpine/master.lua") then
        return ui.print(C.bad, "Master manager is not installed. Run setup on this computer.")
    end
    shell.run("/alpine/master.lua")
end)

add("chat","chat <chatroom> <username> - Join a chatroom", function(args)
    if #args ~= 2 then return ui.print(C.bad, "Usage: chat <room name> <username>") end
    local id = multishell.launch({},"/rom/programs/rednet/chat.lua","join",args[1],args[2])
    multishell.setTitle(id,args[1])
    multishell.setFocus(id)
end)

add("files","Lists files on this computer",function()
    local files = fs.exists("/alpine/files") and fs.list("/alpine/files") or {}
    local lines = {}
    for _, name in ipairs(files) do
        lines[#lines + 1] = { { text = "- " .. name, color = C.accent } }
    end
    if #lines == 0 then
        lines[1] = { { text = "No files found.", color = C.dim } }
    end
    ui.page(lines)
end)

add("edit","edit <filename> - Edit a file on your computer",function(args)
    if #args ~= 1 then return ui.print(C.bad,"Usage: edit <filename>") end
    if not fs.exists("/alpine/files/" .. args[1]) then return ui.print(C.bad,"File doesn't exist") end

    local id = multishell.launch({},"/rom/programs/edit.lua","/alpine/files/" .. args[1])
    multishell.setTitle(id,args[1])
    multishell.setFocus(id)
end)

add("add","add <filename> - Create new file on your computer",function(args)
    if #args ~= 1 then return ui.print(C.bad,"Usage: add <filename>") end
    if args[1]:find("[/\\]") or args[1] == "." or args[1] == ".." then
        return ui.print(C.bad, "Use a filename without a directory path.")
    end
    local path = "/alpine/files/" .. args[1]
    if fs.exists(path) then return ui.print(C.bad, "File already exists.") end
    local f = fs.open(path, "w")
    if not f then return ui.print(C.bad, "Could not create file.") end
    f.write("-- Press CTRL to open menu --")
    f.close()
    ui.print(C.good,"Created file " .. args[1])
end)

add("rm","rm <filename> - Delete a file from your computer",function(args)
    if #args ~= 1 then return ui.print(C.bad,"Usage: rm <filename>") end
    if args[1]:find("[/\\]") or args[1] == "." or args[1] == ".." then
        return ui.print(C.bad, "Use a filename without a directory path.")
    end
    local path = "/alpine/files/" .. args[1]
    if not fs.exists(path) or fs.isDir(path) then
        return ui.print(C.bad, "File doesn't exist")
    end
    fs.delete(path)
    ui.print(C.good,"Deleted file " .. args[1])
end)

add("about", "About Alpine Industries", function()
    ui.print(C.accent, cfg.company .. "  v" .. cfg.version)
    ui.print(C.fg, cfg.tagline)
end)

add("clear", "Clear the screen", function()
    ui.reset()
    cli.banner()
end)

add("reboot", "Reboot this computer", function() os.reboot() end)
add("shutdown", "Shut down this computer", function() os.shutdown() end)
add("exit", "Leave the Alpine CLI (back to CraftOS shell)", function() return "exit" end)

----------------------------------------------------------------
-- Tab completion
----------------------------------------------------------------
local function complete(line)
    local cmd, rest = line:match("^(%S+)%s+(.*)$")
    if not cmd then
        return completion.choice(line, order, false)
    end
    if cmd == "run" or cmd == "install" or cmd == "update" or cmd == "remove" then
        if not rest:find("%s") then
            return completion.choice(rest, programNames(), false)
        end
    end
end

function cli.banner()
    ui.print(C.accent, cfg.company .. "  v" .. cfg.version)
    ui.print(C.dim, "Type `help` for commands. Press TAB to autocomplete.")
    print()
end

function cli.run()
    ui.reset()
    cli.banner()
    local history = {}

    while true do
        ui.write(C.accent, cfg.prompt)
        term.setTextColor(C.fg)
        local line = read(nil, history, complete)
        line = line and line:match("^%s*(.-)%s*$") or ""

        if line ~= "" then
            history[#history + 1] = line
            local args = {}
            for token in line:gmatch("%S+") do args[#args + 1] = token end
            local name = table.remove(args, 1)
            local cmd = commands[name:lower()]

            if cmd then
                if cmd.fn(args) == "exit" then break end
            else
                ui.print(C.bad, "Unknown command: " .. name .. "  (try `help`)")
            end
        end
    end

    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
    term.setCursorPos(1, 1)
end

return cli
