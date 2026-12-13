local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Настройки по умолчанию
local settings = {
	Key = Enum.KeyCode.F,
	Mode = "Dash", -- "Dash" (рывок) или "Teleport" (телепорт)
	SpeedOrDist = 75, -- Скорость для рывка / дистанция в студах для телепорта
	DashTime = 0.2, -- Длительность рывка (сек)
	Cooldown = 1.0, -- Перезарядка (сек)
	AnimId = "rbxassetid://0" -- Вставьте ID своей анимации рывка (если есть)
}

local canUse = true
local waitingForKey = false

-- Создание интерфейса
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DashSettingsGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Кнопка открытия/закрытия меню (кружок в углу)
local toggleMenuBtn = Instance.new("TextButton")
toggleMenuBtn.Size = UDim2.new(0, 42, 0, 42)
toggleMenuBtn.Position = UDim2.new(0.02, 0, 0.2, 0)
toggleMenuBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
toggleMenuBtn.Text = "⚙"
toggleMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleMenuBtn.Font = Enum.Font.GothamBold
toggleMenuBtn.TextSize = 20
toggleMenuBtn.Active = true
toggleMenuBtn.Draggable = true
toggleMenuBtn.Parent = screenGui
Instance.new("UICorner", toggleMenuBtn).CornerRadius = UDim.new(1, 0)

-- Главное окно настроек
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 260, 0, 310)
mainFrame.Position = UDim2.new(0.02, 52, 0.2, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 34)
title.Position = UDim2.new(0, 12, 0, 2)
title.BackgroundTransparency = 1
title.Text = "Настройка движения"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = mainFrame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -32, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = mainFrame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Контейнер для строк настроек
local listContainer = Instance.new("Frame")
listContainer.Size = UDim2.new(1, -24, 1, -46)
listContainer.Position = UDim2.new(0, 12, 0, 40)
listContainer.BackgroundTransparency = 1
listContainer.Parent = mainFrame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = listContainer

-- Вспомогательная функция для создания поля ввода
local function createInputRow(labelText, defaultValue, onChanged)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
	row.Parent = listContainer
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.6, 0, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(220, 220, 230)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.35, -8, 0, 24)
	box.Position = UDim2.new(0.65, 0, 0.5, -12)
	box.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
	box.Text = tostring(defaultValue)
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 12
	box.ClearTextOnFocus = false
	box.Parent = row
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)

	box.FocusLost:Connect(function()
		local num = tonumber(box.Text)
		if num and num >= 0 then
			onChanged(num)
		else
			box.Text = tostring(defaultValue)
		end
	end)

	return lbl, box
end

-- 1. Переключатель режима (Рывок / Телепорт)
local modeBtn = Instance.new("TextButton")
modeBtn.Size = UDim2.new(1, 0, 0, 34)
modeBtn.BackgroundColor3 = Color3.fromRGB(55, 110, 190)
modeBtn.Text = "Режим: Рывок (с анимацией)"
modeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
modeBtn.Font = Enum.Font.GothamBold
modeBtn.TextSize = 12
modeBtn.Parent = listContainer
Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, 6)

-- 2. Кнопка смены клавиши
local keyBtn = Instance.new("TextButton")
keyBtn.Size = UDim2.new(1, 0, 0, 32)
keyBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
keyBtn.Text = "Клавиша: " .. settings.Key.Name
keyBtn.TextColor3 = Color3.fromRGB(230, 230, 240)
keyBtn.Font = Enum.Font.GothamBold
keyBtn.TextSize = 12
keyBtn.Parent = listContainer
Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 6)

-- 3. Числовые параметры
local speedLabel, speedBox = createInputRow("Скорость рывка:", settings.SpeedOrDist, function(val)
	settings.SpeedOrDist = val
end)

local timeRow, timeBox = createInputRow("Длительность (сек):", settings.DashTime, function(val)
	settings.DashTime = val
end)

local cdLabel, cdBox = createInputRow("Перезарядка (сек):", settings.Cooldown, function(val)
	settings.Cooldown = val
end)

-- 4. Поле для ID анимации рывка
local animRow = Instance.new("Frame")
animRow.Size = UDim2.new(1, 0, 0, 32)
animRow.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
animRow.Parent = listContainer
Instance.new("UICorner", animRow).CornerRadius = UDim.new(0, 6)

local animLbl = Instance.new("TextLabel")
animLbl.Size = UDim2.new(0.45, 0, 1, 0)
animLbl.Position = UDim2.new(0, 10, 0, 0)
animLbl.BackgroundTransparency = 1
animLbl.Text = "ID анимации:"
animLbl.TextColor3 = Color3.fromRGB(220, 220, 230)
animLbl.Font = Enum.Font.Gotham
animLbl.TextSize = 12
animLbl.TextXAlignment = Enum.TextXAlignment.Left
animLbl.Parent = animRow

local animBox = Instance.new("TextBox")
animBox.Size = UDim2.new(0.5, -8, 0, 24)
animBox.Position = UDim2.new(0.5, 0, 0.5, -12)
animBox.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
animBox.Text = "0"
animBox.PlaceholderText = "Цифры ID"
animBox.TextColor3 = Color3.fromRGB(255, 255, 255)
animBox.Font = Enum.Font.Gotham
animBox.TextSize = 11
animBox.Parent = animRow
Instance.new("UICorner", animBox).CornerRadius = UDim.new(0, 4)

animBox.FocusLost:Connect(function()
	local digits = animBox.Text:match("%d+")
	if digits then
		settings.AnimId = "rbxassetid://" .. digits
		animBox.Text = digits
	end
end)

-- Логика переключения режима
modeBtn.MouseButton1Click:Connect(function()
	if settings.Mode == "Dash" then
		settings.Mode = "Teleport"
		modeBtn.Text = "Режим: Телепорт (мгновенно)"
		modeBtn.BackgroundColor3 = Color3.fromRGB(130, 75, 185)
		speedLabel.Text = "Дистанция (студы):"
		settings.SpeedOrDist = 20
		speedBox.Text = "20"
	else
		settings.Mode = "Dash"
		modeBtn.Text = "Режим: Рывок (с анимацией)"
		modeBtn.BackgroundColor3 = Color3.fromRGB(55, 110, 190)
		speedLabel.Text = "Скорость рывка:"
		settings.SpeedOrDist = 75
		speedBox.Text = "75"
	end
end)

-- Открытие и закрытие меню
local function toggleMenu()
	mainFrame.Visible = not mainFrame.Visible
end

toggleMenuBtn.MouseButton1Click:Connect(toggleMenu)
closeBtn.MouseButton1Click:Connect(toggleMenu)

-- Смена клавиши
keyBtn.MouseButton1Click:Connect(function()
	waitingForKey = true
	keyBtn.Text = "Нажмите любую клавишу..."
end)

-- Функция анимации при рывке (стандартный наклон + трек анимации если указан ID)
local function playDashAnimation(character, humanoid, duration)
	local animTrack
	if settings.AnimId ~= "rbxassetid://0" then
		local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
		local anim = Instance.new("Animation")
		anim.AnimationId = settings.AnimId
		animTrack = animator:LoadAnimation(anim)
		animTrack:Play()
	end

	-- Плавный визуальный наклон тела и эффект скорости (FOV камеры)
	local camera = workspace.CurrentCamera
	if camera then
		TweenService:Create(camera, TweenInfo.new(duration * 0.5), {FieldOfView = 82}):Play()
	end

	task.delay(duration, function()
		if animTrack then
			animTrack:Stop(0.15)
		end
		if camera then
			TweenService:Create(camera, TweenInfo.new(0.25), {FieldOfView = 70}):Play()
		end
	end)
end

-- Выполнение движения
local function executeAction()
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not hrp or not humanoid or humanoid.Health <= 0 then return end

	canUse = false

	if settings.Mode == "Dash" then
		-- Режим рывка с анимацией и эффектом камеры
		playDashAnimation(character, humanoid, settings.DashTime)

		local attachment = Instance.new("Attachment", hrp)
		local lv = Instance.new("LinearVelocity", hrp)
		lv.Attachment0 = attachment
		lv.MaxForce = 100000
		lv.VectorVelocity = hrp.CFrame.LookVector * settings.SpeedOrDist

		task.wait(settings.DashTime)
		lv:Destroy()
		attachment:Destroy()
	else
		-- Режим телепорта без анимации (мгновенное смещение вперёд)
		hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -settings.SpeedOrDist)
	end

	task.wait(settings.Cooldown)
	canUse = true
end

-- Обработка нажатий клавиатуры
UIS.InputBegan:Connect(function(input, gp)
	if waitingForKey and input.UserInputType == Enum.UserInputType.Keyboard then
		settings.Key = input.KeyCode
		keyBtn.Text = "Клавиша: " .. settings.Key.Name
		waitingForKey = false
		return
	end

	if not gp and input.KeyCode == settings.Key and canUse then
		executeAction()
	end
end)
