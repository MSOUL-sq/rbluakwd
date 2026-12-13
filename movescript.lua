local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ==========================================
-- НАСТРОЙКИ ПО УМОЛЧАНИЮ (МОЖНО МЕНЯТЬ В МЕНЮ)
-- ==========================================
local Settings = {
	DashDistance = 30,    -- Дистанция рывка (в стадах/метрах)
	DashDuration = 0.2,   -- Длительность рывка (в секундах, чем меньше - тем быстрее)
	Cooldown = 1.0,       -- Перезарядка между рывками (в секундах)
	DashKey = Enum.KeyCode.F, -- Клавиша активации
	MenuToggleKey = Enum.KeyCode.M -- Клавиша открытия/закрытия меню
}

local canDash = true
local isMenuOpen = true

-- ==========================================
-- СОЗДАНИЕ ИНТЕРФЕЙСА (GUI)
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DashSettingsGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Кнопка открытия/закрытия меню (всегда видна в углу)
local toggleMenuBtn = Instance.new("TextButton")
toggleMenuBtn.Name = "ToggleMenuBtn"
toggleMenuBtn.Size = UDim2.new(0, 140, 0, 36)
toggleMenuBtn.Position = UDim2.new(0, 20, 0.5, -150)
toggleMenuBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
toggleMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleMenuBtn.Font = Enum.Font.GothamBold
toggleMenuBtn.TextSize = 14
toggleMenuBtn.Text = "Скрыть меню [M]"
toggleMenuBtn.Parent = screenGui

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = toggleMenuBtn

-- Кнопка рывка для мобильных устройств (или клика мышкой)
local mobileDashBtn = Instance.new("TextButton")
mobileDashBtn.Name = "MobileDashBtn"
mobileDashBtn.Size = UDim2.new(0, 100, 0, 45)
mobileDashBtn.Position = UDim2.new(1, -120, 0.7, 0)
mobileDashBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
mobileDashBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
mobileDashBtn.Font = Enum.Font.GothamBold
mobileDashBtn.TextSize = 16
mobileDashBtn.Text = "РЫВОК [F]"
mobileDashBtn.Parent = screenGui

local mobileCorner = Instance.new("UICorner")
mobileCorner.CornerRadius = UDim.new(0, 10)
mobileCorner.Parent = mobileDashBtn

-- Основное окно настроек
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 260, 0, 230)
mainFrame.Position = UDim2.new(0, 20, 0.5, -105)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 10)
frameCorner.Parent = mainFrame

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Text = "Настройки Рывка"
title.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = title

-- Функция для создания удобных строк с настройками (+ / -)
local function createSettingRow(nameText, yPos, minVal, maxVal, step, settingKey, suffix)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.55, 0, 0, 35)
	label.Position = UDim2.new(0.05, 0, 0, yPos)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(220, 220, 220)
	label.Font = Enum.Font.Gotham
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = nameText
	label.Parent = mainFrame

	local minusBtn = Instance.new("TextButton")
	minusBtn.Size = UDim2.new(0, 28, 0, 28)
	minusBtn.Position = UDim2.new(0.6, 0, 0, yPos + 3)
	minusBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
	minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	minusBtn.Font = Enum.Font.GothamBold
	minusBtn.Text = "-"
	minusBtn.Parent = mainFrame
	Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 6)

	local valLabel = Instance.new("TextLabel")
	valLabel.Size = UDim2.new(0, 42, 0, 28)
	valLabel.Position = UDim2.new(0.72, 0, 0, yPos + 3)
	valLabel.BackgroundTransparency = 1
	valLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
	valLabel.Font = Enum.Font.GothamBold
	valLabel.TextSize = 13
	valLabel.Text = tostring(Settings[settingKey]) .. suffix
	valLabel.Parent = mainFrame

	local plusBtn = Instance.new("TextButton")
	plusBtn.Size = UDim2.new(0, 28, 0, 28)
	plusBtn.Position = UDim2.new(0.88, 0, 0, yPos + 3)
	plusBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
	plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	plusBtn.Font = Enum.Font.GothamBold
	plusBtn.Text = "+"
	plusBtn.Parent = mainFrame
	Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 6)

	minusBtn.MouseButton1Click:Connect(function()
		local newVal = math.max(minVal, Settings[settingKey] - step)
		Settings[settingKey] = math.floor(newVal * 100 + 0.5) / 100
		valLabel.Text = tostring(Settings[settingKey]) .. suffix
	end)

	plusBtn.MouseButton1Click:Connect(function()
		local newVal = math.min(maxVal, Settings[settingKey] + step)
		Settings[settingKey] = math.floor(newVal * 100 + 0.5) / 100
		valLabel.Text = tostring(Settings[settingKey]) .. suffix
	end)
end

-- Создаем строки настроек в меню
createSettingRow("Дистанция:", 50, 5, 150, 5, "DashDistance", "")
createSettingRow("Время рывка:", 100, 0.05, 1.0, 0.05, "DashDuration", "с")
createSettingRow("Перезарядка:", 150, 0.1, 5.0, 0.2, "Cooldown", "с")

-- ==========================================
-- ЛОГИКА ОТКРЫТИЯ/ЗАКРЫТИЯ МЕНЮ
-- ==========================================
local function toggleMenu()
	isMenuOpen = not isMenuOpen
	mainFrame.Visible = isMenuOpen
	if isMenuOpen then
		toggleMenuBtn.Text = "Скрыть меню [M]"
	else
		toggleMenuBtn.Text = "Настройки [M]"
	end
end

toggleMenuBtn.MouseButton1Click:Connect(toggleMenu)

-- ==========================================
-- ЛОГИКА ДВИЖЕНИЯ ВПЕРЕД (РЫВКА)
-- ==========================================
local function performDash()
	if not canDash then return end
	
	local character = player.Character
	if not character then return end
	
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	
	-- Не делаем рывок, если персонаж мертв или сидит
	if not humanoid or not rootPart or humanoid.Health <= 0 or humanoid.Sit then
		return
	end

	canDash = false
	mobileDashBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)

	-- Вычисляем скорость: Скорость = Дистанция / Время
	local speed = Settings.DashDistance / Settings.DashDuration
	
	-- Создаем физический толкатель (LinearVelocity) для плавного и контролируемого движения
	local attachment = Instance.new("Attachment")
	attachment.Parent = rootPart

	local linearVelocity = Instance.new("LinearVelocity")
	linearVelocity.Attachment0 = attachment
	linearVelocity.MaxForce = 50000 -- Достаточная сила для преодоления трения, но не ломает физику
	linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
	linearVelocity.Parent = rootPart

	-- Обновляем направление каждый кадр во время рывка (чтобы можно было подруливать камерой)
	local elapsed = 0
	while elapsed < Settings.DashDuration do
		local dt = task.wait()
		elapsed += dt
		-- Направление взгляда персонажа (только по горизонтали, чтобы не улетать в небо)
		local lookDir = rootPart.CFrame.LookVector
		local flatDir = Vector3.new(lookDir.X, 0, lookDir.Z).Unit
		linearVelocity.VectorVelocity = flatDir * speed
	end

	-- Удаляем ускоритель после завершения рывка
	linearVelocity:Destroy()
	attachment:Destroy()

	-- Ждем перезарядку
	task.wait(Settings.Cooldown)
	canDash = true
	mobileDashBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
end

-- ==========================================
-- ОБРАБОТКА НАЖАТИЙ КЛАВИШ И КНОПОК
-- ==========================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	-- Игнорируем нажатия, если игрок пишет в чат
	if gameProcessed then return end

	if input.KeyCode == Settings.DashKey then
		performDash()
	elseif input.KeyCode == Settings.MenuToggleKey then
		toggleMenu()
	end
end)

mobileDashBtn.MouseButton1Click:Connect(performDash)
