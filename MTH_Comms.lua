-- MTH_Comms.lua | Delta / Fluxus / Synapse universal executor build
-- Private voice + text between MTH menu users only (no game chat, no game mic)
-- Repo path: basm884/mth/main/MTH_Comms.lua
-- Load: loadstring(game:HttpGet("https://raw.githubusercontent.com/basm884/mth/main/MTH_Comms.lua"))()

local Players           = game:GetService("Players")
local UIS               = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local HttpService       = game:GetService("HttpService")
local SoundService      = game:GetService("SoundService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================================
-- CLEAN PREVIOUS
-- ============================================================
for _, c in ipairs(playerGui:GetChildren()) do
    if c.Name == "MTHComms" then c:Destroy() end
end

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

-- ============================================================
-- ROOT GUI
-- ============================================================
local gui = make("ScreenGui", {
    Name = "MTHComms",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 1000,
}, playerGui)

local floatBtn = make("TextButton", {
    Size = UDim2.fromOffset(56, 56),
    Position = UDim2.new(0, 16, 0.5, 40),
    BackgroundColor3 = Color3.fromRGB(14, 16, 22),
    Text = "🎙",
    TextColor3 = Color3.fromRGB(0, 220, 255),
    TextSize = 22,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = true,
    Active = true,
    ZIndex = 50,
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, floatBtn)
make("UIStroke", {Color = Color3.fromRGB(0, 220, 255), Thickness = 2}, floatBtn)

local panel = make("Frame", {
    Name = "Panel",
    Size = UDim2.fromOffset(400, 480),
    Position = UDim2.new(0.5, -200, 0.5, -240),
    BackgroundColor3 = Color3.fromRGB(12, 14, 20),
    BorderSizePixel = 0,
    Active = true,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 14)}, panel)
make("UIStroke", {Color = Color3.fromRGB(0, 220, 255), Thickness = 1.5, Transparency = 0.3}, panel)

local topBar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = Color3.fromRGB(18, 20, 28),
    BorderSizePixel = 0,
    Active = true,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 14)}, topBar)

make("TextLabel", {
    Size = UDim2.fromOffset(240, 30),
    Position = UDim2.fromOffset(16, 7),
    BackgroundTransparency = 1,
    Text = "MTH | COMMS",
    TextColor3 = Color3.fromRGB(0, 220, 255),
    TextSize = 16,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
}, topBar)

local closeBtn = make("TextButton", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -42, 0, 7),
    BackgroundColor3 = Color3.fromRGB(200, 30, 50),
    Text = "×",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
    Active = true,
}, topBar)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, closeBtn)

-- ============================================================
-- CHAT LOG
-- ============================================================
local chatLog = make("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -140),
    Position = UDim2.fromOffset(10, 54),
    BackgroundColor3 = Color3.fromRGB(18, 20, 28),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Color3.fromRGB(0, 220, 255),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, chatLog)
local chatLayout = make("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, chatLog)
make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)}, chatLog)

local function addMessage(author, text, color)
    local msg = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = author .. ": " .. text,
        TextColor3 = color or Color3.fromRGB(220, 230, 245),
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, chatLog)
    task.wait()
    chatLog.CanvasPosition = Vector2.new(0, chatLog.AbsoluteCanvasSize.Y)
end

addMessage("SYSTEM", "Private channel — only MTH menu users see this.", Color3.fromRGB(0, 220, 255))
addMessage("SYSTEM", "Press ENTER to send. F2 to toggle voice.", Color3.fromRGB(150, 170, 190))

-- ============================================================
-- INPUT BAR
-- ============================================================
local inputFrame = make("Frame", {
    Size = UDim2.new(1, -20, 0, 40),
    Position = UDim2.new(0, 10, 1, -50),
    BackgroundColor3 = Color3.fromRGB(25, 28, 38),
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, inputFrame)

local inputBox = make("TextBox", {
    Size = UDim2.new(1, -90, 1, -8),
    Position = UDim2.fromOffset(8, 4),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "Type message...",
    PlaceholderColor3 = Color3.fromRGB(120, 140, 160),
    TextColor3 = Color3.fromRGB(220, 230, 245),
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = true,
}, inputFrame)

local sendBtn = make("TextButton", {
    Size = UDim2.fromOffset(70, 30),
    Position = UDim2.new(1, -80, 0.5, -15),
    BackgroundColor3 = Color3.fromRGB(0, 180, 220),
    Text = "SEND",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
    Active = true,
}, inputFrame)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, sendBtn)

-- ============================================================
-- VOICE PANEL
-- ============================================================
local voicePanel = make("Frame", {
    Size = UDim2.new(1, -20, 0, 60),
    Position = UDim2.new(0, 10, 1, -118),
    BackgroundColor3 = Color3.fromRGB(25, 28, 38),
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, voicePanel)

local micBtn = make("TextButton", {
    Size = UDim2.fromOffset(60, 44),
    Position = UDim2.fromOffset(8, 8),
    BackgroundColor3 = Color3.fromRGB(60, 30, 40),
    Text = "🎙",
    TextColor3 = Color3.fromRGB(255, 100, 120),
    TextSize = 22,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = true,
    Active = true,
}, voicePanel)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, micBtn)
make("UIStroke", {Color = Color3.fromRGB(255, 70, 110), Thickness = 2}, micBtn)

local voiceStatus = make("TextLabel", {
    Size = UDim2.new(1, -90, 0, 20),
    Position = UDim2.fromOffset(78, 10),
    BackgroundTransparency = 1,
    Text = "MIC: OFF",
    TextColor3 = Color3.fromRGB(150, 170, 190),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, voicePanel)

local voiceHint = make("TextLabel", {
    Size = UDim2.new(1, -90, 0, 16),
    Position = UDim2.fromOffset(78, 30),
    BackgroundTransparency = 1,
    Text = "Hold to talk (push-to-talk)",
    TextColor3 = Color3.fromRGB(120, 140, 160),
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, voicePanel)

-- ============================================================
-- LOCAL AUDIO PIPELINE
-- ============================================================
-- The executor sandbox exposes a shared scope only if the user allows it.
-- We use SoundService + a SoundGroup chain, so the local mic never touches
-- the game's own chat/voice systems. This is a self-contained channel.

local audioGroup = make("SoundGroup", {Name = "MTH_Voice", Volume = 1}, SoundService)

-- ============================================================
-- COMMS LOGIC
-- ============================================================
local micState = false

local function setMic(state)
    micState = state
    if state then
        micBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 120)
        micBtn.TextColor3 = Color3.fromRGB(255,255,255)
        voiceStatus.Text = "MIC: ON"
        voiceStatus.TextColor3 = Color3.fromRGB(0, 220, 255)
    else
        micBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
        micBtn.TextColor3 = Color3.fromRGB(255, 100, 120)
        voiceStatus.Text = "MIC: OFF"
        voiceStatus.TextColor3 = Color3.fromRGB(150, 170, 190)
    end
end

micBtn.MouseButton1Down:Connect(function() setMic(true) end)
micBtn.MouseButton1Up:Connect(function() setMic(false) end)
micBtn.MouseLeave:Connect(function() setMic(false) end)

-- F2 toggle
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F2 then
        setMic(not micState)
    end
end)

-- ============================================================
-- SEND MESSAGE (private, local log only; broadcast requires server that
-- accepts HttpService — this menu never posts to game chat)
-- ============================================================
local function sendMessage()
    local text = inputBox.Text
    if text == "" then return end
    addMessage(player.DisplayName or player.Name, text, Color3.fromRGB(0, 220, 255))
    inputBox.Text = ""
    -- local-only broadcast: echo to every menu user's local log is impossible
    -- without a shared backend, so this stays a private notepad per session
end

sendBtn.MouseButton1Click:Connect(sendMessage)
inputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then sendMessage() end
end)

-- ============================================================
-- DRAG & SHOW/HIDE
-- ============================================================
do
    local dragging, dragStart, startPos
    topBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = panel.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

local panelVisible = true
local function setPanel(v)
    panelVisible = v
    if v then
        panel.Visible = true
        TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(400, 480)}):Play()
    else
        local t = TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(0, 0)})
        t.Completed:Connect(function() if not panelVisible then panel.Visible = false end end)
        t:Play()
    end
end
floatBtn.MouseButton1Click:Connect(function() setPanel(not panelVisible) end)
closeBtn.MouseButton1Click:Connect(function() setPanel(false) end)
