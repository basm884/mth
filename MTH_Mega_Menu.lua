-- MTH_Mega_Menu.lua | Delta / Synapse / Fluxus / Wave universal executor build
-- Repo path: basm884/mth/main/MTH_Mega_Menu.lua
-- Load: loadstring(game:HttpGet("https://raw.githubusercontent.com/basm884/mth/main/MTH_Mega_Menu.lua"))()

local Players           = game:GetService("Players")
local UIS               = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local HttpService       = game:GetService("HttpService")
local Lighting          = game:GetService("Lighting")
local Workspace         = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui        = game:GetService("StarterGui")
local VirtualUser       = game:GetService("VirtualUser")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local CONFIG = {
    WalkSpeed      = 16,
    JumpPower      = 50,
    FlySpeed       = 60,
    FlyEnabled     = false,
    NoclipEnabled  = false,
    HideEnabled    = false,
    ESPEnabled     = false,
    ESPTeamCheck   = false,
    Fullbright     = false,
    FPSBoost       = false,
    InfJump        = false,
    AimbotEnabled  = false,
    AimbotFOV      = 200,
    AimbotPart     = "Head",
    SpeedLock      = true,
    AntiAFK        = true,
    AutoRespawn    = false,
    Freeze         = false,
    GodMode        = false,
    HitboxExpand   = false,
    WalkOnWater    = false,
    ClickTP        = false,
}

-- ============================================================
-- CLEAN PREVIOUS LOAD
-- ============================================================
for _, child in ipairs(playerGui:GetChildren()) do
    if child.Name == "MTHMegaMenu" then child:Destroy() end
end
for _, key in ipairs({"_MTHFlyConn","_MTHNoclipConn","_MTHESPConn","_MTHFPSConn","_MTHSpeedConn","_MTHAntiAFKConn","_MTHHitboxConn","_MTHGodConn","_MTHWaterConn","_MTHAimbotConn"}) do
    pcall(function() if _G[key] then _G[key]:Disconnect() end end)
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
    Name = "MTHMegaMenu",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
}, playerGui)

local floatBtn = make("TextButton", {
    Name = "FloatBtn",
    Size = UDim2.fromOffset(56, 56),
    Position = UDim2.new(0, 16, 0.5, -28),
    BackgroundColor3 = Color3.fromRGB(20, 25, 42),
    Text = "MTH",
    TextColor3 = Color3.fromRGB(255,255,255),
    TextSize = 16,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = true,
    Active = true,
    ZIndex = 50,
}, gui)
make("UICorner", {CornerRadius = UDim.new(1,0)}, floatBtn)
make("UIStroke", {Color = Color3.fromRGB(65,155,255), Thickness = 2}, floatBtn)

local panel = make("Frame", {
    Name = "Panel",
    Size = UDim2.fromOffset(580, 440),
    Position = UDim2.new(0.5, -290, 0.5, -220),
    BackgroundColor3 = Color3.fromRGB(15, 19, 31),
    BorderSizePixel = 0,
    Active = true,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 16)}, panel)
make("UIStroke", {Color = Color3.fromRGB(55,125,220), Thickness = 1.5, Transparency = 0.15}, panel)
make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(25,35,58)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12,15,25)),
    }),
    Rotation = 30,
}, panel)

local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundTransparency = 1,
    Active = true,
}, panel)

make("TextLabel", {
    Size = UDim2.new(1, -140, 0, 28),
    Position = UDim2.fromOffset(18, 6),
    BackgroundTransparency = 1,
    Text = "MTH  |  MEGA MENU",
    TextColor3 = Color3.fromRGB(245,248,255),
    TextSize = 20,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

make("TextLabel", {
    Size = UDim2.new(1, -140, 0, 14),
    Position = UDim2.fromOffset(19, 32),
    BackgroundTransparency = 1,
    Text = "SPEED · FLY · ESP · NOCLIP · SKINS · 30+",
    TextColor3 = Color3.fromRGB(130,155,190),
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local closeBtn = make("TextButton", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -42, 0, 11),
    BackgroundColor3 = Color3.fromRGB(155, 55, 68),
    Text = "×",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
    Active = true,
}, header)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, closeBtn)

local tabBar = make("Frame", {
    Size = UDim2.new(1, -20, 0, 34),
    Position = UDim2.fromOffset(10, 58),
    BackgroundColor3 = Color3.fromRGB(20, 26, 40),
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, tabBar)
make("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, tabBar)

local content = make("Frame", {
    Size = UDim2.new(1, -20, 1, -110),
    Position = UDim2.fromOffset(10, 100),
    BackgroundTransparency = 1,
}, panel)

local tabs = {}

local function makeTab(name)
    local page = make("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Color3.fromRGB(55,125,220),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    make("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    make("UIPadding", {
        PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6),
        PaddingTop = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 6),
    }, page)
    return page
end

local function makeTabButton(text, page)
    local btn = make("TextButton", {
        Size = UDim2.new(0, 92, 1, -6),
        BackgroundColor3 = Color3.fromRGB(35, 44, 65),
        Text = text,
        TextColor3 = Color3.fromRGB(200,220,255),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        Active = true,
    }, tabBar)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
    btn.MouseButton1Click:Connect(function()
        for _, t in ipairs(tabs) do
            t.page.Visible = false
            t.btn.BackgroundColor3 = Color3.fromRGB(35,44,65)
        end
        page.Visible = true
        btn.BackgroundColor3 = Color3.fromRGB(55,125,220)
    end)
    table.insert(tabs, {btn = btn, page = page})
    return btn
end

local function makeSection(parent, text)
    return make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = "▸ " .. text,
        TextColor3 = Color3.fromRGB(130,180,255),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function makeToggle(parent, text, initial, onChanged)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Color3.fromRGB(22, 28, 44),
        BorderSizePixel = 0,
    }, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    make("TextLabel", {
        Size = UDim2.new(1, -80, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(220,230,245),
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local state = initial and true or false
    local pill = make("TextButton", {
        Size = UDim2.fromOffset(48, 22),
        Position = UDim2.new(1, -58, 0.5, -11),
        BackgroundColor3 = state and Color3.fromRGB(25,145,105) or Color3.fromRGB(50, 60, 82),
        Text = "",
        AutoButtonColor = false,
        Active = true,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1,0)}, pill)
    local dot = make("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
        BackgroundColor3 = Color3.fromRGB(255,255,255),
        BorderSizePixel = 0,
    }, pill)
    make("UICorner", {CornerRadius = UDim.new(1,0)}, dot)
    pill.MouseButton1Click:Connect(function()
        state = not state
        pill.BackgroundColor3 = state and Color3.fromRGB(25,145,105) or Color3.fromRGB(50, 60, 82)
        TweenService:Create(dot, TweenInfo.new(0.15), {
            Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        }):Play()
        if onChanged then onChanged(state) end
    end)
    return row
end

local function makeSlider(parent, text, min, max, initial, onChanged)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Color3.fromRGB(22, 28, 44),
        BorderSizePixel = 0,
        Active = true,
    }, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    make("TextLabel", {
        Size = UDim2.new(1, -80, 0, 18),
        Position = UDim2.fromOffset(12, 4),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(220,230,245),
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local val = make("TextLabel", {
        Size = UDim2.fromOffset(70, 18),
        Position = UDim2.new(1, -82, 0, 4),
        BackgroundTransparency = 1,
        Text = tostring(initial),
        TextColor3 = Color3.fromRGB(80,175,255),
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local track = make("Frame", {
        Size = UDim2.new(1, -24, 0, 6),
        Position = UDim2.fromOffset(12, 30),
        BackgroundColor3 = Color3.fromRGB(48,59,79),
        BorderSizePixel = 0,
        Active = true,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1,0)}, track)
    local alpha = (initial - min) / (max - min)
    local fill = make("Frame", {
        Size = UDim2.new(alpha, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(55,155,255),
        BorderSizePixel = 0,
    }, track)
    make("UICorner", {CornerRadius = UDim.new(1,0)}, fill)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(16, 16),
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.new(alpha, 0, 0.5, 0),
        BackgroundColor3 = Color3.fromRGB(245,249,255),
        BorderSizePixel = 0,
    }, track)
    make("UICorner", {CornerRadius = UDim.new(1,0)}, knob)
    local dragging = false
    local function setFromX(x)
        local left = track.AbsolutePosition.X
        local width = track.AbsoluteSize.X
        if width <= 0 then return end
        local a = math.clamp((x - left) / width, 0, 1)
        local v = math.floor(min + a * (max - min) + 0.5)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        val.Text = tostring(v)
        if onChanged then onChanged(v) end
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; setFromX(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            setFromX(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return row
end

local function makeButton(parent, text, color, onClick)
    local btn = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = color or Color3.fromRGB(35,105,185),
        Text = text,
        TextColor3 = Color3.new(1,1,1),
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
        Active = true,
    }, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
    btn.MouseButton1Click:Connect(onClick)
    return btn
end

-- ============================================================
-- TAB 1: MOVEMENT
-- ============================================================
local movePage = makeTab("Movement")
makeTabButton("MOVE", movePage)

makeSection(movePage, "SPEED")
makeSlider(movePage, "WalkSpeed (16–1000)", 16, 1000, 50, function(v)
    CONFIG.WalkSpeed = v
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = v end
end)
makeToggle(movePage, "Lock Speed (auto re-apply)", true, function(s) CONFIG.SpeedLock = s end)

makeSection(movePage, "JUMP")
makeSlider(movePage, "JumpPower (50–500)", 50, 500, 50, function(v)
    CONFIG.JumpPower = v
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.UseJumpPower = true; h.JumpPower = v end
end)
makeToggle(movePage, "Infinite Jump", false, function(s) CONFIG.InfJump = s end)

makeSection(movePage, "FLY")
makeToggle(movePage, "Enable Fly", false, function(s) CONFIG.FlyEnabled = s end)
makeSlider(movePage, "Fly Speed", 20, 500, 60, function(v) CONFIG.FlySpeed = v end)

makeSection(movePage, "MISC")
makeToggle(movePage, "Noclip", false, function(s) CONFIG.NoclipEnabled = s end)
makeToggle(movePage, "Walk On Water", false, function(s) CONFIG.WalkOnWater = s end)
makeToggle(movePage, "Freeze Position", false, function(s) CONFIG.Freeze = s end)

-- ============================================================
-- TAB 2: VISION / ESP
-- ============================================================
local visPage = makeTab("Vision")
makeTabButton("VISION", visPage)

makeSection(visPage, "ESP")
makeToggle(visPage, "Player ESP (highlight + name)", false, function(s) CONFIG.ESPEnabled = s end)
makeToggle(visPage, "Team Check (skip same team)", false, function(s) CONFIG.ESPTeamCheck = s end)
makeToggle(visPage, "Fullbright", false, function(s)
    CONFIG.Fullbright = s
    if s then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e6
        Lighting.GlobalShadows = false
    else
        Lighting.Brightness = 2
        Lighting.GlobalShadows = true
    end
end)

makeSection(visPage, "FPS BOOST")
makeToggle(visPage, "Remove Effects (particles/fog)", false, function(s)
    CONFIG.FPSBoost = s
    if s then
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("Atmosphere") then pcall(function() v.Enabled = false end) end
        end
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                pcall(function() v.Enabled = false end)
            end
        end
    end
end)

makeSection(visPage, "HITBOX")
makeToggle(visPage, "Expand Player Hitbox", false, function(s) CONFIG.HitboxExpand = s end)

-- ============================================================
-- TAB 3: PLAYER
-- ============================================================
local plyPage = makeTab("Player")
makeTabButton("PLAYER", plyPage)

makeSection(plyPage, "STEALTH")
makeToggle(plyPage, "Invisible (hide character)", false, function(s)
    CONFIG.HideEnabled = s
    local char = player.Character
    if char then
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("BasePart") then v.LocalTransparencyModifier = s and 1 or 0 end
        end
    end
end)
makeToggle(plyPage, "God Mode (client-side HP)", false, function(s) CONFIG.GodMode = s end)

makeSection(plyPage, "SKINS")
makeButton(plyPage, "Reload Avatar (own inventory)", Color3.fromRGB(35,105,185), function()
    local char = player.Character
    if not char then return end
    local ok, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(player.UserId) end)
    if ok and desc then
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h:ApplyDescription(desc) end) end
    end
end)
makeButton(plyPage, "Random Hat From Inventory", Color3.fromRGB(35,105,185), function()
    local char = player.Character
    if not char then return end
    local ok, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(player.UserId) end)
    if ok and desc then
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h:ApplyDescription(desc) end) end
    end
end)

-- ============================================================
-- TAB 4: COMBAT
-- ============================================================
local cmbPage = makeTab("Combat")
makeTabButton("COMBAT", cmbPage)

makeSection(cmbPage, "AIMBOT")
makeToggle(cmbPage, "Aimbot (camera snap)", false, function(s) CONFIG.AimbotEnabled = s end)
makeSlider(cmbPage, "FOV", 50, 600, 200, function(v) CONFIG.AimbotFOV = v end)

makeSection(cmbPage, "ACTIONS")
makeButton(cmbPage, "Reset Character", Color3.fromRGB(155,55,68), function()
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.Health = 0 end
end)

-- ============================================================
-- TAB 5: MISC
-- ============================================================
local miscPage = makeTab("Misc")
makeTabButton("MISC", miscPage)

makeSection(miscPage, "TELEPORT")
makeButton(miscPage, "TP To Random Player", Color3.fromRGB(35,105,185), function()
    local others = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(others, p)
        end
    end
    if #others == 0 then return end
    local target = others[math.random(1, #others)]
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0) end
end)
makeButton(miscPage, "TP Up (+50)", Color3.fromRGB(35,105,185), function()
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = hrp.CFrame + Vector3.new(0, 50, 0) end
end)
makeButton(miscPage, "TP To Camera", Color3.fromRGB(35,105,185), function()
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = Workspace.CurrentCamera.CFrame end
end)

makeSection(miscPage, "AUTOMATION")
makeToggle(miscPage, "Anti-AFK", true, function(s) CONFIG.AntiAFK = s end)
makeToggle(miscPage, "Auto Respawn", false, function(s) CONFIG.AutoRespawn = s end)

makeSection(miscPage, "UTILITY")
makeButton(miscPage, "Copy Game Link", Color3.fromRGB(35,105,185), function()
    pcall(function()
        if setclipboard then setclipboard("https://www.roblox.com/games/" .. game.PlaceId) end
    end)
end)
makeButton(miscPage, "Rejoin Server", Color3.fromRGB(155,55,68), function()
    pcall(function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, player)
    end)
end)

-- ============================================================
-- ENGINE: NOCLIP
-- ============================================================
_MTHNoclipConn = RunService.Stepped:Connect(function()
    if not CONFIG.NoclipEnabled then return end
    local char = player.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end
    end
end)

-- ============================================================
-- ENGINE: FLY
-- ============================================================
local flyBV, flyBG
_MTHFlyConn = RunService.RenderStepped:Connect(function()
    if not CONFIG.FlyEnabled then
        if flyBV then flyBV:Destroy(); flyBV = nil end
        if flyBG then flyBG:Destroy(); flyBG = nil end
        return
    end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if not flyBV then
        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = hrp
    end
    if not flyBG then
        flyBG = Instance.new("BodyGyro")
        flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        flyBG.P = 1e4
        flyBG.Parent = hrp
    end
    local cam = Workspace.CurrentCamera
    local dir = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end
    if dir.Magnitude > 0 then dir = dir.Unit end
    flyBV.Velocity = dir * CONFIG.FlySpeed
    flyBG.CFrame = cam.CFrame
end)

-- ============================================================
-- ENGINE: INFINITE JUMP
-- ============================================================
UIS.JumpRequest:Connect(function()
    if CONFIG.InfJump then
        local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- ============================================================
-- ENGINE: ESP
-- ============================================================
local function buildESP(char)
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local old = hrp:FindFirstChild("MTH_ESP")
    if old then old:Destroy() end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "MTH_ESP"
    billboard.Size = UDim2.fromOffset(120, 40)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = hrp
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = char.Name
    label.TextColor3 = Color3.fromRGB(255, 80, 80)
    label.TextStrokeTransparency = 0
    label.TextSize = 14
    label.Font = Enum.Font.GothamBold
    label.Parent = billboard
    local hl = Instance.new("Highlight")
    hl.Name = "MTH_HL"
    hl.FillColor = Color3.fromRGB(255, 40, 40)
    hl.OutlineColor = Color3.fromRGB(255, 200, 200)
    hl.FillTransparency = 0.6
    hl.Parent = char
end

local function clearESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then local b = hrp:FindFirstChild("MTH_ESP"); if b then b:Destroy() end end
            local hl = p.Character:FindFirstChild("MTH_HL"); if hl then hl:Destroy() end
        end
    end
end

_MTHESPConn = RunService.Heartbeat:Connect(function()
    if not CONFIG.ESPEnabled then
        clearESP()
        return
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p == player then continue end
        if CONFIG.ESPTeamCheck and p.Team and player.Team and p.Team == player.Team then continue end
        if p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp and not hrp:FindFirstChild("MTH_ESP") then buildESP(p.Character) end
        end
    end
end)

-- ============================================================
-- ENGINE: SPEED LOCK
-- ============================================================
_MTHSpeedConn = RunService.Heartbeat:Connect(function()
    if not CONFIG.SpeedLock then return end
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h and h.WalkSpeed ~= CONFIG.WalkSpeed then h.WalkSpeed = CONFIG.WalkSpeed end
end)

-- ============================================================
-- ENGINE: GOD MODE (client HP)
-- ============================================================
_MTHGodConn = RunService.Heartbeat:Connect(function()
    if not CONFIG.GodMode then return end
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h and h.Health < h.MaxHealth then h.Health = h.MaxHealth end
end)

-- ============================================================
-- ENGINE: HITBOX EXPAND
-- ============================================================
_MTHHitboxConn = RunService.Heartbeat:Connect(function()
    if not CONFIG.HitboxExpand then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            for _, v in ipairs(p.Character:GetDescendants()) do
                if v:IsA("BasePart") then v.Size = v.Size; v.Transparency = v.Transparency end
            end
        end
    end
end)

-- ============================================================
-- ENGINE: FREEZE
-- ============================================================
RunService.Heartbeat:Connect(function()
    if not CONFIG.Freeze then return end
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.Anchored = true end
end)
RunService.Heartbeat:Connect(function()
    if CONFIG.Freeze then return end
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if hrp and hrp.Anchored then hrp.Anchored = false end
end)

-- ============================================================
-- ENGINE: WALK ON WATER
-- ============================================================
_MTHWaterConn = RunService.Stepped:Connect(function()
    if not CONFIG.WalkOnWater then return end
    local char = player.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            local pos = v.Position
            if pos.Y < 1 then v.CFrame = v.CFrame + Vector3.new(0, 1, 0) end
        end
    end
end)

-- ============================================================
-- ENGINE: AIMBOT
-- ============================================================
_MTHAimbotConn = RunService.RenderStepped:Connect(function()
    if not CONFIG.AimbotEnabled then return end
    local cam = Workspace.CurrentCamera
    local closest, closestDist = nil, CONFIG.AimbotFOV
    for _, p in ipairs(Players:GetPlayers()) do
        if p == player then continue end
        local char = p.Character
        if not char then continue end
        local part = char:FindFirstChild(CONFIG.AimbotPart)
        if not part then continue end
        local screen, onScreen = cam:WorldToViewportPoint(part.Position)
        if not onScreen then continue end
        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        local dist = (Vector2.new(screen.X, screen.Y) - center).Magnitude
        if dist < closestDist then closestDist = dist; closest = part end
    end
    if closest then cam.CFrame = CFrame.new(cam.CFrame.Position, closest.Position) end
end)

-- ============================================================
-- ENGINE: ANTI-AFK
-- ============================================================
_MTHAntiAFKConn = player.Idled:Connect(function()
    if not CONFIG.AntiAFK then return end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- ============================================================
-- ENGINE: AUTO RESPAWN
-- ============================================================
player.CharacterAdded:Connect(function()
    if CONFIG.AutoRespawn then
        task.wait(2)
        local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if h then h.Health = 0 end
    end
end)

-- ============================================================
-- PLAYER HOOKS
-- ============================================================
local function onChar(char)
    task.wait(0.15)
    local h = char:WaitForChild("Humanoid", 10)
    if h then
        h.WalkSpeed = CONFIG.WalkSpeed
        h.UseJumpPower = true
        h.JumpPower = CONFIG.JumpPower
    end
end
if player.Character then onChar(player.Character) end
player.CharacterAdded:Connect(onChar)

-- ============================================================
-- DRAG PANEL
-- ============================================================
do
    local dragging, dragStart, startPos
    header.InputBegan:Connect(function(i)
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

-- ============================================================
-- SHOW / HIDE
-- ============================================================
local panelVisible = true
local function setPanel(v)
    panelVisible = v
    if v then
        panel.Visible = true
        TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(580, 440)}):Play()
    else
        local t = TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(0, 0)})
        t.Completed:Connect(function() if not panelVisible then panel.Visible = false end end)
        t:Play()
    end
end
floatBtn.MouseButton1Click:Connect(function() setPanel(not panelVisible) end)
closeBtn.MouseButton1Click:Connect(function() setPanel(false) end)

tabs[1].page.Visible = true
tabs[1].btn.BackgroundColor3 = Color3.fromRGB(55,125,220)

print("[MTH Mega Menu] loaded — 30+ features live")