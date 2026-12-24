local safe = true
local mon = peripheral.find("monitor")
if #arg ~= 1 then
    print("Usage: billboard <filename>")
    safe = false
end
local path = "/alpine/files/" .. arg[1]
if not file.exists(path) then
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
    mon.setCursorPos(1,1)
    mon.write(content)

    ::continue::
end