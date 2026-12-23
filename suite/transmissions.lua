local f = fs.open("alpine/data/master","r")
local masterID = tonumber(f.readAll())
if not masterID then error("couldnt find master id") end

peripheral.find("modem",rednet.open)
local id = os.getComputerID()
while true do
    rednet.send(masterID,id,"ping")
    local id,msg = rednet.receive("cmd",5)
    if msg then
        print("Received command from master: " .. msg)
        sleep(4)
    end
end