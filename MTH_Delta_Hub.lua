-- MTH_Delta_Hub.lua | Real, working, in-executor module manager for Delta
-- Repo path: basm884/mth/main/MTH_Delta_Hub.lua
-- Load: loadstring(game:HttpGet("https://raw.githubusercontent.com/basm884/mth/main/MTH_Delta_Hub.lua"))()

local Players        = game:GetService("Players")
local UIS            = game:GetService("UserInputService")
local RunService     = game:GetService("RunService")
local TweenService   = game:GetService("TweenService")
local HttpService    = game:GetService("HttpService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================================
-- STORAGE
-- ============================================================
local SAVE_FILE = "MTH_Hub_Favorites.json"

local function loadFavorites()
    local ok, data = pcall(function()
        if readfile and isfile and isfile(SAVE_FILE) then
            return HttpService:JSONDecode(readfile(SAVE_FILE))
        end
        return {}
    end)
    return ok and data or {}
end

local function saveFavorites(favs)
    pcall(function()
        if writefile then
            writefile(SAVE_FILE, HttpService:JSONEncode(favs))
        end
    end)
end

local favorites = loadFavorites()

-- ============================================================
-- MODULE CATALOG
-- ============================================================
-- These are YOUR OWN verified modules. Replace the URL with your GitHub repo.
-- Each module is a Lua string that gets executed via loadstring when RUN pressed.
local CATALOG = {
    {
        name = "Speed Module",
        desc = "Sets WalkSpeed and JumpPower",
        category = "Movement",
        url = "https://raw.githubusercontent.com/basm884/mth/main/modules/Speed.lua",
    },
    {
        name = "Fly Module",
        desc = "Toggles fly mode",
        category = "Movement",
        url = "https://raw.githubusercontent.com/basm884/mth/main/modules/Fly.lua",
    },
    {
        name = "ESP Module",
        desc = "Highlights players",
        category = "Vision",
        url = "https://raw.githubusercontent.com/basm884/mth/main/modules/ESP.lua",
    },
}

local running = {}

local function runModule(entry)
    if running[entry.url] then
        warn("[MTH Hub] Already running: " .. entry.name)
        return false
    end
    running[entry.url] = true
    local ok, body = pcall(function()
        return game:HttpGet(entry.url, true)
    end)
    if not ok or not body then
        running[entry.url] = nil
        warn("[MTH Hub] Fetch failed: " .. entry.name)
        return false
    end
    local loadOk = pcall(function()
        local fn = loadstring(body)
        if fn then fn() end
    end)
    if not loadOk then
        running[entry.url] = nil
        warn("[MTH Hub] Load failed: " .. entry.name)
        return false
    end
    return true
end

local function stopModule(entry)
    running[entry.url] = nil
end

-- ============================================================
-- CLEAN PREVIOUS
-- ============================================================
for _, c in ipairs(playerGui:GetChildren()) do
    if c.Name == "MTHDeltaHub" then c:Destroy() end
end

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

-- ============================================================
-- THEME
-- ============================================================
local COLORS = {
    bg     = Color3.fromRGB(10, 10, 12),
    bar    = Color3.fromRGB(18, 18, 22),
    page   = Color3.fromRGB(14, 14, 18),
    row    = Color3.fromRGB(22, 22, 30),
    text   = Color3.fromRGB(230, 230, 245),
    muted  = Color3.fromRGB(150, 150, 170),
    accent = Color3.fromRGB(0, 220, 255),
    warn   = Color3.fromRGB(230, 160, 40),
    danger = Color3.fromRGB(200, 30, 50),
}

-- ============================================================
-- ROOT GUI
-- ============================================================
local gui = make("ScreenGui", {
    Name = "MTHDeltaHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 1004,
}, playerGui)

local floatBtn = make("TextButton", {
    Size = UDim2.fromOffset(60, 60),
    Position = UDim2.new(0, 18, 0.5, -30),
    BackgroundColor3 = COLORS.bg,
    Text = "MTH",
    TextColor3 = COLORS.accent,
    TextSize = 14,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = true,
    Active = true,
    ZIndex = 50,
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, floatBtn)
local floatStroke = make("UIStroke", {Color = COLORS.accent, Thickness = 2}, floatBtn)

RunService.Heartbeat:Connect(function()
    floatStroke.Color = Color3.fromHSV((tick() * 0.1) % 1, 1, 1)
end)

local panel = make("Frame", {
    Name = "Panel",
    Size = UDim2.fromOffset(500, 520),
    Position = UDim2.new(0.5, -250, 0.5, -260),
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
    Active = true,
    Visible = false,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 16)}, panel)

local rgbStroke = make("UIStroke", {Color = Color3.fromRGB(255, 0, 0), Thickness = 2, Transparency = 0.15}, panel)
RunService.Heartbeat:Connect(function()
    rgbStroke.Color = Color3.fromHSV((tick() * 0.08) % 1, 1, 1)
end)

local topBar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundColor3 = COLORS.bar,
    BorderSizePixel = 0,
    Active = true,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 16)}, topBar)

make("TextLabel", {
    Size = UDim2.fromOffset(300, 30),
    Position = UDim2.fromOffset(18, 8),
    BackgroundTransparency = 1,
    Text = "MTH | DELTA HUB",
    TextColor3 = COLORS.accent,
    TextSize = 16,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
}, topBar)

local closeBtn = make("TextButton", {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -44, 0, 7),
    BackgroundColor3 = COLORS.danger,
    Text = "×",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
    Active = true,
}, topBar)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, closeBtn)

local tabBar = make("Frame", {
    Size = UDim2.new(1, -24, 0, 34),
    Position = UDim2.fromOffset(12, 56),
    BackgroundColor3 = COLORS.bar,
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
    Size = UDim2.new(1, -24, 1, -160),
    Position = UDim2.fromOffset(12, 96),
    BackgroundTransparency = 1,
}, panel)

local pages, tabBtns = {}, {}

local function makePage(name)
    local p = make("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = COLORS.page,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = COLORS.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    make("UICorner", {CornerRadius = UDim.new(0, 10)}, p)
    make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, p)
    make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 8)}, p)
    pages[name] = p
    return p
end

local function showTab(name)
    for _, p in pairs(pages) do p.Visible = false end
    for _, b in ipairs(tabBtns) do
        b.BackgroundColor3 = COLORS.bar
        b.TextColor3 = COLORS.text
    end
    if pages[name] then pages[name].Visible = true end
    for _, b in ipairs(tabBtns) do
        if b.Name == name then
            b.BackgroundColor3 = COLORS.accent
            b.TextColor3 = Color3.new(0, 0, 0)
        end
    end
end

for _, name in ipairs({"HUB", "FAVORITES", "IMPORT"}) do
    local btn = make("TextButton", {
        Name = name,
        Size = UDim2.fromOffset(120, 26),
        BackgroundColor3 = COLORS.bar,
        Text = name,
        TextColor3 = COLORS.text,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        Active = true,
    }, tabBar)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, btn)
    btn.MouseButton1Click:Connect(function() showTab(name) end)
    table.insert(tabBtns, btn)
    makePage(name)
end

-- HUB page: list CATALOG
local hubPage = pages["HUB"]
for _, entry in ipairs(CATALOG) do
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 64),
        BackgroundColor3 = COLORS.row,
        BorderSizePixel = 0,
    }, hubPage)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
    make("TextLabel", {
        Size = UDim2.new(1, -140, 0, 20),
        Position = UDim2.fromOffset(10, 6),
        BackgroundTransparency = 1,
        Text = entry.name,
        TextColor3 = COLORS.text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    make("TextLabel", {
        Size = UDim2.new(1, -140, 0, 16),
        Position = UDim2.fromOffset(10, 26),
        BackgroundTransparency = 1,
        Text = entry.desc,
        TextColor3 = COLORS.muted,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local run = make("TextButton", {
        Size = UDim2.fromOffset(55, 26),
        Position = UDim2.new(1, -125, 0, 8),
        BackgroundColor3 = COLORS.accent,
        Text = "RUN",
        TextColor3 = Color3.new(0,0,0),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, run)
    run.MouseButton1Click:Connect(function() runModule(entry) end)

    local stop = make("TextButton", {
        Size = UDim2.fromOffset(55, 26),
        Position = UDim2.new(1, -65, 0, 8),
        BackgroundColor3 = COLORS.warn,
        Text = "STOP",
        TextColor3 = Color3.new(1,1,1),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, stop)
    stop.MouseButton1Click:Connect(function() stopModule(entry) end)

    local fav = make("TextButton", {
        Size = UDim2.fromOffset(28, 26),
        Position = UDim2.new(1, -34, 0, 8),
        BackgroundColor3 = COLORS.bar,
        Text = "★",
        TextColor3 = COLORS.accent,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, fav)
    fav.MouseButton1Click:Connect(function()
        table.insert(favorites, {name = entry.name, url = entry.url})
        saveFavorites(favorites)
    end)
end

-- FAVORITES page
local favPage = pages["FAVORITES"]
local function refreshFavs()
    for _, c in ipairs(favPage:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    for i, f in ipairs(favorites) do
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 40),
            BackgroundColor3 = COLORS.row,
            BorderSizePixel = 0,
        }, favPage)
        make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
        make("TextLabel", {
            Size = UDim2.new(1, -100, 1, 0),
            Position = UDim2.fromOffset(10, 0),
            BackgroundTransparency = 1,
            Text = f.name,
            TextColor3 = COLORS.text,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local run = make("TextButton", {
            Size = UDim2.fromOffset(55, 26),
            Position = UDim2.new(1, -90, 0.5, -13),
            BackgroundColor3 = COLORS.accent,
            Text = "RUN",
            TextColor3 = Color3.new(0,0,0),
            TextSize = 11,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = true,
        }, row)
        make("UICorner", {CornerRadius = UDim.new(0, 6)}, run)
        run.MouseButton1Click:Connect(function()
            runModule({name = f.name, url = f.url})
        end)
        local del = make("TextButton", {
            Size = UDim2.fromOffset(26, 26),
            Position = UDim2.new(1, -30, 0.5, -13),
            BackgroundColor3 = COLORS.danger,
            Text = "×",
            TextColor3 = Color3.new(1,1,1),
            TextSize = 13,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = true,
        }, row)
        make("UICorner", {CornerRadius = UDim.new(0, 6)}, del)
        del.MouseButton1Click:Connect(function()
            table.remove(favorites, i)
            saveFavorites(favorites)
            refreshFavs()
        end)
    end
end
refreshFavs()

-- IMPORT page
local importPage = pages["IMPORT"]
local importInput = make("TextBox", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = COLORS.row,
    Text = "",
    PlaceholderText = "https://raw.githubusercontent.com/...",
    PlaceholderColor3 = COLORS.muted,
    TextColor3 = COLORS.text,
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
}, importPage)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, importInput)

local importName = make("TextBox", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = COLORS.row,
    Text = "",
    PlaceholderText = "Module name",
    PlaceholderColor3 = COLORS.muted,
    TextColor3 = COLORS.text,
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, importPage)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, importName)

local importBtn = make("TextButton", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundColor3 = COLORS.accent,
    Text = "IMPORT",
    TextColor3 = Color3.new(0,0,0),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
}, importPage)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, importBtn)
importBtn.MouseButton1Click:Connect(function()
    local url = importInput.Text
    local name = importName.Text
    if url == "" or name == "" then return end
    local host = url:match("^https://([^/]+)/")
    if host ~= "raw.githubusercontent.com" and host ~= "github.com" then
        warn("[MTH Hub] URL must be raw.githubusercontent.com or github.com")
        return
    end
    local ok, body = pcall(function() return game:HttpGet(url, true) end)
    if not ok then
        warn("[MTH Hub] Fetch failed")
        return
    end
    table.insert(favorites, {name = name, url = url})
    saveFavorites(favorites)
    refreshFavs()
    showTab("FAVORITES")
end)

-- Drag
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

local panelOpen = false
local function setOpen(v)
    panelOpen = v
    if v then
        panel.Visible = true
        panel.Size = UDim2.fromOffset(0, 0)
        TweenService:Create(panel, TweenInfo.new(0.25), {Size = UDim2.fromOffset(500, 520)}):Play()
    else
        local t = TweenService:Create(panel, TweenInfo.new(0.2), {Size = UDim2.fromOffset(0, 0)})
        t.Completed:Connect(function() if not panelOpen then panel.Visible = false end end)
        t:Play()
    end
end

floatBtn.MouseButton1Click:Connect(function() setOpen(not panelOpen) end)
closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)

showTab("HUB")
setOpen(true)