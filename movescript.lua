local Players,UIS,RunService,RS=game:GetService("Players"),game:GetService("UserInputService"),game:GetService("RunService"),game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local cfg={Mode="Dash",Dist=30,Time=0.18,CD=0.35,H=0.2,Wall=true,HuntSpeed=120,HuntRange=80,HitDist=2.0,Retreat=12,HuntCD=0.25,Key=Enum.KeyCode.F,AutoKey=Enum.KeyCode.G,MenuKey=Enum.KeyCode.M}
local busy,onCD,open,auto=false,false,true,false
local gui=Instance.new("ScreenGui",player:WaitForChild("PlayerGui"))
gui.ResetOnSpawn=false
local function mkBtn(p,s,pos,t,c)
local b=Instance.new("TextButton",p)
b.Size,b.Position,b.Text,b.BackgroundColor3,b.TextColor3,b.Font,b.TextSize=s,pos,t,c,Color3.new(1,1,1),Enum.Font.GothamBold,11
Instance.new("UICorner",b).CornerRadius=UDim.new(0,5)
return b
end
local toggleBtn=mkBtn(gui,UDim2.new(0,120,0,26),UDim2.new(0,15,0.5,-195),"Меню [M]",Color3.fromRGB(30,30,40))
local dashBtn=mkBtn(gui,UDim2.new(0,110,0,38),UDim2.new(1,-125,0.65,0),"РЫВОК [F]",Color3.fromRGB(0,150,255))
local autoBtn=mkBtn(gui,UDim2.new(0,110,0,38),UDim2.new(1,-125,0.73,0),"ОХОТА [G]: ВЫКЛ",Color3.fromRGB(60,60,75))
local frame=Instance.new("Frame",gui)
frame.Size,frame.Position,frame.BackgroundColor3=UDim2.new(0,235,0,355),UDim2.new(0,15,0.5,-165),Color3.fromRGB(22,22,28)
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,8)
local list=Instance.new("UIListLayout",frame)
list.Padding,list.HorizontalAlignment=UDim.new(0,4),Enum.HorizontalAlignment.Center
local function addSec(txt)
local l=Instance.new("TextLabel",frame)
l.Size,l.BackgroundColor3,l.TextColor3,l.Font,l.TextSize,l.Text=UDim2.new(0.94,0,0,20),Color3.fromRGB(38,38,48),Color3.fromRGB(0,200,255),Enum.Font.GothamBold,11,txt
Instance.new("UICorner",l).CornerRadius=UDim.new(0,4)
end
local function addRow(name,getStr,onSub,onAdd)
local r=Instance.new("Frame",frame)
r.Size,r.BackgroundColor3=UDim2.new(0.94,0,0,25),Color3.fromRGB(30,30,38)
Instance.new("UICorner",r).CornerRadius=UDim.new(0,5)
local lbl=Instance.new("TextLabel",r)
lbl.Size,lbl.Position,lbl.BackgroundTransparency,lbl.TextColor3,lbl.Font,lbl.TextSize,lbl.TextXAlignment=UDim2.new(0.64,0,1,0),UDim2.new(0.04,0,0,0),1,Color3.new(1,1,1),Enum.Font.Gotham,11,Enum.TextXAlignment.Left
lbl.Text=name..": "..getStr()
if onSub then
mkBtn(r,UDim2.new(0,22,0,20),UDim2.new(0.73,0,0.5,-10),"-",Color3.fromRGB(50,50,65)).MouseButton1Click:Connect(function()onSub();lbl.Text=name..": "..getStr()end)
mkBtn(r,UDim2.new(0,22,0,20),UDim2.new(0.86,0,0.5,-10),"+",Color3.fromRGB(50,50,65)).MouseButton1Click:Connect(function()onAdd();lbl.Text=name..": "..getStr()end)
else
mkBtn(r,UDim2.new(0,62,0,20),UDim2.new(0.69,0,0.5,-10),"Сменить",Color3.fromRGB(0,120,210)).MouseButton1Click:Connect(function()onAdd();lbl.Text=name..": "..getStr()end)
end
end
addSec("Управление рывком [F]")
addRow("Режим",function()return cfg.Mode=="Dash"and"Рывок"or"Телепорт"end,nil,function()cfg.Mode=cfg.Mode=="Dash"and"Teleport"or"Dash";dashBtn.Text=(cfg.Mode=="Dash"and"РЫВОК ["or"ТП [")..cfg.Key.Name.."]"end)
addRow("Дистанция",function()return cfg.Dist end,function()cfg.Dist=math.max(5,cfg.Dist-5)end,function()cfg.Dist=cfg.Dist+5 end)
addRow("Время рывка",function()return cfg.Time.."с"end,function()cfg.Time=math.max(0.05,math.floor((cfg.Time-0.05)*100+0.5)/100)end,function()cfg.Time=math.floor((cfg.Time+0.05)*100+0.5)/100 end)
addRow("Запас высоты",function()return cfg.H end,function()cfg.H=math.max(0,math.floor((cfg.H-0.2)*10+0.5)/10)end,function()cfg.H=math.floor((cfg.H+0.2)*10+0.5)/10 end)
addRow("Стены",function()return cfg.Wall and"Стоп"or"Сквозь"end,nil,function()cfg.Wall=not cfg.Wall end)
addSec("Настройки авто-охоты [G]")
addRow("Скорость охоты",function()return cfg.HuntSpeed end,function()cfg.HuntSpeed=math.max(20,cfg.HuntSpeed-15)end,function()cfg.HuntSpeed=cfg.HuntSpeed+15 end)
addRow("Радиус поиска",function()return cfg.HuntRange end,function()cfg.HuntRange=math.max(15,cfg.HuntRange-15)end,function()cfg.HuntRange=cfg.HuntRange+15 end)
addRow("Дист. удара",function()return cfg.HitDist end,function()cfg.HitDist=math.max(1,math.floor((cfg.HitDist-0.5)*10+0.5)/10)end,function()cfg.HitDist=math.floor((cfg.HitDist+0.5)*10+0.5)/10 end)
addRow("Отскок назад",function()return cfg.Retreat end,function()cfg.Retreat=math.max(0,cfg.Retreat-2)end,function()cfg.Retreat=cfg.Retreat+2 end)
addRow("Пауза атак",function()return cfg.HuntCD.."с"end,function()cfg.HuntCD=math.max(0.05,math.floor((cfg.HuntCD-0.05)*100+0.5)/100)end,function()cfg.HuntCD=math.floor((cfg.HuntCD+0.05)*100+0.5)/100 end)
local function getGround(pos,char,root,params)
local hum=char:FindFirstChildOfClass("Humanoid")
local hip=(hum and hum.RigType==Enum.HumanoidRigType.R6)and 2 or(hum and hum.HipHeight or 2)
local down=workspace:Raycast(pos+Vector3.new(0,8,0),Vector3.new(0,-25,0),params)
return down and Vector3.new(pos.X,down.Position.Y+hip+root.Size.Y*0.5+cfg.H,pos.Z)or pos
end
local function faceTarget(root,target)
if not root or not target then return end
local flat=Vector3.new(target.Position.X,root.Position.Y,target.Position.Z)
if(flat-root.Position).Magnitude>0.05 then root.CFrame=CFrame.lookAt(root.Position,flat)end
end
local function doPunch(char,root,target)
faceTarget(root,target)
local hum,tool=char:FindFirstChildOfClass("Humanoid"),char:FindFirstChildOfClass("Tool")
if not tool and hum then
local bp=player.Backpack:FindFirstChildOfClass("Tool")
if bp then hum:EquipTool(bp);tool=bp end
end
if tool then pcall(function()tool:Activate()end)end
if type(mouse1click)=="function"then pcall(mouse1click)end
for _,v in ipairs(RS:GetDescendants())do
if v:IsA("RemoteEvent")then
local n=v.Name:lower()
if n:find("punch")or n:find("attack")or n:find("combat")or n=="m1"or n=="hit"then pcall(function()v:FireServer()end)end
end
end
end
local function moveStep(char,root,mDir,targetObj,maxD,mode,customSpeed)
if maxD<=0.2 then return end
busy=true
local hum=char:FindFirstChildOfClass("Humanoid")
if hum then hum.AutoRotate=false end
local params=RaycastParams.new()
params.FilterDescendantsInstances,params.FilterType={char},Enum.RaycastFilterType.Exclude
root.AssemblyLinearVelocity=Vector3.zero
if mode=="Teleport"then
local hit=cfg.Wall and workspace:Raycast(root.Position+Vector3.new(0,1.5,0),mDir*maxD,params)
local p=getGround(root.Position+mDir*(hit and math.max(0,hit.Distance-1.5)or maxD),char,root,params)
local look=targetObj and Vector3.new(targetObj.Position.X,p.Y,targetObj.Position.Z)or(p+mDir)
root.CFrame=CFrame.lookAt(p,look)
if hum then hum.AutoRotate=true end
busy=false
else
local speed=customSpeed or(maxD/cfg.Time)
local dur=maxD/speed
local moved,conn=0,nil
conn=RunService.Heartbeat:Connect(function(dt)
local step=math.min(speed*dt,maxD-moved)
local hit=cfg.Wall and workspace:Raycast(root.Position+Vector3.new(0,1.5,0),mDir*(step+1.5),params)
if moved>=maxD or hit or not root.Parent then
conn:Disconnect()
if hum then hum.AutoRotate=true end
busy=false
if root.Parent then root.AssemblyLinearVelocity=Vector3.zero end
return
end
local p=getGround(root.Position+mDir*step,char,root,params)
local look=(targetObj and targetObj.Parent)and Vector3.new(targetObj.Position.X,p.Y,targetObj.Position.Z)or(p+mDir)
root.CFrame=CFrame.lookAt(p,look)
root.AssemblyLinearVelocity=Vector3.zero
moved+=step
end)
task.wait(dur)
end
end
task.spawn(function()
while task.wait(0.05)do
if not auto or busy then continue end
local char=player.Character
local root,hum=char and char:FindFirstChild("HumanoidRootPart"),char and char:FindFirstChildOfClass("Humanoid")
if not root or not hum or hum.Health<=0 then continue end
local target,minD=nil,cfg.HuntRange
for _,p in ipairs(Players:GetPlayers())do
if p~=player and p.Character then
local tr,th=p.Character:FindFirstChild("HumanoidRootPart"),p.Character:FindFirstChildOfClass("Humanoid")
if tr and th and th.Health>0 and(tr.Position-root.Position).Magnitude<minD then minD,target=(tr.Position-root.Position).Magnitude,tr end
end
end
if target then
local flat=Vector3.new(target.Position.X,root.Position.Y,target.Position.Z)
local toT=(flat-root.Position).Unit
local app=math.max(0,minD-cfg.HitDist)
if app>0.3 then moveStep(char,root,toT,target,app,"Dash",cfg.HuntSpeed)end
doPunch(char,root,target)
task.wait(0.1)
if auto and cfg.Retreat>0 and target.Parent then
local away=(Vector3.new(root.Position.X,target.Position.Y,root.Position.Z)-target.Position).Unit
moveStep(char,root,away,target,cfg.Retreat,"Dash",cfg.HuntSpeed)
end
task.wait(cfg.HuntCD)
end
end
end)
local function toggleAuto()
auto=not auto
autoBtn.Text,autoBtn.BackgroundColor3="ОХОТА [G]: "..(auto and"ВКЛ"or"ВЫКЛ"),auto and Color3.fromRGB(40,170,90)or Color3.fromRGB(60,60,75)
end
local function runDash()
if busy or onCD then return end
local char=player.Character
local root=char and char:FindFirstChild("HumanoidRootPart")
if not root then return end
onCD,dashBtn.BackgroundColor3=true,Color3.fromRGB(90,90,100)
local dir=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z).Unit
moveStep(char,root,dir,nil,cfg.Dist,cfg.Mode)
task.wait(cfg.CD)
onCD,dashBtn.BackgroundColor3=false,Color3.fromRGB(0,150,255)
end
toggleBtn.MouseButton1Click:Connect(function()open=not open;frame.Visible=open end)
dashBtn.MouseButton1Click:Connect(runDash)
autoBtn.MouseButton1Click:Connect(toggleAuto)
UIS.InputBegan:Connect(function(i,gp)
if gp then return end
if i.KeyCode==cfg.Key then runDash()elseif i.KeyCode==cfg.AutoKey then toggleAuto()elseif i.KeyCode==cfg.MenuKey then open=not open;frame.Visible=open end
end)
