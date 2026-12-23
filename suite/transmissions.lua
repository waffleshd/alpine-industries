local f = fs.open("alpine/data/master","r")
local masterID = tonumber(f.readAll())
if not masterID then error("couldnt find master id") end

peripheral.find("modem",rednet.open)
local id = os.getComputerID()
while true do
    sleep(3)
    rednet.send(masterID,id)
    print("Sent ping to master computer with id " .. id)
end