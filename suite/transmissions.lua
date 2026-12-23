local f = fs.open("alpine/data/master","r")
local masterID = tonumber(f.readAll())
if not masterID then error("couldnt find master id") end

local modem = peripheral.find("modem")
if not modem then error("Couldnt find modem") else rednet.open(modem) end
while true do
    sleep(3)
    rednet.send(masterID,os.getComputerID())
    print("Sent ping to master computer with id " .. os.getComputerID)
end