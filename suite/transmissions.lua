local f = fs.open("alpine/data/master","r")
local masterID = f.readAll()

local modem = peripheral.find("modem",rednet.open)
if not modem then print("Error: couldn't find modem") end

while true do
    sleep(1)
    send(masterID,shell.run("id"))
    print(shell.run("id"))
end