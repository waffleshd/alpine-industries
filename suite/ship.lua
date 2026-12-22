local M = {}
 
b = peripheral.find("redstone_link_bridge")
n = peripheral.find("navigation_table")
 
function M.left()
    b.sendLinkSignal("create:mechanical_bearing","",15)
    b.sendLinkSignal("","create:mechanical_bearing",0)
end
 
function M.right()
    b.sendLinkSignal("create:mechanical_bearing","",0)
    b.sendLinkSignal("","create:mechanical_bearing",15)
end
 
function M.forwards()
    b.sendLinkSignal("create:mechanical_bearing","",0)
    b.sendLinkSignal("","create:mechanical_bearing",0)
end
 
function M.throttle(t)
    local throttle = 15 - t
    b.sendLinkSignal("simulated:throttle_lever","",throttle)
end
 
function M.height(h)
    b.sendLinkSignal("aeronautics:adjustable_burner","",h)
end
 
function M.get_dist(target,x,z)
    local dx = target.x - x
    local dz = target.z - z
    local dist_flat = math.sqrt(dx^2 + dz^2)
    return dist_flat
end
 
function M.get_heading_to_target(target,x,z)
    local x,y,z = gps.locate()
    local dx = target.x - x
    local dz = target.z - z
    local heading = n.getHeadingRad()
    local bearing = math.atan2(dx,dz)
    local rel_bearing = bearing-heading
    rel_bearing = (rel_bearing + math.pi) % (2*math.pi) - math.pi
    
    return rel_bearing
end

function M.get_height(target,ship_data)
    local setting = 15
    for i = 1, 15 do
        if ship_data["h" .. setting] < (target+10) then
            return setting + 1
        else
            setting = setting - 1
        end
    end
    return 0
end

function M.decision(dist,y,dock_dist,ship_data)
    -- returns throttle, buffer, height and sleep
 
    if dist >= 200 then
        local h = 15
        return 15, 10, h, 2

    elseif dist >= 100 then
        local h = 15
        return 10, 10, h, 1

    elseif dist >= 50 then
        local h = 15
        return 7, 5, h, 0.5

    elseif dist >= 20 then
        local h = 15
        return 3, 1, h, 0.5
    
    elseif dist > dock_dist then
        local h = 15
        return 2, 1, h, 0.5

    elseif dist <= dock_dist then
        local h = M.get_height(y,ship_data)
        return 0, 1, h, 0.5
    end
end
 
function M.location()
    local x,y,z = gps.locate()
    
    return x,y,z
end

function M.eta(dist,ship_data)
    -- Estimated time to arrival (very innacurate)
    local time = math.ceil(dist / ship_data["speed"])

    if time > 60 then
        time = math.ceil(time / 60 * 100)/100
        return "Estimated time of arrival: " .. time .. "min"
    else
        return "Estimated time of arrival: " .. time .. "sec"
    end
end
 
return M