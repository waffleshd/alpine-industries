local f = fs.open("alpine/data/master","r")
local masterID = f.readAll()

local modem = peripheral.find("modem",rednet.open)
if not modem then print("Error: couldn't find modem") end

while true do
    sleep(1)
    rednet.send(masterID,os.getComputerID())
    print("Sent ping to master computer with id " .. os.getComputerID)
end