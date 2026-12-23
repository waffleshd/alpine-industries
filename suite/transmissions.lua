local f = fs.open("alpine/data/master","r")
local masterID = tonumber(f.readAll())

local ship = require("programs.ship")
if not masterID then error("couldnt find master id") end

peripheral.find("modem",rednet.open)
local id = os.getComputerID()

local function parseJSON(serialized_data)
    data = textutils.unserialise(serialized_data)
    return data
end

local function loc()
    return ship.location()
end

local function addProgram(program)
    local p = fs.open("alpine/data/prgrms.txt","a")
    local p = textutils.unserialise(p)
    program = textutils.unserialise(program)
    p.insert(program)
end

while true do
    rednet.send(masterID,id,"ping")
    local id,msg = rednet.receive("cmd",5)
    if msg then
        print("Received command from master: " .. msg)
        command = parseJSON(msg)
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