local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.ResetOnSpawn = false

local cfg = {Key = Enum.KeyCode.F, Mode = "Dash", Power = 80, Time = 0.2, CD = 1, Anim = "0"}
local canUse, waitKey = true, false

local function makeUI(cls, parent, size, pos, color, text, round)
	local obj = Instance.new(cls, parent)
	obj.Size, obj.Position, obj.BackgroundColor3 = size, pos, color
	obj.BorderSizePixel = 0
	if text then
		obj.Text, obj.TextColor3 = text, Color3.new(1, 1, 1)
		obj.Font, obj.TextSize = Enum.Font.GothamBold, 13
	end
	if round then Instance.new("UICorner", obj).CornerRadius = round end
	return obj
end

-- Кнопка действия (для телефона и ПК) и кнопка меню
local actBtn = makeUI("TextButton", gui, UDim2.new(0, 80, 0, 80), UDim2.new(1, -105, 1, -160), Color3.fromRGB(45, 120, 210), "РЫВОК", UDim.new(1, 0))
local menuBtn = makeUI("TextButton", gui, UDim2.new(0, 40, 0, 40), UDim2.new(0.02, 0, 0.2, 0), Color3.fromRGB(35, 35, 42), "⚙", UDim.new(1, 0))
local frame = makeUI("Frame", gui, UDim2.new(0, 230, 0, 255), UDim2.new(0.02, 48, 0.2, 0), Color3.fromRGB(26, 26, 32), nil, UDim.new(0, 8))
actBtn.Draggable, menuBtn.Draggable, frame.Draggable = true, true, true
actBtn.Active, menuBtn.Active, frame.Active = true, true, true

local modeBtn = makeUI("TextButton", frame, UDim2.new(1, -16, 0, 30), UDim2.new(0, 8, 0, 8), Color3.fromRGB(55, 110, 190), "Режим: Рывок", UDim.new(0, 6))
local keyBtn = makeUI("TextButton", frame, UDim2.new(1, -16, 0, 28), UDim2.new(0, 8, 0, 44), Color3.fromRGB(40, 40, 48), "Клавиша: F", UDim.new(0, 6))

local function addField(y, title, key, isStr)
	makeUI("TextLabel", frame, UDim2.new(0.55, 0, 0, 26), UDim2.new(0, 8, 0, y), Color3.fromRGB(26, 26, 32), title).TextXAlignment = Enum.TextXAlignment.Left
	local box = makeUI("TextBox", frame, UDim2.new(0.38, -8, 0, 26), UDim2.new(0.62, 0, 0, y), Color3.fromRGB(40, 40, 48), tostring(cfg[key]), UDim.new(0, 5))
	box.FocusLost:Connect(function()
		cfg[key] = isStr and (box.Text:match("%d+") or "0") or (tonumber(box.Text) or cfg[key])
		box.Text = tostring(cfg[key])
	end)
	return box
end

local powerBox = addField(80, "Сила / Дист:", "Power")
addField(114, "Время (сек):", "Time")
addField(148, "КД (сек):", "CD")
addField(182, "ID анимации:", "Anim", true)
local closeBtn = makeUI("TextButton", frame, UDim2.new(1, -16, 0, 28), UDim2.new(0, 8, 0, 218), Color3.fromRGB(160, 55, 55), "Закрыть", UDim.new(0, 6))

-- Управление меню
menuBtn.Activated:Connect(function() frame.Visible = not frame.Visible end)
closeBtn.Activated:Connect(function() frame.Visible = false end)

modeBtn.Activated:Connect(function()
	local isDash = cfg.Mode == "Dash"
	cfg.Mode = isDash and "Teleport" or "Dash"
	cfg.Power = isDash and 35 or 80
	powerBox.Text = tostring(cfg.Power)
	modeBtn.Text = isDash and "Режим: Телепорт" or "Режим: Рывок"
	actBtn.Text = isDash and "ТЕЛЕПОРТ" or "РЫВОК"
	modeBtn.BackgroundColor3 = isDash and Color3.fromRGB(130, 75, 185) or Color3.fromRGB(55, 110, 190)
	actBtn.BackgroundColor3 = modeBtn.BackgroundColor3
end)

keyBtn.Activated:Connect(function()
	waitKey = true
	keyBtn.Text = "Нажмите клавишу..."
end)

-- Рывок (с анимацией) или прямой телепорт (без анимации)
local function run()
	if not canUse then return end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end

	canUse = false
	actBtn.BackgroundTransparency = 0.6

	if cfg.Mode == "Dash" then
		local cam = workspace.CurrentCamera
		local track
		if cfg.Anim ~= "0" then
			local anim = Instance.new("Animation")
			anim.AnimationId = "rbxassetid://" .. cfg.Anim
			track = hum:LoadAnimation(anim)
			track:Play()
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
		hrp.AssemblyLinearVelocity = Vector3.zero
		char:PivotTo(hrp.CFrame * CFrame.new(0, 0, -cfg.Power))
	end

	task.wait(cfg.CD)
	canUse = true
	actBtn.BackgroundTransparency = 0.15
end

actBtn.Activated:Connect(run)
UIS.InputBegan:Connect(function(inp, gp)
	if waitKey and inp.UserInputType == Enum.UserInputType.Keyboard then
		cfg.Key, waitKey = inp.KeyCode, false
		keyBtn.Text = "Клавиша: " .. cfg.Key.Name
	elseif not gp and inp.KeyCode == cfg.Key then
		run()
	end
end)
