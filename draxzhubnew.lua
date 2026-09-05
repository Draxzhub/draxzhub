-- ========== DRAXZ AI - DELTA EDITION (NO GUI) ==========
-- Fitur: ESP Box + Nama + Auto Aim (pake ketik perintah di chat)
-- Cocok buat Delta Executor (yang ga support Drawing)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- ========== SETTING (UBAH DI SINI) ==========
local Settings = {
    ESP = true,          -- Nyalain ESP?
    AutoAim = true,      -- Nyalain Auto Aim?
    AimKey = "q",        -- Tombol buat aim (q, e, f, atau mouse2)
    FOV = 150,           -- Radius aim
}

-- ========== ESP (BOX + NAMA) ==========
local espBoxes = {}
RunService.RenderStepped:Connect(function()
    if not Settings.ESP then return end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        if not char or not char:FindFirstChild("Head") then
            if espBoxes[player] then espBoxes[player].Visible = false end
            continue
        end
        
        local headPos, onScreen = Camera:WorldToViewportPoint(char.Head.Position)
        if onScreen then
            if not espBoxes[player] then
                -- Buat box
                espBoxes[player] = {
                    Box = Drawing.new("Box"),
                    Name = Drawing.new("Text")
                }
                espBoxes[player].Box.Thickness = 1
                espBoxes[player].Box.Color = Color3.fromRGB(255, 0, 0)
                espBoxes[player].Box.Filled = false
                espBoxes[player].Box.Transparency = 0.6
                
                espBoxes[player].Name.Size = 12
                espBoxes[player].Name.Color = Color3.fromRGB(255, 255, 255)
                espBoxes[player].Name.Center = true
                espBoxes[player].Name.Outline = true
            end
            
            local bottom = Camera:WorldToViewportPoint(char.Head.Position - Vector3.new(0, 2.5, 0))
            local height = (headPos.Y - bottom.Y) * 1.5
            local width = height * 0.6
            local centerX = (headPos.X + bottom.X) / 2
            
            -- Box
            espBoxes[player].Box.Visible = true
            espBoxes[player].Box.Position = Vector2.new(centerX - width/2, headPos.Y - height)
            espBoxes[player].Box.Size = Vector2.new(width, height)
            
            -- Nama
            espBoxes[player].Name.Visible = true
            espBoxes[player].Name.Position = Vector2.new(centerX, headPos.Y - height - 15)
            espBoxes[player].Name.Text = player.Name
        else
            if espBoxes[player] then
                espBoxes[player].Box.Visible = false
                espBoxes[player].Name.Visible = false
            end
        end
    end
end)

-- ========== AUTO AIM (TEKAN TOMBOL) ==========
local function GetClosestPlayer()
    local closest = nil
    local shortest = Settings.FOV
    local mousePos = Mouse.ViewportSize / 2
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local headPos, onScreen = Camera:WorldToViewportPoint(player.Character.Head.Position)
            if onScreen then
                local dist = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude
                if dist < shortest then
                    shortest = dist
                    closest = player
                end
            end
        end
    end
    return closest
end

-- Input handler buat tombol aim
game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode[Settings.AimKey:upper()] then
        local target = GetClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            local headPos = target.Character.Head.Position
            local viewport = Camera:WorldToViewportPoint(headPos)
            mousemoverel(
                viewport.X - Mouse.ViewportSize.X/2,
                viewport.Y - Mouse.ViewportSize.Y/2
            )
            print("🎯 Aim ke " .. target.Name)
        end
    end
end)

print("✅ Draxz Delta Edition loaded!")
print("🔧 Settings: ESP=" .. tostring(Settings.ESP) .. ", AutoAim=" .. tostring(Settings.AutoAim))
print("⌨️ Tombol aim: " .. Settings.AimKey)
