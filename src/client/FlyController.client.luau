local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local Events = ReplicatedStorage:WaitForChild("Events")
local ToggleFlyEvent = Events:WaitForChild("ToggleFlyEvent")

local isFlying = false
local bodyVelocity = nil
local bodyGyro = nil
local flyConnection = nil

local function stopFlying()
    isFlying = false
    if flyConnection then flyConnection:Disconnect() end
    if bodyVelocity then bodyVelocity:Destroy() end
    if bodyGyro then bodyGyro:Destroy() end
    
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.PlatformStand = false
    end
end

local function startFlying()
    if isFlying then return end
    isFlying = true
    
    local character = player.Character
    if not character then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not rootPart or not humanoid then return end
    
    humanoid.PlatformStand = true
    
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1, 1, 1) * 10^6
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.Parent = rootPart
    
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(1, 1, 1) * 10^6
    bodyGyro.CFrame = rootPart.CFrame
    bodyGyro.Parent = rootPart
    
    local camera = workspace.CurrentCamera
    local UserInputService = game:GetService("UserInputService")
    
    flyConnection = RunService.RenderStepped:Connect(function()
        local direction = Vector3.new(0, 0, 0)
        
        -- Forward/Backward/Left/Right
        local moveDirection = humanoid.MoveDirection
        if moveDirection.Magnitude > 0 then
            direction = camera.CFrame:VectorToWorldSpace(Vector3.new(
                moveDirection.X,
                0,
                moveDirection.Z
            ))
        end
        
        -- Vertical Movement (U for UP, D for DOWN)
        if UserInputService:IsKeyDown(Enum.KeyCode.U) then
            direction = direction + Vector3.new(0, 1, 0)
        elseif UserInputService:IsKeyDown(Enum.KeyCode.D) then
            direction = direction + Vector3.new(0, -1, 0)
        end
        
        bodyVelocity.Velocity = direction.Unit * 80
        if direction.Magnitude == 0 then
            bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        end
        
        bodyGyro.CFrame = camera.CFrame
    end)
end

ToggleFlyEvent.OnClientEvent:Connect(function(active)
    if active then
        startFlying()
        print("Fly mode enabled")
    else
        stopFlying()
        print("Flying mode turned off")
    end
end)

-- Cleanup on death
player.CharacterAdded:Connect(function()
    stopFlying()
end)
