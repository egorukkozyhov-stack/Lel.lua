loadstring(game:HttpGet(local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Настройки строительства
local blockSize = Vector3.new(4, 4, 4)
local distance = 8 -- расстояние от игрока
local material = Enum.Material.SmoothPlastic
local color = BrickColor.new("Bright blue")

-- Переменные для позиционирования
local currentPart = nil
local previewPart = nil
local buildMode = false

-- Создание панели инструментов GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BuildGUI"
screenGui.Parent = player.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 100)
frame.Position = UDim2.new(0, 10, 0, 10)
frame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
frame.BackgroundTransparency = 0.3
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 25)
title.Text = "🚢 Построй корабль"
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 80, 0, 30)
toggleBtn.Position = UDim2.new(0, 10, 0, 35)
toggleBtn.Text = "Включить"
toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 14
toggleBtn.Parent = frame

local colorBtn = Instance.new("TextButton")
colorBtn.Size = UDim2.new(0, 80, 0, 30)
colorBtn.Position = UDim2.new(0, 100, 0, 35)
colorBtn.Text = "Цвет"
colorBtn.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
colorBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
colorBtn.Font = Enum.Font.GothamBold
colorBtn.TextSize = 14
colorBtn.Parent = frame

local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.new(0, 80, 0, 30)
clearBtn.Position = UDim2.new(0, 10, 0, 70)
clearBtn.Text = "Очистить"
clearBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
clearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
clearBtn.Font = Enum.Font.GothamBold
clearBtn.TextSize = 14
clearBtn.Parent = frame

-- Функция создания превью блока
local function createPreview()
    if previewPart then previewPart:Destroy() end
    previewPart = Instance.new("Part")
    previewPart.Size = blockSize
    previewPart.BrickColor = BrickColor.new("Bright green")
    previewPart.Material = Enum.Material.ForceField
    previewPart.Anchored = true
    previewPart.CanCollide = false
    previewPart.Transparency = 0.5
    previewPart.Parent = workspace
    return previewPart
end

-- Функция получения позиции для блока
local function getPlacementPosition()
    local lookVector = rootPart.CFrame.LookVector
    local position = rootPart.Position + lookVector * distance
    -- Округление до размера блока
    position = Vector3.new(
        math.floor(position.X / blockSize.X + 0.5) * blockSize.X,
        math.floor(position.Y / blockSize.Y + 0.5) * blockSize.Y,
        math.floor(position.Z / blockSize.Z + 0.5) * blockSize.Z
    )
    return position
end

-- Функция размещения блока
local function placeBlock()
    if not buildMode then return end
    local position = getPlacementPosition()
    
    local part = Instance.new("Part")
    part.Size = blockSize
    part.Position = position
    part.BrickColor = color
    part.Material = material
    part.Anchored = true
    part.CanCollide = true
    part.Parent = workspace
end

-- Функция удаления блока
local function removeBlock()
    if not buildMode then return end
    local position = getPlacementPosition()
    local halfSize = blockSize / 2
    
    for _, part in pairs(workspace:GetChildren()) do
        if part:IsA("Part") and part.Anchored and part ~= previewPart and part ~= rootPart then
            local distance = (part.Position - position).Magnitude
            if distance < blockSize.Magnitude / 2 then
                part:Destroy()
                return
            end
        end
    end
end

-- Обновление превью
local function updatePreview()
    if not buildMode then 
        if previewPart then previewPart:Destroy() previewPart = nil end
        return 
    end
    
    if not previewPart then createPreview() end
    local position = getPlacementPosition()
    previewPart.Position = position
end

-- Цикл обновления
game:GetService("RunService").Heartbeat:Connect(updatePreview)

-- Обработка кликов
mouse.Button1Down:Connect(placeBlock)
mouse.Button2Down:Connect(removeBlock)

-- Управление режимом
toggleBtn.MouseButton1Click:Connect(function()
    buildMode = not buildMode
    if buildMode then
        toggleBtn.Text = "Выключить"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
        createPreview()
    else
        toggleBtn.Text = "Включить"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
        if previewPart then previewPart:Destroy() previewPart = nil end
    end
end)

-- Смена цвета
colorBtn.MouseButton1Click:Connect(function()
    local colors = {
        BrickColor.new("Bright blue"),
        BrickColor.new("Bright red"),
        BrickColor.new("Bright green"),
        BrickColor.new("Bright yellow"),
        BrickColor.new("White"),
        BrickColor.new("Black"),
        BrickColor.new("Brown"),
        BrickColor.new("Dark gray")
    }
    local currentIndex = 1
    for i, c in pairs(colors) do
        if c == color then currentIndex = i break end
    end
    currentIndex = currentIndex % #colors + 1
    color = colors[currentIndex]
    colorBtn.BackgroundColor3 = color.Color
end)

-- Очистка всех блоков
clearBtn.MouseButton1Click:Connect(function()
    for _, part in pairs(workspace:GetChildren()) do
        if part:IsA("Part") and part.Anchored and part ~= previewPart and part ~= rootPart and part.Parent ~= character then
            part:Destroy()
        end
    end
end)

-- Управление с клавиатуры (движение)
local speed = 0.5
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.W then
        rootPart.CFrame = rootPart.CFrame + rootPart.CFrame.LookVector * speed
    elseif input.KeyCode == Enum.KeyCode.S then
        rootPart.CFrame = rootPart.CFrame - rootPart.CFrame.LookVector * speed
    elseif input.KeyCode == Enum.KeyCode.A then
        rootPart.CFrame = rootPart.CFrame - rootPart.CFrame.RightVector * speed
    elseif input.KeyCode == Enum.KeyCode.D then
        rootPart.CFrame = rootPart.CFrame + rootPart.CFrame.RightVector * speed
    elseif input.KeyCode == Enum.KeyCode.Space then
        rootPart.CFrame = rootPart.CFrame + Vector3.new(0, speed, 0)
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
        rootPart.CFrame = rootPart.CFrame - Vector3.new(0, speed, 0)
    end
end)))()
