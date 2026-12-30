-- Usage: dig <startX> <startY> <startZ> <endX> <endY> <endZ>
-- Requires GPS. The approach to the cube must be clear; it will not dig while navigating there.
-- Coordinates are inclusive.

local args = {...}
if #args ~= 6 then
	print("Usage: dig <x1> <y1> <z1> <x2> <y2> <z2>")
	return
end

local p = {}
for i = 1, 6 do
	p[i] = tonumber(args[i])
	if not p[i] or p[i] % 1 ~= 0 then
		print("All coordinates must be integers")
		return
	end
end

local x1, y1, z1, x2, y2, z2 = table.unpack(p)
local function step(from, to)
	return from <= to and 1 or -1
end
local sx, sy, sz = step(x1, x2), step(y1, y2), step(z1, z2)

local function sideHasModem(side)
	local types = peripheral.getType(side)
	if types == "modem" then return true end
	if type(types) == "table" then
		for _, peripheralType in ipairs(types) do
			if peripheralType == "modem" then return true end
		end
	end
	return false
end

if not peripheral or type(peripheral.getType) ~= "function" then
	error("Cannot detect the modem; refusing to swap turtle upgrades")
end

local modemSide
if sideHasModem("left") then
	modemSide = "left"
elseif sideHasModem("right") then
	modemSide = "right"
else
	error("A modem must be equipped on the turtle before digging")
end

local toolSide = modemSide == "left" and "right" or "left"
local function equipTool()
	if toolSide == "left" then return turtle.equipLeft() end
	return turtle.equipRight()
end

local equippedSlot = nil
local function equip(slot)
	if equippedSlot == slot then return end
	if equippedSlot then
		turtle.select(equippedSlot)
		if not equipTool() then error("Could not stow equipped tool") end
	end
	turtle.select(slot)
	if not equipTool() then error("Could not equip tool in slot " .. slot) end
	equippedSlot = slot
end

local function toolFor(name)
	name = string.lower(name or "")
	if name:find("dirt", 1, true) or name:find("sand", 1, true)
			or name:find("gravel", 1, true) or name:find("clay", 1, true)
			or name:find("snow", 1, true) or name:find("soul_sand", 1, true) then
		return 3 -- shovel
	elseif name:find("wood", 1, true) or name:find("log", 1, true)
			or name:find("planks", 1, true) or name:find("stem", 1, true)
			or name:find("hyphae", 1, true) or name:find("bamboo", 1, true) then
		return 2 -- axe
	end
	return 1 -- pickaxe
end

local function dig(direction)
	local inspect = direction == "up" and turtle.inspectUp
			or direction == "down" and turtle.inspectDown or turtle.inspect
	local digBlock = direction == "up" and turtle.digUp
			or direction == "down" and turtle.digDown or turtle.dig
	local ok, block = inspect()
	if not ok then return end
	equip(toolFor(block.name))
	if not digBlock() then error("Unable to dig " .. (block.name or "block")) end
end

local function refuel()
	if turtle.getFuelLevel() == "unlimited" then return end
	if turtle.getFuelLevel() < 1 then
		turtle.select(4)
		if not turtle.refuel() then error("Out of fuel (refuel items must be in slot 4)") end
	end
end

local function move(direction)
	while true do
		refuel()
		local moved
		if direction == "up" then
			moved = turtle.up()
		elseif direction == "down" then
			moved = turtle.down()
		else
			moved = turtle.forward()
		end
		if moved then return end
		if direction == "up" or direction == "down" then
			dig(direction)
		else
			dig("forward")
		end
		if turtle.attack then turtle.attack() end
	end
end

-- Heading 0 is +X, 1 is +Z, 2 is -X, and 3 is -Z.
local heading = 0
local function face(wanted)
	local turns = (wanted - heading) % 4
	if turns == 3 then
		if not turtle.turnLeft() then error("Unable to turn left") end
		heading = (heading + 3) % 4
	else
		for _ = 1, turns do
			if not turtle.turnRight() then error("Unable to turn right") end
			heading = (heading + 1) % 4
		end
	end
end

local function locate()
	if not gps or type(gps.locate) ~= "function" then
		error("GPS is required to navigate to the cube")
	end
	local x, y, z = gps.locate(5)
	if x == nil or y == nil or z == nil then
		error("GPS location is unavailable")
	end
	return x, y, z
end

local function detectHeading()
	local startX, startY, startZ = locate()
	for _ = 1, 4 do
		refuel()
		if turtle.forward() then
			local x, y, z = locate()
			local dx, dy, dz = x - startX, y - startY, z - startZ
			if dx == 1 and dy == 0 and dz == 0 then
				heading = 0
			elseif dx == 0 and dy == 0 and dz == 1 then
				heading = 1
			elseif dx == -1 and dy == 0 and dz == 0 then
				heading = 2
			elseif dx == 0 and dy == 0 and dz == -1 then
				heading = 3
			else
				if not turtle.back() then error("Could not return after GPS heading check") end
				error("GPS could not determine the turtle's heading")
			end
			return x, y, z
		end
		if not turtle.turnRight() then error("Unable to turn while checking heading") end
	end
	error("Could not find a clear direction to determine the turtle's heading")
end

local function moveWithoutDigging(direction)
	refuel()
	local moved
	if direction == "up" then
		moved = turtle.up()
	elseif direction == "down" then
		moved = turtle.down()
	else
		moved = turtle.forward()
	end
	if not moved then
		error("Approach to the cube is blocked; no blocks were dug outside the requested area")
	end
end

local function navigateToApproachPoint(targetX, targetY, targetZ, x, y, z)
	while y < targetY do
		moveWithoutDigging("up")
		y = y + 1
	end
	while y > targetY do
		moveWithoutDigging("down")
		y = y - 1
	end

	while x < targetX do
		face(0)
		moveWithoutDigging("forward")
		x = x + 1
	end
	while x > targetX do
		face(2)
		moveWithoutDigging("forward")
		x = x - 1
	end

	while z < targetZ do
		face(1)
		moveWithoutDigging("forward")
		z = z + 1
	end
	while z > targetZ do
		face(3)
		moveWithoutDigging("forward")
		z = z - 1
	end
end

local currentX, currentY, currentZ = detectHeading()
local approachX = x1 - sx
navigateToApproachPoint(approachX, y1, z1, currentX, currentY, currentZ)
face(sx > 0 and 0 or 2)
move("forward")

-- Sweep each horizontal layer in a serpentine path.
local path = {}
local row = 0
local z = z1
while true do
	if row % 2 == 0 then
		local x = x1
		while true do
			path[#path + 1] = {x, z}
			if x == x2 then break end
			x = x + sx
		end
	else
		local x = x2
		while true do
			path[#path + 1] = {x, z}
			if x == x1 then break end
			x = x - sx
		end
	end
	if z == z2 then break end
	z = z + sz
	row = row + 1
end

local reverse = false
local y = y1
while true do
	if reverse then
		for i = #path, 1, -1 do
			local target = path[i]
			local current = path[i + 1]
			if current then
				if target[1] ~= current[1] then
					face(target[1] > current[1] and 0 or 2)
				else
					face(target[2] > current[2] and 1 or 3)
				end
				move("forward")
			end
		end
	else
		for i = 1, #path do
			local target = path[i]
			local current = path[i - 1]
			if current then
				if target[1] ~= current[1] then
					face(target[1] > current[1] and 0 or 2)
				else
					face(target[2] > current[2] and 1 or 3)
				end
				move("forward")
			end
		end
	end

	if y == y2 then break end
	if sy > 0 then move("up") else move("down") end
	y = y + sy
	reverse = not reverse
end

print("Digging complete")
