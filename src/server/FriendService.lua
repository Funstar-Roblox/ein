local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Party = require(ReplicatedStorage:WaitForChild("Party"))

local FriendService = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local bonusRemote = remotes:WaitForChild(Config.RemoteNames.FriendBonusUpdated)
local friendshipCache = {}
local lastBonuses = {}

local function getPairKey(userIdA, userIdB)
    if userIdA < userIdB then
        return userIdA .. ":" .. userIdB
    end
    return userIdB .. ":" .. userIdA
end

function FriendService.areFriends(userIdA, userIdB)
    if userIdA == userIdB then
        return false
    end

    local key = getPairKey(userIdA, userIdB)
    if friendshipCache[key] ~= nil then
        return friendshipCache[key]
    end

    local playerA = Players:GetPlayerByUserId(userIdA)
    local playerB = Players:GetPlayerByUserId(userIdB)
    if not playerA or not playerB then
        return false
    end

    local successA, resultA = pcall(function()
        return playerA:IsFriendsWith(userIdB)
    end)
    local successB, resultB = pcall(function()
        return playerB:IsFriendsWith(userIdA)
    end)

    if not successA or not successB then
        return false
    end

    local areFriends = resultA and resultB
    friendshipCache[key] = areFriends
    return areFriends
end

local function getRoot(player)
    local character = player.Character
    return character and character:FindFirstChild("HumanoidRootPart") or nil
end

function FriendService.getNearbyFriendCount(player)
    local root = getRoot(player)
    if not root then
        return 0
    end

    local count = 0
    for _, other in ipairs(Players:GetPlayers()) do
        local otherRoot = getRoot(other)
        if other ~= player and otherRoot then
            local distance = (otherRoot.Position - root.Position).Magnitude
            if
                distance <= Party.Radius and FriendService.areFriends(player.UserId, other.UserId)
            then
                count = count + 1
            end
        end
    end
    return count
end

function FriendService.getBonusPercent(player, force)
    local count = FriendService.getNearbyFriendCount(player)
    local percent = Party.getBonusPercent(count)
    local previous = lastBonuses[player]

    if force or not previous or previous.Percent ~= percent or previous.Count ~= count then
        lastBonuses[player] = { Percent = percent, Count = count }
        player:SetAttribute("FriendBonusPercent", percent)
        player:SetAttribute("NearbyFriends", count)
        bonusRemote:FireClient(player, percent, count)
    end

    return percent, count
end

function FriendService.init()
    Players.PlayerRemoving:Connect(function(player)
        lastBonuses[player] = nil
    end)

    task.spawn(function()
        while true do
            task.wait(1)
            for _, player in ipairs(Players:GetPlayers()) do
                FriendService.getBonusPercent(player)
            end
        end
    end)
end

return FriendService
