-- Создаем простое меню без внешних библиотек
local ScreenGui = Instance.new("ScreenGui")
local Frame = Instance.new("Frame")
local TextLabel = Instance.new("TextLabel")
local SpeedButton = Instance.new("TextButton")
local JumpButton = Instance.new("TextButton")

ScreenGui.Parent = game.CoreGui
ScreenGui.Name = "DeltaSimpleHub"

Frame.Parent = ScreenGui
Frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
Frame.Position = UDim2.new(0.5, -100, 0.5, -75)
Frame.Size = UDim2.new(0, 200, 0, 150)
Frame.Active = true
Frame.Draggable = true -- Можно двигать по экрану

TextLabel.Parent = Frame
TextLabel.Size = UDim2.new(1, 0, 0, 40)
TextLabel.Text = "DELTA SIMPLE HUB"
TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TextLabel.BackgroundColor3 = Color3.fromRGB(60, 60, 60)

-- Кнопка скорости
SpeedButton.Parent = Frame
SpeedButton.Position = UDim2.new(0.1, 0, 0.35, 0)
SpeedButton.Size = UDim2.new(0.8, 0, 0, 35)
SpeedButton.Text = "Speed: 100"
SpeedButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
SpeedButton.TextColor3 = Color3.fromRGB(255, 255, 255)

-- Кнопка прыжка
JumpButton.Parent = Frame
JumpButton.Position = UDim2.new(0.1, 0, 0.65, 0)
JumpButton.Size = UDim2.new(0.8, 0, 0, 35)
JumpButton.Text = "Jump: 150"
JumpButton.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
JumpButton.TextColor3 = Color3.fromRGB(255, 255, 255)

-- Функции
SpeedButton.MouseButton1Click:Connect(function()
    game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = 100
    print("Speed set to 100")
end)

JumpButton.MouseButton1Click:Connect(function()
    game.Players.LocalPlayer.Character.Humanoid.JumpPower = 150
    print("Jump set to 150")
end)
