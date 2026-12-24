local args = {...}
local safe = true
local mon = peripheral.find("monitor")
if #args ~= 1 then
    print("Usage: billboard <filename>")
    return
end
local path = "/alpine/files/" .. args[1]
if not fs.exists(path) then
    print("File doesn't exist")
    safe = false
    end


while safe do
    local f = fs.open(path,"r")
    if not f then
        print("Error opening file")
        safe = false
        goto continue
    end
    local content = f.readAll()
    f.close()
    
    mon.clear()
    mon.setCursorPos(1,1)
    local old = term.redirect(mon)
    print(content)
    term.redirect(old)

    sleep(10)
    ::continue::
end