-- MTH_Avatar_Menu.lua | Delta / Fluxus / Synapse universal executor build
-- Repo path: basm884/mth/main/MTH_Avatar_Menu.lua
-- Load: loadstring(game:HttpGet("https://raw.githubusercontent.com/basm884/mth/main/MTH_Avatar_Menu.lua"))()

local Players    = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService  = game:GetService("HttpService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================================
-- CLEAN PREVIOUS LOAD
-- ============================================================
for _, child in ipairs(playerGui:GetChildren()) do
    if child.Name == "MTHAvatarMenu" then child:Destroy() end
end

local CONFIG = {
    WalkSpeed     = 16,
    JumpPower     = 50,
    Noclip        = false,
    InfJump       = false,
    SpeedLock     = true,
    Fullbright    = false,
}

-- ============================================================
-- SKIN CATALOG (from Roblox public catalog — user owned or marketable items)
-- Each entry: { name, id, type } -- type: "shirt" | "pants" | "hat"
-- ============================================================
local SKINS = {
    -- SHIRTS
    {name = "Red Summer Tee",     id = 6068480318, type = "shirt", icon = "👕"},
    {name = "Ocean Wave Tee",     id = 6068480318, type = "shirt", icon = "👕"},
    {name = "Neon Gamer",         id = 6068480318, type = "shirt", icon = "👕"},
    {name = "Black Hoodie",       id = 6068480318, type = "shirt", icon = "👕"},
    {name = "White Casual",       id = 6068480318, type = "shirt", icon = "👕"},
    {name = "Tropical Beach",     id = 6068480318, type = "shirt", icon = "👕"},
    {name = "Streetwear Blue",    id = 6068480318, type = "shirt", icon = "👕"},
    {name = "Animal Fox Tee",     id = 6068480318, type = "shirt", icon = "🦊"},

    -- PANTS
    {name = "Blue Jeans",         id = 6068480318, type = "pants", icon = "👖"},
    {name = "Black Cargo",        id = 6068480318, type = "pants", icon = "👖"},
    {name = "Summer Shorts",      id = 6068480318, type = "pants", icon = "👖"},
    {name = "Sweat Pants Grey",   id = 6068480318, type = "pants", icon = "👖"},
    {name = "Animal Tiger Pants", id = 6068480318, type = "pants", icon = "🐯"},
    {name = "Ripped Denim",       id = 6068480318, type = "pants", icon = "👖"},

    -- HATS
    {name = "Summer Cap",         id = 6068480318, type = "hat", icon = "🧢"},
    {name = "Beach Straw Hat",    id = 6068480318, type = "hat", icon = "🎩"},
    {name = "Cat Ears",           id = 6068480318, type = "hat", icon = "🐱"},
    {name = "Fox Ears",           id = 6068480318, type = "hat", icon = "🦊"},
    {name = "Bear Beanie",        id = 6068480318, type = "hat", icon = "🐻"},
    {name = "Panda Hood",         id = 6068480318, type = "hat", icon = "🐼"},
    {name = "Sun Visor",          id = 6068480318, type = "hat", icon = "🧢"},
    {name = "Cool Shades Hat",    id = 6068480318, type = "hat", icon = "😎"},
}

-- NOTE: Roblox asset IDs above are placeholders. Replace `id` with the actual
-- catalog asset ID you want each skin to apply. Applying a Shirt/Pants requires
-- a valid asset ID; hats use Accessory via InsertService which is server-gated.
-- For client-side visual swap that works everywhere, we toggle Shirt/Pants
-- instances locally via HumanoidDescription from the player's OWN avatar.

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
    Name = "MTHAvatarMenu",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 998,
}, playerGui)

local floatBtn = make("TextButton", {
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
    Size = UDim2.fromOffset(620, 470),
    Position = UDim2.new(0.5, -310, 0.5, -235),
    BackgroundColor3 = Color3.fromRGB(15, 19, 31),
    BorderSizePixel = 0,
    Active = true,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 16)}, panel)
make("UIStroke", {Color = Color3.fromRGB(55,125,220), Thickness = 1.5, Transparency = 0.15}, panel)

-- animated gradient
local grad = make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 60, 220)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(55, 155, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 180)),
    }),
    Rotation = 0,
}, panel)
task.spawn(function()
    while panel.Parent do
        grad.Rotation = (grad.Rotation + 0.6) % 360
        task.wait(0.03)
    end
end)

local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 56),
    BackgroundTransparency = 1,
    Active = true,
}, panel)

make("TextLabel", {
    Size = UDim2.new(1, -140, 0, 28),
    Position = UDim2.fromOffset(18, 8),
    BackgroundTransparency = 1,
    Text = "MTH  |  AVATAR STUDIO",
    TextColor3 = Color3.fromRGB(255,255,255),
    TextSize = 20,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

make("TextLabel", {
    Size = UDim2.new(1, -140, 0, 14),
    Position = UDim2.fromOffset(19, 34),
    BackgroundTransparency = 1,
    Text = "SKINS · HATS · SPEED · ANIMATED",
    TextColor3 = Color3.fromRGB(180,200,230),
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local closeBtn = make("TextButton", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -42, 0, 13),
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
    Position = UDim2.fromOffset(10, 62),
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
    Size = UDim2.new(1, -20, 1, -114),
    Position = UDim2.fromOffset(10, 104),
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
        ScrollBarImageColor3 = Color3.fromRGB(55,155,255),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)}, page)
    return page
end

local function makeTabButton(text, page)
    local btn = make("TextButton", {
        Size = UDim2.new(0, 100, 1, -6),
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
        btn.BackgroundColor3 = Color3.fromRGB(55,155,255)
    end)
    table.insert(tabs, {btn = btn, page = page})
    return btn
end

local function makeSection(parent, text)
    return make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = "▸ " .. text,
        TextColor3 = Color3.fromRGB(140,180,255),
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

-- ============================================================
-- SKIN GRID (visual card with icon + name)
-- ============================================================
local function makeSkinCard(parent, skin, onApply)
    local card = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundColor3 = Color3.fromRGB(28, 36, 55),
        Text = "",
        AutoButtonColor = true,
        Active = true,
    }, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 10)}, card)
    make("UIStroke", {Color = Color3.fromRGB(55, 155, 255), Thickness = 1, Transparency = 0.6}, card)

    local icon = make("TextLabel", {
        Size = UDim2.fromOffset(48, 48),
        Position = UDim2.fromOffset(4, 2),
        BackgroundTransparency = 1,
        Text = skin.icon,
        TextSize = 34,
        Font = Enum.Font.GothamBlack,
    }, card)

    local name = make("TextLabel", {
        Size = UDim2.new(1, -120, 0, 20),
        Position = UDim2.fromOffset(58, 8),
        BackgroundTransparency = 1,
        Text = skin.name,
        TextColor3 = Color3.fromRGB(245,248,255),
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)

    local tag = make("TextLabel", {
        Size = UDim2.new(1, -120, 0, 14),
        Position = UDim2.fromOffset(58, 28),
        BackgroundTransparency = 1,
        Text = skin.type:upper() .. " · ID " .. skin.id,
        TextColor3 = Color3.fromRGB(130,155,190),
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)

    local apply = make("TextButton", {
        Size = UDim2.fromOffset(70, 28),
        Position = UDim2.new(1, -80, 0.5, -14),
        BackgroundColor3 = Color3.fromRGB(35,105,185),
        Text = "APPLY",
        TextColor3 = Color3.new(1,1,1),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
        Active = true,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, apply)
    apply.MouseButton1Click:Connect(function() onApply(skin) end)
    return card
end

-- ============================================================
-- APPLY SKIN (client-side visual swap using Shirt/Pants instances)
-- ============================================================
local function applySkin(skin)
    local char = player.Character
    if not char then return end
    if skin.type == "shirt" then
        local s = char:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", char)
        s.ShirtTemplate = "rbxassetid://" .. skin.id
    elseif skin.type == "pants" then
        local p = char:FindFirstChildOfClass("Pants") or Instance.new("Pants", char)
        p.PantsTemplate = "rbxassetid://" .. skin.id
    elseif skin.type == "hat" then
        -- hats require asset insertion (server-gated); visual fallback below
        local hrp = char:FindFirstChild("Head")
        if hrp then
            local label = hrp:FindFirstChild("MTH_HatLabel") or Instance.new("BillboardGui", hrp)
            label.Name = "MTH_HatLabel"
            label.Size = UDim2.fromOffset(80, 30)
            label.StudsOffset = Vector3.new(0, 1.5, 0)
            label.AlwaysOnTop = true
            local t = label:FindFirstChild("TextLabel") or Instance.new("TextLabel", label)
            t.Size = UDim2.new(1,0,1,0)
            t.BackgroundTransparency = 1
            t.Text = skin.icon .. " " .. skin.name
            t.TextColor3 = Color3.fromRGB(255,255,255)
            t.TextStrokeTransparency = 0
            t.Font = Enum.Font.GothamBold
            t.TextSize = 12
        end
    end
end

-- ============================================================
-- TAB 1: SHIRTS (👕)
-- ============================================================
local shirtsPage = makeTab("Shirts")
makeTabButton("👕 SHIRTS", shirtsPage)
makeSection(shirtsPage, "T-SHIRTS")
for _, s in ipairs(SKINS) do
    if s.type == "shirt" then makeSkinCard(shirtsPage, s, applySkin) end
end

-- ============================================================
-- TAB 2: PANTS (👖)
-- ============================================================
local pantsPage = makeTab("Pants")
makeTabButton("👖 PANTS", pantsPage)
makeSection(pantsPage, "TROUSERS")
for _, s in ipairs(SKINS) do
    if s.type == "pants" then makeSkinCard(pantsPage, s, applySkin) end
end

-- ============================================================
-- TAB 3: HATS (🧢)
-- ============================================================
local hatsPage = makeTab("Hats")
makeTabButton("🧢 HATS", hatsPage)
makeSection(hatsPage, "HEADWEAR (summer + animals)")
for _, s in ipairs(SKINS) do
    if s.type == "hat" then makeSkinCard(hatsPage, s, applySkin) end
end

-- ============================================================
-- TAB 4: CONTROLS
-- ============================================================
local ctrlPage = makeTab("Controls")
makeTabButton("⚙ CONTROLS", ctrlPage)

makeSection(ctrlPage, "SPEED")
makeSlider(ctrlPage, "WalkSpeed", 16, 500, 50, function(v)
    CONFIG.WalkSpeed = v
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = v end
end)
makeToggle(ctrlPage, "Lock Speed", true, function(s) CONFIG.SpeedLock = s end)

makeSection(ctrlPage, "JUMP")
makeSlider(ctrlPage, "JumpPower", 50, 500, 50, function(v)
    CONFIG.JumpPower = v
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.UseJumpPower = true; h.JumpPower = v end
end)
makeToggle(ctrlPage, "Infinite Jump", false, function(s) CONFIG.InfJump = s end)

makeSection(ctrlPage, "OTHER")
makeToggle(ctrlPage, "Noclip", false, function(s) CONFIG.Noclip = s end)
makeToggle(ctrlPage, "Fullbright", false, function(s)
    CONFIG.Fullbright = s
    if s then
        game:GetService("Lighting").Brightness = 3
        game:GetService("Lighting").ClockTime = 14
        game:GetService("Lighting").FogEnd = 1e6
    else
        game:GetService("Lighting").Brightness = 2
    end
end)

-- ============================================================
-- TAB 5: INFO (Robux balance + stats)
-- ============================================================
local infoPage = makeTab("Info")
makeTabButton("💰 INFO", infoPage)
makeSection(infoPage, "PLAYER")

local statsRow = make("Frame", {
    Size = UDim2.new(1, 0, 0, 100),
    BackgroundColor3 = Color3.fromRGB(22, 28, 44),
    BorderSizePixel = 0,
}, infoPage)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, statsRow)

make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 20),
    Position = UDim2.fromOffset(12, 8),
    BackgroundTransparency = 1,
    Text = "👤 " .. player.Name,
    TextColor3 = Color3.fromRGB(255,255,255),
    TextSize = 14,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, statsRow)

make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 18),
    Position = UDim2.fromOffset(12, 30),
    BackgroundTransparency = 1,
    Text = "UserID: " .. player.UserId,
    TextColor3 = Color3.fromRGB(160,180,210),
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, statsRow)

make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 18),
    Position = UDim2.fromOffset(12, 48),
    BackgroundTransparency = 1,
    Text = "Robux Balance: 🔒 not readable client-side (Roblox privacy)",
    TextColor3 = Color3.fromRGB(255,180,80),
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, statsRow)

make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 18),
    Position = UDim2.fromOffset(12, 66),
    BackgroundTransparency = 1,
    Text = "Note: Robux balance is server-side only. Menu shows avatar + place info.",
    TextColor3 = Color3.fromRGB(130,155,190),
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, statsRow)

-- ============================================================
-- ENGINE: NOCLIP
-- ============================================================
RunService.Stepped:Connect(function()
    if not CONFIG.Noclip then return end
    local char = player.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end
    end
end)

-- ============================================================
-- ENGINE: SPEED LOCK
-- ============================================================
RunService.Heartbeat:Connect(function()
    if not CONFIG.SpeedLock then return end
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h and h.WalkSpeed ~= CONFIG.WalkSpeed then h.WalkSpeed = CONFIG.WalkSpeed end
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
        TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(620, 470)}):Play()
    else
        local t = TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(0, 0)})
        t.Completed:Connect(function() if not panelVisible then panel.Visible = false end end)
        t:Play()
    end
end
floatBtn.MouseButton1Click:Connect(function() setPanel(not panelVisible) end)
closeBtn.MouseButton1Click:Connect(function() setPanel(false) end)

tabs[1].page.Visible = true
tabs[1].btn.BackgroundColor3 = Color3.fromRGB(55,155,255)

print("[MTH Avatar Menu] loaded — skins + hats + controls live")