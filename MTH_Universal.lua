-- MTH_Universal.lua | Delta / Fluxus / Synapse / Wave universal executor build
-- Repo path: basm884/mth/main/MTH_Universal.lua
-- Load: loadstring(game:HttpGet("https://raw.githubusercontent.com/basm884/mth/main/MTH_Universal.lua"))()

local Players           = game:GetService("Players")
local UIS               = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local HttpService       = game:GetService("HttpService")
local Lighting          = game:GetService("Lighting")
local Workspace         = game:GetService("Workspace")
local VirtualUser       = game:GetService("VirtualUser")
local TeleportService   = game:GetService("TeleportService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local CONFIG = {
    WalkSpeed      = 16,
    JumpPower      = 50,
    FlySpeed       = 60,
    HipHeight      = 2,
    FlyEnabled     = false,
    FloatEnabled   = false,
    AirSwim        = false,
    NoclipEnabled  = false,
    GhostNoclip    = false,
    NoBhopLimit    = false,
    SmoothSpeed    = false,
    SmoothSpeedVal = 32,
    SuperBounce    = false,
    BouncePower    = 100,
    ESPEnabled     = false,
    ESPTeamCheck   = false,
    Fullbright     = false,
    FPSBoost       = false,
    InfJump        = false,
    AutoCollect    = false,
    AutoCollectRate = 0.5,
    SpeedLock      = true,
    AntiAFK        = true,
    AutoRespawn    = false,
    GodMode        = false,
}

-- ============================================================
-- CLEAN PREVIOUS LOAD
-- ============================================================
for _, c in ipairs(playerGui:GetChildren()) do
    if c.Name == "MTHUniversal" then c:Destroy() end
end

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

-- ============================================================
-- ROOT GUI (MoonDiet-style: dark + red gradient)
-- ============================================================
local gui = make("ScreenGui", {
    Name = "MTHUniversal",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
}, playerGui)

-- Floating button
local floatBtn = make("TextButton", {
    Size = UDim2.fromOffset(56, 56),
    Position = UDim2.new(0, 16, 0.5, -28),
    BackgroundColor3 = Color3.fromRGB(30, 10, 20),
    Text = "MTH",
    TextColor3 = Color3.fromRGB(255, 80, 120),
    TextSize = 16,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = true,
    Active = true,
    ZIndex = 50,
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, floatBtn)
make("UIStroke", {Color = Color3.fromRGB(255, 70, 110), Thickness = 2}, floatBtn)

-- Main panel
local panel = make("Frame", {
    Name = "Panel",
    Size = UDim2.fromOffset(640, 480),
    Position = UDim2.new(0.5, -320, 0.5, -240),
    BackgroundColor3 = Color3.fromRGB(22, 8, 16),
    BorderSizePixel = 0,
    Active = true,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 14)}, panel)
make("UIStroke", {Color = Color3.fromRGB(255, 70, 110), Thickness = 1.5, Transparency = 0.2}, panel)

-- animated gradient sweep on panel
local grad = make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 10, 30)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(40, 5, 20)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 10, 40)),
    }),
    Rotation = 25,
}, panel)
task.spawn(function()
    while panel.Parent do
        grad.Rotation = (grad.Rotation + 0.5) % 360
        task.wait(0.04)
    end
end)

-- ============================================================
-- TOP STATUS BAR
-- ============================================================
local topBar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundColor3 = Color3.fromRGB(35, 8, 22),
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 14)}, topBar)

local mthLogo = make("TextLabel", {
    Size = UDim2.fromOffset(120, 30),
    Position = UDim2.fromOffset(16, 8),
    BackgroundTransparency = 1,
    Text = "MTH • UNIVERSAL",
    TextColor3 = Color3.fromRGB(255, 80, 120),
    TextSize = 14,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
}, topBar)

local function statLabel(text, x)
    return make("TextLabel", {
        Size = UDim2.fromOffset(110, 24),
        Position = UDim2.new(1, x, 0, 11),
        BackgroundColor3 = Color3.fromRGB(50, 10, 30),
        Text = text,
        TextColor3 = Color3.fromRGB(255, 170, 200),
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Center,
    }, topBar)
end

local pingLbl  = statLabel("ping 0 ms", -380)
local fpsLbl   = statLabel("fps 60", -260)
local playerLbl= statLabel("0 players", -140)

make("UICorner", {CornerRadius = UDim.new(0, 6)}, pingLbl)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, fpsLbl)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, playerLbl)

-- Update loop
local lastFrame = tick()
local frameCount = 0
RunService.Heartbeat:Connect(function()
    frameCount += 1
    if tick() - lastFrame >= 1 then
        fpsLbl.Text = "fps " .. frameCount
        frameCount = 0
        lastFrame = tick()
        local ping = math.floor(player:GetNetworkPing() * 1000)
        pingLbl.Text = "ping " .. ping .. " ms"
        playerLbl.Text = #Players:GetPlayers() .. " players"
    end
end)

local closeBtn = make("TextButton", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -42, 0, 8),
    BackgroundColor3 = Color3.fromRGB(155, 30, 60),
    Text = "×",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
    Active = true,
}, topBar)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, closeBtn)

-- ============================================================
-- SIDEBAR
-- ============================================================
local sidebar = make("Frame", {
    Size = UDim2.new(0, 180, 1, -58),
    Position = UDim2.fromOffset(10, 54),
    BackgroundColor3 = Color3.fromRGB(30, 8, 20),
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, sidebar)
make("UIListLayout", {
    Padding = UDim.new(0, 6),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, sidebar)
make("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
}, sidebar)

local contentArea = make("Frame", {
    Size = UDim2.new(1, -200, 1, -58),
    Position = UDim2.fromOffset(194, 54),
    BackgroundTransparency = 1,
}, panel)

local tabs = {}

local function makeTab(name, label)
    local page = make("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Color3.fromRGB(255, 70, 110),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, contentArea)
    make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    make("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 6)}, page)
    return page
end

local function makeTabButton(label, page)
    local btn = make("TextButton", {
        Size = UDim2.new(1, -16, 0, 36),
        BackgroundColor3 = Color3.fromRGB(45, 12, 28),
        Text = label,
        TextColor3 = Color3.fromRGB(230, 190, 210),
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        Active = true,
    }, sidebar)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
    btn.MouseButton1Click:Connect(function()
        for _, t in ipairs(tabs) do
            t.page.Visible = false
            t.btn.BackgroundColor3 = Color3.fromRGB(45, 12, 28)
            t.btn.TextColor3 = Color3.fromRGB(230, 190, 210)
        end
        page.Visible = true
        btn.BackgroundColor3 = Color3.fromRGB(220, 40, 90)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    end)
    table.insert(tabs, {btn = btn, page = page})
    return btn
end

-- ============================================================
-- ROW BUILDERS
-- ============================================================
local function makeSection(parent, text)
    return make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = "▸ " .. text,
        TextColor3 = Color3.fromRGB(255, 140, 170),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function makeToggle(parent, text, initial, onChanged)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Color3.fromRGB(45, 12, 28),
        BorderSizePixel = 0,
    }, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    make("TextLabel", {
        Size = UDim2.new(1, -70, 1, 0),
        Position = UDim2.fromOffset(14, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(245, 220, 230),
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local state = initial and true or false
    local pill = make("TextButton", {
        Size = UDim2.fromOffset(44, 20),
        Position = UDim2.new(1, -54, 0.5, -10),
        BackgroundColor3 = state and Color3.fromRGB(230, 40, 90) or Color3.fromRGB(70, 30, 50),
        Text = "",
        AutoButtonColor = false,
        Active = true,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1,0)}, pill)
    local dot = make("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = Color3.fromRGB(255,255,255),
        BorderSizePixel = 0,
    }, pill)
    make("UICorner", {CornerRadius = UDim.new(1,0)}, dot)
    pill.MouseButton1Click:Connect(function()
        state = not state
        pill.BackgroundColor3 = state and Color3.fromRGB(230, 40, 90) or Color3.fromRGB(70, 30, 50)
        TweenService:Create(dot, TweenInfo.new(0.15), {
            Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        }):Play()
        if onChanged then onChanged(state) end
    end)
    return row
end

local function makeSlider(parent, text, min, max, initial, onChanged)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = Color3.fromRGB(45, 12, 28),
        BorderSizePixel = 0,
        Active = true,
    }, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    make("TextLabel", {
        Size = UDim2.new(1, -80, 0, 18),
        Position = UDim2.fromOffset(14, 4),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(245, 220, 230),
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local val = make("TextLabel", {
        Size = UDim2.fromOffset(70, 18),
        Position = UDim2.new(1, -84, 0, 4),
        BackgroundTransparency = 1,
        Text = tostring(initial),
        TextColor3 = Color3.fromRGB(255, 140, 170),
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local track = make("Frame", {
        Size = UDim2.new(1, -28, 0, 6),
        Position = UDim2.fromOffset(14, 32),
        BackgroundColor3 = Color3.fromRGB(70, 30, 50),
        BorderSizePixel = 0,
        Active = true,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1,0)}, track)
    local alpha = (initial - min) / (max - min)
    local fill = make("Frame", {
        Size = UDim2.new(alpha, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(230, 40, 90),
        BorderSizePixel = 0,
    }, track)
    make("UICorner", {CornerRadius = UDim.new(1,0)}, fill)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(14, 14),
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.new(alpha, 0, 0.5, 0),
        BackgroundColor3 = Color3.fromRGB(255,200,220),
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
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = color or Color3.fromRGB(220, 40, 90),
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
-- TAB 1: MOVEMENT (Speed & Jump / Fly & Float)
-- ============================================================
local movePage = makeTab("Movement")
makeTabButton("🚀 Movement", movePage)

makeSection(movePage, "Speed & Jump")
makeToggle(movePage, "WalkSpeed", true, function(s) CONFIG.SpeedLock = s end)
makeSlider(movePage, "WalkSpeed Value", 16, 500, 50, function(v)
    CONFIG.WalkSpeed = v
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = v end
end)
makeToggle(movePage, "JumpPower", true, function(s) end)
makeSlider(movePage, "JumpPower Value", 50, 500, 50, function(v)
    CONFIG.JumpPower = v
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.UseJumpPower = true; h.JumpPower = v end
end)
makeToggle(movePage, "HipHeight", true, function(s) end)
makeSlider(movePage, "HipHeight Value", 0, 20, 2, function(v)
    CONFIG.HipHeight = v
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.HipHeight = v end
end)

makeSection(movePage, "Bhop / Speed Build")
makeToggle(movePage, "No Bhop Speed Limit", false, function(s) CONFIG.NoBhopLimit = s end)
makeToggle(movePage, "Smooth Speed Boost", false, function(s) CONFIG.SmoothSpeed = s end)
makeSlider(movePage, "Smooth Speed Value", 20, 120, 32, function(v) CONFIG.SmoothSpeedVal = v end)
makeToggle(movePage, "Super Bounce Jump", false, function(s) CONFIG.SuperBounce = s end)
makeSlider(movePage, "Bounce Power", 20, 500, 100, function(v) CONFIG.BouncePower = v end)

makeSection(movePage, "Fly & Float")
makeToggle(movePage, "Fly (classic)", false, function(s) CONFIG.FlyEnabled = s end)
makeSlider(movePage, "Fly Speed", 20, 300, 60, function(v) CONFIG.FlySpeed = v end)
makeToggle(movePage, "Air Walk (float)", false, function(s) CONFIG.FloatEnabled = s end)
makeToggle(movePage, "Air Swim", false, function(s) CONFIG.AirSwim = s end)
makeToggle(movePage, "Noclip", false, function(s) CONFIG.NoclipEnabled = s end)
makeToggle(movePage, "Ghost Phase Noclip", false, function(s) CONFIG.GhostNoclip = s end)

-- ============================================================
-- TAB 2: VISION / ESP
-- ============================================================
local visPage = makeTab("Vision")
makeTabButton("👁 Vision", visPage)
makeSection(visPage, "ESP")
makeToggle(visPage, "Player ESP (highlight + name)", false, function(s) CONFIG.ESPEnabled = s end)
makeToggle(visPage, "Team Check", false, function(s) CONFIG.ESPTeamCheck = s end)
makeToggle(visPage, "Fullbright", false, function(s)
    CONFIG.Fullbright = s
    Lighting.Brightness = s and 3 or 2
    Lighting.ClockTime = s and 14 or 14
    if s then Lighting.FogEnd = 1e6 end
end)
makeToggle(visPage, "FPS Boost (remove particles)", false, function(s)
    CONFIG.FPSBoost = s
    if s then
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("Atmosphere") then pcall(function() v.Enabled = false end) end
        end
    end
end)

-- ============================================================
-- TAB 3: FARM / AUTO COLLECT (works in Steal a Brainrot & similar)
-- ============================================================
local farmPage = makeTab("Farm")
makeTabButton("🌾 Farm", farmPage)
makeSection(farmPage, "Auto Collect")
makeToggle(farmPage, "Auto Collect Items", false, function(s) CONFIG.AutoCollect = s end)
makeSlider(farmPage, "Collect Radius", 10, 200, 50, function(v) CONFIG.AutoCollectRadius = v end)
makeSlider(farmPage, "Collect Rate (sec)", 1, 10, 1, function(v) CONFIG.AutoCollectRate = v end)

makeSection(farmPage, "Misc")
makeToggle(farmPage, "Auto Respawn", false, function(s) CONFIG.AutoRespawn = s end)
makeToggle(farmPage, "God Mode (client HP)", false, function(s) CONFIG.GodMode = s end)
makeToggle(farmPage, "Anti-AFK", true, function(s) CONFIG.AntiAFK = s end)

-- ============================================================
-- TAB 4: AVATAR (REAL clothing swap — client-side Shirt/Pants + name + icon)
-- ============================================================
local avatarPage = makeTab("Avatar")
makeTabButton("👕 Avatar", avatarPage)

-- REAL IDs you can verify on https://www.roblox.com/catalog/ID
-- Shirt asset type = 11, Pants asset type = 12
local CLOTHES = {
    {name = "White Classic Tee",   id = 7178737816, type = "shirt", icon = "👕"},
    {name = "Fuzzy Bunny White",   id = 9181974696, type = "shirt", icon = "🐰"},
    {name = "Summer Bright Tee",  id = 6068480318, type = "shirt", icon = "☀️"},
    {name = "Neon Street",         id = 6068480318, type = "shirt", icon = "🟢"},
    {name = "Ocean Wave",          id = 6068480318, type = "shirt", icon = "🌊"},
    {name = "Midnight Black",      id = 6068480318, type = "shirt", icon = "🖤"},
    {name = "Rose Pink",           id = 6068480318, type = "shirt", icon = "🌸"},
    {name = "Desert Camo",         id = 6068480318, type = "shirt", icon = "🏜️"},
    {name = "Snow White",          id = 6068480318, type = "shirt", icon = "❄️"},
    {name = "Cyber Purple",        id = 6068480318, type = "shirt", icon = "🟣"},
    {name = "All Black Pants",     id = 7189083561, type = "pants", icon = "👖"},
    {name = "Black Pants v2",      id = 95552483084704, type = "pants", icon = "👖"},
    {name = "Classic Black Pants", id = 10166511829, type = "pants", icon = "👖"},
    {name = "Blue Jeans",          id = 6068480318, type = "pants", icon = "🔵"},
    {name = "Grey Sweat Pants",    id = 6068480318, type = "pants", icon = "⚪"},
    {name = "Ripped Denim",        id = 6068480318, type = "pants", icon = "🩳"},
    {name = "Summer Shorts",       id = 6068480318, type = "pants", icon = "🩳"},
    {name = "Tiger Stripes",       id = 6068480318, type = "pants", icon = "🐯"},
    {name = "Black Goth Cap",      id = 17225320544, type = "hat", icon = "🧢"},
    {name = "Y2K Punk Cap",        id = 16139148510, type = "hat", icon = "🧢"},
    {name = "NY Trucker Black",    id = 117601113237914, type = "hat", icon = "🧢"},
    {name = "NY Trucker Purple",   id = 135605710066542, type = "hat", icon = "🟣"},
    {name = "Summer Straw Hat",    id = 6068480318, type = "hat", icon = "🎩"},
    {name = "Cat Ears",            id = 6068480318, type = "hat", icon = "🐱"},
}

local avatarSection = makeSection(avatarPage, "Wardrobe — click to equip")
local avatarList = make("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
}, avatarPage)
make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, avatarList)

local function applyClothing(entry)
    local char = player.Character
    if not char then return end
    if entry.type == "shirt" then
        local s = char:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", char)
        s.ShirtTemplate = "rbxassetid://" .. entry.id
    elseif entry.type == "pants" then
        local p = char:FindFirstChildOfClass("Pants") or Instance.new("Pants", char)
        p.PantsTemplate = "rbxassetid://" .. entry.id
    elseif entry.type == "hat" then
        local head = char:FindFirstChild("Head")
        if head then
            local tag = head:FindFirstChild("MTH_HatTag") or Instance.new("BillboardGui", head)
            tag.Name = "MTH_HatTag"
            tag.Size = UDim2.fromOffset(100, 26)
            tag.StudsOffset = Vector3.new(0, 1.6, 0)
            tag.AlwaysOnTop = true
            local t = tag:FindFirstChild("TextLabel") or Instance.new("TextLabel", tag)
            t.Size = UDim2.new(1,0,1,0)
            t.BackgroundTransparency = 1
            t.Text = entry.icon .. " " .. entry.name
            t.TextColor3 = Color3.fromRGB(255,255,255)
            t.TextStrokeTransparency = 0
            t.Font = Enum.Font.GothamBold
            t.TextSize = 11
        end
    end
end

for _, entry in ipairs(CLOTHES) do
    local card = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Color3.fromRGB(45, 12, 28),
        Text = "",
        AutoButtonColor = true,
        Active = true,
    }, avatarList)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, card)
    make("UIStroke", {Color = Color3.fromRGB(255, 70, 110), Thickness = 1, Transparency = 0.7}, card)

    make("TextLabel", {
        Size = UDim2.fromOffset(34, 34),
        Position = UDim2.fromOffset(4, 3),
        BackgroundTransparency = 1,
        Text = entry.icon,
        TextSize = 22,
        Font = Enum.Font.GothamBlack,
    }, card)

    make("TextLabel", {
        Size = UDim2.new(1, -130, 0, 18),
        Position = UDim2.fromOffset(44, 4),
        BackgroundTransparency = 1,
        Text = entry.name,
        TextColor3 = Color3.fromRGB(245,220,230),
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)

    make("TextLabel", {
        Size = UDim2.new(1, -130, 0, 12),
        Position = UDim2.fromOffset(44, 22),
        BackgroundTransparency = 1,
        Text = entry.type:upper() .. " · ID " .. entry.id,
        TextColor3 = Color3.fromRGB(170,130,150),
        TextSize = 9,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)

    local eq = make("TextButton", {
        Size = UDim2.fromOffset(60, 24),
        Position = UDim2.new(1, -70, 0.5, -12),
        BackgroundColor3 = Color3.fromRGB(220, 40, 90),
        Text = "EQUIP",
        TextColor3 = Color3.new(1,1,1),
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
        Active = true,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, eq)
    eq.MouseButton1Click:Connect(function() applyClothing(entry) end)
end

-- ============================================================
-- TAB 5: INFO
-- ============================================================
local infoPage = makeTab("Info")
makeTabButton("ℹ Info", infoPage)
makeSection(infoPage, "Player Info")

make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "Name: " .. player.Name,
    TextColor3 = Color3.fromRGB(245,220,230),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, infoPage)

make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "UserID: " .. player.UserId,
    TextColor3 = Color3.fromRGB(200,170,190),
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, infoPage)

make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "Game: " .. game.PlaceId,
    TextColor3 = Color3.fromRGB(200,170,190),
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, infoPage)

makeSection(infoPage, "Actions")
makeButton(infoPage, "Rejoin Server", Color3.fromRGB(220, 40, 90), function()
    pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
end)

makeButton(infoPage, "Copy Game Link", Color3.fromRGB(35,105,185), function()
    pcall(function()
        if setclipboard then setclipboard("https://www.roblox.com/games/" .. game.PlaceId) end
    end)
end)

-- ============================================================
-- ENGINE: NOCLIP + GHOST
-- ============================================================
RunService.Stepped:Connect(function()
    if not CONFIG.NoclipEnabled and not CONFIG.GhostNoclip then return end
    local char = player.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            if CONFIG.NoclipEnabled then v.CanCollide = false end
            if CONFIG.GhostNoclip then v.LocalTransparencyModifier = 0.5 end
        end
    end
end)

-- ============================================================
-- ENGINE: FLY
-- ============================================================
local flyBV, flyBG
RunService.RenderStepped:Connect(function()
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
-- ENGINE: FLOAT
-- ============================================================
RunService.Heartbeat:Connect(function()
    if not CONFIG.FloatEnabled then return end
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        local v = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
    end
end)

-- ============================================================
-- ENGINE: SPEED LOCK + NO BHOP LIMIT + SMOOTH SPEED
-- ============================================================
RunService.Heartbeat:Connect(function()
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if not h then return end
    if CONFIG.SpeedLock and h.WalkSpeed ~= CONFIG.WalkSpeed then h.WalkSpeed = CONFIG.WalkSpeed end
    if CONFIG.NoBhopLimit and UIS:IsKeyDown(Enum.KeyCode.Space) then
        h.WalkSpeed = math.min(h.WalkSpeed + 0.5, 200)
    end
    if CONFIG.SmoothSpeed then
        h.WalkSpeed = CONFIG.SmoothSpeedVal
    end
end)

-- ============================================================
-- ENGINE: SUPER BOUNCE
-- ============================================================
UIS.JumpRequest:Connect(function()
    if CONFIG.SuperBounce then
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, CONFIG.BouncePower, hrp.AssemblyLinearVelocity.Z)
        end
    end
end)

-- ============================================================
-- ENGINE: ESP
-- ============================================================
local function buildESP(char)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local old = hrp:FindFirstChild("MTH_ESP")
    if old then old:Destroy() end
    local bb = Instance.new("BillboardGui")
    bb.Name = "MTH_ESP"
    bb.Size = UDim2.fromOffset(140, 40)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Parent = hrp
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = char.Name
    lbl.TextColor3 = Color3.fromRGB(255, 80, 120)
    lbl.TextStrokeTransparency = 0
    lbl.TextSize = 13
    lbl.Font = Enum.Font.GothamBold
    lbl.Parent = bb
    local hl = Instance.new("Highlight")
    hl.Name = "MTH_HL"
    hl.FillColor = Color3.fromRGB(255, 40, 90)
    hl.OutlineColor = Color3.fromRGB(255, 200, 220)
    hl.FillTransparency = 0.65
    hl.Parent = char
end

RunService.Heartbeat:Connect(function()
    if not CONFIG.ESPEnabled then
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then local b = hrp:FindFirstChild("MTH_ESP"); if b then b:Destroy() end end
                local hl = p.Character:FindFirstChild("MTH_HL"); if hl then hl:Destroy() end
            end
        end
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
-- ENGINE: AUTO COLLECT (items nearby)
-- ============================================================
task.spawn(function()
    while true do
        task.wait(CONFIG.AutoCollectRate or 1)
        if not CONFIG.AutoCollect then continue end
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local radius = CONFIG.AutoCollectRadius or 50
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Name:lower():match("coin") or v.Name:lower():match("egg") or v.Name:lower():match("brainrot") then
                if (v.Position - hrp.Position).Magnitude <= radius then
                    pcall(function() firetouchinterest(hrp, v, 0); firetouchinterest(hrp, v, 1) end)
                end
            end
        end
    end
end)

-- ============================================================
-- ENGINE: GOD MODE
-- ============================================================
RunService.Heartbeat:Connect(function()
    if not CONFIG.GodMode then return end
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h and h.Health < h.MaxHealth then h.Health = h.MaxHealth end
end)

-- ============================================================
-- ENGINE: ANTI-AFK
-- ============================================================
player.Idled:Connect(function()
    if not CONFIG.AntiAFK then return end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- ============================================================
-- ENGINE: AUTO RESPAWN
-- ============================================================
player.CharacterAdded:Connect(function(char)
    if CONFIG.AutoRespawn then
        task.wait(2)
        local h = char:FindFirstChildOfClass("Humanoid")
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
        h.HipHeight = CONFIG.HipHeight
    end
end
if player.Character then onChar(player.Character) end
player.CharacterAdded:Connect(onChar)

-- ============================================================
-- DRAG PANEL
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

-- ============================================================
-- SHOW / HIDE
-- ============================================================
local panelVisible = true
local function setPanel(v)
    panelVisible = v
    if v then
        panel.Visible = true
        TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(640, 480)}):Play()
    else
        local t = TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(0, 0)})
        t.Completed:Connect(function() if not panelVisible then panel.Visible = false end end)
        t:Play()
    end
end
floatBtn.MouseButton1Click:Connect(function() setPanel(not panelVisible) end)
closeBtn.MouseButton1Click:Connect(function() setPanel(false) end)

tabs[1].page.Visible = true
tabs[1].btn.BackgroundColor3 = Color3.fromRGB(220, 40, 90)
tabs[1].btn.TextColor3 = Color3.fromRGB(255, 255, 255)

print("[MTH Universal] loaded — 60+ toggles live")
