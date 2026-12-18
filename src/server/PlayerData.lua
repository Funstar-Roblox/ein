local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Signal = require(ReplicatedStorage:WaitForChild("Signal"))

local PlayerData = {}
local store = DataStoreService:GetDataStore(Config.SaveName)
local profiles = {}
local loading = {}
local loadAttempts = {}

PlayerData.ProfileLoaded = Signal.new()

local function createDefaultProfile()
    return {
        Cash = 0,
        TotalEarned = 0,
        FriendEarned = 0,
        TotalBlocksPlaced = 0,
        Quests = {},
        PlotId = nil,
        Blocks = {},
    }
end

local function sanitizeNumber(value, fallback)
    local numericValue = tonumber(value) or fallback
    if numericValue ~= numericValue or math.abs(numericValue) > 1000000000000 then
        return fallback
    end
    return math.max(0, numericValue)
end

local function sanitizeProfile(data)
    local profile = createDefaultProfile()
    if type(data) ~= "table" then
        return profile
    end

    profile.Cash = sanitizeNumber(data.Cash, 0)
    profile.TotalEarned = sanitizeNumber(data.TotalEarned, profile.Cash)
    profile.FriendEarned = sanitizeNumber(data.FriendEarned, 0)
    profile.TotalBlocksPlaced = math.floor(sanitizeNumber(data.TotalBlocksPlaced, 0))
    profile.Quests = type(data.Quests) == "table" and data.Quests or {}

    local plotId = tonumber(data.PlotId)
    if
        plotId
        and (plotId ~= plotId or plotId < 1 or plotId > Config.PlotCount or plotId % 1 ~= 0)
    then
        plotId = nil
    end
    profile.PlotId = plotId
    profile.Blocks = type(data.Blocks) == "table" and data.Blocks or {}
    return profile
end

local function getKey(player)
    return "Player_" .. player.UserId
end

function PlayerData.getProfile(player)
    return profiles[player]
end

function PlayerData.loadPlayer(player)
    if profiles[player] or loading[player] then
        return
    end

    loading[player] = true
    local attempt = (loadAttempts[player] or 0) + 1
    loadAttempts[player] = attempt

    local success, data = pcall(function()
        return store:GetAsync(getKey(player))
    end)

    loading[player] = nil
    if not success then
        warn("Could not load data for " .. player.Name .. ": " .. tostring(data))
        if player.Parent and attempt < 3 then
            task.delay(attempt * 2, function()
                if player.Parent and not profiles[player] then
                    PlayerData.loadPlayer(player)
                end
            end)
        end
        return
    end

    loadAttempts[player] = nil
    if not player.Parent then
        return
    end

    local profile = sanitizeProfile(data)
    profiles[player] = profile
    PlayerData.ProfileLoaded:Fire(player, profile)
end

function PlayerData.savePlayer(player)
    local profile = profiles[player]
    if not profile then
        return
    end

    local success, err = pcall(function()
        store:UpdateAsync(getKey(player), function()
            return profile
        end)
    end)

    if not success then
        warn("Could not save data for " .. player.Name .. ": " .. tostring(err))
    end
end

function PlayerData.init()
    Players.PlayerAdded:Connect(function(player)
        task.spawn(PlayerData.loadPlayer, player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        PlayerData.savePlayer(player)
        profiles[player] = nil
        loading[player] = nil
        loadAttempts[player] = nil
    end)

    game:BindToClose(function()
        for _, player in ipairs(Players:GetPlayers()) do
            PlayerData.savePlayer(player)
        end
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(PlayerData.loadPlayer, player)
    end
end

return PlayerData
