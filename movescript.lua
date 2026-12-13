local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- === НАСТРОЙКИ ПО УМОЛЧАНИЮ ===
local settings = {
	DashSpeed = 80,       -- Скорость рывка
	DashDuration = 0.2,   -- Длительность (сек)
	Cooldown = 1.5,       -- Перезарядка (сек)
	DashKey = Enum.KeyCode.F
}

local canDash = true

-- Создаем основной ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DashSystemGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Вспомогательная функция для скругления углов
local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 8)
	corner.Parent = parent
end

-- === 1. КНОПКА РЫВКА ===
local dashButton = Instance.new("TextButton")
dashButton.Name = "DashButton"
dashButton.Size = UDim2.new(0, 130, 0, 50)
dashButton.Position = UDim2.new(1, -150, 1, -120)
dashButton.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
dashButton.TextColor3 = Color3.fromRGB(255, 255, 255)
dashButton.Font = Enum.Font.GothamBold
dashButton.TextSize = 16
dashButton.Text = "Рывок [F]"
dashButton.Parent = screenGui
addCorner(dashButton, 10)

-- === 2. КНОПКА ОТКРЫТИЯ НАСТРОЕК ===
local toggleSettingsBtn = Instance.new("TextButton")
toggleSettingsBtn.Name = "ToggleSettings"
toggleSettingsBtn.Size = UDim2.new(0, 130, 0, 36)
toggleSettingsBtn.Position = UDim2.new(1, -150, 1, -165) -- Над кнопкой рывка
toggleSettingsBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
toggleSettingsBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
toggleSettingsBtn.Font = Enum.Font.GothamSemibold
toggleSettingsBtn.TextSize = 14
toggleSettingsBtn.Text = "⚙ Настройки"
toggleSettingsBtn.Parent = screenGui
addCorner(toggleSettingsBtn, 8)

-- === 3. ОКНО МЕНЮ НАСТРОЕК ===
local settingsFrame = Instance.new("Frame")
settingsFrame.Name = "SettingsMenu"
settingsFrame.Size = UDim2.new(0, 260, 0, 210)
settingsFrame.Position = UDim2.new(0.5, -130, 0.5, -105) -- По центру экрана
settingsFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
settingsFrame.Visible = false -- Изначально закрыто
settingsFrame.Parent = screenGui
addCorner(settingsFrame, 12)

-- Заголовок окна
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -40, 0, 40)
titleLabel.Position = UDim2.new(0, 15, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Настройки рывка"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = settingsFrame

-- Кнопка закрытия (крестик) внутри меню
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -35, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = settingsFrame
addCorner(closeBtn, 6)

-- Функция для создания строки настройки (Текст + Поле ввода)
local function createSettingRow(labelText, settingKey, yPos)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0, 140, 0, 32)
	label.Position = UDim2.new(0, 15, 0, yPos)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = Color3.fromRGB(200, 200, 210)
	label.Font = Enum.Font.Gotham
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = settingsFrame

	local inputBox = Instance.new("TextBox")
	inputBox.Size = UDim2.new(0, 80, 0, 32)
	inputBox.Position = UDim2.new(1, -95, 0, yPos)
	inputBox.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	inputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	inputBox.Font = Enum.Font.GothamBold
	inputBox.TextSize = 14
	inputBox.Text = tostring(settings[settingKey])
	inputBox.ClearTextOnFocus = false
	inputBox.Parent = settingsFrame
	addCorner(inputBox, 6)

	-- Сохраняем новое число, когда игрок закончил ввод
	inputBox.FocusLost:Connect(function()
		local num = tonumber(inputBox.Text)
		if num and num > 0 then
			settings[settingKey] = num
		else
			-- Если ввели буквы или 0, возвращаем прошлое значение
			inputBox.Text = tostring(settings[settingKey])
		end
	end)
end

-- Добавляем поля в меню
createSettingRow("Сила рывка:", "DashSpeed", 50)
createSettingRow("Длительность (с):", "DashDuration", 95)
createSettingRow("Перезарядка (с):", "Cooldown", 140)

-- === ЛОГИКА ОТКРЫТИЯ / ЗАКРЫТИЯ МЕНЮ ===
local function toggleMenu()
	settingsFrame.Visible = not settingsFrame.Visible
end

toggleSettingsBtn.MouseButton1Click:Connect(toggleMenu)
closeBtn.MouseButton1Click:Connect(function()
	settingsFrame.Visible = false
end)

-- === ЛОГИКА САМОГО РЫВКА ===
local function performDash()
	if not canDash then return end
	
	local character = player.Character
	if not character then return end
	
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	
	if not humanoid or not rootPart or humanoid.Health <= 0 then return end
	
	canDash = false
	dashButton.BackgroundColor3 = Color3.fromRGB(80, 80, 90)
	dashButton.Text = "КД..."
	
	local attachment = Instance.new("Attachment")
	attachment.Parent = rootPart
	
	local linearVelocity = Instance.new("LinearVelocity")
	linearVelocity.MaxForce = 100000
	linearVelocity.VectorVelocity = rootPart.CFrame.LookVector * settings.DashSpeed
	linearVelocity.Attachment0 = attachment
	linearVelocity.Parent = rootPart
	
	task.wait(settings.DashDuration)
	linearVelocity:Destroy()
	attachment:Destroy()
	
	local remainingCooldown = math.max(0, settings.Cooldown - settings.DashDuration)
	task.wait(remainingCooldown)
	
	canDash = true
	dashButton.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
	dashButton.Text = "Рывок [F]"
end

dashButton.MouseButton1Click:Connect(performDash)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	
	if input.KeyCode == settings.DashKey then
		performDash()
	end
end)
