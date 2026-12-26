-- WARNING: Heads up! This script has not been verified by ScriptBlox. Use at your own risk!
local Config = {
    Enabled = true,
    ToggleKey = Enum.KeyCode.E,
    Distance = 28,
    FOV = 150, -- Радиус круга захвата (в пикселях)
    CameraFOV = 70, -- Угол обзора самой игры (от 30 до 120)
    ShowFOV = true,
    TargetMode = "cursor",
}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")

local localPlayer = Players.LocalPlayer
local targetPosition = nil
local isBindingKey = false

-- ==========================================
-- ЧАСТЬ 1: РУНИЧЕСКИЙ ИНТЕРФЕЙС И КРУГ FOV
-- ==========================================
local playerGui = localPlayer:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("ConfigControlPanel") then
	playerGui.ConfigControlPanel:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ConfigControlPanel"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

local fovCircle = Instance.new("Frame")
fovCircle.Name = "MagicFOVCircle"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Size = UDim2.new(0, Config.FOV * 2, 0, Config.FOV * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = Config.Enabled and Config.ShowFOV
fovCircle.Parent = screenGui

local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovCircle

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(115, 175, 255)
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.25
fovStroke.Parent = fovCircle

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 230, 0, 302)
mainFrame.Position = UDim2.new(0.05, 0, 0.25, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 32)
titleLabel.BackgroundColor3 = Color3.fromRGB(40, 44, 56)
titleLabel.Text = "FTAP Панель (RightShift)"
titleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 13
titleLabel.Parent = mainFrame
Instance.new("UICorner", titleLabel).CornerRadius = UDim.new(0, 8)

-- 1. Руна Переключения Притягивания
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.9, 0, 0, 32)
toggleBtn.Position = UDim2.new(0.05, 0, 0, 42)
toggleBtn.Font = Enum.Font.GothamSemibold
toggleBtn.TextSize = 13
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Parent = mainFrame
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 6)

local function refreshToggleVisual()
	toggleBtn.Text = Config.Enabled and "Притягивание: ВКЛ" or "Притягивание: ВЫКЛ"
	toggleBtn.BackgroundColor3 = Config.Enabled and Color3.fromRGB(46, 160, 67) or Color3.fromRGB(185, 55, 55)
	fovCircle.Visible = Config.Enabled and Config.ShowFOV
end
refreshToggleVisual()

toggleBtn.MouseButton1Click:Connect(function()
	Config.Enabled = not Config.Enabled
	refreshToggleVisual()
end)

-- 2. Руна Бинда Клавиши
local bindBtn = Instance.new("TextButton")
bindBtn.Size = UDim2.new(0.9, 0, 0, 32)
bindBtn.Position = UDim2.new(0.05, 0, 0, 84)
bindBtn.BackgroundColor3 = Color3.fromRGB(115, 75, 165)
bindBtn.Font = Enum.Font.GothamSemibold
bindBtn.TextSize = 13
bindBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
bindBtn.Text = "Бинд Аима: " .. Config.ToggleKey.Name
bindBtn.Parent = mainFrame
Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 6)

bindBtn.MouseButton1Click:Connect(function()
	isBindingKey = true
	bindBtn.Text = "Нажми любую клавишу..."
	bindBtn.BackgroundColor3 = Color3.fromRGB(210, 140, 45)
end)

-- 3. Руна Режима (Cursor / Center)
local modeBtn = Instance.new("TextButton")
modeBtn.Size = UDim2.new(0.9, 0, 0, 32)
modeBtn.Position = UDim2.new(0.05, 0, 0, 126)
modeBtn.BackgroundColor3 = Color3.fromRGB(58, 100, 175)
modeBtn.Font = Enum.Font.GothamSemibold
modeBtn.TextSize = 13
modeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
modeBtn.Text = "Режим: " .. Config.TargetMode
modeBtn.Parent = mainFrame
Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, 6)

modeBtn.MouseButton1Click:Connect(function()
	Config.TargetMode = (Config.TargetMode == "cursor") and "center" or "cursor"
	modeBtn.Text = "Режим: " .. Config.TargetMode
end)

-- 4. Руна Дистанции
local distBox = Instance.new("TextBox")
distBox.Size = UDim2.new(0.9, 0, 0, 32)
distBox.Position = UDim2.new(0.05, 0, 0, 168)
distBox.BackgroundColor3 = Color3.fromRGB(42, 45, 55)
distBox.Font = Enum.Font.Gotham
distBox.TextSize = 13
distBox.TextColor3 = Color3.fromRGB(255, 255, 255)
distBox.PlaceholderText = "Дистанция (число)"
distBox.Text = "Дистанция: " .. tostring(Config.Distance)
distBox.ClearTextOnFocus = true
distBox.Parent = mainFrame
Instance.new("UICorner", distBox).CornerRadius = UDim.new(0, 6)

distBox.FocusLost:Connect(function()
	local num = tonumber(distBox.Text)
	if num and num > 0 then
		Config.Distance = num
	end
	distBox.Text = "Дистанция: " .. tostring(Config.Distance)
end)

-- 5. Руна Радиуса Круга (FOV Circle)
local fovBox = Instance.new("TextBox")
fovBox.Size = UDim2.new(0.9, 0, 0, 32)
fovBox.Position = UDim2.new(0.05, 0, 0, 210)
fovBox.BackgroundColor3 = Color3.fromRGB(42, 45, 55)
fovBox.Font = Enum.Font.Gotham
fovBox.TextSize = 13
fovBox.TextColor3 = Color3.fromRGB(255, 255, 255)
fovBox.PlaceholderText = "Радиус круга (пиксели)"
fovBox.Text = "Радиус круга: " .. tostring(Config.FOV)
fovBox.ClearTextOnFocus = true
fovBox.Parent = mainFrame
Instance.new("UICorner", fovBox).CornerRadius = UDim.new(0, 6)

fovBox.FocusLost:Connect(function()
	local num = tonumber(fovBox.Text)
	if num and num >= 10 and num <= 1000 then
		Config.FOV = num
		fovCircle.Size = UDim2.new(0, Config.FOV * 2, 0, Config.FOV * 2)
	end
	fovBox.Text = "Радиус круга: " .. tostring(Config.FOV)
end)

-- 6. Руна Угла Обзора Игры (Camera FOV)
local camFovBox = Instance.new("TextBox")
camFovBox.Size = UDim2.new(0.9, 0, 0, 32)
camFovBox.Position = UDim2.new(0.05, 0, 0, 252)
camFovBox.BackgroundColor3 = Color3.fromRGB(42, 45, 55)
camFovBox.Font = Enum.Font.Gotham
camFovBox.TextSize = 13
camFovBox.TextColor3 = Color3.fromRGB(255, 255, 255)
camFovBox.PlaceholderText = "FOV камеры (30 - 120)"
camFovBox.Text = "FOV игры: " .. tostring(Config.CameraFOV)
camFovBox.ClearTextOnFocus = true
camFovBox.Parent = mainFrame
Instance.new("UICorner", camFovBox).CornerRadius = UDim.new(0, 6)

camFovBox.FocusLost:Connect(function()
	local num = tonumber(camFovBox.Text)
	if num and num >= 30 and num <= 120 then
		Config.CameraFOV = num
		local cam = Workspace.CurrentCamera
		if cam then
			cam.FieldOfView = num
		end
	end
	camFovBox.Text = "FOV игры: " .. tostring(Config.CameraFOV)
end)

-- Заклинание Левитации (перетаскивание мышью)
local dragging, dragStart, startPos = false, nil, nil
titleLabel.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

-- Слушатель Клавиш
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if isBindingKey then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode ~= Enum.KeyCode.RightShift then
				Config.ToggleKey = input.KeyCode
			end
			isBindingKey = false
			bindBtn.Text = "Бинд Аима: " .. Config.ToggleKey.Name
			bindBtn.BackgroundColor3 = Color3.fromRGB(115, 75, 165)
		end
		return
	end
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		mainFrame.Visible = not mainFrame.Visible
	elseif input.KeyCode == Config.ToggleKey then
		Config.Enabled = not Config.Enabled
		refreshToggleVisual()
	end
end)

-- ==========================================
-- ЧАСТЬ 2: ЖЕЛЕЗНАЯ ФИКСАЦИЯ FOV КАМЕРЫ И ПОИСК ЦЕЛЕЙ
-- ==========================================
RunService:UnbindFromRenderStep("FTAP_OverrideCameraFOV")
RunService:BindToRenderStep("FTAP_OverrideCameraFOV", Enum.RenderPriority.Camera.Value + 50, function()
	local cam = Workspace.CurrentCamera
	if cam and math.abs(cam.FieldOfView - Config.CameraFOV) > 0.01 then
		cam.FieldOfView = Config.CameraFOV
	end
end)

local function updateTarget()
	local cam = Workspace.CurrentCamera
	if not cam then return end

	if not Config.Enabled then
		targetPosition = nil
		fovCircle.Visible = false
		return
	end

	local guiInset = GuiService:GetGuiInset()
	local referencePos
	if Config.TargetMode == "cursor" then
		referencePos = UserInputService:GetMouseLocation()
	else
		referencePos = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	end
	if not referencePos then return end

	fovCircle.Visible = Config.ShowFOV
	fovCircle.Size = UDim2.new(0, Config.FOV * 2, 0, Config.FOV * 2)
	fovCircle.Position = UDim2.fromOffset(referencePos.X, referencePos.Y)

	local closestPart = nil
	local minScreenDist = Config.FOV

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= localPlayer then
			local char = player.Character
			if char then
				local humanoid = char:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.Health > 0 then
					local targetPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
					if targetPart then
local worldDist = (targetPart.Position - cam.CFrame.Position).Magnitude
if worldDist <= Config.Distance then
local screenPos, onScreen = cam:WorldToViewportPoint(targetPart.Position)
if onScreen then
-- Приводим координаты WorldToViewportPoint к системе IgnoreGuiInset = true
local screenVec = Vector2.new(screenPos.X, screenPos.Y + guiInset.Y)
local screenDist = (screenVec - referencePos).Magnitude
if screenDist <= minScreenDist then
minScreenDist = screenDist
closestPart = targetPart
end
end
end
end
end
end
end
end
if closestPart then
targetPosition = closestPart.Position
fovStroke.Color = Color3.fromRGB(70, 230, 120)
else
targetPosition = nil
fovStroke.Color = Color3.fromRGB(115, 175, 255)
end
end
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
local method = getnamecallmethod()
if Config.Enabled and targetPosition and self == Workspace and method == "Raycast" then
local firstArg = select(1, ...)
if typeof(firstArg) == "Vector3" then
local newDir = (targetPosition - firstArg).Unit * Config.Distance
return oldNamecall(self, firstArg, newDir, select(3, ...))
end
end
return oldNamecall(self, ...)
end))
RunService.RenderStepped:Connect(updateTarget)