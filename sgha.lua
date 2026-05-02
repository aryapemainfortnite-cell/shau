local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- === STATE / SETTINGS ===
local Settings = {
    Enabled = false,
    SilentAim = false,
    FOVRadius = 100,
    ShowFOV = true,
    ESP = false,
}

-- === CREATE GUI ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ExperimentalMenu"
ScreenGui.Parent = (RunService:IsStudio() and LocalPlayer:WaitForChild("PlayerGui") or game:GetService("CoreGui"))

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 200, 0, 250)
MainFrame.Position = UDim2.new(0.05, 0, 0.4, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "TESTING MENU"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
Title.Parent = MainFrame

-- UI Helper Function
local function CreateToggleButton(name, pos, settingKey)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    btn.Text = name .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Parent = MainFrame

    btn.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        btn.Text = name .. ": " .. (Settings[settingKey] and "ON" or "OFF")
        btn.BackgroundColor3 = Settings[settingKey] and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(60, 60, 60)
    end)
end

-- Create Buttons
CreateToggleButton("Master Switch", UDim2.new(0.05, 0, 0.15, 0), "Enabled")
CreateToggleButton("Silent Logic", UDim2.new(0.05, 0, 0.32, 0), "SilentAim")
CreateToggleButton("Visual ESP", UDim2.new(0.05, 0, 0.49, 0), "ESP")
CreateToggleButton("Show FOV Circle", UDim2.new(0.05, 0, 0.66, 0), "ShowFOV")

-- Slider Sederhana buat FOV
local FOVLabel = Instance.new("TextLabel")
FOVLabel.Size = UDim2.new(1, 0, 0, 20)
FOVLabel.Position = UDim2.new(0, 0, 0.85, 0)
FOVLabel.Text = "FOV Radius: 100"
FOVLabel.BackgroundTransparency = 1
FOVLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
FOVLabel.Parent = MainFrame

-- === DRAWING VISUALS ===
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Transparency = 0.7
FOVCircle.Color = Color3.fromRGB(255, 255, 255)

-- === LOGIC CORE ===
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.K then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

local function GetClosestTarget()
    local target = nil
    local dist = Settings.FOVRadius
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local pos, onScreen = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
            if onScreen then
                local mag = (Vector2.new(pos.X, pos.Y) - UserInputService:GetMouseLocation()).Magnitude
                if mag < dist then
                    target = p.Character.HumanoidRootPart
                    dist = mag
                end
            end
        end
    end
    return target
end

RunService.RenderStepped:Connect(function()
    -- Update FOV Circle
    FOVCircle.Visible = Settings.Enabled and Settings.ShowFOV
    FOVCircle.Radius = Settings.FOVRadius
    FOVCircle.Position = UserInputService:GetMouseLocation()

    -- Update ESP
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local high = p.Character:FindFirstChild("TestHigh")
            if Settings.Enabled and Settings.ESP then
                if not high then
                    high = Instance.new("Highlight", p.Character)
                    high.Name = "TestHigh"
                    high.FillColor = Color3.fromRGB(255, 0, 0)
                end
            else
                if high then high:Destroy() end
            end
        end
    end
end)
