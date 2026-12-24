local safe = true
local mon = peripheral.find("monitor")
if #arg ~= 1 then
    print("Usage: billboard <filename>")
    safe = false
end
local path = "/alpine/files/" .. arg[1]
if not fs.exists(path) then
    print("File doesn't exist")
    safe = false
    end


while safe do
    sleep(10)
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

    ::continue::
end