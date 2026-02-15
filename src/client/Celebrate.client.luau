local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local Events = ReplicatedStorage:WaitForChild("Events")
local CelebrateEvent = Events:WaitForChild("CelebrateEvent")

CelebrateEvent.OnClientEvent:Connect(function()
    -- Zoom out camera
    local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    
    -- In Roblox, standard camera zoom manipulation is usually done via FieldOfView 
    -- or by setting CameraMaxZoomDistance. 
    -- To "zoom out" 10x, we can increase the FieldOfView or move the camera focus.
    
    -- Let's increase FieldOfView and MaxZoomDistance
    local goal = {
        FieldOfView = 150 -- Increase FOV for a wider view
    }
    
    local tween = TweenService:Create(camera, tweenInfo, goal)
    tween:Play()
    
    -- Also allow player to zoom out much further if they want
    player.CameraMaxZoomDistance = 400
    
    -- Alternatively, we can force a cinematic zoom out if the camera is Scriptable
    -- But keeping it simple with FOV and MaxZoom distance for now.
    
    print("Celebrating! Camera zoomed out.")
    
    -- Return to normal after some time? Maybe not, level is over!
end)
