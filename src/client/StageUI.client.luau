local Players = game:GetService("Players")
local player = Players.LocalPlayer

local function setupUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "StageUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 200, 0, 50)
    frame.Position = UDim2.new(0.5, -100, 0, 20)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.5
    frame.BorderSizePixel = 0
    frame.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 24
    label.Font = Enum.Font.GothamBold
    label.Text = "Stage: 1"
    label.Parent = frame

    local leaderstats = player:WaitForChild("leaderstats")
    local stage = leaderstats:WaitForChild("Stage")

    stage.Changed:Connect(function(newValue)
        label.Text = "Stage: " .. newValue
    end)
    
    label.Text = "Stage: " .. stage.Value
end

setupUI()
