local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local ShopService = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local notifyRemote = remotes:WaitForChild(Config.RemoteNames.Notify)
local ownershipCache = {}

local function findPassKey(passId)
    for _, passKey in ipairs(Config.GamePassOrder) do
        if Config.GamePasses[passKey].Id == passId then
            return passKey
        end
    end
    return nil
end

local function ownsPass(player, passKey)
    local pass = Config.GamePasses[passKey]
    if pass.Id <= 0 then
        return false
    end

    local userId = player.UserId
    local userCache = ownershipCache[userId]
    if userCache and userCache[passKey] ~= nil then
        return userCache[passKey]
    end

    local success, owns = pcall(function()
        return MarketplaceService:UserOwnsGamePassAsync(userId, pass.Id)
    end)

    if not success then
        warn("Could not check game pass " .. passKey .. ": " .. tostring(owns))
        return false
    end

    ownershipCache[userId] = ownershipCache[userId] or {}
    ownershipCache[userId][passKey] = owns
    return owns
end

function ShopService.refreshPlayer(player)
    local result = {}
    for _, passKey in ipairs(Config.GamePassOrder) do
        if not player.Parent then
            return result
        end

        local pass = Config.GamePasses[passKey]
        local owns = ownsPass(player, passKey)
        result[passKey] = owns
        player:SetAttribute(pass.Attribute, owns)
    end
    return result
end

function ShopService.init()
    MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
        if not purchased then
            return
        end

        local passKey = findPassKey(passId)
        if not passKey then
            return
        end

        local userId = player.UserId
        if ownershipCache[userId] then
            ownershipCache[userId][passKey] = nil
        end

        task.spawn(function()
            ShopService.refreshPlayer(player)
            if player.Parent then
                notifyRemote:FireClient(
                    player,
                    "Purchase complete: " .. Config.GamePasses[passKey].Name .. " is now active."
                )
            end
        end)
    end)

    Players.PlayerRemoving:Connect(function(player)
        ownershipCache[player.UserId] = nil
    end)
end

return ShopService
