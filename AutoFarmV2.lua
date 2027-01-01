--========================================
-- BLOX FRUITS AUTO FARM V2
-- Experimental Development Version
--========================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove previous menu
local oldGui = playerGui:FindFirstChild("AutoFarmV2GUI")

if oldGui then
    oldGui:Destroy()
end

-- SETTINGS

local autoFarm = false
local autoQuest = true
local farmMode = "Above"
local currentQuest = nil
local previousLevel = nil

-- QUEST DATABASE
-- Quest information must be verified before adding.
-- Higher eligible minLevel takes priority.

local QuestData = {
    {
        minLevel = 60,
        maxLevel = 74,
        questName = "Desert Bandits",
        enemyName = "Desert Bandit"
    },
    {
        minLevel = 75,
        maxLevel = 89,
        questName = "Desert Officers",
        enemyName = "Desert Officer"
    }
}

--========================================
-- LEVEL DETECTION
--========================================

local function getLevel()

    local data = player:FindFirstChild("Data")

    if not data then
        return nil
    end

    local level = data:FindFirstChild("Level")

    if level and typeof(level.Value) == "number" then
        return level.Value
    end

    return nil

end

--========================================
-- QUEST SELECTION
--========================================

local function getBestQuest(level)

    if not level then
        return nil
    end

    local best = nil

    for _, quest in ipairs(QuestData) do

        if level >= quest.minLevel
        and level <= quest.maxLevel then

            if not best
            or quest.minLevel > best.minLevel then

                best = quest

            end

        end

    end

    return best

end

--========================================
-- GUI
--========================================

local gui = Instance.new("ScreenGui")
gui.Name = "AutoFarmV2GUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(300, 330)
frame.Position = UDim2.fromOffset(30, 150)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local function makeLabel(text, y, height)

    local label = Instance.new("TextLabel")

    label.Size = UDim2.new(1, -20, 0, height)
    label.Position = UDim2.fromOffset(10, y)

    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)

    label.TextScaled = true
    label.TextWrapped = true
    label.Parent = frame

    return label

end

local function makeButton(text, y)

    local button = Instance.new("TextButton")

    button.Size = UDim2.new(1, -20, 0, 40)
    button.Position = UDim2.fromOffset(10, y)

    button.Text = text
    button.TextScaled = true

    button.TextColor3 = Color3.new(1, 1, 1)
    button.BackgroundColor3 = Color3.fromRGB(50, 90, 150)

    button.Parent = frame

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 7)
    buttonCorner.Parent = button

    return button

end

-- TITLE

local title = makeLabel(
    "AUTO FARM V2",
    10,
    35
)

-- LEVEL

local levelLabel = makeLabel(
    "Level: Detecting...",
    50,
    30
)

-- QUEST

local questLabel = makeLabel(
    "Quest: None",
    85,
    40
)

-- FARM BUTTON

local farmToggle = makeButton(
    "AUTO FARM: OFF",
    135
)

-- MODE BUTTON

local modeToggle = makeButton(
    "MODE: ABOVE ENEMY",
    185
)

-- AUTO QUEST BUTTON

local questToggle = makeButton(
    "AUTO QUEST: ON",
    235
)

-- STATUS

local statusLabel = makeLabel(
    "Status: Idle",
    285,
    30
)

--========================================
-- BUTTON EVENTS
--========================================

farmToggle.MouseButton1Click:Connect(function()

    autoFarm = not autoFarm

    farmToggle.Text =
        autoFarm and "AUTO FARM: ON"
        or "AUTO FARM: OFF"

end)

modeToggle.MouseButton1Click:Connect(function()

    if farmMode == "Above" then

        farmMode = "Near"

    else

        farmMode = "Above"

    end

    modeToggle.Text =
        "MODE: " .. string.upper(farmMode) .. " ENEMY"

end)

questToggle.MouseButton1Click:Connect(function()

    autoQuest = not autoQuest

    questToggle.Text =
        autoQuest and "AUTO QUEST: ON"
        or "AUTO QUEST: OFF"

end)

--========================================
-- DRAGGABLE MENU
--========================================

local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)

    if input.UserInputType ==
        Enum.UserInputType.MouseButton1 then

        dragging = true

        dragStart = input.Position
        startPosition = frame.Position

    end

end)

UserInputService.InputEnded:Connect(function(input)

    if input.UserInputType ==
        Enum.UserInputType.MouseButton1 then

        dragging = false

    end

end)

UserInputService.InputChanged:Connect(function(input)

    if dragging
    and input.UserInputType ==
        Enum.UserInputType.MouseMovement then

        local delta = input.Position - dragStart

        frame.Position = UDim2.new(

            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,

            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y

        )

    end

end)

--========================================
-- LEVEL AND QUEST MONITOR
--========================================

task.spawn(function()

    while gui.Parent do

        local level = getLevel()

        if level then

            levelLabel.Text = "Level: " .. level

            if level ~= previousLevel then

                previousLevel = level

                currentQuest = getBestQuest(level)

            end

            if currentQuest then

                questLabel.Text =
                    "Quest: " .. currentQuest.questName ..
                    "\nEnemy: " .. currentQuest.enemyName

            else

                questLabel.Text =
                    "Quest: No quest configured"

            end

if not autoFarm then
    statusLabel.Text = "Status: Idle"
elseif not currentQuest then
    statusLabel.Text = "Status: Waiting for quest data"
end

        else
            levelLabel.Text = "Level: Not detected"
            questLabel.Text = "Quest: Unavailable"
            statusLabel.Text = "Status: Waiting for data"

        end

        task.wait(1)

    end

end)

print("Auto Farm V2 development version loaded")
--========================================
-- SEA DETECTION AND DISPLAY
--========================================

local SeaIDs = {
    [2753915549] = "First Sea",
    [4442272183] = "Second Sea",
    [7449423635] = "Third Sea"
}

local seaLabel = Instance.new("TextLabel")
seaLabel.Name = "SeaLabel"
seaLabel.Size = UDim2.new(1, -20, 0, 30)
seaLabel.Position = UDim2.fromOffset(10, 315)
seaLabel.BackgroundTransparency = 1
seaLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
seaLabel.TextScaled = true
seaLabel.Parent = frame

frame.Size = UDim2.fromOffset(300, 355)

local function updateSea()
    local currentSea = SeaIDs[game.PlaceId]

    if currentSea then
        seaLabel.Text = "Sea: " .. currentSea
    else
        seaLabel.Text = "Sea: Unknown (" .. game.PlaceId .. ")"
    end
end

updateSea()
--========================================
-- AUTO FARM MOVEMENT TEST
--========================================

local function findNearestEnemy(enemyName)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then
        return nil
    end

    local nearest = nil
    local shortestDistance = math.huge

    for _, object in ipairs(workspace:GetDescendants()) do
        if object:IsA("Model") and object.Name == enemyName then

            local humanoid = object:FindFirstChildOfClass("Humanoid")
            local enemyRoot = object:FindFirstChild("HumanoidRootPart")

            if humanoid and enemyRoot and humanoid.Health > 0 then
                local distance = (root.Position - enemyRoot.Position).Magnitude

                if distance < shortestDistance then
                    shortestDistance = distance
                    nearest = object
                end
            end
        end
    end

    return nearest
end
--========================================
-- AUTO FARM V2.1
-- MOVEMENT AND COMBAT TEST
--========================================

local attackDistance = 15
local hoverHeight = 15
local attackDelay = 0.3

local function getCombatTool()

    local character = player.Character
    if not character then
        return nil
    end

    -- Check equipped weapon
    local equipped = character:FindFirstChildOfClass("Tool")

    if equipped then
        return equipped
    end

    -- Equip first available tool
    local backpack = player:FindFirstChild("Backpack")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if backpack and humanoid then

        local tool = backpack:FindFirstChildOfClass("Tool")

        if tool then
            humanoid:EquipTool(tool)
            return tool
        end

    end

    return nil

end

local function attackEnemy(enemy)

    local character = player.Character

    if not character or not enemy then
        return
    end

    local tool = getCombatTool()

    if tool then

        if tool.Parent == character then
            tool:Activate()

            statusLabel.Text = "Status: Attacking enemy"
        else
            statusLabel.Text = "Status: Equipping weapon"
        end

    else

        statusLabel.Text = "Status: No weapon equipped"

    end

end

--========================================
-- STABLE HOVER SYSTEM
--========================================

local hoverAttachment = nil
local hoverConstraint = nil

local function stopHover()
    if hoverConstraint then
        hoverConstraint:Destroy()
        hoverConstraint = nil
    end

    if hoverAttachment then
        hoverAttachment:Destroy()
        hoverAttachment = nil
    end
end

local function maintainHover(root, targetPosition)

    if not hoverConstraint
        or hoverConstraint.Parent ~= root then

        stopHover()

        hoverAttachment = Instance.new("Attachment")
        hoverAttachment.Parent = root

        hoverConstraint = Instance.new("AlignPosition")
        hoverConstraint.Mode =
            Enum.PositionAlignmentMode.OneAttachment

        hoverConstraint.Attachment0 = hoverAttachment
        hoverConstraint.ApplyAtCenterOfMass = true
        hoverConstraint.MaxForce = 100000
        hoverConstraint.MaxVelocity = 100
        hoverConstraint.Responsiveness = 40
        hoverConstraint.Parent = root
    end

    hoverConstraint.Position = targetPosition
end
local function moveToEnemy(enemy)

    local character = player.Character

    if not character then
        return false
    end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    local enemyRoot = enemy:FindFirstChild("HumanoidRootPart")

    if not root or not humanoid or not enemyRoot then
        return false
    end

    local distance = (root.Position - enemyRoot.Position).Magnitude

   if farmMode == "Above" then

    local targetPosition =
        enemyRoot.Position + Vector3.new(0, hoverHeight, 0)

  maintainHover(root, targetPosition)

    else

        if distance > 6 then
            humanoid:MoveTo(enemyRoot.Position)
        end

    end

local actualDistance =
    (root.Position - enemyRoot.Position).Magnitude

return actualDistance <= attackDistance + 3

end

--========================================
-- MAIN AUTO FARM LOOP
--========================================

task.spawn(function()

    while gui.Parent do

        if autoFarm and currentQuest then

            local enemy = findNearestEnemy(currentQuest.enemyName)

            if enemy then

                local enemyHumanoid =
                    enemy:FindFirstChildOfClass("Humanoid")

                if enemyHumanoid and enemyHumanoid.Health > 0 then

                    local inRange = moveToEnemy(enemy)

                    if inRange then

                        attackEnemy(enemy)

                    else

                        statusLabel.Text =
                            "Status: Moving towards enemy"

                    end

                end

            else

                statusLabel.Text =
                    "Status: Waiting for enemy"

            end

        end

        task.wait(attackDelay)

    end

end)

print("Auto Farm V2.1 combat test loaded")

