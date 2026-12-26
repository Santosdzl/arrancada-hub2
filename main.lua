-- ARRANCADA HUB - base integrada v2.0
-- Funciona como painel cliente; não inventa remotes nem altera dinheiro do servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "ARRANCADA_HUB"
pcall(function() local old = (gethui and gethui():FindFirstChild(GUI_NAME)) or playerGui:FindFirstChild(GUI_NAME); if old then old:Destroy() end end)
local parent = playerGui
if gethui then pcall(function() parent = gethui() end) end

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME; gui.ResetOnSpawn = false; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = parent
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(300, 365); frame.Position = UDim2.new(.5,-150,.5,-182)
frame.BackgroundColor3 = Color3.fromRGB(18,21,29); frame.BorderSizePixel = 0
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,12)
local stroke = Instance.new("UIStroke", frame); stroke.Color = Color3.fromRGB(55,105,165); stroke.Thickness = 1.5
local top = Instance.new("Frame", frame); top.Size = UDim2.new(1,0,0,42); top.BackgroundColor3 = Color3.fromRGB(29,73,119); top.BorderSizePixel = 0
Instance.new("UICorner", top).CornerRadius = UDim.new(0,12)
local title = Instance.new("TextLabel", top); title.Size = UDim2.new(1,-50,1,0); title.Position = UDim2.fromOffset(12,0); title.BackgroundTransparency = 1; title.Text = "ARRANCADA HUB  •  v2.0"; title.TextColor3 = Color3.new(1,1,1); title.Font = Enum.Font.GothamBold; title.TextSize = 13; title.TextXAlignment = Enum.TextXAlignment.Left
local minimize = Instance.new("TextButton", top); minimize.Size = UDim2.fromOffset(34,28); minimize.Position = UDim2.new(1,-40,0,7); minimize.Text = "—"; minimize.Font = Enum.Font.GothamBold; minimize.TextSize = 18; minimize.TextColor3 = Color3.new(1,1,1); minimize.BackgroundColor3 = Color3.fromRGB(42,90,140); Instance.new("UICorner", minimize).CornerRadius = UDim.new(0,7)
local body = Instance.new("Frame", frame); body.Position = UDim2.fromOffset(10,50); body.Size = UDim2.new(1,-20,1,-60); body.BackgroundTransparency = 1
local tabs = Instance.new("Frame", body); tabs.Size = UDim2.new(1,0,0,32); tabs.BackgroundTransparency = 1
local content = Instance.new("Frame", body); content.Position = UDim2.fromOffset(0,40); content.Size = UDim2.new(1,0,1,-40); content.BackgroundTransparency = 1
local status = Instance.new("TextLabel", content); status.Position = UDim2.new(0,0,1,-27); status.Size = UDim2.new(1,0,0,24); status.BackgroundTransparency = 1; status.TextColor3 = Color3.fromRGB(160,190,220); status.Font = Enum.Font.Gotham; status.TextSize = 10; status.TextXAlignment = Enum.TextXAlignment.Left; status.Text = "Pronto • aguardando"
local pages = {}; local activePage
local function makePage(name)
 local p=Instance.new("Frame",content); p.Size=UDim2.new(1,0,1,-32); p.BackgroundTransparency=1; p.Visible=false; pages[name]=p
 local b=Instance.new("TextButton",tabs); b.Size=UDim2.new(1/3,-4,1,0); b.Position=UDim2.new((#(function() local t={} for _ in pairs(pages) do table.insert(t,1) end return t end)()-1)/3,0,0,0); b.Text=name; b.Font=Enum.Font.GothamBold; b.TextSize=11; b.TextColor3=Color3.new(1,1,1); b.BackgroundColor3=Color3.fromRGB(38,48,64); Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
 b.MouseButton1Click:Connect(function() if activePage then activePage.Visible=false end; p.Visible=true; activePage=p end)
 return p
end
local farm=makePage("FARM"); local race=makePage("CORRIDA"); local cfg=makePage("CONFIG")
farm.Visible=true; activePage=farm
local function button(parentObj, text, y, color)
 local b=Instance.new("TextButton",parentObj); b.Size=UDim2.new(1,0,0,36); b.Position=UDim2.fromOffset(0,y); b.BackgroundColor3=color or Color3.fromRGB(38,48,64); b.TextColor3=Color3.new(1,1,1); b.Font=Enum.Font.GothamBold; b.TextSize=11; b.Text=text; Instance.new("UICorner",b).CornerRadius=UDim.new(0,7); return b
end
local function label(parentObj,text,y,height)
 local l=Instance.new("TextLabel",parentObj); l.Size=UDim2.new(1,0,0,height or 34); l.Position=UDim2.fromOffset(0,y); l.BackgroundTransparency=1; l.TextColor3=Color3.fromRGB(205,215,230); l.Font=Enum.Font.Gotham; l.TextSize=11; l.TextWrapped=true; l.TextXAlignment=Enum.TextXAlignment.Left; l.TextYAlignment=Enum.TextYAlignment.Center; l.Text=text; return l
end
local candyEnabled=false; local candyThread
local function getCandyParts()
 local root=workspace:FindFirstChild("SeasonalPickups")
 if not root then return {} end
 local found={}
 for _,obj in ipairs(root:GetDescendants()) do
  if obj:IsA("BasePart") and (obj.Name:lower():find("candy") or obj.Parent.Name:lower():find("candy")) then table.insert(found,obj) end
 end
 return found
end
local function candyLoop()
 while candyEnabled do
  local char=player.Character; local hrp=char and char:FindFirstChild("HumanoidRootPart")
  if hrp then
   local parts=getCandyParts(); local nearest,dist
   for _,part in ipairs(parts) do
    if part:IsDescendantOf(workspace) then local d=(part.Position-hrp.Position).Magnitude; if not dist or d<dist then nearest,dist=part,d end end
   end
   if nearest and dist and dist<180 then
    if typeof(firetouchinterest)=="function" then
     pcall(function() firetouchinterest(hrp,nearest,0); task.wait(.12); firetouchinterest(hrp,nearest,1) end)
    else status.Text="Doces: executor sem firetouchinterest" end
   end
   status.Text="Doces: "..#parts.." objetos detectados • coleta depende do servidor"
  else status.Text="Doces: aguardando personagem" end
  task.wait(1.2)
 end
end
button(farm,"DOCES: DESLIGADO  [TOCAR PARA LIGAR]",8,Color3.fromRGB(35,105,75)).MouseButton1Click:Connect(function()
 candyEnabled=not candyEnabled
 if candyEnabled then status.Text="Doces: automação iniciada"; task.spawn(candyLoop) else status.Text="Doces: desligado" end
end)
button(farm,"ANALISAR OBJETOS DE DOCES",52).MouseButton1Click:Connect(function() local n=#getCandyParts(); status.Text="Doces encontrados: "..n end)
label(farm,"A coleta tenta acionar o toque nos objetos Candy já existentes no mapa. O servidor ainda precisa aceitar a coleta.",98,65)
button(race,"ANALISAR PISTA / CORRIDA",8).MouseButton1Click:Connect(function()
 local strip=workspace:FindFirstChild("DragStrip",true)
 local remotes={}
 for _,v in ipairs(ReplicatedStorage:GetDescendants()) do if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then if v.Name:lower():find("race") or v.Name:lower():find("drag") then table.insert(remotes,v.Name) end end end
 status.Text="Pista: "..(strip and "DragStrip localizado" or "não localizada").." • remotes: "..table.concat(remotes,",")
end)
label(race,"Farm de corrida automática ainda não ativada: o cliente não conhece o protocolo de inscrição, largada e pagamento. Não envio chamadas inventadas para DragEvent/RaceInputProtocol.",58,100)
button(farm,"STATUS DE DINHEIRO",145).MouseButton1Click:Connect(function()
 local ls=player:FindFirstChild("leaderstats"); local vals={}
 if ls then for _,v in ipairs(ls:GetChildren()) do if v:IsA("ValueBase") then table.insert(vals,v.Name.."="..tostring(v.Value)) end end end
 status.Text=#vals>0 and table.concat(vals," | ") or "Dinheiro: nenhum leaderstat visível"
end)
button(cfg,"DESLIGAR TODAS AS AUTOMAÇÕES",8,Color3.fromRGB(130,55,55)).MouseButton1Click:Connect(function() candyEnabled=false; status.Text="Todas as automações desligadas" end)
button(cfg,"FECHAR PAINEL",52).MouseButton1Click:Connect(function() candyEnabled=false; gui:Destroy() end)
label(cfg,"Versão base integrada. Nenhum RemoteEvent de dinheiro ou corrida é disparado sem protocolo confirmado.",100,60)
minimize.MouseButton1Click:Connect(function() body.Visible=not body.Visible; frame.Size=body.Visible and UDim2.fromOffset(300,365) or UDim2.fromOffset(300,42) end)
-- Arrastar painel em toque ou mouse
local dragging=false; local dragStart; local startPos
 top.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; dragStart=input.Position; startPos=frame.Position end end)
 top.InputChanged:Connect(function(input) if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then local d=input.Position-dragStart; frame.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y) end end)
 UIS.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
print("[ARRANCADA HUB] painel integrado carregado")
