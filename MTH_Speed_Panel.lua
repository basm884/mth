-- MTH Speed Panel | Roblox Studio LocalScript
-- Place in: StarterPlayer > StarterPlayerScripts
-- Designed for your own Roblox experience.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local NORMAL_SPEED = 16
local MIN_SPEED = 16
local MAX_SPEED = 100
local selectedSpeed = 50
local speedEnabled = false

local oldGui = playerGui:FindFirstChild("MTHSpeedPanel")
if oldGui then
    oldGui:Destroy()
end

local function make(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local gui = make("ScreenGui", {
    Name = "MTHSpeedPanel",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local reopen = make("TextButton", {
    Name = "ReopenButton",
    Size = UDim2.fromOffset(58, 58),
    Position = UDim2.new(0, 18, 0.5, -29),
    BackgroundColor3 = Color3.fromRGB(20, 25, 42),
    Text = "MTH",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 17,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = true,
    ZIndex = 10,
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, reopen)
make("UIStroke", {Color = Color3.fromRGB(65, 155, 255), Thickness = 2}, reopen)

local panel = make("Frame", {
    Name = "MainPanel",
    Size = UDim2.fromOffset(320, 270),
    Position = UDim2.new(0.5, -160, 0.5, -135),
    BackgroundColor3 = Color3.fromRGB(15, 19, 31),
    BorderSizePixel = 0,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 18)}, panel)
make("UIStroke", {Color = Color3.fromRGB(55, 125, 220), Thickness = 1.5, Transparency = 0.15}, panel)
make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 35, 58)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 15, 25)),
    }),
    Rotation = 35,
}, panel)

local header = make("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundTransparency = 1,
}, panel)

local title = make("TextLabel", {
    Size = UDim2.new(1, -105, 0, 27),
    Position = UDim2.fromOffset(17, 8),
    BackgroundTransparency = 1,
    Text = "MTH  |  SPEED",
    TextColor3 = Color3.fromRGB(245, 248, 255),
    TextSize = 19,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

make("TextLabel", {
    Size = UDim2.new(1, -105, 0, 16),
    Position = UDim2.fromOffset(18, 34),
    BackgroundTransparency = 1,
    Text = "MOVEMENT CONTROL PANEL",
    TextColor3 = Color3.fromRGB(130, 155, 190),
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local function headerButton(name, text, x, color)
    local button = make("TextButton", {
        Name = name,
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.new(1, x, 0, 14),
        BackgroundColor3 = color,
        Text = text,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
    }, header)
    make("UICorner", {CornerRadius = UDim.new(0, 9)}, button)
    return button
end

local minimizeButton = headerButton("MinimizeButton", "—", -76, Color3.fromRGB(48, 61, 86))
local closeButton = headerButton("CloseButton", "×", -38, Color3.fromRGB(155, 55, 68))

make("Frame", {
    Size = UDim2.new(1, -30, 0, 1),
    Position = UDim2.fromOffset(15, 59),
    BackgroundColor3 = Color3.fromRGB(62, 83, 116),
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
}, panel)

local statusLabel = make("TextLabel", {
    Size = UDim2.new(1, -36, 0, 22),
    Position = UDim2.fromOffset(18, 73),
    BackgroundTransparency = 1,
    Text = "SPEED BOOST",
    TextColor3 = Color3.fromRGB(175, 195, 225),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local speedValue = make("TextLabel", {
    Size = UDim2.fromOffset(90, 26),
    Position = UDim2.new(1, -108, 0, 69),
    BackgroundTransparency = 1,
    Text = tostring(selectedSpeed),
    TextColor3 = Color3.fromRGB(80, 175, 255),
    TextSize = 21,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Right,
}, panel)

local toggle = make("TextButton", {
    Name = "SpeedToggle",
    Size = UDim2.new(1, -36, 0, 43),
    Position = UDim2.fromOffset(18, 105),
    BackgroundColor3 = Color3.fromRGB(35, 105, 185),
    Text = "ENABLE SPEED",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 11)}, toggle)

make("TextLabel", {
    Size = UDim2.new(1, -36, 0, 20),
    Position = UDim2.fromOffset(18, 161),
    BackgroundTransparency = 1,
    Text = "ADJUST SPEED",
    TextColor3 = Color3.fromRGB(175, 195, 225),
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local sliderTrack = make("Frame", {
    Name = "SliderTrack",
    Size = UDim2.new(1, -42, 0, 8),
    Position = UDim2.fromOffset(21, 194),
    BackgroundColor3 = Color3.fromRGB(48, 59, 79),
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, sliderTrack)

local sliderFill = make("Frame", {
    Size = UDim2.new((selectedSpeed - MIN_SPEED) / (MAX_SPEED - MIN_SPEED), 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(55, 155, 255),
    BorderSizePixel = 0,
}, sliderTrack)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, sliderFill)

local knob = make("Frame", {
    Size = UDim2.fromOffset(18, 18),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new((selectedSpeed - MIN_SPEED) / (MAX_SPEED - MIN_SPEED), 0, 0.5, 0),
    BackgroundColor3 = Color3.fromRGB(245, 249, 255),
    BorderSizePixel = 0,
}, sliderTrack)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
make("UIStroke", {Color = Color3.fromRGB(55, 155, 255), Thickness = 2}, knob)

local minLabel = make("TextLabel", {
    Size = UDim2.fromOffset(50, 18),
    Position = UDim2.fromOffset(18, 211),
    BackgroundTransparency = 1,
    Text = tostring(MIN_SPEED),
    TextColor3 = Color3.fromRGB(130, 150, 180),
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local maxLabel = make("TextLabel", {
    Size = UDim2.fromOffset(50, 18),
    Position = UDim2.new(1, -68, 0, 211),
    BackgroundTransparency = 1,
    Text = tostring(MAX_SPEED),
    TextColor3 = Color3.fromRGB(130, 150, 180),
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Right,
}, panel)

make("TextLabel", {
    Size = UDim2.new(1, -36, 0, 17),
    Position = UDim2.fromOffset(18, 244),
    BackgroundTransparency = 1,
    Text = "MTH  •  PERSONAL GAME SETTINGS",
    TextColor3 = Color3.fromRGB(95, 115, 145),
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Center,
}, panel)

local function getHumanoid()
    local character = player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function applySpeed()
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = speedEnabled and selectedSpeed or NORMAL_SPEED
    end
end

local function updateToggle()
    if speedEnabled then
        toggle.Text = "SPEED: ON  •  TAP TO DISABLE"
        toggle.BackgroundColor3 = Color3.fromRGB(25, 145, 105)
    else
        toggle.Text = "ENABLE SPEED"
        toggle.BackgroundColor3 = Color3.fromRGB(35, 105, 185)
    end
end

local function setSpeedFromX(x)
    local left = sliderTrack.AbsolutePosition.X
    local width = sliderTrack.AbsoluteSize.X
    local alpha = math.clamp((x - left) / width, 0, 1)
    selectedSpeed = math.floor(MIN_SPEED + alpha * (MAX_SPEED - MIN_SPEED) + 0.5)
    local normalized = (selectedSpeed - MIN_SPEED) / (MAX_SPEED - MIN_SPEED)
    sliderFill.Size = UDim2.new(normalized, 0, 1, 0)
    knob.Position = UDim2.new(normalized, 0, 0.5, 0)
    speedValue.Text = tostring(selectedSpeed)
    applySpeed()
end

local draggingSlider = false
sliderTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = true
        setSpeedFromX(input.Position.X)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        setSpeedFromX(input.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = false
    end
end)

toggle.Activated:Connect(function()
    speedEnabled = not speedEnabled
    updateToggle()
    applySpeed()
end)

minimizeButton.Activated:Connect(function()
    panel.Visible = false
    reopen.Visible = true
end)

closeButton.Activated:Connect(function()
    panel.Visible = false
    reopen.Visible = true
end)

reopen.Activated:Connect(function()
    panel.Visible = true
    reopen.Visible = false
end)

player.CharacterAdded:Connect(function(character)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if humanoid then
        humanoid.WalkSpeed = speedEnabled and selectedSpeed or NORMAL_SPEED
    end
end)

updateToggle()
applySpeed()
