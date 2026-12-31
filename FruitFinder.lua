local Players = game:GetService("Players")
local player = Players.LocalPlayer

local fruitFinderEnabled = false
local flightSpeed = 50

local gui = Instance.new("ScreenGui")
gui.Name = "FruitFinderGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 180)
frame.Position = UDim2.new(0.5, -125, 0.5, -90)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.Parent = gui

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0, 220, 0, 50)
toggle.Position = UDim2.new(0, 15, 0, 20)
toggle.Text = "Fruit Finder: OFF"
toggle.Parent = frame

toggle.MouseButton1Click:Connect(function()
    fruitFinderEnabled = not fruitFinderEnabled
    toggle.Text = fruitFinderEnabled and "Fruit Finder: ON" or "Fruit Finder: OFF"
end)

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0, 220, 0, 40)
speedBox.Position = UDim2.new(0, 15, 0, 90)
speedBox.Text = tostring(flightSpeed)
speedBox.PlaceholderText = "Enter flight speed"
speedBox.Parent = frame

speedBox.FocusLost:Connect(function()
    local speed = tonumber(speedBox.Text)
    if speed and speed > 0 then
        flightSpeed = speed
    end
end)

print("Fruit Finder GUI loaded!")
