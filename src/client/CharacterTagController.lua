local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local CharacterTagController = {}
local tags = {}
local vipEffects = {}
local vipAttribute = Config.GamePasses.VIPTag.Attribute
local titleAttribute = "BuilderTitle"
local teamAttribute = "TeamPlayer"

local function removeTag(player)
    local tag = tags[player]
    if tag then
        tag:Destroy()
        tags[player] = nil
    end
end

local function removeVipEffect(player)
    local effect = vipEffects[player]
    if effect then
        effect:Destroy()
        vipEffects[player] = nil
    end
end

local function removeVisuals(player)
    removeTag(player)
    removeVipEffect(player)
end

local function updateVipEffect(player)
    removeVipEffect(player)
    if not player:GetAttribute(vipAttribute) or not player.Parent then
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "VIPSparkles"
    emitter.Color = ColorSequence.new(Color3.fromRGB(255, 215, 70))
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(0.7, 0.3),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(1, 1),
    })
    emitter.Lifetime = NumberRange.new(0.45, 0.9)
    emitter.Rate = 6
    emitter.Speed = NumberRange.new(0.3, 0.8)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.EmissionDirection = Enum.NormalId.Top
    emitter.Parent = root
    vipEffects[player] = emitter
end

local function updateTag(player)
    removeTag(player)
    if not player.Parent then
        return
    end

    local isVip = player:GetAttribute(vipAttribute) == true
    local isTeamPlayer = player:GetAttribute(teamAttribute) == true
    local title = player:GetAttribute(titleAttribute)
    if not isVip and not isTeamPlayer and (not title or title == "") then
        return
    end

    local character = player.Character
    local head = character and character:FindFirstChild("Head")
    if not head then
        return
    end

    local text = title or "Builder"
    if isVip then
        text = "VIP | " .. text
    end
    if isTeamPlayer then
        text = text .. " | Team"
    end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "BuilderTag"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 240, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 120
    billboard.Parent = head

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextScaled = true
    label.TextColor3 = isVip and Color3.fromRGB(255, 215, 70)
        or (isTeamPlayer and Color3.fromRGB(130, 255, 190) or Color3.fromRGB(120, 220, 255))
    label.TextStrokeTransparency = 0
    label.Parent = billboard

    tags[player] = billboard
end

local function updateVisuals(player)
    updateTag(player)
    updateVipEffect(player)
end

local function watchPlayer(player)
    updateVisuals(player)

    player:GetAttributeChangedSignal(vipAttribute):Connect(function()
        updateVisuals(player)
    end)
    player:GetAttributeChangedSignal(titleAttribute):Connect(function()
        updateTag(player)
    end)
    player:GetAttributeChangedSignal(teamAttribute):Connect(function()
        updateTag(player)
    end)

    player.CharacterAdded:Connect(function()
        task.spawn(function()
            local character = player.Character
            if character then
                character:WaitForChild("Head", 5)
                updateVisuals(player)
            end
        end)
    end)
end

function CharacterTagController.init()
    Players.PlayerAdded:Connect(watchPlayer)
    Players.PlayerRemoving:Connect(removeVisuals)

    for _, player in ipairs(Players:GetPlayers()) do
        watchPlayer(player)
    end
end

return CharacterTagController
