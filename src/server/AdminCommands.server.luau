local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local Events = ReplicatedStorage:WaitForChild("Events")
local ToggleFlyEvent = Events:WaitForChild("ToggleFlyEvent")

-- Non-blocking initialization

local function toggleFly(player, active)
    print("Attempting to toggle fly for " .. player.Name .. ": " .. tostring(active))
    if ToggleFlyEvent then
        ToggleFlyEvent:FireClient(player, active)
    else
        warn("ToggleFlyEvent NOT FOUND!")
    end
end

local function onPlayerAdded(player)
    player.Chatted:Connect(function(message)
        local command = message:lower()
        if command == "/fly" or command == "/f" then
            toggleFly(player, true)
        elseif command == "/nofly" or command == "/nf" then
            toggleFly(player, false)
        end
    end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
    onPlayerAdded(player)
end

-- TextChatService support
task.spawn(function()
    local FlyCommand = TextChatService:FindFirstChild("FlyCommand")
    local NoFlyCommand = TextChatService:FindFirstChild("NoFlyCommand")
    
    if FlyCommand and NoFlyCommand then
        FlyCommand.Triggered:Connect(function(textSource, text)
            local player = Players:GetPlayerByUserId(textSource.UserId)
            if player then
                print("TextChatCommand: /fly triggered")
                toggleFly(player, true)
            end
        end)
        
        NoFlyCommand.Triggered:Connect(function(textSource, text)
            local player = Players:GetPlayerByUserId(textSource.UserId)
            if player then
                print("TextChatCommand: /nofly triggered")
                toggleFly(player, false)
            end
        end)
        print("TextChatCommand connections successful")
    else
        warn("TextChatCommands not found in TextChatService!")
    end
end)

print("AdminCommands server script fully loaded")
