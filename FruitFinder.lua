-- Fruit Finder - experimental version
-- Detection, ESP, nearest target, movement and draggable UI

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("FruitFinderGUI")
if oldGui then
    oldGui:Destroy()
end

local enabled = false
local espEnabled = true
local flightSpeed = 50
local activeTween = nil
local marked = {}

local gui = Instance.new("ScreenGui")
gui.Name = "FruitFinderGUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280, 245)
frame.Position = UDim2.fromOffset(25, 120)
frame.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local function makeLabel(text, y, height)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, height)
    label.Position = UDim2.fromOffset(10, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextScaled = true
    label.Parent = frame
    return label
end

local title = makeLabel("🍎 FRUIT FINDER", 8, 30)

local status = makeLabel("Searching: OFF", 45, 25)

local function makeButton(text, y)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 35)
    button.Position = UDim2.fromOffset(10, y)
    button.Text = text
    button.TextScaled = true
    button.BackgroundColor3 = Color3.fromRGB(55, 90, 145)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Parent = frame
    return button
end

local toggle = makeButton("AUTO FIND: OFF", 78)
local espToggle = makeButton("FRUIT ESP: ON", 119)

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(1, -20, 0, 35)
speedBox.Position = UDim2.fromOffset(10, 160)
speedBox.Text = "50"
speedBox.PlaceholderText = "Movement speed"
speedBox.TextScaled = true
speedBox.Parent = frame

local nearestLabel = makeLabel("Nearest fruit: None", 203, 28)

local function getRoot()
    local character = player.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function fruitPart(object)
    if object:IsA("Tool") then
        return object:FindFirstChild("Handle")
    elseif object:IsA("Model") then
        return object.PrimaryPart
            or object:FindFirstChild("Handle", true)
    elseif object:IsA("BasePart") then
        return object
    end
end

local function isFruit(object)
    if not object:IsA("Tool") then
        return false
    end

    if not object:FindFirstChild("Handle") then
        return false
    end

    local name = string.lower(object.Name)

    if not string.find(name, "fruit", 1, true) then
        return false
    end

    if player.Character and object:IsDescendantOf(player.Character) then
        return false
    end

    if player:FindFirstChild("Backpack")
        and object:IsDescendantOf(player.Backpack) then
        return false
    end

    return true
end
local function getFruits()
 local fruits = {}
    for _, object in ipairs(Workspace:GetDescendants()) do
        if isFruit(object) then
            local nested = false
            local parent = object.Parent

            while parent and parent ~= Workspace do
                if isFruit(parent) then
                    nested = true
                    break
                end
                parent = parent.Parent
            end

            if not nested then
                table.insert(fruits, object)
            end
        end
    end

    return fruits
end

local function getNearest(fruits)
    local root = getRoot()
    if not root then return nil, math.huge end

    local nearest = nil
    local shortest = math.huge

    for _, fruit in ipairs(fruits) do
        local part = fruitPart(fruit)

        if part and part:IsA("BasePart") then
            local distance = (root.Position - part.Position).Magnitude

            if distance < shortest then
                shortest = distance
                nearest = fruit
            end
        end
    end

    return nearest, shortest
end

local function removeMarker(fruit)
    local marker = marked[fruit]

    if marker then
        marker.highlight:Destroy()
        marker.billboard:Destroy()
        marked[fruit] = nil
    end
end

local function addMarker(fruit)
    if marked[fruit] then return end

    local part = fruitPart(fruit)
    if not part or not part:IsA("BasePart") then return end

    local highlight = Instance.new("Highlight")
    highlight.Adornee = fruit
    highlight.FillColor = Color3.fromRGB(255, 180, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = gui

    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = part
    billboard.Size = UDim2.fromOffset(180, 55)
 billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 100000
    billboard.Parent = gui

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 235, 50)
    label.TextStrokeTransparency = 0
    label.TextScaled = true
    label.Parent = billboard

    marked[fruit] = {
        highlight = highlight,
        billboard = billboard,
        label = label
    }
end

local function updateESP(fruits)
    local root = getRoot()
    local present = {}
     for _, fruit in ipairs(fruits) do
        present[fruit] = true

        if espEnabled then
            addMarker(fruit)

            local marker = marked[fruit]
            local part = fruitPart(fruit)

            if marker and part and root then
                local distance = (root.Position - part.Position).Magnitude
                marker.label.Text =
                    fruit.Name .. "\n" ..
                    math.floor(distance) .. " studs"
            end
        end
    end

    for fruit in pairs(marked) do
        if not present[fruit] or not espEnabled then
            removeMarker(fruit)
        end
    end
end

local function stopMovement()
    if activeTween then
        activeTween:Cancel()
        activeTween = nil
    end
end

local function moveToFruit(fruit)
    local root = getRoot()
    local part = fruitPart(fruit)

    if not root or not part then return end

    local distance = (root.Position - part.Position).Magnitude
    if distance < 5 then return end

    stopMovement()

    local destination = part.Position + Vector3.new(0, 2, 0)
    local duration = distance / flightSpeed

    activeTween = TweenService:Create(
        root,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        {CFrame = CFrame.new(destination)}
    )

    activeTween:Play()
end

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    toggle.Text = enabled and "AUTO FIND: ON" or "AUTO FIND: OFF"
    status.Text = enabled and "Searching: ON" or "Searching: OFF"

    if not enabled then
        stopMovement()
    end
end)

espToggle.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espToggle.Text = espEnabled and "FRUIT ESP: ON" or "FRUIT ESP: OFF"
end)

speedBox.FocusLost:Connect(function()
    local number = tonumber(speedBox.Text)

    if number and number >= 5 and number <= 300 then
        flightSpeed = number
    else
        speedBox.Text = tostring(flightSpeed)
    end
end)

-- Draggable menu
local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart

        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

task.spawn(function()
    local previousTarget = nil

    while gui.Parent do
        local fruits = getFruits()
        local nearest, distance = getNearest(fruits)

        updateESP(fruits)

        if nearest then
            nearestLabel.Text =
                "Nearest: " .. nearest.Name ..
                " (" .. math.floor(distance) .. " studs)"
        else
            nearestLabel.Text = "Nearest fruit: None detected"
        end

        if enabled and nearest then
            if nearest ~= previousTarget or not activeTween then
                moveToFruit(nearest)
                previousTarget = nearest
            end
        else
            previousTarget = nil
            stopMovement()
        end

        task.wait(1)
    end
end)

print("Fruit Finder loaded")
