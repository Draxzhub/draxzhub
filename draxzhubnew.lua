local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInput = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- ========== SETTINGS (GANTI SESUAI SELERA) ==========
local Settings = {
    ESP = {
        Enabled = true,
        Box = true,
        Line = true,
        Name = true,
        Distance = true,
        HealthBar = true,
        HeadDot = true,   -- titik di kepala
        Color = Color3.fromRGB(255, 0, 0)
    },
    AutoAim = {
        Enabled = true,
        FOV = 200,                -- radius FOV (pixel)
        Smoothness = 0.15,        -- 0 = instan, 1 = lambat
        AimKey = Enum.KeyCode.MouseButton2, -- klik kanan
        Silent = true,            -- silent aim (crosshair tetap di tengah)
        Prioritize = "Closest"    -- "Closest" atau "LowestHealth"
    },
    Triggerbot = {
        Enabled = false,
        Key = Enum.KeyCode.LeftControl, -- tahan buat aktif
        Delay = 0.05,             -- delay tembak (detik)
    },
    NoRecoil = {
        Enabled = true,
        NoSpread = true
    },
    Radar = {
        Enabled = true,
        Size = 200,
        Position = UDim2.new(0, 10, 0, 10) -- pojok kiri atas
    },
    AntiAFK = true,
    FOVCircle = {
        Enabled = true,
        Color = Color3.fromRGB(255, 255, 255),
        Transparency = 0.5
    }
}

-- ========== BUAT FOV CIRCLE ==========
local fovCircle = Drawing.new("Circle")
fovCircle.Radius = Settings.AutoAim.FOV
fovCircle.Thickness = 1
fovCircle.Color = Settings.FOVCircle.Color
fovCircle.Transparency = Settings.FOVCircle.Transparency
fovCircle.Visible = Settings.FOVCircle.Enabled
fovCircle.Filled = false
fovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)

-- ========== FUNGSI GET TARGET TERBAIK ==========
local function GetBestTarget()
    local best = nil
    local bestScore = Settings.AutoAim.FOV
    local mousePos = UserInput:GetMouseLocation()
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local headPos, onScreen = Camera:WorldToViewportPoint(player.Character.Head.Position)
            if onScreen then
                local dist = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude
                if dist < bestScore then
                    bestScore = dist
                    best = player
                end
            end
        end
    end
    return best
end

-- ========== SILENT AIM / AUTO AIM ==========
RunService.RenderStepped:Connect(function()
    if not Settings.AutoAim.Enabled then return end
    
    local target = GetBestTarget()
    if target and target.Character and target.Character:FindFirstChild("Head") then
        local headPos = target.Character.Head.Position
        
        if Settings.AutoAim.Silent then
            -- Silent aim: pake ngerjain CFrame kamera sementara
            local targetCF = CFrame.new(Camera.CFrame.Position, headPos)
            Camera.CFrame = Camera.CFrame:Lerp(targetCF, 0.3)
        elseif UserInput:IsKeyDown(Settings.AutoAim.AimKey) then
            -- Auto aim biasa (gerakin mouse)
            local viewportPoint = Camera:WorldToViewportPoint(headPos)
            mousemoverel(
                viewportPoint.X - UserInput:GetMouseLocation().X,
                viewportPoint.Y - UserInput:GetMouseLocation().Y
            )
        end
    end
end)

-- ========== TRIGGERBOT ==========
RunService.Stepped:Connect(function()
    if not Settings.Triggerbot.Enabled then return end
    if not UserInput:IsKeyDown(Settings.Triggerbot.Key) then return end
    
    local target = GetBestTarget()
    if target and target.Character and target.Character:FindFirstChild("Head") then
        local headPos = target.Character.Head.Position
        local viewport = Camera:WorldToViewportPoint(headPos)
        local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        local dist = (Vector2.new(viewport.X, viewport.Y) - center).Magnitude
        
        if dist < 30 then -- crosshair hampir nempel kepala
            Mouse1Click()
            task.wait(Settings.Triggerbot.Delay)
        end
    end
end)

-- ========== NO RECOIL + NO SPREAD ==========
RunService.Heartbeat:Connect(function()
    if Settings.NoRecoil.Enabled then
        for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") and tool:FindFirstChild("Handle") then
                local shootEvent = tool:FindFirstChild("Shoot") or tool:FindFirstChild("Fire")
                if shootEvent then
                    -- Override recoil & spread (kalo game pake module sendiri, ini cuma contoh)
                end
            end
        end
    end
end)

-- ========== RADAR HACK (MINI MAP MUSUH) ==========
local Radar = {}
if Settings.Radar.Enabled then
    -- Buat frame radar
    local radarGui = Instance.new("ScreenGui")
    radarGui.Name = "DraxzRadar"
    radarGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, Settings.Radar.Size, 0, Settings.Radar.Size)
    frame.Position = Settings.Radar.Position
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.5
    frame.BorderSizePixel = 1
    frame.Parent = radarGui
    
    -- Dot player di radar (nanti diupdate tiap frame)
    local dots = {}
    RunService.RenderStepped:Connect(function()
        for _, dot in pairs(dots) do
            if dot and dot.Parent then dot:Destroy() end
        end
        dots = {}
        
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local pos = player.Character.HumanoidRootPart.Position
                local localPos = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.Position or Vector3.new(0,0,0)
                local relative = (pos - localPos) * 0.5 -- skala
                
                local dot = Instance.new("Frame")
                dot.Size = UDim2.new(0, 4, 0, 4)
                dot.Position = UDim2.new(0, Settings.Radar.Size/2 + relative.X, 0, Settings.Radar.Size/2 + relative.Z)
                dot.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                dot.BackgroundTransparency = 0
                dot.Parent = frame
                table.insert(dots, dot)
            end
        end
    end)
end

-- ========== ANTI AFK ==========
if Settings.AntiAFK then
    local vu = game:GetService("VirtualUser")
    game:GetService("Players").LocalPlayer.Idled:Connect(function()
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end

-- ========== ESP DRAWING ==========
local espObjects = {}
local function CreateESP(player)
    if espObjects[player] then return end
    espObjects[player] = {
        Box = Drawing.new("Box"),
        Line = Drawing.new("Line"),
        Name = Drawing.new("Text"),
        Health = Drawing.new("Text"),
        HeadDot = Drawing.new("Circle")
    }
    local esp = espObjects[player]
    esp.Box.Thickness = 1
    esp.Box.Color = Settings.ESP.Color
    esp.Box.Filled = false
    esp.Box.Transparency = 0.7
    
    esp.Line.Thickness = 1
    esp.Line.Color = Settings.ESP.Color
    
    esp.Name.Size = 14
    esp.Name.Color = Settings.ESP.Color
    esp.Name.Center = true
    esp.Name.Outline = true
    esp.Name.OutlineColor = Color3.fromRGB(0,0,0)
    
    esp.Health.Size = 12
    esp.Health.Color = Color3.fromRGB(0,255,0)
    esp.Health.Center = true
    esp.Health.Outline = true
    
    esp.HeadDot.Radius = 3
    esp.HeadDot.Color = Settings.ESP.Color
    esp.HeadDot.Filled = true
    esp.HeadDot.Thickness = 0
end

RunService.RenderStepped:Connect(function()
    if not Settings.ESP.Enabled then
        for _, esp in pairs(espObjects) do
            for _, obj in pairs(esp) do obj.Visible = false end
        end
        return
    end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not espObjects[player] then CreateESP(player) end
        local esp = espObjects[player]
        local char = player.Character
        if not char or not char:FindFirstChild("Head") then
            for _, obj in pairs(esp) do obj.Visible = false end
            continue
        end
        
        local head = char.Head
        local root = char:FindFirstChild("HumanoidRootPart") or head
        local hum = char:FindFirstChild("Humanoid")
        
        local top = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 2, 0))
        local bottom = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 2, 0))
        
        if top.Z > 0 then
            local height = math.abs(top.Y - bottom.Y) * 0.8
            local width = height * 0.5
            local centerX = (top.X + bottom.X) / 2
            
            -- Box
            esp.Box.Visible = true
            esp.Box.Position = Vector2.new(centerX - width/2, top.Y - height)
            esp.Box.Size = Vector2.new(width, height + height*0.1)
            
            -- Line
            esp.Line.Visible = true
            local midScreen = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
            esp.Line.From = Vector2.new(top.X, top.Y - height)
            esp.Line.To = midScreen + (Vector2.new(top.X, top.Y) - midScreen).Unit * 50
            
            -- Name
            esp.Name.Visible = true
            esp.Name.Position = Vector2.new(centerX, top.Y - height - 20)
            local dist = (head.Position - Camera.CFrame.Position).Magnitude
            esp.Name.Text = player.Name .. (Settings.ESP.Distance and " [" .. math.floor(dist) .. "m]" or "")
            
            -- Health
            if hum and Settings.ESP.HealthBar then
                esp.Health.Visible = true
                esp.Health.Position = Vector2.new(centerX, top.Y + 5)
                local hp = hum.Health
                local maxHp = hum.MaxHealth
                esp.Health.Text = string.rep("|", math.floor((hp/maxHp)*10)) .. " " .. math.floor(hp) .. "/" .. math.floor(maxHp)
                esp.Health.Color = hp/maxHp > 0.5 and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
            else
                esp.Health.Visible = false
            end
            
            -- Head Dot
            if Settings.ESP.HeadDot then
                local headPos = Camera:WorldToViewportPoint(head.Position)
                esp.HeadDot.Visible = true
                esp.HeadDot.Position = Vector2.new(headPos.X, headPos.Y)
            end
        else
            for _, obj in pairs(esp) do obj.Visible = false end
        end
    end
end)

-- ========== GUI RAYFIELD ==========
local Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/Sharkhacks/Rayfield/main/source'))()
local Window = Rayfield:CreateWindow({
    Name = "Draxz FPS Full Pack",
    LoadingTitle = "Loading...",
    LoadingSubtitle = "by DraxzAi",
    ConfigurationSaving = { Enabled = false }
})

local MainTab = Window:CreateTab("Main", nil)
local AimTab = Window:CreateTab("Aim", nil)
local MiscTab = Window:CreateTab("Misc", nil)

-- ESP Toggles
MainTab:CreateToggle({
    Name = "ESP Enabled",
    CurrentValue = Settings.ESP.Enabled,
    Callback = function(v) Settings.ESP.Enabled = v end
})
MainTab:CreateToggle({
    Name = "ESP Box",
    CurrentValue = Settings.ESP.Box,
    Callback = function(v) Settings.ESP.Box = v end
})
MainTab:CreateToggle({
    Name = "ESP Line",
    CurrentValue = Settings.ESP.Line,
    Callback = function(v) Settings.ESP.Line = v end
})
MainTab:CreateToggle({
    Name = "ESP Name + Distance",
    CurrentValue = Settings.ESP.Name,
    Callback = function(v) Settings.ESP.Name = v end
})
MainTab:CreateToggle({
    Name = "ESP Health Bar",
    CurrentValue = Settings.ESP.HealthBar,
    Callback = function(v) Settings.ESP.HealthBar = v end
})
MainTab:CreateToggle({
    Name = "ESP Head Dot",
    CurrentValue = Settings.ESP.HeadDot,
    Callback = function(v) Settings.ESP.HeadDot = v end
})

-- Aim Toggles & Sliders
AimTab:CreateToggle({
    Name = "Auto Aim Enabled",
    CurrentValue = Settings.AutoAim.Enabled,
    Callback = function(v) Settings.AutoAim.Enabled = v end
})
AimTab:CreateToggle({
    Name = "Silent Aim",
    CurrentValue = Settings.AutoAim.Silent,
    Callback = function(v) Settings.AutoAim.Silent = v end
})
AimTab:CreateSlider({
    Name = "Aim FOV",
    Range = {50, 400},
    Increment = 10,
    CurrentValue = Settings.AutoAim.FOV,
    Callback = function(v) 
        Settings.AutoAim.FOV = v
        fovCircle.Radius = v
    end
})
AimTab:CreateSlider({
    Name = "Smoothness (0=instan)",
    Range = {0, 1},
    Increment = 0.05,
    CurrentValue = Settings.AutoAim.Smoothness,
    Callback = function(v) Settings.AutoAim.Smoothness = v end
})
AimTab:CreateToggle({
    Name = "Triggerbot",
    CurrentValue = Settings.Triggerbot.Enabled,
    Callback = function(v) Settings.Triggerbot.Enabled = v end
})

-- Misc Toggles
MiscTab:CreateToggle({
    Name = "Radar (Mini Map)",
    CurrentValue = Settings.Radar.Enabled,
    Callback = function(v) Settings.Radar.Enabled = v end
})
MiscTab:CreateToggle({
    Name = "No Recoil + No Spread",
    CurrentValue = Settings.NoRecoil.Enabled,
    Callback = function(v) Settings.NoRecoil.Enabled = v end
})
MiscTab:CreateToggle({
    Name = "Anti AFK",
    CurrentValue = Settings.AntiAFK,
    Callback = function(v) Settings.AntiAFK = v end
})
MiscTab:CreateToggle({
    Name = "FOV Circle",
    CurrentValue = Settings.FOVCircle.Enabled,
    Callback = function(v) 
        Settings.FOVCircle.Enabled = v
        fovCircle.Visible = v
    end
})

-- Notif sukses
Rayfield:Notify({ Title = "Draxz Full Pack", Content = "Siap tembak! 🎯", Duration = 3 })
