
--[[
    ARRANCADA HUB 3.0
    Painel mobile para Roblox
    Coleta de doces por ProximityPrompt
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ProximityPromptService = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local settings = {
    candy = false,
    money = false,
    race = false
}

local running = true
local busy = {}

-- INTERFACE
local gui = Instance.new("ScreenGui")
gui.Name = "ArrancadaHub"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(260, 300)
frame.Position = UDim2.new(0.5, -130, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -15, 0, 40)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "ARRANCADA HUB 3.0"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 35)
status.Position = UDim2.fromOffset(10, 45)
status.BackgroundTransparency = 1
status.Text = "Sistema iniciado"
status.TextColor3 = Color3.fromRGB(180, 180, 180)
status.TextSize = 12
status.Parent = frame

local function createButton(text, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 38)
    button.Position = UDim2.fromOffset(10, y)
    button.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextSize = 13
    button.Font = Enum.Font.GothamBold
    button.Parent = frame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = button

    button.MouseButton1Click:Connect(callback)
    return button
end

local function toggle(name, button, label)
    settings[name] = not settings[name]
    button.Text = label .. (settings[name] and " [ON]" or " [OFF]")
end

local candyButton
local moneyButton
local raceButton

candyButton = createButton("DOCES [OFF]", 90, function()
    toggle("candy", candyButton, "DOCES")
end)

moneyButton = createButton("DINHEIRO [OFF]", 135, function()
    toggle("money", moneyButton, "DINHEIRO")
end)

raceButton = createButton("CORRIDA [OFF]", 180, function()
    toggle("race", raceButton, "CORRIDA")
end)

createButton("DESLIGAR TUDO", 230, function()
    settings.candy = false
    settings.money = false
    settings.race = false

    candyButton.Text = "DOCES [OFF]"
    moneyButton.Text = "DINHEIRO [OFF]"
    raceButton.Text = "CORRIDA [OFF]"

    status.Text = "Automações desligadas"
end)

-- LOCALIZAÇÃO DE DOCES
local function isCandyPrompt(prompt)
    local current = prompt.Parent

    while current and current ~= Workspace do
        local name = current.Name:lower()

        if name:find("candy") or name:find("doce") then
            return true
        end

        current = current.Parent
    end

    return false
end

local function getPart(prompt)
    local current = prompt.Parent

    while current and current ~= Workspace do
        if current:IsA("BasePart") then
            return current
        end

        current = current.Parent
    end

    return nil
end

-- COLETA
local function collect(prompt)
    if not running or not settings.candy then return end
    if not prompt:IsA("ProximityPrompt") then return end
    if not prompt.Enabled or busy[prompt] then return end
    if not isCandyPrompt(prompt) then return end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local part = getPart(prompt)

    if not root or not part then return end

    local distance = (root.Position - part.Position).Magnitude

    if distance > prompt.MaxActivationDistance then return end

    if typeof(fireproximityprompt) ~= "function" then
        status.Text = "Executor sem suporte"
        return
    end

    busy[prompt] = true

    task.spawn(function()
        local ok = pcall(function()
            fireproximityprompt(prompt)
        end)

        status.Text = ok and "Interação enviada" or "Falha na interação"

        task.wait(2)
        busy[prompt] = nil
    end)
end

-- DETECÇÃO CONTÍNUA
task.spawn(function()
    while running and gui.Parent do
        if settings.candy then
            for _, object in ipairs(Workspace:GetDescendants()) do
                if object:IsA("ProximityPrompt") then
                    collect(object)
                end
            end
        end

        task.wait(1)
    end
end)

ProximityPromptService.PromptShown:Connect(collect)

-- STATUS
task.spawn(function()
    while running and gui.Parent do
        if settings.candy then
            status.Text = "Farm de doces ativada"
        elseif settings.money then
            status.Text = "Dinheiro: aguardando integração"
        elseif settings.race then
            status.Text = "Corrida: aguardando integração"
        else
            status.Text = "Sistema pronto"
        end

        task.wait(1)
    end
end)

print("ARRANCADA HUB 3.0 carregado")

