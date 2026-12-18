local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))

local NavigationService = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local teleportRemote = remotes:WaitForChild(Config.RemoteNames.TeleportRequest)
local cooldowns = {}

local function getDestination(player, destination)
    if destination == "Plot" then
        local plot = PlotService.getPlot(player)
        if plot then
            return CFrame.new(plot.Center.X, plot.TopY + 3, plot.Center.Z + 22)
        end
    elseif destination == "Spawn" then
        return CFrame.new(0, 5, 150)
    elseif destination == "Shop" then
        return CFrame.new(0, 3, 118)
    end
    return nil
end

local function onTeleport(player, destination)
    if type(destination) ~= "string" then
        return
    end

    local now = os.clock()
    if now - (cooldowns[player] or 0) < Config.TeleportCooldown then
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 then
        return
    end

    local destinationCFrame = getDestination(player, destination)
    if not destinationCFrame then
        return
    end

    character:PivotTo(destinationCFrame)
    cooldowns[player] = now
end

function NavigationService.init()
    teleportRemote.OnServerEvent:Connect(onTeleport)
    Players.PlayerRemoving:Connect(function(player)
        cooldowns[player] = nil
    end)
end

return NavigationService
