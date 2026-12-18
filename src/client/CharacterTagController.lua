local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local CharacterTagController = {}
local tags = {}
local vipAttribute = Config.GamePasses.VIPTag.Attribute

local function removeTag(player)
    local tag = tags[player]
    if tag then
        tag:Destroy()
        tags[player] = nil
    end
end

local function updateTag(player)
    removeTag(player)

    if not player:GetAttribute(vipAttribute) or not player.Parent then
        return
    end

    local character = player.Character
    local head = character and character:FindFirstChild("Head")
    if not head then
        return
    end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "VIPTag"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 180, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 120
    billboard.Parent = head

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.Text = "VIP"
    label.TextSize = 26
    label.TextColor3 = Color3.fromRGB(255, 215, 70)
    label.TextStrokeTransparency = 0
    label.Parent = billboard

    tags[player] = billboard
end

local function watchPlayer(player)
    updateTag(player)

    player:GetAttributeChangedSignal(vipAttribute):Connect(function()
        updateTag(player)
    end)

    player.CharacterAdded:Connect(function()
        task.spawn(function()
            local character = player.Character
            if character then
                character:WaitForChild("Head", 5)
                updateTag(player)
            end
        end)
    end)
end

function CharacterTagController.init()
    Players.PlayerAdded:Connect(watchPlayer)
    Players.PlayerRemoving:Connect(removeTag)

    for _, player in ipairs(Players:GetPlayers()) do
        watchPlayer(player)
    end
end

return CharacterTagController
