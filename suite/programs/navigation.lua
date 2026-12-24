local args = {...}
local DEBUG = false

if #args == 3 then
    DEBUG = false
else
    if args[4] == "true" then
        DEBUG = true
    end
end

local safe = true

nav = peripheral.find("navigation_table")
if not nav then
    print("Error: nav table not found")
    safe = false
end

bridge = peripheral.find("redstone_link_bridge")
if not bridge then
    print("Error: redstone link bridge not found")
    safe = false
end

if not peripheral.find("modem") then
    print("Error: ender modem not found")
    safe = false
end

-- Target coordinates
local target = {
    x = args[1], 
    y = args[2],
    z = args[3]
}
print(args[1],args[2],args[3])

-- 15 is highest, 0 is lowest
local throttle = 0

-- Edit the first number in degrees, and the rest will convert to rad
local buffer = 0

-- 15 is highest, 0 is lowest
local height = 15

-- Time per tick of function
local SLEEP = 1

local dock_dist = 8

-- Buffer for if the gps location fails
local xb = 0
local yb = 0
local zb = 0

local ship = require("ship")

local function rad(d)   
    return d * math.pi / 180
end

-- Open calibration data file
local file = fs.open("alpine/calibration_data","r")
if not file then
    print("Error: couldnt read calibration data")
    safe = false
end
local content = file.readAll()
file.close()
local ship_data = textutils.unserialise(content)

while safe do
    sleep(SLEEP)

    x,y,z = ship.location()
    if not x then
        print("Error: couldn't establish location")
        x,y,z = xb,yb,zb
    else
        xb,yb,zb = x,y,z
    end

    local dist = ship.get_dist(target,x,z)
    
    throttle, buffer, height, SLEEP = ship.decision(dist, target.y,dock_dist,ship_data)
    buffer = rad(buffer)
    
    ship.throttle(throttle)
    ship.height(height)
    
    local relative_bearing = ship.get_heading_to_target(target,x,z)
    
    if dist > dock_dist then 
        if relative_bearing > 0 + buffer then
            ship.left()
        elseif relative_bearing < 0 - buffer then
            ship.right()
        else
            ship.forwards()
        end
    else
        ship.forwards()
    end
    
    if DEBUG then
        term.clear()
        term.setCursorPos(1,1)
        print("=========== SHIP DATA ============")
        print("Location: " .. x,y,z)
        print("Relative Heading: " .. math.deg(relative_bearing))
        print("Height: " .. height)
        print("Throttle: " .. throttle)
        print(ship.eta(dist,ship_data))
        print(buffer)
    end
        
end