local f = fs.open("alpine/data/master","r")
local masterID = tonumber(f.readAll())

local ship = require("programs.ship")
if not masterID then error("couldnt find master id") end

peripheral.find("modem",rednet.open)
local id = os.getComputerID()

local function parseMessage(message)
    if type(message) == "string" then
        message = textutils.unserialise(message)
    end
    if type(message) ~= "table" then error("invalid command") end
    return message
end

local function loc()
    return ship.location()
end

local function addProgram(program)
    local path = "alpine/data/prgrms.txt"
    local data = {}

    if type(program) == "string" then
        program = textutils.unserialise(program)
    end
    if type(program) ~= "table"
        or type(program.name) ~= "string"
        or type(program.description) ~= "string"
        or type(program.path) ~= "string"
        or type(program.url) ~= "string" then
        error("invalid program")
    end

    if fs.exists(path) then
        local file = fs.open(path, "r")
        if not file then error("couldn't open program registry for reading") end
        data = textutils.unserialise(file.readAll())
        file.close()
        if type(data) ~= "table" then error("invalid program registry") end
    end

    table.insert(data, program)

    local file = fs.open(path, "w")
    if not file then error("couldn't open program registry for writing") end
    file.write(textutils.serialise(data))
    file.close()
end

while true do
    rednet.send(masterID,id,"ping")
    local id,msg = rednet.receive("cmd",5)
    if msg then
        local command = parseMessage(msg)
        print("Received command from master: " .. tostring(command.cmd))
        if command["cmd"] == "Location" then
            local sloc = loc()
            rednet.send(masterID,sloc,"rtn")
        elseif command["cmd"] == "Ping" then
            rednet.send(masterID,"Ping","rtn")
        elseif command["cmd"] == "Add Program" then
            addProgram(command["arg"])
            rednet.send(masterID,"Added program","rtn")
        end
        sleep(4)
    end
end