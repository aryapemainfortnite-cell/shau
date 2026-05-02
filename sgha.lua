-- [[ EXPERIMENTAL ADMIN MENU - RED THEME & DYNAMIC VISUALS ]] --
-- Gunakan hanya untuk testing di map pribadi.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- === KONFIGURASI ===
local Settings = {
	SilentAim = false,
	ESP = false,
	HideFOV = false,
	FOVRadius = 100, -- Default
	MinFOV = 0,
	MaxFOV = 300,
	MenuOpen = false,
}

-- === UI COLOR THEME ===
local Colors = {
	Main = Color3.fromRGB(30, 0, 0), -- Dark Red/Black
	Title = Color3.fromRGB(150, 0, 0), -- Medium Red
	ButtonsOn = Color3.fromRGB(200, 0, 0), -- Bright Red
	ButtonsOff = Color3.fromRGB(70, 70, 70), -- Grey
	Text = Color3.fromRGB(255, 255, 255),
}

-- === 1. CREATE CORE GUI COMPONENTS ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ExpAdminSystem"
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
-- Buat GUI stabil meski player respawn
ScreenGui.ResetOnSpawn = false

-- === 2. CREATE MINIMIZED ICON (THE LAUNCHER) ===
local MenuIcon = Instance.new("ImageButton")
MenuIcon.Name = "MenuLauncherIcon"
MenuIcon.Size = UDim2.new(0, 35, 0, 35) -- Ukuran ikon kecil
MenuIcon.Position = UDim2.new(0.015, 0, 0.12, 0) -- Kiri atas, di bawah menu roblox
MenuIcon.BackgroundColor3 = Colors.Main
MenuIcon.BorderColor3 = Colors.ButtonsOn
MenuIcon.BorderSizePixel = 1
MenuIcon.AutoButtonColor = true
MenuIcon.Parent = ScreenGui

local UICornerIcon = Instance.new("UICorner")
UICornerIcon.CornerRadius = UDim.new(0, 8)
UICornerIcon.Parent = MenuIcon

-- Buat teks kecil "ADMIN" atau ikon kotak di dalam
local IconText = Instance.new("TextLabel")
IconText.Size = UDim2.new(1, 0, 1, 0)
IconText.Text = "▣" -- Ikon kotak unicode
IconText.TextColor3 = Colors.ButtonsOn
IconText.BackgroundTransparency = 1
IconText.Font = Enum.Font.Code
IconText.TextSize = 25
IconText.Parent = MenuIcon

-- === 3. CREATE MAIN MENU FRAME (THE PANEL) ===
local MainFrame = Instance.new("Frame")
MainFrame.Name = "AdminPanel"
MainFrame.Size = UDim2.new(0, 250, 0, 320)
MainFrame.Position = UDim2.new(0.5, -125, 0.5, -160) -- Tengah layar
MainFrame.BackgroundColor3 = Colors.Main
MainFrame.BorderSizePixel = 1
MainFrame.BorderColor3 = Colors.Title
MainFrame.Active = true
MainFrame.Draggable = true -- Biar bisa digeser
MainFrame.Visible = Settings.MenuOpen
MainFrame.Parent = ScreenGui

local UICornerMain = Instance.new("UICorner")
UICornerMain.CornerRadius = UDim.new(0, 5)
UICornerMain.Parent = MainFrame

local TitleBar = Instance.new("TextLabel")
TitleBar.Size = UDim2.new(1, 0, 0, 35)
TitleBar.Text = "EXP ADMIN v1.0"
TitleBar.BackgroundColor3 = Colors.Title
TitleBar.TextColor3 = Colors.Text
TitleBar.Font = Enum.Font.Code
TitleBar.TextSize = 18
TitleBar.Parent = MainFrame

-- UI HELPER FUNCTIONS
local function CreateToggleButton(name, yPos, settingKey, description)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.9, 0, 0, 40)
	btn.Position = UDim2.new(0.05, 0, 0, yPos)
	btn.BackgroundColor3 = Colors.ButtonsOff
	btn.TextColor3 = Colors.Text
	btn.Font = Enum.Font.SourceSans
	btn.TextSize = 18
	btn.AutoButtonColor = true
	btn.Parent = MainFrame
	
	local desc = Instance.new("TextLabel")
	desc.Size = UDim2.new(0.9, 0, 0, 15)
	desc.Position = UDim2.new(0.05, 0, 0, yPos + 38)
	desc.Text = description
	desc.TextColor3 = Color3.fromRGB(180, 180, 180)
	desc.TextSize = 12
	desc.BackgroundTransparency = 1
	desc.Parent = MainFrame

	local function UpdateVisuals()
		local state = Settings[settingKey]
		btn.Text = name .. (state and " (On)" or " (Off)")
		btn.BackgroundColor3 = state and Colors.ButtonsOn or Colors.ButtonsOff
	end

	UpdateVisuals() -- Set initial state

	btn.MouseButton1Click:Connect(function()
		Settings[settingKey] = not Settings[settingKey]
		UpdateVisuals()
		print("Admin: " .. name .. " is now " .. (Settings[settingKey] and "Enabled" or "Disabled"))
	end)
end

-- === 4. ADD MENU BUTTONS ===
CreateToggleButton("Silent Aim", 50, "SilentAim", "(Logic calculation only)")
CreateToggleButton("Target ESP", 105, "ESP", "(Aura Red - XRay)")
CreateToggleButton("Hide FOV Circle", 160, "HideFOV", "(Removes Visual Circle)")

-- === 5. ADD FOV SLIDER (INPUT BOX VERSION) ===
local FOVFrame = Instance.new("Frame")
FOVFrame.Size = UDim2.new(0.9, 0, 0, 50)
FOVFrame.Position = UDim2.new(0.05, 0, 0, 240)
FOVFrame.BackgroundTransparency = 1
FOVFrame.Parent = MainFrame

local FOVLabel = Instance.new("TextLabel")
FOVLabel.Size = UDim2.new(1, 0, 0, 20)
FOVLabel.Text = "FOV Radius: [Min:0, Max:300]"
FOVLabel.TextColor3 = Colors.Text
FOVLabel.TextSize = 14
FOVLabel.BackgroundTransparency = 1
FOVLabel.Parent = FOVFrame

local FOVInput = Instance.new("TextBox")
FOVInput.Size = UDim2.new(0.5, 0, 0, 30)
FOVInput.Position = UDim2.new(0.25, 0, 0, 20)
FOVInput.Text = tostring(Settings.FOVRadius)
FOVInput.TextColor3 = Colors.ButtonsOn
FOVInput.BackgroundColor3 = Colors.ButtonsOff
FOVInput.Font = Enum.Font.Code
FOVInput.TextSize = 16
FOVInput.ClearTextOnFocus = true
FOVInput.Parent = FOVFrame

-- UICorner for Input
local UICornerInput = Instance.new("UICorner")
UICornerInput.CornerRadius = UDim.new(0, 5)
UICornerInput.Parent = FOVInput

-- Validasi Input FOV
FOVInput.FocusLost:Connect(function()
	local num = tonumber(FOVInput.Text)
	if not num then
		FOVInput.Text = tostring(Settings.FOVRadius)
		return
	end
	
	-- Clamp value between min and max
	Settings.FOVRadius = math.clamp(math.round(num), Settings.MinFOV, Settings.MaxFOV)
	FOVInput.Text = tostring(Settings.FOVRadius)
	print("Admin: FOV set to " .. Settings.FOVRadius)
end)

-- === 6. DRAWING VISUALS (FOV Circle) ===
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Color = Color3.fromRGB(255, 255, 255) -- White for visibility
FOVCircle.Filled = false
FOVCircle.Transparency = 0.5

-- === 7. LOGIC CORE ===

-- Menu Launcher Toggle
MenuIcon.MouseButton1Click:Connect(function()
	Settings.MenuOpen = not Settings.MenuOpen
	MainFrame.Visible = Settings.MenuOpen
	-- Feedback visual pada ikon
	MenuIcon.BorderColor3 = Settings.MenuOpen and Colors.Text or Colors.ButtonsOn
end)

-- Logika Utama (Cari Target Terdekat)
local function GetClosestTarget()
	local target = nil
	local shortestDist = Settings.FOVRadius

	for _, p in pairs(Players:GetPlayers()) do
		-- Hanya cari lawan
		if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
			
			local root = p.Character.HumanoidRootPart
			local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
			
			if onScreen then
				local mousePos = UserInputService:GetMouseLocation()
				local dist = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
				
				-- Harus di dalam radius FOV
				if dist < shortestDist then
					target = root
					shortestDist = dist
				end
			end
		end
	end
	return target
end

-- RenderStepped Loop (Visual Update & Logic Trigger)
RunService.RenderStepped:Connect(function()
	-- A. UPDATE FOV CIRCLE VISUAL
	local isAimOn = Settings.SilentAim
	local shouldShowFOV = (isAimOn and not Settings.HideFOV)
	
	FOVCircle.Visible = shouldShowFOV
	if shouldShowFOV then
		FOVCircle.Radius = Settings.FOVRadius
		FOVCircle.Position = UserInputService:GetMouseLocation()
	end
	
	-- B. UPDATE ESP
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character then
			local high = p.Character:FindFirstChild("HighExpAdmin")
			
			if Settings.ESP then
				if not high then
					high = Instance.new("Highlight")
					high.Name = "HighExpAdmin"
					high.FillColor = Colors.ButtonsOn -- Red
					high.OutlineColor = Colors.Text -- White outline
					high.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- See through walls
					high.Parent = p.Character
				end
			else
				if high then high:Destroy() end
			end
		end
	end
	
	-- C. TRIGGER SILENT AIM (Konsep)
	if Settings.SilentAim then
		local target = GetClosestTarget()
		if target then
			-- Di sini lu hubungkan ke RemoteEvent senjata map lu
			-- Contoh: MyShootEvent:FireServer(target.Position)
		end
	end
end)

-- Feedback awal saat script load
print("Experimental Admin System Loaded.")
print("Click the RED ICON on the top-left to toggle menu.")
print("Press 'Enter' on FOV Input to confirm new radius.")
