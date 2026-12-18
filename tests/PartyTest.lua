local Party = require("../src/shared/Party")

local function expectEqual(actual, expected, message)
    if actual ~= expected then
        error(
            string.format("%s: expected %s, got %s", message, tostring(expected), tostring(actual))
        )
    end
end

expectEqual(Party.getBonusPercent(-1), 0, "Negative friends")
expectEqual(Party.getBonusPercent(0), 0, "No friends")
expectEqual(Party.getBonusPercent(1), 10, "One friend")
expectEqual(Party.getBonusPercent(2), 20, "Two friends")
expectEqual(Party.getBonusPercent(3), 30, "Three friends")
expectEqual(Party.getBonusPercent(4), 30, "Bonus cap")
expectEqual(Party.getBonusPercent(100), 30, "Large party cap")
expectEqual(Party.getBonusPercent(1.9), 10, "Fractional count")
expectEqual(Party.getMultiplier(0), 1, "Base multiplier")
expectEqual(Party.getMultiplier(2), 1.2, "Party multiplier")
expectEqual(Party.getMultiplier(10), 1.3, "Capped multiplier")
expectEqual(Party.Radius > 0, true, "Positive nearby radius")

print("Party tests passed")
