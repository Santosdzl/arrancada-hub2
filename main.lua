
-- ARRANCADA HUB | COLETA AUTOMATICA V2

local busy = {}
local lastAttempt = {}
local collectedAttempts = 0

local function classifyPrompt(prompt)
    local current = prompt.Parent

    while current and current ~= workspace do
        local name = current.Name:lower()

        -- Doces permanentes
        if name == "candy" or name:find("doce")
            or name == "seasonalpickups" then
            return "candy"
        end

        -- Drops de dinheiro
        if name == "livemoneydrops"
            or name:find("money")
            or name:find("cash")
            or name:find("drop") then
            return "money"
        end

        current = current.Parent
    end

    return nil
end

local function getPromptPart(prompt)
    local parent = prompt.Parent

    if parent and parent:IsA("BasePart") then
        return parent
    end

    if parent then
        return parent:FindFirstAncestorWhichIsA("BasePart")
    end

    return nil
end

local function interact(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then
        return
    end

    if not prompt.Enabled or busy[prompt] then
        return
    end

    local category = classifyPrompt(prompt)

    if category == "candy" and not settings.candy then
        return
    end

    if category == "money" and not settings.money then
        return
    end

    if not category then return end

    if typeof(fireproximityprompt) ~= "function" then
        status.Text = "Delta sem suporte a prompt"
        return
    end

    local character = player.Character
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    local part = getPromptPart(prompt)

    if not root or not part then return end

    local distance = (root.Position - part.Position).Magnitude

    if distance > prompt.MaxActivationDistance then
        return
    end

    local now = os.clock()

    if lastAttempt[prompt]
        and now - lastAttempt[prompt] < 2 then
        return
    end

    lastAttempt[prompt] = now
    busy[prompt] = true

    task.spawn(function()
        local success = pcall(function()
            fireproximityprompt(prompt)
        end)

        if success then
            collectedAttempts += 1
            status.Text = category == "candy"
                and "Interacao com doce enviada"
                or "Interacao com drop enviada"
        else
            status.Text = "Falha na interacao"
        end

        task.wait(1)
        busy[prompt] = nil
    end)
end

-- Detecta prompts que aparecem
ProximityPromptService.PromptShown:Connect(function(prompt)
    interact(prompt)
end)

-- Busca contínua no mapa
task.spawn(function()
    while gui.Parent do
        if settings.money or settings.candy then
            local descendants = workspace:GetDescendants()

            for _, object in ipairs(descendants) do
                if object:IsA("ProximityPrompt") then
                    interact(object)
                end
            end
        end

        task.wait(0.8)
    end
end)

-- Estado do sistema
task.spawn(function()
    while gui.Parent do
        if settings.candy then
            status.Text = "Coleta de doces ativa"
        elseif settings.money then
            status.Text = "Coleta de drops ativa"
        elseif settings.race then
            status.Text = "Corrida: automacao pendente"
        else
            status.Text = "Sistema aguardando"
        end

        task.wait(2)
    end
end)

print("ARRANCADA HUB | COLETA V2 carregada")
