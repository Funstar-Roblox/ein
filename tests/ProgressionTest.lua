local Progression = require("../src/shared/Progression")

local function expectEqual(actual, expected, message)
    if actual ~= expected then
        error(
            string.format("%s: expected %s, got %s", message, tostring(expected), tostring(actual))
        )
    end
end

expectEqual(Progression.getTitle(0).Name, "Newcomer", "Starting title")
expectEqual(Progression.getTitle(249).Name, "Newcomer", "Below Builder threshold")
expectEqual(Progression.getTitle(250).Name, "Builder", "Builder threshold")
expectEqual(Progression.getTitle(1000).Name, "Architect", "Architect threshold")
expectEqual(Progression.getTitle(5000).Name, "Legend", "Legend threshold")
expectEqual(Progression.getTitle(10000).Name, "Legend", "Highest title")

expectEqual(Progression.getNextTitle(0).RequiredEarned, 250, "First next title")
expectEqual(Progression.getNextTitle(250).RequiredEarned, 1000, "Second next title")
expectEqual(Progression.getNextTitle(5000), nil, "No title after Legend")

local profile = { TotalBlocksPlaced = 3, TotalEarned = 500, FriendEarned = 320 }
expectEqual(Progression.getQuestProgress(profile, Progression.Quests[1]), 3, "Block quest progress")
expectEqual(
    Progression.getQuestProgress(profile, Progression.Quests[3]),
    500,
    "Income quest progress"
)
expectEqual(
    Progression.getQuestProgress(profile, Progression.Quests[4]),
    320,
    "Friend quest progress"
)

profile.TotalBlocksPlaced = 10
expectEqual(Progression.getQuestProgress(profile, Progression.Quests[1]), 5, "Block quest cap")
expectEqual(Progression.getQuestProgress(profile, Progression.Quests[2]), 10, "Second block quest")

profile.TotalEarned = 2000
expectEqual(Progression.getQuestProgress(profile, Progression.Quests[3]), 1000, "Income quest cap")

profile.FriendEarned = 600
expectEqual(Progression.getQuestProgress(profile, Progression.Quests[4]), 500, "Friend quest cap")

local questIds = {}
for _, quest in ipairs(Progression.Quests) do
    expectEqual(questIds[quest.Id], nil, "Unique quest ID " .. quest.Id)
    questIds[quest.Id] = true
    expectEqual(quest.Reward > 0, true, "Positive quest reward")
    expectEqual(quest.Goal > 0, true, "Positive quest goal")
end

print("Progression tests passed")
