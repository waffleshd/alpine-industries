local masterFile = fs.open("/alpine/data/master", "r")
if not masterFile then error("couldn't find master id") end
local masterID = tonumber(masterFile.readAll())
masterFile.close()

local ship = require("programs.ship")
if not masterID then error("couldn't find master id") end

peripheral.find("modem", rednet.open)
local id = os.getComputerID()
local registryPath = "/alpine/data/prgrms.txt"
local computerDetailsPath = "/alpine/data/computer.txt"

local function parseMessage(message)
    if type(message) == "string" then
        message = textutils.unserialise(message)
    end
    if type(message) ~= "table" then return nil, "invalid command" end
    return message
end

local function readPrograms()
    if not fs.exists(registryPath) then return {} end

    local file = fs.open(registryPath, "r")
    if not file then return nil, "couldn't open program registry for reading" end
    local data = textutils.unserialise(file.readAll())
    file.close()

    if type(data) ~= "table" then return nil, "invalid program registry" end
    return data
end

local function readComputerDetails()
    if not fs.exists(computerDetailsPath) then return nil end

    local file = fs.open(computerDetailsPath, "r")
    if not file then return nil, "couldn't open computer details for reading" end
    local data = textutils.unserialise(file.readAll())
    file.close()

    if type(data) ~= "table"
        or type(data.name) ~= "string"
        or type(data.owner) ~= "string"
        or (data.type ~= "computer" and data.type ~= "turtle")
        or (data.mobility ~= "moving" and data.mobility ~= "stationary")
        or type(data.purpose) ~= "string"
        or type(data.locationLabel) ~= "string" then
        return nil, "invalid computer details"
    end
    return data
end

local function writePrograms(data)
    local file = fs.open(registryPath, "w")
    if not file then return false, "couldn't open program registry for writing" end
    file.write(textutils.serialise(data))
    file.close()
    return true
end

local function addProgram(program)
    if type(program) == "string" then
        program = textutils.unserialise(program)
    end
    if type(program) ~= "table"
        or type(program.name) ~= "string"
        or type(program.description) ~= "string"
        or type(program.path) ~= "string"
        or type(program.url) ~= "string" then
        return false, "invalid program"
    end

    local data, err = readPrograms()
    if not data then return false, err end

    for _, existing in ipairs(data) do
        if type(existing) == "table" and existing.name == program.name then
            return false, "program is already listed"
        end
    end

    table.insert(data, program)
    return writePrograms(data)
end

local function removeProgram(name)
    if type(name) ~= "string" or name == "" then
        return false, "program name is required"
    end

    local data, err = readPrograms()
    if not data then return false, err end

    local removed = false
    for index = #data, 1, -1 do
        local program = data[index]
        if type(program) == "table" and program.name == name then
            table.remove(data, index)
            removed = true
        end
    end
    if not removed then return false, "program is not listed" end

    return writePrograms(data)
end

local function sendResponse(command, ok, message, data)
    local response
    if command.requestId ~= nil then
        response = {
            requestId = command.requestId,
            ok = ok,
            message = message,
            data = data,
        }
    else
        response = data or message
    end
    rednet.send(masterID, response, "rtn")
end

local function location()
    local x, y, z = ship.location()
    if x == nil or y == nil or z == nil then return nil end
    return { x = x, y = y, z = z }
end

local function handleCommand(command)
    if type(command.cmd) ~= "string" then
        sendResponse(command, false, "invalid command name")
        return
    end

    if command.cmd == "Ping" then
        sendResponse(command, true, "Ping")
    elseif command.cmd == "Location" then
        local currentLocation = location()
        if not currentLocation then
            sendResponse(command, false, "location is unavailable")
        else
            sendResponse(command, true, "Location", currentLocation)
        end
    elseif command.cmd == "Get Programs" then
        local data, err = readPrograms()
        if not data then
            sendResponse(command, false, err)
        else
            sendResponse(command, true, "Program list", data)
        end
    elseif command.cmd == "Get Info" then
        local data, err = readPrograms()
        if not data then
            sendResponse(command, false, err)
        else
            local details, detailsError = readComputerDetails()
            if detailsError then
                sendResponse(command, false, detailsError)
                return
            end
            local info = {
                id = id,
                programs = data,
                location = location(),
                details = details,
            }
            sendResponse(command, true, "Computer info", info)
        end
    elseif command.cmd == "Add Program" then
        local ok, message = addProgram(command.arg)
        sendResponse(command, ok, ok and "Added program" or message)
    elseif command.cmd == "Remove Program" then
        local ok, message = removeProgram(command.arg)
        sendResponse(command, ok, ok and "Removed program" or message)
    else
        sendResponse(command, false, "unknown command: " .. command.cmd)
    end
end

while true do
    rednet.send(masterID, id, "ping")
    local senderID, message = rednet.receive("cmd", 5)
    if message then
        if senderID ~= masterID then
            print("Ignored command from unauthorized computer " .. tostring(senderID))
        else
            local command, err = parseMessage(message)
            if command then
                print("Received command from master: " .. tostring(command.cmd))
                handleCommand(command)
            else
                rednet.send(masterID, "Error: " .. err, "rtn")
            end
        end
        sleep(4)
    end
end
