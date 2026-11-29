-- MTH_Intel.lua | Delta / Fluxus / Synapse universal executor build
-- Public info only. Local hide = client-side visibility. Never bans, never decrypts.
-- Repo path: basm884/mth/main/MTH_Intel.lua
-- Load: loadstring(game:HttpGet("https://raw.githubusercontent.com/basm884/mth/main/MTH_Intel.lua"))()

local Players           = game:GetService("Players")
local UIS               = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local HttpService       = game:GetService("HttpService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================================
-- CLEAN PREVIOUS
-- ============================================================
for _, c in ipairs(playerGui:GetChildren()) do
    if c.Name == "MTHIntel" then c:Destroy() end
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
    Name = "MTHIntel",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 1002,
}, playerGui)

local floatBtn = make("TextButton", {
    Size = UDim2.fromOffset(56, 56),
    Position = UDim2.new(0, 16, 0.5, 170),
    BackgroundColor3 = Color3.fromRGB(14, 16, 22),
    Text = "🛡️",
    TextColor3 = Color3.fromRGB(255, 70, 110),
    TextSize = 22,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = true,
    Active = true,
    ZIndex = 50,
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, floatBtn)
make("UIStroke", {Color = Color3.fromRGB(255, 70, 110), Thickness = 2}, floatBtn)

local panel = make("Frame", {
    Name = "Panel",
    Size = UDim2.fromOffset(400, 460),
    Position = UDim2.new(0.5, -200, 0.5, -230),
    BackgroundColor3 = Color3.fromRGB(12, 14, 20),
    BorderSizePixel = 0,
    Active = true,
    Visible = false,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 14)}, panel)
make("UIStroke", {Color = Color3.fromRGB(255, 70, 110), Thickness = 1.5, Transparency = 0.3}, panel)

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
    Text = "MTH | INTEL",
    TextColor3 = Color3.fromRGB(255, 70, 110),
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
-- INFO AREA
-- ============================================================
local infoScroll = make("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -100),
    Position = UDim2.fromOffset(10, 54),
    BackgroundColor3 = Color3.fromRGB(18, 20, 28),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Color3.fromRGB(255, 70, 110),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, infoScroll)
make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, infoScroll)
make("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 10)}, infoScroll)

local function addInfo(label, value, color)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Color3.fromRGB(25, 28, 38),
        BorderSizePixel = 0,
    }, infoScroll)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)}, row)

    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = color or Color3.fromRGB(255, 70, 110),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = Color3.fromRGB(220, 230, 245),
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    return row
end

-- ============================================================
-- HIDE / UNHIDE (local, client-side only)
-- ============================================================
local hiddenPlayers = {}

local function setHidden(target, hide)
    hiddenPlayers[target] = hide
    local char = target.Character
    if char then
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                v.LocalTransparencyModifier = hide and 1 or 0
            elseif v:IsA("BillboardGui") or v:IsA("SurfaceGui") then
                v.Enabled = not hide
            end
        end
    end
end

local function refreshVisibility(target)
    if hiddenPlayers[target] then
        setHidden(target, true)
    end
end

RunService.Heartbeat:Connect(function()
    for _, p in ipairs(Players:GetPlayers()) do
        if hiddenPlayers[p] and p.Character then
            for _, v in ipairs(p.Character:GetDescendants()) do
                if v:IsA("BasePart") and v.LocalTransparencyModifier ~= 1 then
                    v.LocalTransparencyModifier = 1
                end
            end
        end
    end
end)

-- ============================================================
-- PUBLIC INFO FETCH (Roblox public API only)
-- ============================================================
local function fetchPublicInfo(userId)
    local ok, res = pcall(function()
        return game:HttpGet("https://users.roblox.com/v1/users/" .. tostring(userId), true)
    end)
    if not ok or not res then return nil end
    local ok2, data = pcall(function() return HttpService:JSONDecode(res) end)
    if not ok2 then return nil end
    return data
end

local function showInfoFor(target)
    for _, c in ipairs(infoScroll:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end

    addInfo("Display Name", target.DisplayName or target.Name)
    addInfo("Username", target.Name)
    addInfo("UserID", target.UserId)
    addInfo("Account Age (days)", tostring(target.AccountAge or "N/A"))
    addInfo("Membership", tostring(target.MembershipType or "None"))

    local pub = fetchPublicInfo(target.UserId)
    if pub then
        addInfo("Description", pub.description ~= "" and pub.description or "(empty)")
        addInfo("Created", pub.created or "N/A")
        addInfo("Verified", tostring(pub.hasVerifiedBadge or false))
        addInfo("Banned", tostring(pub.isBanned or false))
    end

    addInfo("Profile URL", "https://www.roblox.com/users/" .. tostring(target.UserId) .. "/profile")

    -- hide button
    local hideBtn = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = hiddenPlayers[target] and Color3.fromRGB(0, 180, 120) or Color3.fromRGB(200, 30, 50),
        Text = hiddenPlayers[target] and "UNHIDE (SHOW)" or "HIDE LOCALLY (CLIENT-ONLY)",
        TextColor3 = Color3.new(1,1,1),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
        Active = true,
    }, infoScroll)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, hideBtn)
    hideBtn.MouseButton1Click:Connect(function()
        local newState = not hiddenPlayers[target]
        setHidden(target, newState)
        hideBtn.Text = newState and "UNHIDE (SHOW)" or "HIDE LOCALLY (CLIENT-ONLY)"
        hideBtn.BackgroundColor3 = newState and Color3.fromRGB(0, 180, 120) or Color3.fromRGB(200, 30, 50)
    end)
end

-- ============================================================
-- PLAYER SELECT
-- ============================================================
local playerSelect = make("TextButton", {
    Size = UDim2.new(1, -20, 0, 36),
    Position = UDim2.new(0, 10, 1, -46),
    BackgroundColor3 = Color3.fromRGB(25, 28, 38),
    Text = "Select Player ▼",
    TextColor3 = Color3.fromRGB(220, 230, 245),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
    Active = true,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, playerSelect)

local dropdown = make("Frame", {
    Size = UDim2.new(1, -20, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    Position = UDim2.new(0, 10, 1, -86),
    BackgroundColor3 = Color3.fromRGB(18, 20, 28),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 100,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, dropdown)
make("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, dropdown)
make("UIPadding", {PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4)}, dropdown)

local function refreshPlayerList()
    for _, c in ipairs(dropdown:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        local btn = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = Color3.fromRGB(25, 28, 38),
            Text = p.DisplayName .. " (@" .. p.Name .. ")",
            TextColor3 = Color3.fromRGB(220, 230, 245),
            TextSize = 11,
            Font = Enum.Font.Gotham,
            AutoButtonColor = true,
            Active = true,
            ZIndex = 101,
        }, dropdown)
        make("UICorner", {CornerRadius = UDim.new(0, 6)}, btn)
        btn.MouseButton1Click:Connect(function()
            dropdown.Visible = false
            playerSelect.Text = p.DisplayName .. " ▼"
            showInfoFor(p)
        end)
    end
end

playerSelect.MouseButton1Click:Connect(function()
    dropdown.Visible = not dropdown.Visible
    if dropdown.Visible then refreshPlayerList() end
end)

showInfoFor(player)

-- ============================================================
-- DRAG / SHOW-HIDE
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

local panelVisible = false
local function setPanel(v)
    panelVisible = v
    if v then
        panel.Visible = true
        panel.Size = UDim2.fromOffset(0, 0)
        TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(400, 460)}):Play()
    else
        local t = TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(0, 0)})
        t.Completed:Connect(function() if not panelVisible then panel.Visible = false end end)
        t:Play()
    end
end
floatBtn.MouseButton1Click:Connect(function() setPanel(not panelVisible) end)
closeBtn.MouseButton1Click:Connect(function() setPanel(false) end)
