
--==================================================
-- ARRANCADA HUB v2.2
-- Menu integrado + diagnostico automatico
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- Evitar duplicacao
local GUI_NAME = "ARRANCADA_HUB"
local function getParent()
    if gethui then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    return player:WaitForChild("PlayerGui")
end

local parent = getParent()
local old = parent:FindFirstChild(GUI_NAME)
if old then old:Destroy() end

-- ESTADO
local states = {
    doces = false,
    dinheiro = false,
    eventos = false,
    diagnostico = false
}

local report = {}

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.Parent = parent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(390, 440)
main.Position = UDim2.new(0.5, -195, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(18, 21, 29)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 10)

local function make(class, props, parentObject)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parentObject
    return obj
end

-- CABECALHO
local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Color3.fromRGB(28, 91, 160),
    BorderSizePixel = 0
}, main)

local title = make("TextLabel", {
    Size = UDim2.new(1, -85, 1, 0),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "ARRANCADA HUB v2.2",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

local minimize = make("TextButton", {
    Size = UDim2.fromOffset(35, 30),
    Position = UDim2.new(1, -42, 0, 6),
    Text = "-",
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    TextColor3 = Color3.new(1,1,1),
    BackgroundColor3 = Color3.fromRGB(40, 55, 75)
}, header)

-- ARRASTAR
local dragging = false
local dragStart, startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- CORPO
local body = make("Frame", {
    Position = UDim2.fromOffset(0, 43),
    Size = UDim2.new(1, 0, 1, -43),
    BackgroundTransparency = 1
}, main)

local nav = make("Frame", {
    Size = UDim2.new(1, -16, 0, 38),
    Position = UDim2.fromOffset(8, 5),
    BackgroundTransparency = 1
}, body)

local content = make("ScrollingFrame", {
    Position = UDim2.fromOffset(8, 48),
    Size = UDim2.new(1, -16, 1, -56),
    BackgroundColor3 = Color3.fromRGB(12, 15, 22),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, body)

Instance.new("UICorner", content).CornerRadius =
    UDim.new(0, 7)

local layout = make("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, content)

local padding = make("UIPadding", {
    PaddingTop = UDim.new(0, 9),
    PaddingLeft = UDim.new(0, 9),
    PaddingRight = UDim.new(0, 9),
    PaddingBottom = UDim.new(0, 9)
}, content)

local function clearContent()
    for _, obj in ipairs(content:GetChildren()) do
        if obj ~= layout and obj ~= padding then
            obj:Destroy()
        end
    end
end

local function label(text, color)
    return make("TextLabel", {
        Size = UDim2.new(1, -4, 0, 32),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Color3.fromRGB(225,230,240),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    }, content)
end

local function button(text, callback, color)
    local b = make("TextButton", {
        Size = UDim2.new(1, -4, 0, 37),
        BackgroundColor3 = color or Color3.fromRGB(35, 75, 120),
        Text = text,
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0
    }, content)

    Instance.new("UICorner", b).CornerRadius =
        UDim.new(0, 6)

    b.MouseButton1Click:Connect(callback)
    return b
end

-- DIAGNOSTICO
local function getCount(path)
    local obj = workspace
    for part in string.gmatch(path, "[^%.]+") do
        obj = obj and obj:FindFirstChild(part)
    end
    return obj
end

local function countModels(folder)
    if not folder then return 0 end
    local n = 0
    for _, obj in ipairs(folder:GetChildren()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then
            n += 1
        end
    end
    return n
end

local function scan()
    report = {}

    local candy = getCount("SeasonalPickups")
    local money = getCount("LiveMoneyDrops")
    local scenes = getCount("SeasonalEventScenes")

    table.insert(report, "ARRANCADA HUB - DIAGNOSTICO")
    table.insert(report, "Jogador: " .. player.Name)
    table.insert(report, "")

    table.insert(report, "DOCES:")
    table.insert(report, "Modelos: " ..
        countModels(candy))

    if candy then
        for _, obj in ipairs(candy:GetChildren()) do
            table.insert(report, obj:GetFullName())
        end
    end

    table.insert(report, "")
    table.insert(report, "DINHEIRO:")
    table.insert(report, "Objetos: " ..
        countModels(money))

    if money then
        for _, obj in ipairs(money:GetChildren()) do
            table.insert(report, obj:GetFullName())
        end
    end

    table.insert(report, "")
    table.insert(report, "EVENTOS:")

    if scenes then
        for _, obj in ipairs(scenes:GetDescendants()) do
            if obj:IsA("ProximityPrompt")
            or obj:IsA("ClickDetector") then
                table.insert(report, obj:GetFullName())
            end
        end
    end

    table.insert(report, "")
    table.insert(report, "REMOTES:")

    for _, obj in ipairs(RS:GetDescendants()) do
        if obj:IsA("RemoteEvent")
        or obj:IsA("RemoteFunction") then
            table.insert(report, obj:GetFullName())
        end
    end
end

-- ABAS
local function setTab(name)
    clearContent()

    if name == "FARM" then
        label("SISTEMAS DE COLETA", Color3.fromRGB(80,180,255))

        label("Doces encontrados: " ..
            countModels(getCount("SeasonalPickups")))

        label("Objetos de dinheiro: " ..
            countModels(getCount("LiveMoneyDrops")))

        local function toggle(key, titleText)
            local b
            local function update()
                b.Text = titleText .. ": " ..
                    (states[key] and "ON" or "OFF")
                b.BackgroundColor3 = states[key]
                    and Color3.fromRGB(35,130,75)
                    or Color3.fromRGB(80,55,55)
            end

            b = button(titleText .. ": OFF", function()
                states[key] = not states[key]
                update()
            end)
            update()
        end

        toggle("doces", "Monitorar doces")
        toggle("dinheiro", "Monitorar dinheiro")

        label("Monitoramento identifica os objetos. A coleta automatica ainda depende da validacao do jogo.",
            Color3.fromRGB(230,190,100))

    elseif name == "EVENTOS" then
        label("EVENTOS E RECOMPENSAS",
            Color3.fromRGB(80,180,255))

        local scenes = getCount("SeasonalEventScenes")

        label("Cenario de eventos: " ..
            (scenes and "Encontrado" or "Nao encontrado"))

        local gift = getCount("CommunityGift")
        label("Presente comunitario: " ..
            (gift and "Encontrado" or "Nao encontrado"))

        button("ATUALIZAR EVENTOS", function()
            setTab("EVENTOS")
        end)

        label("Os eventos podem exigir interacao ou requisitos do servidor.")
        label("Nenhum Remote desconhecido sera acionado automaticamente.")

    elseif name == "CONFIG" then
        label("CONFIGURACOES E DIAGNOSTICO",
            Color3.fromRGB(80,180,255))

        button("EXECUTAR DIAGNOSTICO", function()
            scan()
            label("Diagnostico atualizado!")
        end)

        button("COPIAR RELATORIO", function()
            scan()
            local data = table.concat(report, "\n")

            if setclipboard then
                local ok = pcall(setclipboard, data)
                label(ok and "Relatorio copiado!" or
                    "Nao foi possivel copiar.")
            else
                label("Copie o relatorio pelo console.")
                print(data)
            end
        end)

        button("DESATIVAR TODAS", function()
            for key in pairs(states) do
                states[key] = false
            end
            setTab("CONFIG")
            label("Todos os monitoramentos desligados.")
        end)

        label("Versao 2.2")
        label("Jogador: " .. player.Name)
    end
end

local tabs = {"FARM", "EVENTOS", "CONFIG"}

for i, name in ipairs(tabs) do
    local b = make("TextButton", {
        Size = UDim2.new(1/3, -4, 1, 0),
        Position = UDim2.new((i-1)/3, 0, 0, 0),
        BackgroundColor3 = Color3.fromRGB(35, 75, 120),
        Text = name,
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 11
    }, nav)

    b.MouseButton1Click:Connect(function()
        setTab(name)
    end)
end

local minimized = false

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    main.Size = minimized
        and UDim2.fromOffset(390, 42)
        or UDim2.fromOffset(390, 440)
    minimize.Text = minimized and "+" or "-"
end)

-- MONITORAMENTO
task.spawn(function()
    while gui.Parent do
        if states.doces then
            local folder = getCount("SeasonalPickups")
            if folder then
                -- Apenas identifica objetos; nao coleta.
                local total = countModels(folder)
            end
        end

        if states.dinheiro then
            local folder = getCount("LiveMoneyDrops")
            if folder then
                -- Apenas identifica objetos; nao coleta.
                local total = countModels(folder)
            end
        end

        task.wait(2)
    end
end)

setTab("FARM")

print("[ARRANCADA HUB] v2.2 carregado!")
