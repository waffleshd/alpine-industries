local f = fs.open("alpine/data/master","r")
local masterID = tonumber(f.readAll())
if not masterID then error("couldnt find master id") end

peripheral.find("modem",rednet.open)
while true do
    sleep(1)
    rednet.send(masterID,os.getComputerID())
    print("Sent ping to master computer with id " .. os.getComputerID)
end