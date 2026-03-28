-- semionel scripts
-- Delta Executor compatible custom Roblox script

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Camera = workspace.CurrentCamera

local Orion
local ok, result = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Orion/main/source.lua"))()
end)

if not ok or not result then
    warn("[semionel scripts] Orion library failed to load.")
    return
end

Orion = result
local scriptName = "semionel scripts"

local character
local humanoid
local rootPart

local walkSpeed = 16
local jumpPower = 50
local flyEnabled = false
local flySpeed = 80
local infiniteJumpEnabled = false
local noclipEnabled = false
local espEnabled = false

local flyInput = {
    Forward = false,
    Backward = false,
    Left = false,
    Right = false,
    Up = false,
    Down = false
}

local flyVelocity
local flyGyro
local espCache = {}
local drawingAvailable = pcall(function()
    return Drawing.new("Text")
end)

local function refreshCharacter()
    character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    humanoid = character:FindFirstChildOfClass("Humanoid")
    rootPart = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")
end

local function applyMovementDefaults()
    if humanoid then
        humanoid.WalkSpeed = math.clamp(walkSpeed, 16, 500)
        humanoid.JumpPower = math.clamp(jumpPower, 50, 500)
    end
    if noclipEnabled and character then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end

local function setWalkSpeed(value)
    walkSpeed = value
    if humanoid then
        humanoid.WalkSpeed = math.clamp(value, 16, 500)
    end
end

local function setJumpPower(value)
    jumpPower = value
    if humanoid then
        humanoid.JumpPower = math.clamp(value, 50, 500)
    end
end

local function enableFly()
    if flyEnabled or not rootPart then
        return
    end
    flyEnabled = true
    if humanoid then
        humanoid.PlatformStand = true
    end
    flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.Name = "SemionelFlyVelocity"
    flyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    flyVelocity.P = 1250
    flyVelocity.Velocity = Vector3.new()
    flyVelocity.Parent = rootPart

    flyGyro = Instance.new("BodyGyro")
    flyGyro.Name = "SemionelFlyGyro"
    flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    flyGyro.P = 10000
    flyGyro.CFrame = Camera.CFrame
    flyGyro.Parent = rootPart
end

local function disableFly()
    flyEnabled = false
    if flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end
    if flyGyro then
        flyGyro:Destroy()
        flyGyro = nil
    end
    if humanoid then
        humanoid.PlatformStand = false
    end
end

local function updateFly()
    if not flyEnabled or not flyVelocity or not flyGyro then
        return
    end
    local direction = Vector3.new()
    local camCF = Camera.CFrame

    if flyInput.Forward then
        direction += camCF.LookVector
    end
    if flyInput.Backward then
        direction -= camCF.LookVector
    end
    if flyInput.Left then
        direction -= camCF.RightVector
    end
    if flyInput.Right then
        direction += camCF.RightVector
    end
    if flyInput.Up then
        direction += Vector3.new(0, 1, 0)
    end
    if flyInput.Down then
        direction -= Vector3.new(0, 1, 0)
    end

    if direction.Magnitude > 0 then
        flyVelocity.Velocity = direction.Unit * flySpeed
    else
        flyVelocity.Velocity = Vector3.new()
    end
    flyGyro.CFrame = camCF
end

local function setNoclip(enabled)
    noclipEnabled = enabled
    if character then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = not noclipEnabled and part.CanCollide or false
            end
        end
    end
end

local function createESP(player)
    if espCache[player] or not drawingAvailable then
        return
    end
    local box = Drawing.new("Square")
    box.Color = Color3.fromRGB(0, 170, 255)
    box.Thickness = 2
    box.Filled = false
    box.Visible = false

    local nameTag = Drawing.new("Text")
    nameTag.Color = Color3.new(1, 1, 1)
    nameTag.Size = 14
    nameTag.Center = true
    nameTag.Outline = true
    nameTag.OutlineColor = Color3.new(0, 0, 0)
    nameTag.Visible = false
    nameTag.Text = player.Name

    espCache[player] = {
        Box = box,
        Name = nameTag
    }
end

local function destroyESP(player)
    local data = espCache[player]
    if not data then
        return
    end
    if data.Box then
        data.Box:Remove()
    end
    if data.Name then
        data.Name:Remove()
    end
    espCache[player] = nil
end

local function updateESP()
    if not espEnabled or not drawingAvailable then
        return
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local head = char and char:FindFirstChild("Head")
            if root and head then
                createESP(player)
                local data = espCache[player]
                local rootPos, rootOnScreen = Camera:WorldToViewportPoint(root.Position)
                local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                local bottomPos = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 2.5, 0))
                if rootOnScreen and data then
                    local height = math.abs(headPos.Y - bottomPos.Y)
                    local width = math.max(height / 2, 30)
                    local x = rootPos.X - width / 2
                    local y = headPos.Y - 10

                    data.Box.Position = Vector2.new(x, y)
                    data.Box.Size = Vector2.new(width, height + 10)
                    data.Box.Visible = true

                    data.Name.Text = player.Name
                    data.Name.Position = Vector2.new(rootPos.X, y - 15)
                    data.Name.Visible = true
                elseif data then
                    data.Box.Visible = false
                    data.Name.Visible = false
                end
            elseif espCache[player] then
                espCache[player].Box.Visible = false
                espCache[player].Name.Visible = false
            end
        end
    end
end

local function clearAllESP()
    for player, _ in pairs(espCache) do
        destroyESP(player)
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    wait(0.5)
    refreshCharacter()
    applyMovementDefaults()
end)

Players.PlayerRemoving:Connect(function(player)
    destroyESP(player)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then
        return
    end
    if input.KeyCode == Enum.KeyCode.W then
        flyInput.Forward = true
    elseif input.KeyCode == Enum.KeyCode.S then
        flyInput.Backward = true
    elseif input.KeyCode == Enum.KeyCode.A then
        flyInput.Left = true
    elseif input.KeyCode == Enum.KeyCode.D then
        flyInput.Right = true
    elseif input.KeyCode == Enum.KeyCode.Space then
        flyInput.Up = true
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
        flyInput.Down = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then
        flyInput.Forward = false
    elseif input.KeyCode == Enum.KeyCode.S then
        flyInput.Backward = false
    elseif input.KeyCode == Enum.KeyCode.A then
        flyInput.Left = false
    elseif input.KeyCode == Enum.KeyCode.D then
        flyInput.Right = false
    elseif input.KeyCode == Enum.KeyCode.Space then
        flyInput.Up = false
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
        flyInput.Down = false
    end
end)

UserInputService.JumpRequest:Connect(function()
    if infiniteJumpEnabled and humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

RunService.Heartbeat:Connect(function()
    if flyEnabled then
        updateFly()
    end
    if noclipEnabled then
        updateNoclipParts()
    end
end)

RunService.RenderStepped:Connect(function()
    if espEnabled then
        updateESP()
    end
end)

refreshCharacter()
applyMovementDefaults()

local Window = Orion:MakeWindow({
    Name = scriptName,
    HidePremium = true,
    IntroText = "RightControl to toggle",
    SaveConfig = false
})

local mainTab = Window:MakeTab({
    Name = "Main",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

mainTab:AddBind({
    Name = "Toggle UI",
    Default = Enum.KeyCode.RightControl,
    Hold = false,
    Callback = function()
        Orion:ToggleUI()
    end
})

mainTab:AddSlider({
    Name = "WalkSpeed",
    Min = 16,
    Max = 500,
    Default = 16,
    Color = Color3.fromRGB(0, 170, 255),
    Increment = 1,
    ValueName = "WS",
    Callback = function(value)
        setWalkSpeed(value)
    end
})

mainTab:AddSlider({
    Name = "JumpPower",
    Min = 50,
    Max = 500,
    Default = 50,
    Color = Color3.fromRGB(0, 170, 255),
    Increment = 1,
    ValueName = "JP",
    Callback = function(value)
        setJumpPower(value)
    end
})

local movementTab = Window:MakeTab({
    Name = "Movement",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

movementTab:AddToggle({
    Name = "Fly",
    Default = false,
    Callback = function(enabled)
        if enabled then
            enableFly()
        else
            disableFly()
        end
    end
})

movementTab:AddSlider({
    Name = "Fly Speed",
    Min = 20,
    Max = 250,
    Default = 80,
    Color = Color3.fromRGB(0, 170, 255),
    Increment = 1,
    ValueName = "SPD",
    Callback = function(value)
        flySpeed = value
    end
})

movementTab:AddToggle({
    Name = "Infinite Jump",
    Default = false,
    Callback = function(enabled)
        infiniteJumpEnabled = enabled
    end
})

movementTab:AddToggle({
    Name = "Noclip",
    Default = false,
    Callback = function(enabled)
        setNoclip(enabled)
    end
})

local visualsTab = Window:MakeTab({
    Name = "Visuals",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

visualsTab:AddToggle({
    Name = "ESP (Boxes + Names)",
    Default = false,
    Callback = function(enabled)
        espEnabled = enabled
        if not enabled then
            clearAllESP()
        end
    end
})

print("[semionel scripts] loaded successfully.")
