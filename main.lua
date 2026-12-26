
-- ARRANCADA HUB | FARM EDITION
-- Roblox / Delta Mobile
-- Interface e automacao de interacoes disponiveis.

local Players = game:GetService("Players")
local ProximityPromptService =
    game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local previous = playerGui:FindFirstChild("ARRANCADA_FARM")
if previous then previous:Destroy() end

local settings = {
    money = false,
    race = false,
    candy = false,
    minimized = false
}

local gui = Instance.new("ScreenGui")
gui.Name = "ARRANCADA_FARM"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(280, 290)
main.Position = UDim2.new(0.5, -140, 0.5, -145)
main.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 12)

local function create(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local header = create("TextLabel", {
    Size = UDim2.new(1, -45, 0, 42),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "ARRANCADA | FARM",
    TextColor3 = Color3.fromRGB(255,255,255),
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local minimize = create("TextButton", {
    Size = UDim2.fromOffset(32, 30),
    Position = UDim2.new(1, -38, 0, 6),
    Text = "-",
    TextSize = 20,
    TextColor3 = Color3.new(1,1,1),
    BackgroundColor3 = Color3.fromRGB(45,50,65)
}, main)

local content = create("Frame", {
    Size = UDim2.new(1, 0, 1, -48),
    Position = UDim2.fromOffset(0, 48),
    BackgroundTransparency = 1
}, main)

local status = create("TextLabel", {
    Size = UDim2.new(1, -24, 0, 30),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "Sistema aguardando",
    TextColor3 = Color3.fromRGB(170,190,210),
    Font = Enum.Font.Gotham,
    TextSize = 11
}, content)

local function makeButton(text, y, callback)
    local b = create("TextButton", {
        Size = UDim2.new(1, -24, 0, 40),
        Position = UDim2.fromOffset(12, y),
        BackgroundColor3 = Color3.fromRGB(37,43,58),
        Text = text,
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        AutoButtonColor = true
    }, content)

    Instance.new("UICorner", b).CornerRadius =
        UDim.new(0, 8)

    b.MouseButton1Click:Connect(callback)
    return b
end

local function toggle(key, button, name)
    settings[key] = not settings[key]
    button.Text = name .. ": " ..
        (settings[key] and "ATIVADO" or "DESATIVADO")
    button.BackgroundColor3 = settings[key]
        and Color3.fromRGB(35,110,75)
        or Color3.fromRGB(37,43,58)
end

local moneyButton, raceButton, candyButton

moneyButton = makeButton("FARM DINHEIRO: DESATIVADO", 38,
    function()
        toggle("money", moneyButton, "FARM DINHEIRO")
    end)

raceButton = makeButton("FARM CORRIDA: DESATIVADO", 86,
    function()
        toggle("race", raceButton, "FARM CORRIDA")
    end)

candyButton = makeButton("FARM DOCES: DESATIVADO", 134,
    function()
        toggle("candy", candyButton, "FARM DOCES")
    end)

makeButton("PARAR TODAS AS FARMS", 182, function()
    settings.money = false
    settings.race = false
    settings.candy = false

    moneyButton.Text = "FARM DINHEIRO: DESATIVADO"
    raceButton.Text = "FARM CORRIDA: DESATIVADO"
    candyButton.Text = "FARM DOCES: DESATIVADO"

    status.Text = "Todas as funcoes desligadas"
end)

minimize.MouseButton1Click:Connect(function()
    settings.minimized = not settings.minimized
    content.Visible = not settings.minimized
    main.Size = settings.minimized
        and UDim2.fromOffset(280,45)
        or UDim2.fromOffset(280,290)
end)

-- Interacoes somente por prompts visiveis e autorizados.
local function relevant(prompt)
    local name = prompt:GetFullName():lower()

    if settings.candy and
        (name:find("candy") or name:find("doce")) then
        return true
    end

    if settings.money and
        (name:find("cash") or name:find("money") or
         name:find("coin") or name:find("drop")) then
        return true
    end

    return false
end

local busy = {}

local function interact(prompt)
    if not relevant(prompt) then return end
    if not prompt.Enabled or busy[prompt] then return end

    local character = player.Character
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    local part = prompt.Parent
    if not root or not part:IsA("BasePart") then return end

    if (root.Position-part.Position).Magnitude >
        prompt.MaxActivationDistance then return end

    busy[prompt] = true

    task.spawn(function()
        pcall(function()
            fireproximityprompt(prompt)
        end)
        task.wait(1)
        busy[prompt] = nil
    end)
end

ProximityPromptService.PromptShown:Connect(function(prompt)
    interact(prompt)
end)

task.spawn(function()
    while gui.Parent do
        if settings.race then
            status.Text =
                "Corrida ativada - aguardando interacao valida"
        elseif settings.money or settings.candy then
            status.Text =
                "Coleta ativada - aguardando itens proximos"
        else
            status.Text = "Sistema aguardando"
        end
        task.wait(1)
    end
end)

print("ARRANCADA FARM carregado")
