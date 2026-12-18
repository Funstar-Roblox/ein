local Progression = {}

Progression.Titles = {
    { Name = "Newcomer", RequiredEarned = 0 },
    { Name = "Builder", RequiredEarned = 250 },
    { Name = "Architect", RequiredEarned = 1000 },
    { Name = "Legend", RequiredEarned = 5000 },
}

Progression.Quests = {
    {
        Id = "FirstSteps",
        Name = "First Steps",
        Description = "Place 5 attraction pieces",
        Metric = "Blocks",
        Goal = 5,
        Reward = 50,
    },
    {
        Id = "GettingCreative",
        Name = "Getting Creative",
        Description = "Place 25 attraction pieces",
        Metric = "Blocks",
        Goal = 25,
        Reward = 150,
    },
    {
        Id = "PlotTycoon",
        Name = "Plot Tycoon",
        Description = "Earn 1,000 Cash from your attractions",
        Metric = "Earned",
        Goal = 1000,
        Reward = 250,
    },
    {
        Id = "BetterTogether",
        Name = "Better Together",
        Description = "Earn 500 Cash with nearby friends",
        Metric = "FriendEarned",
        Goal = 500,
        Reward = 200,
    },
}

function Progression.getTitle(totalEarned)
    local result = Progression.Titles[1]
    for _, title in ipairs(Progression.Titles) do
        if totalEarned >= title.RequiredEarned then
            result = title
        else
            break
        end
    end
    return result
end

function Progression.getNextTitle(totalEarned)
    for _, title in ipairs(Progression.Titles) do
        if totalEarned < title.RequiredEarned then
            return title
        end
    end
    return nil
end

function Progression.getQuestProgress(profile, quest)
    local value = 0
    if quest.Metric == "Blocks" then
        value = profile.TotalBlocksPlaced or 0
    elseif quest.Metric == "Earned" then
        value = profile.TotalEarned or 0
    elseif quest.Metric == "FriendEarned" then
        value = profile.FriendEarned or 0
    end
    return math.min(value, quest.Goal)
end

return Progression
