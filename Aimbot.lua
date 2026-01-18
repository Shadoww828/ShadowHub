local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Configurações
local Smoothing = 0.15
local Active = false
local MinDistance = 5 -- Não trava se o player estiver a menos de 5 studs (evita giro 360)

-- Interface Melhorada
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UltraSafe_V3"
ScreenGui.Parent = game:GetService("CoreGui")

local Btn = Instance.new("TextButton")
Btn.Size = UDim2.new(0, 160, 0, 45)
Btn.Position = UDim2.new(0.02, 0, 0.45, 0)
Btn.Text = "Aimbot/ESP: OFF"
Btn.Font = Enum.Font.GothamBold
Btn.TextSize = 14
Btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Btn.TextColor3 = Color3.new(1, 1, 1)
Btn.Parent = ScreenGui

-- Bordas Arredondadas
local Corner = Instance.new("UICorner")
Corner.CornerRadius = ToolPoint.new(0, 8)
Corner.Parent = Btn

-- Efeito de Clique "Satisfatório"
Btn.MouseButton1Down:Connect(function()
    Btn:TweenSize(UDim2.new(0, 150, 0, 40), "Out", "Quad", 0.1, true)
end)

Btn.MouseButton1Up:Connect(function()
    Btn:TweenSize(UDim2.new(0, 160, 0, 45), "Out", "Quad", 0.1, true)
    Active = not Active
    
    -- Cores Vibrantes
    if Active then
        Btn.Text = "Aimbot/ESP: ON"
        Btn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
    else
        Btn.Text = "Aimbot/ESP: OFF"
        Btn.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
        for _, v in pairs(workspace:GetChildren()) do -- Limpa ESP simples se houver
            if v.Name == "Highlight_ESP" then v:Destroy() end
        end
    end
end)

-- Função de Alvo Melhorada (Filtra distância e altura)
local function getTarget()
    local closest = nil
    local dist = math.huge

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") then
            local char = v.Character
            local hum = char:FindFirstChild("Humanoid")
            
            if hum and hum.Health > 0 then
                local screenPos, onScreen = Camera:WorldToViewportPoint(char.Head.Position)
                local mag = (char.Head.Position - Camera.CFrame.Position).Magnitude
                
                -- Só mira se não estiver "colado" e estiver na tela
                if onScreen and mag > MinDistance then
                    local mouseDist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                    if mouseDist < dist then
                        closest = char.Head
                        dist = mouseDist
                    end
                end
            end
        end
    end
    return closest
end

-- Loop de Renderização
RunService.RenderStepped:Connect(function()
    if Active then
        local target = getTarget()
        if target then
            -- Suavização calculada para não bugar perto
            local lookAt = CFrame.new(Camera.CFrame.Position, target.Position)
            Camera.CFrame = Camera.CFrame:Lerp(lookAt, Smoothing)
        end
    end
end)
