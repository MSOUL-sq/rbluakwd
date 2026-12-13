local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("MoveActionRemote")
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.Name = "MoveMenuGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
local cfg = {Key = Enum.KeyCode.F, Mode = "Dash", Power = 80, Time = 0.2, CD = 1, Anim = ""}
local canUse, waitKey = true, false

local function make(cls, parent, size, pos, bg, text, r)
	local o = Instance.new(cls)
	o.Size, o.Position = size, pos or UDim2.new()
	o.BackgroundColor3 = bg or Color3.fromRGB(30, 30, 36)
	o.BorderSizePixel = 0
	if text then
		o.Text, o.TextColor3 = text, Color3.new(1, 1, 1)
		o.Font, o.TextSize = Enum.Font.GothamBold, 13
	end
	if r then Instance.new("UICorner", o).CornerRadius = UDim.new(0, r) end
	o.Parent = parent
	return o
end

-- Кнопка действия: на телефоне чуть меньше и левее кнопки прыжка
local actSize = isMobile and UDim2.new(0, 68, 0, 68) or UDim2.new(0, 84, 0, 84)
local actPos = isMobile and UDim2.new(1, -165, 1, -105) or UDim2.new(1, -110, 1, -170)
local actBtn = make("TextButton", gui, actSize, actPos, Color3.fromRGB(50, 120, 215), "РЫВОК", 34)
actBtn.TextSize = isMobile and 11 or 13
Instance.new("UIStroke", actBtn).Color = Color3.new(1, 1, 1)

-- Кнопка настроек: сверху рядом с иконкой чата/меню (не мешает джойстику)
local menuBtn = make("TextButton", gui, UDim2.new(0, 38, 0, 38), UDim2.new(0, 110, 0, 12), Color3.fromRGB(32, 32, 40), "⚙", 19)
menuBtn.TextSize = 18

-- Окно настроек: компактнее и с авто-масштабом под экран
local frame = make("Frame", gui, UDim2.new(0, 220, 0, isMobile and 235 or 270), UDim2.new(0.5, -110, 0.5, -120), Color3.fromRGB(24, 24, 30), nil, 10)
frame.Visible = false -- На телефоне по умолчанию скрыто, чтобы не закрывать обзор
Instance.new("UIStroke", frame).Color = Color3.fromRGB(60, 60, 75)

local uiScale = Instance.new("UIScale", frame)
local function updateScale()
	local cam = workspace.CurrentCamera
	if cam and cam.ViewportSize.Y < 450 then
		uiScale.Scale = math.clamp(cam.ViewportSize.Y / 450, 0.72, 1)
	else
		uiScale.Scale = 1
	end
end
updateScale()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

local header = make("Frame", frame, UDim2.new(1, 0, 0, 32), nil, Color3.fromRGB(32, 32, 40), nil, 10)
local title = make("TextLabel", header, UDim2.new(1, -38, 1, 0), UDim2.new(0, 10, 0, 0), Color3.fromRGB(32, 32, 40), "Движение", 0)
title.BackgroundTransparency, title.TextXAlignment = 1, Enum.TextXAlignment.Left
local closeBtn = make("TextButton", header, UDim2.new(0, 24, 0, 24), UDim2.new(1, -28, 0, 4), Color3.fromRGB(175, 55, 55), "✕", 6)

-- Перетаскивание окна за шапку
header.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		local startPos, startFrame = inp.Position, frame.Position
		local moveConn, endConn
		moveConn = UIS.InputChanged:Connect(function(m)
			if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
				local d = m.Position - startPos
				frame.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + d.X, startFrame.Y.Scale, startFrame.Y.Offset + d.Y)
			end
		end)
		endConn = UIS.InputEnded:Connect(function(e)
			if e == inp then moveConn:Disconnect() endConn:Disconnect() end
		end)
	end
end)

local body = make("Frame", frame, UDim2.new(1, -16, 1, -40), UDim2.new(0, 8, 0, 36), Color3.new(), nil, 0)
body.BackgroundTransparency = 1
Instance.new("UIListLayout", body).Padding = UDim.new(0, 6)

local modeBtn = make("TextButton", body, UDim2.new(1, 0, 0, 30), nil, Color3.fromRGB(50, 120, 215), "Режим: Рывок", 6)

-- Кнопка смены клавиши показывается только если есть клавиатура
local keyBtn
if not isMobile then
	keyBtn = make("TextButton", body, UDim2.new(1, 0, 0, 28), nil, Color3.fromRGB(38, 38, 46), "Клавиша: F", 6)
	keyBtn.MouseButton1Click:Connect(function()
		waitKey = true
		keyBtn.Text = "Нажмите клавишу..."
	end)
end

local function addRow(name, key, isAnim)
	local row = make("Frame", body, UDim2.new(1, 0, 0, 28), nil, Color3.fromRGB(34, 34, 42), nil, 6)
	local lbl = make("TextLabel", row, UDim2.new(0.58, 0, 1, 0), UDim2.new(0, 8, 0, 0), Color3.new(), name, 0)
	lbl.BackgroundTransparency, lbl.Font, lbl.TextSize, lbl.TextXAlignment = 1, Enum.Font.Gotham, 11, Enum.TextXAlignment.Left
	local box = make("TextBox", row, UDim2.new(0.38, -6, 0, 20), UDim2.new(0.62, 0, 0, 4), Color3.fromRGB(20, 20, 26), tostring(cfg[key]), 4)
	box.TextSize = 11
	box.PlaceholderText = isAnim and "ID" or ""
	box.FocusLost:Connect(function()
		if isAnim then
			cfg[key] = box.Text:match("%d+") or ""
		else
			cfg[key] = math.max(0, tonumber(box.Text) or cfg[key])
		end
		box.Text = tostring(cfg[key])
	end)
	return box
end

local powerBox = addRow("Сила / Дист:", "Power")
addRow("Время (сек):", "Time")
addRow("КД (сек):", "CD")
addRow("Анимация ID:", "Anim", true)

menuBtn.MouseButton1Click:Connect(function() frame.Visible = not frame.Visible end)
closeBtn.MouseButton1Click:Connect(function() frame.Visible = false end)

modeBtn.MouseButton1Click:Connect(function()
	local toTp = cfg.Mode == "Dash"
	cfg.Mode = toTp and "Teleport" or "Dash"
	cfg.Power = toTp and 35 or 80
	powerBox.Text = tostring(cfg.Power)
	modeBtn.Text = toTp and "Режим: Телепорт" or "Режим: Рывок"
	actBtn.Text = toTp and "ТЕЛЕПОРТ" or "РЫВОК"
	local col = toTp and Color3.fromRGB(135, 75, 195) or Color3.fromRGB(50, 120, 215)
	modeBtn.BackgroundColor3, actBtn.BackgroundColor3 = col, col
end)

local function run()
	if not canUse then return end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end

	canUse = false
	actBtn.BackgroundTransparency = 0.6

	if cfg.Mode == "Dash" then
		local cam, track = workspace.CurrentCamera, nil
		if cfg.Anim ~= "" then
			pcall(function()
				local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
				local anim = Instance.new("Animation")
				anim.AnimationId = "rbxassetid://" .. cfg.Anim
				track = animator:LoadAnimation(anim)
				track:Play()
			end)
		end
		if cam then TweenService:Create(cam, TweenInfo.new(0.1), {FieldOfView = 82}):Play() end

		local att = Instance.new("Attachment", hrp)
		local lv = Instance.new("LinearVelocity", hrp)
		lv.Attachment0, lv.MaxForce = att, 100000
		lv.VectorVelocity = hrp.CFrame.LookVector * cfg.Power

		task.wait(cfg.Time)
		lv:Destroy()
		att:Destroy()
		if track then track:Stop(0.1) end
		if cam then TweenService:Create(cam, TweenInfo.new(0.2), {FieldOfView = 70}):Play() end
	else
		remote:FireServer("Teleport", cfg.Power)
	end

	task.wait(cfg.CD)
	canUse = true
	actBtn.BackgroundTransparency = 0.1
end

actBtn.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		run()
	end
end)

UIS.InputBegan:Connect(function(inp, gp)
	if waitKey and keyBtn and inp.UserInputType == Enum.UserInputType.Keyboard then
		cfg.Key, waitKey = inp.KeyCode, false
		keyBtn.Text = "Клавиша: " .. cfg.Key.Name
	elseif not gp and inp.KeyCode == cfg.Key then
		run()
	end
end)
