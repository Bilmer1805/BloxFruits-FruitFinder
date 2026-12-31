local fruitFinderEnabled = false
local flightSpeed = 50

print("Fruit Finder loaded!")

local function toggleFruitFinder()
    fruitFinderEnabled = not fruitFinderEnabled
    print("Fruit Finder enabled:", fruitFinderEnabled)
end

local function setFlightSpeed(speed)
    if type(speed) == "number" and speed > 0 then
        flightSpeed = speed
        print("Flight speed set to:", flightSpeed)
    end
end
