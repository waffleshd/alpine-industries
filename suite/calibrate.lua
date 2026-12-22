nav = peripheral.find("navigation_table")
if not nav then
    print("Error: nav table not found")
end

bridge = peripheral.find("redstone_link_bridge")
if not bridge then
    print("Error: redstone link bridge not found")
end

modem = peripheral.find("modem")
if not modem then
    print("Error: modem not found")
end

local function get_sensor()
    speed = peripheral.find("velocity_sensor")
    if not speed then
        print("Error: velocity sensor not found")
    else
        return speed
    end
end

ship = require("alpine.programs.ship")

local function adj_height(h)
    print("Setting height to " .. h)
    ship.height(h)
end

ship.throttle(0)

local data = {
    calibrated = false
}

print("========== Calibration Beginning ===========")
print("VERTICAL CALIBRATION")
print("Please ensure that the velocity sensor is facing towards the top of the ship. Confirm (y/n): ")
local g = io.read()
if g == "y" then
    local speed = get_sensor()
    print("Beginning height calibration...")
    local h = 0
    ship.height(0)
    sleep(1)
    while speed.getVelocity() > 0.15 do
    sleep(1)
    end
    for i = 0, 14 do
        h = h + 1
        adj_height(h)
        sleep(5)
        while speed.getVelocity() > 0.15 do
            sleep(2)
        end
        local x,y,z = ship.location()
        data["h" .. h] = y
        print("Height at " .. h .. ": " .. y)
    end
end
print("HORIZONTAL CALIBRATION")
print("Please ensure that the velocity sensor is facing in the direction of the front of the ship. Confirm (y/n): ")
local g = io.read()
if g == "y" then
    local speed = get_sensor()
    print("Adjusting throttle to max speed...")
    ship.throttle(15)
    sleep(5)
    
    local tspeed = 0
    for i = 1,10 do
        vel = speed.getVelocity()
        tspeed = tspeed + vel
        print("Current velocity: " .. vel)
        sleep(1)
    end
    print("Average velocity: " .. tspeed / 10)
    data["speed"] = tspeed / 10
end

print(" =========== Calibration done =========== ")
data["calibrated"] = true
ship.throttle(0)

local file = fs.open("calibration_data","w")
if not file then return false end
file.write(textutils.serialise(data))
file.close()
print("Data saved to calibration_data")