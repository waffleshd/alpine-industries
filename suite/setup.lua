-- https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/setup.lua

local masterID = tonumber(arg[1])
if not masterID then error("Usage: setup <master-computer-id>") end

local default_programs = {
    {
        name        = "ship",
        description = "Airship controller",
        path        = "/alpine/programs/ship.lua",
        url         = "https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/programs/ship.lua",
    }
}

print("Setting up directories...")
shell.run("mkdir","alpine")
print("Created /alpine/")
shell.run("mkdir","alpine/programs")
print("Created /alpine/programs/")
shell.run("mkdir","/alpine/data")
print("Created /alpine/data/")
shell.run("mkdir","/alpine/files")
print("Created /alpine/files/")

local f = fs.open("/alpine/data/master","w")
f.write(tostring(masterID))
f.close()
if not fs.exists("/alpine/data/prgrms.txt") then
    local f = fs.open("/alpine/data/prgrms.txt","w")
    f.write(textutils.serialise(default_programs))
    f.close()
end

local function install(url,path)
    print("Grabbing url: " .. url)
    local res, err = http.get(url)
    if not res then
        print("Download failed: " .. tostring(err))
        return false
    end
    local body = res.readAll()
    res.close()

    local f = fs.open(path,"w")
    if not f then
        print("Error creating file")
        return false
    end
    f.write(body)
    f.close()
    print("Installed program to " .. path)
    return true
end

install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/startup.lua","startup.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/ui.lua","alpine/ui.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/programs.lua","alpine/programs.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/config.lua","alpine/config.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/cli.lua","alpine/cli.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/transmissions.lua","alpine/transmissions.lua")
install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/programs/ship.lua","alpine/programs/ship.lua")
if os.getComputerID() == masterID then
    if not install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/masterPrograms.lua","alpine/masterPrograms.lua") then
        error("couldn't install the master program catalog")
    end
    if not install("https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/master.lua","alpine/master.lua") then
        error("couldn't install the master manager")
    end
end
shell.run("reboot")
