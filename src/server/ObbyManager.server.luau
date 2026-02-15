local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

local ObbyFolder = Instance.new("Folder")
ObbyFolder.Name = "Obby"
ObbyFolder.Parent = workspace

-- Function to create a fireworks display
local function createFireworks(position)
    task.spawn(function()
        for _ = 1, 10 do
            local firework = Instance.new("Part")
            firework.Name = "Firework"
            firework.Anchored = true
            firework.CanCollide = false
            firework.Transparency = 1
            firework.Position = position + Vector3.new(math.random(-20, 20), 10 + math.random(0, 20), math.random(-20, 20))
            firework.Parent = workspace
            
            local attachment = Instance.new("Attachment")
            attachment.Parent = firework
            
            local particles = Instance.new("ParticleEmitter")
            particles.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Constants.COLORS[math.random(#Constants.COLORS)]),
                ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
            })
            particles.Size = NumberSequence.new(0.5, 0)
            particles.Speed = NumberRange.new(20, 50)
            particles.Lifetime = NumberRange.new(1, 2)
            particles.Rate = 0
            particles.Parent = attachment
            
            particles:Emit(100)
            
            task.delay(3, function()
                firework:Destroy()
            end)
            
            task.wait(0.5)
        end
    end)
end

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
    -- Calculate target position and orientation
    local spawnPos = position + Vector3.new(0, 0.5, 0)
    -- Face towards positive Z (progression direction)
    spawn.CFrame = CFrame.lookAt(spawnPos, spawnPos + Vector3.new(0, 0, 1))
    
    spawn.Anchored = true
    spawn.CanCollide = true
    spawn.Neutral = true
    spawn.AllowTeamChangeOnTouch = true
    spawn.Duration = 0
    spawn.Parent = ObbyFolder
    
    -- Add an attribute to identify the stage
    spawn:SetAttribute("Stage", stageNum)
    
    -- Visual marker
    spawn.Color = Color3.fromRGB(255, 255, 255)
    spawn.Transparency = 0.5
    
    -- Touch event to update leaderstats and respawn location
    spawn.Touched:Connect(function(hit)
        local character = hit.Parent
        local player = Players:GetPlayerFromCharacter(character)
        if player then
            -- Update RespawnLocation so Roblox handles the spawn automatically
            player.RespawnLocation = spawn
            
            local leaderstats = player:FindFirstChild("leaderstats")
            if leaderstats then
                local stage = leaderstats:FindFirstChild("Stage")
                if stage then
                    if stage.Value < stageNum then
                        stage.Value = stageNum
                        -- Trigger fireworks if it's the last stage
                        if stageNum == Constants.TOTAL_LEVELS then
                            local Events = ReplicatedStorage:FindFirstChild("Events")
                            local CelebrateEvent = Events and Events:FindFirstChild("CelebrateEvent")
                            if CelebrateEvent then
                                CelebrateEvent:FireClient(player)
                            end
                            createFireworks(spawn.Position)
                        end
                    end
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
    
    -- Set initial respawn location to the start
    task.spawn(function()
        local startCheckpoint = ObbyFolder:WaitForChild("Checkpoint1")
        player.RespawnLocation = startCheckpoint
        -- Force a load character for the first time to ensure they start at the right spot
        player:LoadCharacter()
    end)
end)

print("Obby with " .. Constants.TOTAL_LEVELS .. " levels generated!")
