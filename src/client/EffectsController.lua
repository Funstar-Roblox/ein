local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local EffectsController = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local effectRemote = remotes:WaitForChild(Config.RemoteNames.BuildEffect)
local player = Players.LocalPlayer

local soundIds = {
    Place = "rbxasset://sounds/electronicpingsharp.wav",
    Remove = "rbxasset://sounds/click.wav",
    Clear = "rbxasset://sounds/electronicpingsharp.wav",
}

local function playSound(kind)
    local sound = Instance.new("Sound")
    sound.Name = "BuildFeedback"
    sound.SoundId = soundIds[kind]
    sound.Volume = kind == "Clear" and 0.55 or 0.35
    sound.PlaybackSpeed = kind == "Remove" and 0.75 or 1.1
    sound.Parent = SoundService
    SoundService:PlayLocalSound(sound)
    Debris:AddItem(sound, 2)
end

local function createBurst(position, color, kind)
    local part = Instance.new("Part")
    part.Name = "BuildEffect"
    part.Size = Vector3.new(1, 1, 1)
    part.Position = position
    part.Transparency = 1
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.Parent = Workspace

    local emitter = Instance.new("ParticleEmitter")
    emitter.Color = ColorSequence.new(color)
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(0.6, 0.3),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(1, 1),
    })
    emitter.Lifetime = NumberRange.new(0.35, 0.7)
    emitter.Speed = kind == "Clear" and NumberRange.new(8, 14) or NumberRange.new(4, 8)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.EmissionDirection = Enum.NormalId.Top
    emitter.Rate = 0
    emitter.Parent = part
    emitter:Emit(kind == "Clear" and 40 or 18)

    Debris:AddItem(part, 1.5)
end

function EffectsController.init()
    effectRemote.OnClientEvent:Connect(function(position, color, kind)
        if typeof(position) ~= "Vector3" or typeof(color) ~= "Color3" then
            return
        end
        if not soundIds[kind] then
            return
        end

        local camera = Workspace.CurrentCamera
        local distance = camera and (camera.CFrame.Position - position).Magnitude or 0
        if distance > 300 then
            return
        end

        createBurst(position, color, kind)
        if distance <= 100 then
            playSound(kind)
        end
    end)
end

return EffectsController
