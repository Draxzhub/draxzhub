-- ╔══════════════════════════════════════════════════╗
-- ║     CYBERPUNK HUB - PICKAXE SIMULATOR EDITION   ║
-- ║         Auto Farm + Teleport Khusus             ║
-- ║              by Delta Executor                  ║
-- ╚══════════════════════════════════════════════════╝

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")

local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- ══════════════════════════════════════
--           VARIABEL
-- ══════════════════════════════════════
local AutoFarmEnabled = false
local AutoSellEnabled = false
local FlyEnabled = false
local FlySpeed = 60
local WalkSpeedEnabled = false
local WalkSpeedValue = 50
local DefaultWalkSpeed = 16
local InfiniteJumpEnabled = false
local AntiAFKEnabled = false
local BodyVelocity, BodyGyro = nil, nil
local isMinimized = false
local CurrentTab = "FARM"

-- ══════════════════════════════════════
--               GUI
-- ══════════════════════════════════════
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PickaxeHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = Player.PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 340, 0, 480)
MainFrame.Position = UDim2.new(0.5, -170, 0.5, -240)
MainFrame.BackgroundColor3 = Color3.fromRGB(4, 4, 14)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

-- Border glow
local Border = Instance.new("Frame")
Border.Size = UDim2.new(1, 4, 1, 4)
Border.Position = UDim2.new(0, -2, 0, -2)
Border.BackgroundColor3 = Color3.fromRGB(255, 170, 0)
Border.BorderSizePixel = 0
Border.ZIndex = 0
Border.Parent = MainFrame
Instance.new("UICorner", Border).CornerRadius = UDim.new(0, 16)

local BgGrad = Instance.new("UIGradient")
BgGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(6, 6, 22)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 4, 14)),
})
BgGrad.Rotation = 135
BgGrad.Parent = MainFrame

-- Scanline
local ScanLine = Instance.new("Frame")
ScanLine.Size = UDim2.new(1, 0, 0, 1)
ScanLine.BackgroundColor3 = Color3.fromRGB(255, 170, 0)
ScanLine.BackgroundTransparency = 0.88
ScanLine.BorderSizePixel = 0
ScanLine.ZIndex = 5
ScanLine.Parent = MainFrame

-- TITLE BAR
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 55)
TitleBar.BackgroundColor3 = Color3.fromRGB(15, 10, 0)
TitleBar.BorderSizePixel = 0
TitleBar.ZIndex = 2
TitleBar.Parent = MainFrame

local TitleGrad = Instance.new("UIGradient")
TitleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 18, 0)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 6, 0)),
})
TitleGrad.Rotation = 90
TitleGrad.Parent = TitleBar

local TitleLine = Instance.new("Frame")
TitleLine.Size = UDim2.new(1, 0, 0, 2)
TitleLine.Position = UDim2.new(0, 0, 1, -2)
TitleLine.BackgroundColor3 = Color3.fromRGB(255, 170, 0)
TitleLine.BorderSizePixel = 0
TitleLine.ZIndex = 3
TitleLine.Parent = TitleBar

local TitleIcon = Instance.new("TextLabel")
TitleIcon.Size = UDim2.new(0, 36, 0, 36)
TitleIcon.Position = UDim2.new(0, 10, 0, 9)
TitleIcon.BackgroundTransparency = 1
TitleIcon.Text = "⛏️"
TitleIcon.TextSize = 26
TitleIcon.Font = Enum.Font.GothamBold
TitleIcon.ZIndex = 3
TitleIcon.Parent = TitleBar

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(0, 190, 0, 28)
TitleText.Position = UDim2.new(0, 50, 0, 5)
TitleText.BackgroundTransparency = 1
TitleText.Text = "PICKAXE SIM HUB"
TitleText.TextColor3 = Color3.fromRGB(255, 180, 0)
TitleText.TextSize = 15
TitleText.Font = Enum.Font.GothamBold
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.ZIndex = 3
TitleText.Parent = TitleBar

local SubText = Instance.new("TextLabel")
SubText.Size = UDim2.new(0, 190, 0, 16)
SubText.Position = UDim2.new(0, 51, 0, 30)
SubText.BackgroundTransparency = 1
SubText.Text = "Delta Executor | by 6 7 Games"
SubText.TextColor3 = Color3.fromRGB(160, 110, 0)
SubText.TextSize = 10
SubText.Font = Enum.Font.Gotham
SubText.TextXAlignment = Enum.TextXAlignment.Left
SubText.ZIndex = 3
SubText.Parent = TitleBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -66, 0, 13)
MinBtn.BackgroundColor3 = Color3.fromRGB(40, 25, 0)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(255, 180, 0)
MinBtn.TextSize = 13
MinBtn.Font = Enum.Font.GothamBold
MinBtn.BorderSizePixel = 0
MinBtn.ZIndex = 4
MinBtn.Parent = TitleBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -33, 0, 13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60, 0, 10)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 60, 80)
CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0
CloseBtn.ZIndex = 4
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- TAB BAR
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, 0, 0, 36)
TabBar.Position = UDim2.new(0, 0, 0, 55)
TabBar.BackgroundColor3 = Color3.fromRGB(3, 3, 12)
TabBar.BorderSizePixel = 0
TabBar.ZIndex = 2
TabBar.Parent = MainFrame

local TabLine = Instance.new("Frame")
TabLine.Size = UDim2.new(1, 0, 0, 1)
TabLine.Position = UDim2.new(0, 0, 1, -1)
TabLine.BackgroundColor3 = Color3.fromRGB(80, 50, 0)
TabLine.BorderSizePixel = 0
TabLine.ZIndex = 3
TabLine.Parent = TabBar

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabLayout.Padding = UDim.new(0, 5)
TabLayout.Parent = TabBar

-- Content frames
local function MakeFrame()
    local cf = Instance.new("ScrollingFrame")
    cf.Size = UDim2.new(1, 0, 1, -95)
    cf.Position = UDim2.new(0, 0, 0, 93)
    cf.BackgroundTransparency = 1
    cf.BorderSizePixel = 0
    cf.ScrollBarThickness = 3
    cf.ScrollBarImageColor3 = Color3.fromRGB(255, 170, 0)
    cf.CanvasSize = UDim2.new(0, 0, 0, 600)
    cf.ZIndex = 2
    cf.Visible = false
    cf.Parent = MainFrame

    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 8)
    l.HorizontalAlignment = Enum.HorizontalAlignment.Center
    l.Parent = cf

    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 10)
    p.PaddingLeft = UDim.new(0, 12)
    p.PaddingRight = UDim.new(0, 12)
    p.PaddingBottom = UDim.new(0, 16)
    p.Parent = cf

    return cf
end

local Frames = {
    FARM     = MakeFrame(),
    TELEPORT = MakeFrame(),
    PLAYER   = MakeFrame(),
}
Frames.FARM.Visible = true

-- Tab buttons
local TabBtns = {}
local tabDefs = {
    {name="FARM",     icon="⛏️"},
    {name="TELEPORT", icon="🗺️"},
    {name="PLAYER",   icon="⚡"},
}

local GOLD = Color3.fromRGB(255, 180, 0)
local GOLD_DIM = Color3.fromRGB(70, 45, 0)

local function SetTab(name)
    CurrentTab = name
    for _, d in ipairs(tabDefs) do
        local b = TabBtns[d.name]
        local active = d.name == name
        TweenService:Create(b, TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(50, 30, 0) or Color3.fromRGB(3, 3, 12),
            TextColor3 = active and GOLD or Color3.fromRGB(80, 60, 20),
        }):Play()
        Frames[d.name].Visible = active
    end
end

for _, d in ipairs(tabDefs) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 96, 0, 28)
    b.BackgroundColor3 = Color3.fromRGB(3, 3, 12)
    b.Text = d.icon .. " " .. d.name
    b.TextColor3 = Color3.fromRGB(80, 60, 20)
    b.TextSize = 10
    b.Font = Enum.Font.GothamBold
    b.BorderSizePixel = 0
    b.ZIndex = 4
    b.Parent = TabBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    TabBtns[d.name] = b
    b.MouseButton1Click:Connect(function() SetTab(d.name) end)
end
SetTab("FARM")

-- ══════════════════════════════════════
--          HELPERS
-- ══════════════════════════════════════
local function Section(parent, title)
    local sf = Instance.new("Frame")
    sf.Size = UDim2.new(1, 0, 0, 26)
    sf.BackgroundTransparency = 1
    sf.Parent = parent

    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Position = UDim2.new(0, 0, 0.5, 0)
    line.BackgroundColor3 = Color3.fromRGB(60, 40, 0)
    line.BorderSizePixel = 0
    line.Parent = sf

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 140, 1, 0)
    lbl.Position = UDim2.new(0.5, -70, 0, 0)
    lbl.BackgroundColor3 = Color3.fromRGB(4, 4, 14)
    lbl.Text = "[ " .. title .. " ]"
    lbl.TextColor3 = Color3.fromRGB(200, 140, 0)
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamBold
    lbl.BorderSizePixel = 0
    lbl.ZIndex = 3
    lbl.Parent = sf
end

local function Toggle(parent, text, color, callback)
    color = color or GOLD
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 46)
    frame.BackgroundColor3 = Color3.fromRGB(8, 8, 20)
    frame.BorderSizePixel = 0
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 0.6, 0)
    bar.Position = UDim2.new(0, 0, 0.2, 0)
    bar.BackgroundColor3 = color
    bar.BorderSizePixel = 0
    bar.Parent = frame
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.58, 0, 1, 0)
    lbl.Position = UDim2.new(0, 13, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(210, 210, 210)
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local state = false
    local swBg = Instance.new("Frame")
    swBg.Size = UDim2.new(0, 46, 0, 24)
    swBg.Position = UDim2.new(1, -56, 0.5, -12)
    swBg.BackgroundColor3 = Color3.fromRGB(25, 20, 5)
    swBg.BorderSizePixel = 0
    swBg.Parent = frame
    Instance.new("UICorner", swBg).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = UDim2.new(0, 3, 0.5, -9)
    knob.BackgroundColor3 = Color3.fromRGB(80, 70, 30)
    knob.BorderSizePixel = 0
    knob.Parent = swBg
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local statusL = Instance.new("TextLabel")
    statusL.Size = UDim2.new(0, 46, 0, 12)
    statusL.Position = UDim2.new(1, -56, 0, 4)
    statusL.BackgroundTransparency = 1
    statusL.Text = "OFF"
    statusL.TextColor3 = Color3.fromRGB(80, 70, 30)
    statusL.TextSize = 9
    statusL.Font = Enum.Font.GothamBold
    statusL.Parent = frame

    local click = Instance.new("TextButton")
    click.Size = UDim2.new(1, 0, 1, 0)
    click.BackgroundTransparency = 1
    click.Text = ""
    click.Parent = frame

    local tw = TweenInfo.new(0.18, Enum.EasingStyle.Quad)
    click.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(swBg, tw, {
            BackgroundColor3 = state and Color3.fromRGB(60, 40, 0) or Color3.fromRGB(25, 20, 5)
        }):Play()
        TweenService:Create(knob, tw, {
            Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
            BackgroundColor3 = state and color or Color3.fromRGB(80, 70, 30)
        }):Play()
        statusL.Text = state and "ON" or "OFF"
        statusL.TextColor3 = state and color or Color3.fromRGB(80, 70, 30)
        if callback then callback(state) end
    end)
end

local function Btn(parent, text, color, callback)
    color = color or GOLD
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 42)
    btn.BackgroundColor3 = Color3.fromRGB(20, 12, 0)
    btn.Text = text
    btn.TextColor3 = color
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Transparency = 0.6
    stroke.Thickness = 1
    stroke.Parent = btn

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(60, 35, 0)}):Play()
        task.wait(0.12)
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(20, 12, 0)}):Play()
        if callback then callback() end
    end)
end

local function InfoBox(parent, text)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 38)
    f.BackgroundColor3 = Color3.fromRGB(15, 10, 0)
    f.BorderSizePixel = 0
    f.Parent = parent
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -10, 1, 0)
    l.Position = UDim2.new(0, 5, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(160, 110, 0)
    l.TextSize = 10
    l.Font = Enum.Font.Gotham
    l.TextWrapped = true
    l.Parent = f
end

-- ══════════════════════════════════════
--       TAB 1: FARM ⛏️
-- ══════════════════════════════════════
local FF = Frames.FARM

Section(FF, "AUTO MINE")

Toggle(FF, "⛏️  Auto Mine Batu/Ore", GOLD, function(s)
    AutoFarmEnabled = s
end)

InfoBox(FF, "💡 Karakter otomatis bergerak ke batu/ore\nterdekat dan memukul untuk mining")

Section(FF, "AUTO SELL")

Toggle(FF, "💰  Auto Sell (Jual Otomatis)", Color3.fromRGB(0, 220, 100), function(s)
    AutoSellEnabled = s
end)

InfoBox(FF, "💡 Otomatis teleport ke Sell Area lalu\nkembali ke area mine setiap 30 detik")

Section(FF, "SPEED MINE")

Toggle(FF, "⚡  Walk Speed Boost", Color3.fromRGB(100, 200, 255), function(s)
    WalkSpeedEnabled = s
    Humanoid.WalkSpeed = s and WalkSpeedValue or DefaultWalkSpeed
end)

-- Speed slider
local sliderFrame = Instance.new("Frame")
sliderFrame.Size = UDim2.new(1, 0, 0, 52)
sliderFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 20)
sliderFrame.BorderSizePixel = 0
sliderFrame.Parent = FF
Instance.new("UICorner", sliderFrame).CornerRadius = UDim.new(0, 10)

local sLbl = Instance.new("TextLabel")
sLbl.Size = UDim2.new(0.6, 0, 0, 22)
sLbl.Position = UDim2.new(0, 13, 0, 5)
sLbl.BackgroundTransparency = 1
sLbl.Text = "Mine Speed"
sLbl.TextColor3 = Color3.fromRGB(210, 210, 210)
sLbl.TextSize = 12
sLbl.Font = Enum.Font.Gotham
sLbl.TextXAlignment = Enum.TextXAlignment.Left
sLbl.Parent = sliderFrame

local sVal = Instance.new("TextLabel")
sVal.Size = UDim2.new(0.35, 0, 0, 22)
sVal.Position = UDim2.new(0.65, 0, 0, 5)
sVal.BackgroundTransparency = 1
sVal.Text = "50"
sVal.TextColor3 = Color3.fromRGB(255, 180, 0)
sVal.TextSize = 13
sVal.Font = Enum.Font.GothamBold
sVal.TextXAlignment = Enum.TextXAlignment.Right
sVal.Parent = sliderFrame

local sTrack = Instance.new("Frame")
sTrack.Size = UDim2.new(1, -26, 0, 5)
sTrack.Position = UDim2.new(0, 13, 0, 36)
sTrack.BackgroundColor3 = Color3.fromRGB(20, 15, 5)
sTrack.BorderSizePixel = 0
sTrack.Parent = sliderFrame
Instance.new("UICorner", sTrack).CornerRadius = UDim.new(1, 0)

local sFill = Instance.new("Frame")
sFill.Size = UDim2.new(0.21, 0, 1, 0)
sFill.BackgroundColor3 = GOLD
sFill.BorderSizePixel = 0
sFill.Parent = sTrack
Instance.new("UICorner", sFill).CornerRadius = UDim.new(1, 0)

local sKnob = Instance.new("Frame")
sKnob.Size = UDim2.new(0, 13, 0, 13)
sKnob.Position = UDim2.new(0.21, -6, 0.5, -6)
sKnob.BackgroundColor3 = GOLD
sKnob.BorderSizePixel = 0
sKnob.ZIndex = 3
sKnob.Parent = sTrack
Instance.new("UICorner", sKnob).CornerRadius = UDim.new(1, 0)

local sDragging = false
local sDragRef
local sCA = Instance.new("TextButton")
sCA.Size = UDim2.new(1, 0, 0, 22)
sCA.Position = UDim2.new(0, 0, 0.5, -11)
sCA.BackgroundTransparency = 1
sCA.Text = ""
sCA.ZIndex = 4
sCA.Parent = sTrack

sCA.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        sDragging = true
        sDragRef = inp
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if sDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local r = math.clamp((inp.Position.X - sTrack.AbsolutePosition.X) / sTrack.AbsoluteSize.X, 0, 1)
        local v = math.floor(16 + (300 - 16) * r)
        WalkSpeedValue = v
        sVal.Text = tostring(v)
        sFill.Size = UDim2.new(r, 0, 1, 0)
        sKnob.Position = UDim2.new(r, -6, 0.5, -6)
        if WalkSpeedEnabled then Humanoid.WalkSpeed = v end
    end
end)
UserInputService.InputEnded:Connect(function(inp)
    if inp == sDragRef then sDragging = false end
end)

-- ══════════════════════════════════════
--       TAB 2: TELEPORT 🗺️
-- ══════════════════════════════════════
local TF = Frames.TELEPORT

Section(TF, "AREA MINING")

Btn(TF, "⛏️  Teleport ke Mining Area", GOLD, function()
    -- Mining area biasanya di tengah/dekat spawn
    -- Cari objek mine/rock/ore di workspace
    local targets = {"MineArea", "Mine", "MiningZone", "Rock", "Stone", "Ore"}
    for _, name in ipairs(targets) do
        local found = workspace:FindFirstChild(name, true)
        if found and found:IsA("BasePart") then
            RootPart.CFrame = found.CFrame + Vector3.new(0, 5, 0)
            return
        end
    end
    -- Fallback ke spawn
    local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation")
    RootPart.CFrame = spawn and spawn.CFrame + Vector3.new(0, 5, 0) or CFrame.new(0, 10, 0)
end)

Btn(TF, "💰  Teleport ke Sell Area", Color3.fromRGB(0, 220, 100), function()
    local targets = {"SellArea", "Sell", "Shop", "Store", "Merchant", "Vendor", "SellZone"}
    for _, name in ipairs(targets) do
        local found = workspace:FindFirstChild(name, true)
        if found and found:IsA("BasePart") then
            RootPart.CFrame = found.CFrame + Vector3.new(0, 5, 0)
            return
        end
    end
    -- Coba cari TextLabel bertuliskan Sell
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("TextLabel") and obj.Text:lower():find("sell") then
            local part = obj:FindFirstAncestorWhichIsA("BasePart")
            if part then
                RootPart.CFrame = part.CFrame + Vector3.new(0, 5, 0)
                return
            end
        end
    end
end)

Btn(TF, "🛒  Teleport ke Shop/Upgrade", Color3.fromRGB(100, 180, 255), function()
    local targets = {"ShopArea", "UpgradeArea", "Upgrade", "Shop", "PickaxeShop"}
    for _, name in ipairs(targets) do
        local found = workspace:FindFirstChild(name, true)
        if found and found:IsA("BasePart") then
            RootPart.CFrame = found.CFrame + Vector3.new(0, 5, 0)
            return
        end
    end
end)

Btn(TF, "🥚  Teleport ke Pet Area", Color3.fromRGB(255, 120, 200), function()
    local targets = {"PetArea", "HatchArea", "Hatch", "PetShop", "EggArea"}
    for _, name in ipairs(targets) do
        local found = workspace:FindFirstChild(name, true)
        if found and found:IsA("BasePart") then
            RootPart.CFrame = found.CFrame + Vector3.new(0, 5, 0)
            return
        end
    end
end)

Btn(TF, "🏠  Teleport ke Spawn", Color3.fromRGB(200, 200, 200), function()
    local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation")
    RootPart.CFrame = spawn and spawn.CFrame + Vector3.new(0, 5, 0) or CFrame.new(0, 10, 0)
end)

Section(TF, "SCAN AREA")

Btn(TF, "🔍  Scan & Print Semua Area", Color3.fromRGB(255, 200, 100), function()
    print("=== SCAN WORKSPACE PICKAXE SIM ===")
    local keywords = {"area","zone","shop","sell","mine","hatch","pet","upgrade","spawn","hub"}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local n = obj.Name:lower()
            for _, kw in ipairs(keywords) do
                if n:find(kw) then
                    print("📍 " .. obj.Name .. " | " .. obj.ClassName)
                    break
                end
            end
        end
    end
    print("=== SELESAI - Lihat di Output Delta ===")
end)

InfoBox(TF, "💡 Klik 'Scan Area' lalu lihat Output Delta\nuntuk cari nama area yang tepat di map ini")

-- ══════════════════════════════════════
--       TAB 3: PLAYER ⚡
-- ══════════════════════════════════════
local PF = Frames.PLAYER

Section(PF, "MOVEMENT")

Toggle(PF, "🚀  Fly Mode", Color3.fromRGB(100, 180, 255), function(s)
    FlyEnabled = s
    if s then
        if BodyVelocity then BodyVelocity:Destroy() end
        if BodyGyro then BodyGyro:Destroy() end
        BodyVelocity = Instance.new("BodyVelocity")
        BodyVelocity.Velocity = Vector3.zero
        BodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        BodyVelocity.Parent = RootPart
        BodyGyro = Instance.new("BodyGyro")
        BodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        BodyGyro.D = 100
        BodyGyro.Parent = RootPart
        Humanoid.PlatformStand = true
    else
        if BodyVelocity then BodyVelocity:Destroy() BodyVelocity = nil end
        if BodyGyro then BodyGyro:Destroy() BodyGyro = nil end
        Humanoid.PlatformStand = false
    end
end)

Toggle(PF, "🌀  Infinite Jump", Color3.fromRGB(200, 100, 255), function(s)
    InfiniteJumpEnabled = s
end)

Toggle(PF, "😴  Anti AFK", Color3.fromRGB(255, 210, 0), function(s)
    AntiAFKEnabled = s
end)

Section(PF, "LAINNYA")

Btn(PF, "🔄  Rejoin Server", Color3.fromRGB(0, 200, 255), function()
    TeleportService:Teleport(game.PlaceId, Player)
end)

Btn(PF, "☀️  Fullbright (Map Terang)", Color3.fromRGB(255, 230, 100), function()
    local l = game:GetService("Lighting")
    l.Brightness = l.Brightness == 10 and 1 or 10
end)

Btn(PF, "💀  Reset Character", Color3.fromRGB(255, 80, 80), function()
    Humanoid.Health = 0
end)

-- ══════════════════════════════════════
--       AUTO MINE LOOP
-- ══════════════════════════════════════
-- Keyword khusus Pickaxe Simulator
local mineKeywords = {
    "rock", "stone", "ore", "block", "gem",
    "diamond", "gold", "silver", "coal",
    "emerald", "ruby", "crystal", "chest",
    "sakura", "jungle", "desert", "frost",
    "heaven", "candy", "lava"
}

task.spawn(function()
    while true do
        task.wait(0.3)
        if AutoFarmEnabled and Character and RootPart then
            local nearest = nil
            local nearestDist = math.huge

            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") then
                    local n = obj.Name:lower()
                    for _, kw in ipairs(mineKeywords) do
                        if n:find(kw) then
                            local dist = (obj.Position - RootPart.Position).Magnitude
                            if dist < nearestDist then
                                nearestDist = dist
                                nearest = obj
                            end
                            break
                        end
                    end
                end
            end

            if nearest and nearestDist > 3 then
                RootPart.CFrame = CFrame.new(nearest.Position + Vector3.new(0, 3, 0))
            end
        end
    end
end)

-- ══════════════════════════════════════
--       AUTO SELL LOOP (tiap 30 detik)
-- ══════════════════════════════════════
task.spawn(function()
    while true do
        task.wait(30)
        if AutoSellEnabled then
            -- Cari sell area
            local sellTargets = {"SellArea","Sell","SellZone","Vendor"}
            for _, name in ipairs(sellTargets) do
                local found = workspace:FindFirstChild(name, true)
                if found and found:IsA("BasePart") then
                    local savedPos = RootPart.CFrame
                    RootPart.CFrame = found.CFrame + Vector3.new(0, 4, 0)
                    task.wait(2) -- tunggu sell proses
                    RootPart.CFrame = savedPos
                    break
                end
            end
        end
    end
end)

-- FLY LOOP
RunService.RenderStepped:Connect(function()
    if FlyEnabled and BodyVelocity and BodyGyro then
        local cam = workspace.CurrentCamera
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end
        local mv = Humanoid.MoveDirection
        if mv.Magnitude > 0 then dir += Vector3.new(mv.X, 0, mv.Z) end
        if dir.Magnitude > 0 then dir = dir.Unit end
        BodyVelocity.Velocity = dir * FlySpeed
        BodyGyro.CFrame = cam.CFrame
    end
end)

-- INFINITE JUMP
UserInputService.JumpRequest:Connect(function()
    if InfiniteJumpEnabled then
        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ANTI AFK
task.spawn(function()
    while true do
        task.wait(55)
        if AntiAFKEnabled then
            pcall(function()
                Humanoid.Jump = true
                task.wait(0.1)
                Humanoid.Jump = false
            end)
        end
    end
end)

-- MINIMIZE & CLOSE
MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    local tw = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(MainFrame, tw, {
        Size = isMinimized and UDim2.new(0, 340, 0, 55) or UDim2.new(0, 340, 0, 480)
    }):Play()
    MinBtn.Text = isMinimized and "▢" or "—"
end)

CloseBtn.MouseButton1Click:Connect(function()
    TweenService:Create(MainFrame, TweenInfo.new(0.25), {Size = UDim2.new(0,0,0,0)}):Play()
    task.wait(0.3)
    if BodyVelocity then BodyVelocity:Destroy() end
    if BodyGyro then BodyGyro:Destroy() end
    Humanoid.PlatformStand = false
    Humanoid.WalkSpeed = DefaultWalkSpeed
    ScreenGui:Destroy()
end)

-- DRAG
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
TitleBar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = inp.Position
        startPos = MainFrame.Position
        inp.Changed:Connect(function()
            if inp.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
TitleBar.InputChanged:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
        dragInput = inp
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if inp == dragInput and dragging then
        local d = inp.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+d.X, startPos.Y.Scale, startPos.Y.Offset+d.Y)
    end
end)

-- SCANLINE ANIMASI
task.spawn(function()
    while ScreenGui.Parent do
        for i = 0, 1, 0.005 do
            if not ScreenGui.Parent then break end
            ScanLine.Position = UDim2.new(0, 0, i, 0)
            task.wait(0.016)
        end
    end
end)

-- RESPAWN
Player.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = newChar:WaitForChild("Humanoid")
    RootPart = newChar:WaitForChild("HumanoidRootPart")
    FlyEnabled = false
    BodyVelocity = nil
    BodyGyro = nil
end)

print("✅ Pickaxe Simulator Hub loaded!")
print("⛏️ Auto Mine | 💰 Auto Sell | 🗺️ Teleport | ⚡ Player")
