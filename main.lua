--==================================================
-- ARRANCADA HUB - DIAGNOSTICO v1.0
-- Inspecao segura de objetos do jogo
--==================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer

local guiName = "ARRANCADA_DIAGNOSTICO"

local function getParent()
    if gethui then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end

    return player:WaitForChild("PlayerGui")
end

local parent = getParent()

pcall(function()
    local old = parent:FindFirstChild(guiName)
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = guiName
gui.ResetOnSpawn = false
gui.Parent = parent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(330, 390)
main.Position = UDim2.new(0.5, -165, 0.5, -195)
main.BackgroundColor3 = Color3.fromRGB(20, 23, 31)
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 38)
title.BackgroundColor3 = Color3.fromRGB(35, 85, 150)
title.Text = "ARRANCADA - DIAGNOSTICO"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = main

local output = Instance.new("ScrollingFrame")
output.Position = UDim2.fromOffset(8, 46)
output.Size = UDim2.new(1, -16, 1, -100)
output.BackgroundColor3 = Color3.fromRGB(12, 15, 21)
output.BorderSizePixel = 0
output.ScrollBarThickness = 5
output.CanvasSize = UDim2.new()
output.Parent = main

local text = Instance.new("TextLabel")
text.Size = UDim2.new(1, -10, 0, 0)
text.Position = UDim2.fromOffset(5, 5)
text.BackgroundTransparency = 1
text.TextColor3 = Color3.fromRGB(220, 225, 235)
text.Font = Enum.Font.Code
text.TextSize = 10
text.TextXAlignment = Enum.TextXAlignment.Left
text.TextYAlignment = Enum.TextYAlignment.Top
text.TextWrapped = true
text.AutomaticSize = Enum.AutomaticSize.Y
text.Parent = output

local log = {}

local function add(value)
    table.insert(log, tostring(value))
    text.Text = table.concat(log, "\n")
    output.CanvasSize = UDim2.new(0, 0, 0, text.AbsoluteSize.Y + 15)
end

local function scan(root, label)
    add("")
    add("===== " .. label .. " =====")

    local count = 0

    for _, obj in ipairs(root:GetDescendants()) do
        local name = obj.Name:lower()

        local interesting =
            name:find("doce")
            or name:find("candy")
            or name:find("sweet")
            or name:find("collect")
            or name:find("coin")
            or name:find("race")
            or name:find("corrida")
            or name:find("reward")
            or name:find("event")
            or name:find("drop")
            or name:find("money")
            or obj:IsA("ProximityPrompt")
            or obj:IsA("ClickDetector")
            or obj:IsA("TouchTransmitter")

        if interesting then
            count += 1

            if count <= 100 then
                add(
                    obj.ClassName .. " | "
                    .. obj.Name .. " | "
                    .. obj:GetFullName()
                )
            end
        end
    end

    add("Total encontrado: " .. count)
end

local function runDiagnostic()
    log = {}
    text.Text = ""

    add("ARRANCADA HUB - RELATORIO")
    add("Jogador: " .. player.Name)
    add("Horario: " .. os.date("%H:%M:%S"))

    scan(workspace, "WORKSPACE")
    scan(ReplicatedStorage, "REPLICATED STORAGE")

    add("")
    add("===== REMOTES =====")

    local remoteCount = 0

    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent")
        or obj:IsA("RemoteFunction")
        or obj:IsA("BindableEvent")
        or obj:IsA("BindableFunction") then

            remoteCount += 1

            if remoteCount <= 100 then
                add(obj.ClassName .. " | " .. obj:GetFullName())
            end
        end
    end

    add("Total de remotes: " .. remoteCount)

    add("")
    add("===== TAGS DO JOGO =====")

    local ok, tags = pcall(function()
        return CollectionService:GetAllTags()
    end)

    if ok then
        for _, tag in ipairs(tags) do
            add("TAG: " .. tag)
        end
    end

    add("")
    add("===== FIM DO RELATORIO =====")
end

local scanButton = Instance.new("TextButton")
scanButton.Size = UDim2.new(0.48, 0, 0, 35)
scanButton.Position = UDim2.new(0.02, 0, 1, -43)
scanButton.BackgroundColor3 = Color3.fromRGB(35, 125, 80)
scanButton.Text = "ANALISAR"
scanButton.TextColor3 = Color3.new(1,1,1)
scanButton.Font = Enum.Font.GothamBold
scanButton.TextSize = 12
scanButton.Parent = main

local copyButton = Instance.new("TextButton")
copyButton.Size = UDim2.new(0.48, 0, 0, 35)
copyButton.Position = UDim2.new(0.50, 0, 1, -43)
copyButton.BackgroundColor3 = Color3.fromRGB(45, 95, 160)
copyButton.Text = "COPIAR RELATORIO"
copyButton.TextColor3 = Color3.new(1,1,1)
copyButton.Font = Enum.Font.GothamBold
copyButton.TextSize = 11
copyButton.Parent = main

scanButton.MouseButton1Click:Connect(runDiagnostic)

copyButton.MouseButton1Click:Connect(function()
    local report = table.concat(log, "\n")

    if setclipboard then
        local ok = pcall(setclipboard, report)
        copyButton.Text = ok and "COPIADO!" or "ERRO AO COPIAR"
    else
        copyButton.Text = "COPIA NAO DISPONIVEL"
        print(report)
    end
end)

runDiagnostic()

print("[ARRANCADA] Diagnostico carregado.")
