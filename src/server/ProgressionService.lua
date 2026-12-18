local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Progression = require(ReplicatedStorage:WaitForChild("Progression"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local ProgressionService = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local statsRemote = remotes:WaitForChild(Config.RemoteNames.StatsUpdated)
local notifyRemote = remotes:WaitForChild(Config.RemoteNames.Notify)
local cashRemote = remotes:WaitForChild(Config.RemoteNames.CashUpdated)

local function createStats(profile)
    local title = Progression.getTitle(profile.TotalEarned)
    local nextTitle = Progression.getNextTitle(profile.TotalEarned)
    local quests = {}

    for _, quest in ipairs(Progression.Quests) do
        table.insert(quests, {
            Id = quest.Id,
            Name = quest.Name,
            Description = quest.Description,
            Goal = quest.Goal,
            Reward = quest.Reward,
            Progress = Progression.getQuestProgress(profile, quest),
            Claimed = profile.Quests[quest.Id] == true,
        })
    end

    return {
        Cash = profile.Cash,
        TotalEarned = profile.TotalEarned,
        FriendEarned = profile.FriendEarned,
        TotalBlocksPlaced = profile.TotalBlocksPlaced,
        Title = title.Name,
        NextTitleAt = nextTitle and nextTitle.RequiredEarned or -1,
        Quests = quests,
    }
end

local function updateLeaderstats(player, profile)
    local leaderstats = player:FindFirstChild("leaderstats")
    local cash = leaderstats and leaderstats:FindFirstChild("Cash")
    if cash then
        cash.Value = profile.Cash
    end
end

function ProgressionService.sendStats(player)
    local profile = PlayerData.getProfile(player)
    if not profile then
        return
    end

    local stats = createStats(profile)
    local previousTitle = player:GetAttribute("BuilderTitle")
    player:SetAttribute("BuilderTitle", stats.Title)
    player:SetAttribute("TeamPlayer", profile.Quests.BetterTogether == true)

    if previousTitle and previousTitle ~= stats.Title then
        notifyRemote:FireClient(player, "Title unlocked: " .. stats.Title .. "!")
    end

    statsRemote:FireClient(player, stats)
end

local function evaluateQuests(player, profile)
    local rewarded = false

    for _, quest in ipairs(Progression.Quests) do
        if profile.Quests[quest.Id] ~= true then
            local progress = Progression.getQuestProgress(profile, quest)
            if progress >= quest.Goal then
                profile.Quests[quest.Id] = true
                profile.Cash = profile.Cash + quest.Reward
                rewarded = true
                notifyRemote:FireClient(
                    player,
                    string.format("Quest complete: %s! +$%d", quest.Name, quest.Reward)
                )
            end
        end
    end

    if rewarded then
        updateLeaderstats(player, profile)
        cashRemote:FireClient(player, profile.Cash, 0)
    end
end

function ProgressionService.onBlockPlaced(player, profile)
    profile.TotalBlocksPlaced = profile.TotalBlocksPlaced + 1
    evaluateQuests(player, profile)
    ProgressionService.sendStats(player)
end

function ProgressionService.onIncome(player, profile)
    evaluateQuests(player, profile)
    ProgressionService.sendStats(player)
end

return ProgressionService
