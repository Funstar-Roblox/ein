local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local BuildService = require(script.Parent:WaitForChild("BuildService"))
local FriendService = require(script.Parent:WaitForChild("FriendService"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))
local ProgressionService = require(script.Parent:WaitForChild("ProgressionService"))

local EconomyService = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local cashUpdatedRemote = remotes:WaitForChild(Config.RemoteNames.CashUpdated)
local activePlayers = {}

local function getCashValue(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then
        leaderstats = Instance.new("Folder")
        leaderstats.Name = "leaderstats"
        leaderstats.Parent = player
    end

    local cash = leaderstats:FindFirstChild("Cash")
    if not cash then
        cash = Instance.new("IntValue")
        cash.Name = "Cash"
        cash.Parent = leaderstats
    end
    return cash
end

local function updateCash(player, profile, income)
    local cash = getCashValue(player)
    cash.Value = profile.Cash
    cashUpdatedRemote:FireClient(player, profile.Cash, income)
end

function EconomyService.addPlayer(player)
    local profile = PlayerData.getProfile(player)
    if not profile then
        return
    end

    activePlayers[player.UserId] = player
    updateCash(player, profile, 0)
end

function EconomyService.removePlayer(player)
    activePlayers[player.UserId] = nil
end

function EconomyService.init()
    task.spawn(function()
        while true do
            task.wait(Config.IncomeInterval)

            for userId, player in pairs(activePlayers) do
                if not player.Parent then
                    activePlayers[userId] = nil
                else
                    local profile = PlayerData.getProfile(player)
                    local plot = PlotService.getPlot(player)
                    if profile and plot then
                        local friendBonusPercent = FriendService.getBonusPercent(player)
                        local blockCount = BuildService.getBlockCount(plot)
                        local countedBlocks = math.min(blockCount, Config.MaxIncomeBlocks)
                        local income = Config.BaseIncome + countedBlocks * Config.IncomePerBlock
                        if player:GetAttribute("DoubleMoney") then
                            income = income * 2
                        end

                        income = math.floor(income * (1 + friendBonusPercent / 100) + 0.5)
                        profile.Cash = profile.Cash + income
                        profile.TotalEarned = profile.TotalEarned + income
                        if friendBonusPercent > 0 then
                            profile.FriendEarned = profile.FriendEarned + income
                        end

                        updateCash(player, profile, income)
                        ProgressionService.onIncome(player, profile)
                    end
                end
            end
        end
    end)
end

return EconomyService
