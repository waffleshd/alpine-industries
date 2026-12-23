-- https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/setup.lua

local default_programs = {
    {
        name        = "ship",
        description = "Airship controller",
        path        = "/alpine/programs/ship.lua",
        url         = "https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/ship.lua",
    }
}

print("Setting up directories...")
shell.run("mkdir","alpine")
print("Created /alpine/")
shell.run("mkdir","alpine/programs")
print("Created /alpine/programs/")
shell.run("mkdir","/alpine/data")
print("Created /alpine/data/")

local f = fs.open("/alpine/data/master","w")
f.write(arg[1])
f.close()
local f = fs.open("/alpine/data/prgrms.txt","w")
f.write(textutils.serialise(default_programs))
f.close()

local function install(url,path)
    print("Grabbing url: " .. url)
    local res, err = http.get(url)
    if not res then print("Download failed: " .. tostring(err)) end
    local body = res.readAll()
    res.close()

    local f = fs.open(path,"w")
    if not f then
        print("Error creating file")
        return
    end
    f.write(body)
    f.close()
    print("Installed program to " .. path)
end

install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/startup.lua","startup.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/ui.lua","alpine/ui.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/programs.lua","alpine/programs.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/config.lua","alpine/config.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/cli.lua","alpine/cli.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/transmissions.lua","alpine/transmissions.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/ship.lua","alpine/programs/ship.lua")
shell.run("reboot")
