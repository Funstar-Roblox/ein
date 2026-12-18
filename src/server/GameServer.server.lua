local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local remoteFolder = ReplicatedStorage:FindFirstChild("Remotes")
if not remoteFolder then
    remoteFolder = Instance.new("Folder")
    remoteFolder.Name = "Remotes"
    remoteFolder.Parent = ReplicatedStorage
end

for _, remoteName in pairs(Config.RemoteNames) do
    if not remoteFolder:FindFirstChild(remoteName) then
        local remote = Instance.new("RemoteEvent")
        remote.Name = remoteName
        remote.Parent = remoteFolder
    end
end

local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local ProgressionService = require(script.Parent:WaitForChild("ProgressionService"))
local BuildService = require(script.Parent:WaitForChild("BuildService"))
local EconomyService = require(script.Parent:WaitForChild("EconomyService"))
local FriendService = require(script.Parent:WaitForChild("FriendService"))
local NavigationService = require(script.Parent:WaitForChild("NavigationService"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))
local ShopService = require(script.Parent:WaitForChild("ShopService"))
local WorldService = require(script.Parent:WaitForChild("WorldService"))

local remotes = remoteFolder
local plotAssignedRemote = remotes:WaitForChild(Config.RemoteNames.PlotAssigned)
local cashUpdatedRemote = remotes:WaitForChild(Config.RemoteNames.CashUpdated)
local notifyRemote = remotes:WaitForChild(Config.RemoteNames.Notify)
local clientReadyRemote = remotes:WaitForChild(Config.RemoteNames.ClientReady)

WorldService.init()
PlotService.init()
BuildService.init()
ShopService.init()
FriendService.init()
EconomyService.init()
NavigationService.init()

local function sendState(player)
    local profile = PlayerData.getProfile(player)
    local plot = PlotService.getPlot(player)
    if not profile or not plot then
        return
    end

    plotAssignedRemote:FireClient(player, plot.Id, plot.Center, plot.TopY)
    cashUpdatedRemote:FireClient(player, profile.Cash, 0)
    ProgressionService.sendStats(player)
    FriendService.getBonusPercent(player, true)
end

PlayerData.ProfileLoaded:Connect(function(player, profile)
    if not player.Parent then
        return
    end

    local plot = PlotService.assignPlot(player, profile)
    if not plot then
        notifyRemote:FireClient(player, "All building plots are currently full.")
        return
    end

    BuildService.restorePlot(player, plot, profile.Blocks)
    EconomyService.addPlayer(player)
    sendState(player)
    task.spawn(ShopService.refreshPlayer, player)
end)

clientReadyRemote.OnServerEvent:Connect(sendState)

Players.PlayerRemoving:Connect(function(player)
    EconomyService.removePlayer(player)
    PlotService.releasePlot(player)
end)

PlayerData.init()
