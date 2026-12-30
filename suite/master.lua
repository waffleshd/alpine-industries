local masterFile = fs.open("/alpine/data/master", "r")
if not masterFile then error("master ID is not configured; run setup with this computer's ID") end
local masterID = tonumber(masterFile.readAll())
masterFile.close()
if masterID ~= os.getComputerID() then
    error("this computer is not configured as the master")
end
local programs = dofile("/alpine/masterPrograms.lua")
if type(programs) ~= "table" then error("master program catalog is invalid") end

peripheral.find("modem", rednet.open)

local onlineComputers = {}
local waitingFor = {}
local responses = {}
local requestID = 0
local onlineTimeout = 20

local function listenForMessages()
    while true do
        local senderID, message, protocol = rednet.receive()
        if protocol == "ping" then
            onlineComputers[senderID] = os.clock()
        elseif protocol == "rtn"
            and type(message) == "table"
            and waitingFor[message.requestId] == senderID then
            responses[message.requestId] = message
            os.queueEvent("alpine_master_response", message.requestId)
        end
    end
end

local function request(computerID, command, argument)
    requestID = requestID + 1
    local currentRequest = requestID
    waitingFor[currentRequest] = computerID

    rednet.send(computerID, {
        cmd = command,
        arg = argument,
        requestId = currentRequest,
    }, "cmd")

    local timerID = os.startTimer(5)
    while true do
        local event, value = os.pullEvent()
        if event == "alpine_master_response" and value == currentRequest then
            local response = responses[currentRequest]
            waitingFor[currentRequest] = nil
            responses[currentRequest] = nil
            if response then return response end
            return nil, "invalid response"
        elseif event == "timer" and value == timerID then
            waitingFor[currentRequest] = nil
            responses[currentRequest] = nil
            return nil, "request timed out"
        end
    end
end

local function printProgramList(list)
    if type(list) ~= "table" or #list == 0 then
        print("  No programs listed.")
        return
    end
    for _, program in ipairs(list) do
        if type(program) == "table" then
            print(string.format("  %-14s %s", tostring(program.name), tostring(program.description)))
        end
    end
end

local function printResult(response, err)
    if not response then
        print("Request failed: " .. tostring(err))
    elseif response.ok then
        print(response.message or "Command completed.")
        if response.data ~= nil and type(response.data) ~= "table" then
            print(tostring(response.data))
        elseif response.data ~= nil then
            print(textutils.serialise(response.data))
        end
    else
        print("Command failed: " .. tostring(response.message))
    end
end

local function printComputerInfo(info)
    if type(info) ~= "table" then
        print("Computer returned invalid information.")
        return
    end

    print("Computer ID: " .. tostring(info.id))
    if type(info.details) == "table" then
        if info.details.name ~= "" then
            print("Name: " .. tostring(info.details.name))
        end
        print("Owner: " .. tostring(info.details.owner))
        print("Type: " .. tostring(info.details.type))
        print("Mobility: " .. tostring(info.details.mobility))
        if info.details.purpose ~= "" then
            print("Purpose: " .. tostring(info.details.purpose))
        end
        if info.details.locationLabel ~= "" then
            print("Location label: " .. tostring(info.details.locationLabel))
        end
    else
        print("Device details: unavailable (run setup to add them)")
    end
    if type(info.location) == "table" then
        print(string.format(
            "Location: x=%s y=%s z=%s",
            tostring(info.location.x),
            tostring(info.location.y),
            tostring(info.location.z)
        ))
    else
        print("Location: unavailable")
    end
    print("Programs:")
    printProgramList(info.programs)
end

local function printOnlineComputers()
    local now = os.clock()
    local ids = {}
    for computerID, lastSeen in pairs(onlineComputers) do
        if now - lastSeen <= onlineTimeout then
            ids[#ids + 1] = computerID
        end
    end
    table.sort(ids)

    if #ids == 0 then
        print("No computers have sent a heartbeat recently.")
        return
    end
    print("Online computers:")
    for _, computerID in ipairs(ids) do
        local age = math.floor(now - onlineComputers[computerID])
        print(string.format("  ID %-6d heartbeat %ds ago", computerID, age))
    end
end

local function findProgram(name)
    for _, program in ipairs(programs) do
        if program.name == name then return program end
    end
end

local function updatePrograms(url,path)
    print("Grabbing url: " .. url)
    local res, err = http.get(url)
    if not res then
        print("Download failed: " .. tostring(err))
        return false
    end
    local body = res.readAll()
    res.close()

    local f = fs.open(path,"w")
    if not f then
        print("Error creating file")
        return false
    end
    f.write(body)
    f.close()
    print("Installed program to " .. path)
    return true
end

local function parseComputerID(value)
    local computerID = tonumber(value)
    if not computerID or computerID < 0 or computerID % 1 ~= 0 then
        return nil
    end
    return computerID
end

local function printHelp()
    print("Master computer manager")
    print("  computers                 List computers with recent heartbeats")
    print("  programs                  List programs available to add")
    print("  pupdate                   Update list of programs")
    print("  info <id>                 Get a computer's details, location, and programs")
    print("  list <id>                 List programs on a computer")
    print("  add <id> <program>        Add a catalog program to a computer")
    print("  remove <id> <program>     Remove a program from a computer's list")
    print("  ping <id>                 Check whether a computer responds")
    print("  location <id>             Get a computer's GPS location")
    print("  send <id> <command> [arg] Send a custom command")
    print("  help                      Show this help")
    print("  exit                      Return to CraftOS")
end

local function runCLI()
    printHelp()
    while true do
        write("master> ")
        local line = read()
        local args = {}
        for token in (line or ""):gmatch("%S+") do
            args[#args + 1] = token
        end

        local command = (table.remove(args, 1) or ""):lower()
        if command == "exit" or command == "quit" then
            return
        elseif command == "help" then
            printHelp()
        elseif command == "computers" then
            printOnlineComputers()
        elseif command == "programs" then
            print("Programs available from the master catalog:")
            printProgramList(programs)
        elseif command == "pupdate" then
            updatePrograms("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/masterPrograms.lua","alpine/masterPrograms.lua")
        elseif command == "info" or command == "list" or command == "add"
            or command == "remove" or command == "ping" or command == "location"
            or command == "send" then
            local computerID = parseComputerID(args[1])
            if not computerID then
                print("A valid computer ID is required. Type `help` for usage.")
            elseif command == "info" then
                local response, err = request(computerID, "Get Info")
                if response and response.ok then
                    printComputerInfo(response.data)
                else
                    printResult(response, err)
                end
            elseif command == "list" then
                local response, err = request(computerID, "Get Programs")
                if response and response.ok then
                    printProgramList(response.data)
                else
                    printResult(response, err)
                end
            elseif command == "add" then
                local program = findProgram(args[2] or "")
                if not program then
                    print("Unknown catalog program. Use `programs` to see available names.")
                else
                    printResult(request(computerID, "Add Program", program))
                end
            elseif command == "remove" then
                if not args[2] then
                    print("Usage: remove <id> <program>")
                else
                    printResult(request(computerID, "Remove Program", args[2]))
                end
            elseif command == "ping" then
                printResult(request(computerID, "Ping"))
            elseif command == "location" then
                printResult(request(computerID, "Location"))
            else
                local networkCommand = args[2]
                if not networkCommand then
                    print("Usage: send <id> <command> [arg]")
                else
                    local aliases = {
                        ping = "Ping",
                        location = "Location",
                        programs = "Get Programs",
                        info = "Get Info",
                    }
                    networkCommand = aliases[networkCommand:lower()] or networkCommand
                    local argument = table.concat(args, " ", 3)
                    if argument == "" then argument = nil end
                    printResult(request(computerID, networkCommand, argument))
                end
            end
        elseif command ~= "" then
            print("Unknown command: " .. command .. " (type `help`)")
        end
    end
end

parallel.waitForAny(runCLI, listenForMessages)
