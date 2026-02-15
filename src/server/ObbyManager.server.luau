local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

local ObbyFolder = Instance.new("Folder")
ObbyFolder.Name = "Obby"
ObbyFolder.Parent = workspace

-- Function to create a platform
local function createPlatform(position, size, color, name)
    local part = Instance.new("Part")
    part.Name = name or "Platform"
    part.Size = size
    part.Position = position
    part.Color = color
    part.Anchored = true
    part.Parent = ObbyFolder
    return part
end

-- Function to create a checkpoint
local function createCheckpoint(position, stageNum)
    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "Checkpoint" .. stageNum
    spawn.Size = Vector3.new(10, 1, 10)
    spawn.Position = position + Vector3.new(0, 0.5, 0)
    spawn.Anchored = true
    spawn.CanCollide = true
    spawn.Neutral = false
    spawn.AllowTeamChangeOnTouch = true
    spawn.Duration = 0
    spawn.Parent = ObbyFolder
    
    -- Add an attribute to identify the stage
    spawn:SetAttribute("Stage", stageNum)
    
    -- Visual marker
    spawn.Color = Color3.fromRGB(255, 255, 255)
    spawn.Transparency = 0.5
    
    -- Touch event to update leaderstats
    spawn.Touched:Connect(function(hit)
        local character = hit.Parent
        local player = Players:GetPlayerFromCharacter(character)
        if player then
            local leaderstats = player:FindFirstChild("leaderstats")
            if leaderstats then
                local stage = leaderstats:FindFirstChild("Stage")
                if stage and stage.Value < stageNum then
                    stage.Value = stageNum
                end
            end
        end
    end)
    
    return spawn
end

-- Function to create a kill part (lava)
local function createKillPart(position, size)
    local part = Instance.new("Part")
    part.Name = "KillPart"
    part.Size = size
    part.Position = position
    part.Color = Color3.fromRGB(255, 0, 0)
    part.Material = Enum.Material.Neon
    part.Anchored = true
    part.Parent = ObbyFolder
    
    part.Touched:Connect(function(hit)
        local character = hit.Parent
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Health = 0
        end
    end)
    
    return part
end

-- Function to create a spinning part
local function createSpinner(position, size, color)
    local rotor = Instance.new("Part")
    rotor.Name = "Spinner"
    rotor.Size = size
    rotor.Position = position
    rotor.Color = color
    rotor.Anchored = true
    rotor.Parent = ObbyFolder
    
    local speed = math.random(1, 2)
    if math.random() > 0.5 then speed = -speed end
    
    task.spawn(function()
        while rotor.Parent do
            rotor.CFrame = rotor.CFrame * CFrame.Angles(0, math.rad(speed), 0)
            task.wait()
        end
    end)
    
    rotor.Touched:Connect(function(hit)
        local character = hit.Parent
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Health = 0
        end
    end)
    
    return rotor
end

-- Generate levels
local currentPos = Vector3.new(0, 50, -20) -- Start higher up and back a bit

-- Initial platform
createPlatform(currentPos, Constants.PLATFORM_SIZE * 2, Color3.fromRGB(100, 100, 100), "StartPlatform")
createCheckpoint(currentPos, 1)

for i = 2, Constants.TOTAL_LEVELS do
    local color = Constants.COLORS[(i % #Constants.COLORS) + 1]
    
    -- Move to next position
    currentPos = currentPos + Vector3.new(0, 0, Constants.OBSTACLE_SPACING)
    
    -- Obstacle variation
    local obstacleType = i % 4
    if obstacleType == 0 then
        -- Jump sequence
        for j = 1, 3 do
            local jumpPos = currentPos - Vector3.new(0, 0, Constants.OBSTACLE_SPACING * (1 - j/4))
            createPlatform(jumpPos + Vector3.new(math.random(-3, 3), 0, 0), Vector3.new(8, 1, 8), color)
        end
    elseif obstacleType == 1 then
        -- Killer floor with gaps
        local killFloorPos = currentPos - Vector3.new(0, 0, Constants.OBSTACLE_SPACING / 2)
        createKillPart(killFloorPos, Vector3.new(20, 0.5, Constants.OBSTACLE_SPACING - 10))
        -- Path of platforms across the kill floor
        for j = 1, 3 do
            local pathPos = currentPos - Vector3.new(0, 0, Constants.OBSTACLE_SPACING * (1 - j/4))
            createPlatform(pathPos + Vector3.new(math.sin(j) * 3, 0, 0), Vector3.new(8, 1.1, 8), color)
        end
    elseif obstacleType == 2 then
        -- Spinning bars
        local bridgePos = currentPos - Vector3.new(0, 0, Constants.OBSTACLE_SPACING / 2)
        createPlatform(bridgePos, Vector3.new(6, 1, Constants.OBSTACLE_SPACING - 5), color)
        createSpinner(bridgePos + Vector3.new(0, 2, 0), Vector3.new(12, 1, 1), Color3.fromRGB(255, 100, 0))
    else
        -- Simple bridge with moving parts
        local bridgePos = currentPos - Vector3.new(0, 0, Constants.OBSTACLE_SPACING / 2)
        createPlatform(bridgePos, Vector3.new(4, 1, Constants.OBSTACLE_SPACING - 5), color)
        
        -- Add only one floating kill part if any
        if math.random() > 0.5 then
            local partPos = bridgePos + Vector3.new(0, 1.5, 0)
            createKillPart(partPos, Vector3.new(4, 4, 4))
        end
    end
    
    -- Create the next checkpoint platform
    createPlatform(currentPos, Constants.PLATFORM_SIZE, color, "Stage" .. i)
    createCheckpoint(currentPos, i)
end

-- Leaderstats setup
Players.PlayerAdded:Connect(function(player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player
    
    local stage = Instance.new("IntValue")
    stage.Name = "Stage"
    stage.Value = 1
    stage.Parent = leaderstats
    
    player.CharacterAdded:Connect(function(character)
        -- Wait for character to be in workspace
        task.wait(0.1)
        
        -- Teleport player to their current stage
        local currentStage = stage.Value
        local checkpoint = ObbyFolder:FindFirstChild("Checkpoint" .. currentStage)
        if checkpoint then
            character:SetPrimaryPartCFrame(checkpoint.CFrame + Vector3.new(0, 3, 0))
        end
    end)
end)

print("Obby with " .. Constants.TOTAL_LEVELS .. " levels generated!")
