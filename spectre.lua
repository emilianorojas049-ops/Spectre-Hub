-- ==========================================================
-- SPECTRE HUB / RIVALS - FOV AZUL + ESP + AIMBOT + AURA ENEMIGA
-- ==========================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- CONFIGURACIÓN DE FUNCIONES (ESTADOS INDEPENDIENTES)
local AIMBOT_ENABLED = false
local FOV_VISIBLE = false
local ESP_ENABLED = false
local AURA_ENABLED = false

-- CONFIGURACIÓN GENERAL
local FOV_RADIO = 120 

-- ==========================================================
-- CREACIÓN DE LA INTERFAZ GRÁFICA (CUADRO ALARGADO)
-- ==========================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SpectreHubUI"
ScreenGui.ResetOnSpawn = false
pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Ventana Principal estilo Cuadro Alargado hacia Abajo con Borde Rojo
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
MainFrame.BorderColor3 = Color3.fromRGB(255, 50, 50)
MainFrame.BorderSizePixel = 3
MainFrame.Position = UDim2.new(0.5, -110, 0, 10)
MainFrame.Size = UDim2.new(0, 220, 0, 60) -- Altura aumentada para que quepan ambos sin solaparse
MainFrame.Active = true

-- Esquinas redondeadas para el cuadro alargado
local UICornerMain = Instance.new("UICorner")
UICornerMain.CornerRadius = UDim.new(0, 8)
UICornerMain.Parent = MainFrame

-- Botón Principal / Barra de Título Fija en la parte superior (Spectre hub / rivals)
local TitleButton = Instance.new("TextButton")
TitleButton.Name = "TitleButton"
TitleButton.Parent = MainFrame
TitleButton.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
TitleButton.BackgroundTransparency = 1
TitleButton.BorderSizePixel = 0
TitleButton.Size = UDim2.new(1, 0, 0, 30) -- Ocupa la mitad superior
TitleButton.Font = Enum.Font.SourceSansBold
TitleButton.Text = "   spectre hub / rivals [▼]"
TitleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleButton.TextSize = 16
TitleButton.TextXAlignment = Enum.TextXAlignment.Left
TitleButton.ZIndex = 2

local UICornerTitle = Instance.new("UICorner")
UICornerTitle.CornerRadius = UDim.new(0, 8)
UICornerTitle.Parent = TitleButton

-- Subtexto v1.0 debajo del título principal (colocado más abajo para que no lo tape la 'p')
local VersionLabel = Instance.new("TextLabel")
VersionLabel.Name = "VersionLabel"
VersionLabel.Parent = MainFrame
VersionLabel.BackgroundTransparency = 1
VersionLabel.Position = UDim2.new(0, 15, 0, 33) -- Posición Y ajustada debajo del título
VersionLabel.Size = UDim2.new(1, -20, 0, 20)
VersionLabel.Font = Enum.Font.SourceSansBold
VersionLabel.Text = "v1.0"
VersionLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
VersionLabel.TextSize = 13
VersionLabel.TextXAlignment = Enum.TextXAlignment.Left
VersionLabel.ZIndex = 2

-- Contenedor de las Opciones (Desplegable debajo de la barra de título ampliada)
local OptionsFrame = Instance.new("ScrollingFrame")
OptionsFrame.Name = "OptionsFrame"
OptionsFrame.Parent = MainFrame
OptionsFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
OptionsFrame.BorderColor3 = Color3.fromRGB(255, 50, 50)
OptionsFrame.BorderSizePixel = 0
OptionsFrame.Position = UDim2.new(0, 0, 0, 60) -- Inicia exactamente donde termina el MainFrame cerrado
OptionsFrame.Size = UDim2.new(1, 0, 0, 0) -- Empieza cerrado
OptionsFrame.CanvasSize = UDim2.new(0, 0, 0, 200)
OptionsFrame.ScrollBarThickness = 4
OptionsFrame.Visible = false

local UICornerOptions = Instance.new("UICorner")
UICornerOptions.CornerRadius = UDim.new(0, 8)
UICornerOptions.Parent = OptionsFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = OptionsFrame
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

-- Función para crear botones de opción (toggles)
local function CreateToggle(name, defaultState, callback)
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Parent = OptionsFrame
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    ToggleBtn.BorderSizePixel = 0
    ToggleBtn.Size = UDim2.new(1, 0, 0, 35)
    ToggleBtn.Font = Enum.Font.SourceSans
    ToggleBtn.TextSize = 14
    
    local state = defaultState
    local function updateVisual()
        if state then
            ToggleBtn.Text = "  " .. name .. ": [ON]"
            ToggleBtn.TextColor3 = Color3.fromRGB(60, 255, 60)
        else
            ToggleBtn.Text = "  " .. name .. ": [OFF]"
            ToggleBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
        end
    end
    updateVisual()
    
    ToggleBtn.MouseButton1Click:Connect(function()
        state = not state
        updateVisual()
        callback(state)
    end)
end

-- Crear Toggles (Aimbot, FOV Circle, ESP y Aura)
CreateToggle("Aimbot", AIMBOT_ENABLED, function(state)
    AIMBOT_ENABLED = state
end)

CreateToggle("FOV Circle", FOV_VISIBLE, function(state)
    FOV_VISIBLE = state
    Circle.Visible = state
end)

CreateToggle("ESP", ESP_ENABLED, function(state)
    ESP_ENABLED = state
end)

CreateToggle("Enemy Aura", AURA_ENABLED, function(state)
    AURA_ENABLED = state
end)

-- ==========================================================
-- SISTEMA DE ARRASTRE TÁCTIL Y DE MOUSE (DRAG AND DROP)
-- ==========================================================
local dragging = false
local dragInput, dragStart, startPos

TitleButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TitleButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, 
            startPos.X.Offset + delta.X, 
            startPos.Y.Scale, 
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- Lógica para abrir y cerrar el menú desplegable (Detecta si fue arrastre o clic)
local isMoving = false
TitleButton.InputBegan:Connect(function()
    isMoving = false
end)
TitleButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        isMoving = true
    end
end)

local isOpen = false
TitleButton.MouseButton1Click:Connect(function()
    if isMoving then return end
    isOpen = not isOpen
    if isOpen then
        TitleButton.Text = "   spectre hub / rivals [▲]"
        OptionsFrame.Visible = true
        MainFrame:TweenSize(UDim2.new(0, 220, 0, 225), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
        OptionsFrame:TweenSize(UDim2.new(1, 0, 0, 160), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
    else
        TitleButton.Text = "   spectre hub / rivals [▼]"
        MainFrame:TweenSize(UDim2.new(0, 220, 0, 60), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
        OptionsFrame:TweenSize(UDim2.new(1, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true, function()
            OptionsFrame.Visible = false
        end)
    end
end)

-- ==========================================================
-- CÍRCULO DEL FOV (COLOR AZUL)
-- ==========================================================
local Circle = Drawing.new("Circle")
Circle.Radius = FOV_RADIO
Circle.Thickness = 2
Circle.Color = Color3.fromRGB(0, 120, 255)
Circle.Filled = false
Circle.Visible = false

-- ==========================================================
-- ALMACÉN Y CONFIGURACIÓN DE ESP Y AURA
-- ==========================================================
Storage = {}

local function CreateVisuals(Player)
    if Player == LocalPlayer then return end
    
    Storage[Player] = {
        Name = Drawing.new("Text"),
        HealthText = Drawing.new("Text"),
        Highlight = Instance.new("Highlight")
    }
    
    local name = Storage[Player].Name
    name.Size = 15
    name.Color = Color3.fromRGB(255, 255, 255)
    name.Outline = true
    name.Center = true
    name.Visible = false
    
    local health = Storage[Player].HealthText
    health.Size = 13
    health.Color = Color3.fromRGB(60, 255, 60)
    health.Outline = true
    health.Center = true
    health.Visible = false
    
    local hl = Storage[Player].Highlight
    hl.Name = "SpectreAura"
    hl.FillColor = Color3.fromRGB(0, 120, 255) -- Aura Azul
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.Enabled = false
    hl.Parent = CoreGui
end

local function RemoveVisuals(Player)
    if Storage[Player] then
        if Storage[Player].Name then Storage[Player].Name:Remove() end
        if Storage[Player].HealthText then Storage[Player].HealthText:Remove() end
        if Storage[Player].Highlight then Storage[Player].Highlight:Destroy() end
        Storage[Player] = nil
    end
end

for _, p in pairs(Players:GetPlayers()) do 
    CreateVisuals(p) 
end

Players.PlayerAdded:Connect(CreateVisuals)
Players.PlayerRemoving:Connect(RemoveVisuals)

-- ==========================================================
-- BUCLE PRINCIPAL
-- ==========================================================
RunService.RenderStepped:Connect(function()
    Circle.Radius = FOV_RADIO
    Circle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    if FOV_VISIBLE then
        Circle.Visible = true
    else
        Circle.Visible = false
    end
    
    local Target = nil
    local MaxDistance = FOV_RADIO
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, Player in pairs(Players:GetPlayers()) do
        if Player ~= LocalPlayer then
            local Data = Storage[Player]
            local char = Player.Character
            local head = char and char:FindFirstChild("Head")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChild("Humanoid")
            
            if char and root and hum then
                -- Lógica de Aura Azul en el personaje
                if Data and Data.Highlight then
                    if AURA_ENABLED and hum.Health > 0 and char:IsDescendantOf(workspace) then
                        Data.Highlight.Adornee = char
                        Data.Highlight.Enabled = true
                    else
                        Data.Highlight.Adornee = nil
                        Data.Highlight.Enabled = false
                    end
                end

                -- Lógica de ESP (Nombre y Vida)
                if ESP_ENABLED and hum.Health > 0 and char:IsDescendantOf(workspace) then
                    local Pos, OnScreen = Camera:WorldToViewportPoint(root.Position)
                    
                    if OnScreen and Data then
                        Data.Name.Text = Player.Name
                        Data.Name.Position = Vector2.new(Pos.X, Pos.Y - 35)
                        Data.Name.Visible = true
                        
                        Data.HealthText.Text = "HP: " .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth)
                        Data.HealthText.Position = Vector2.new(Pos.X, Pos.Y - 18)
                        Data.HealthText.Visible = true
                    else
                        if Data then
                            Data.Name.Visible = false
                            Data.HealthText.Visible = false
                        end
                    end
                else
                    if Data then
                        Data.Name.Visible = false
                        Data.HealthText.Visible = false
                    end
                end

                -- Búsqueda de objetivo dentro del FOV para la cabeza (Aimbot)
                if AIMBOT_ENABLED and head and hum.Health > 0 and char:IsDescendantOf(workspace) then
                    local HeadPos, OnScreenHead = Camera:WorldToViewportPoint(head.Position)
                    if OnScreenHead then
                        local dist = (screenCenter - Vector2.new(HeadPos.X, HeadPos.Y)).Magnitude
                        if dist < MaxDistance then
                            Target = head
                            MaxDistance = dist
                        end
                    end
                end
            elseif Data then
                Data.Name.Visible = false
                Data.HealthText.Visible = false
                if Data.Highlight then Data.Highlight.Enabled = false end
            end
        end
    end
    
    -- Bloqueo rígido y directo a la cabeza
    if Target and AIMBOT_ENABLED then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, Target.Position)
    end
end)
