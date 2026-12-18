local Party = {
    Radius = 35,
    BonusPerFriendPercent = 10,
    MaxBonusPercent = 30,
}

function Party.getBonusPercent(friendCount)
    local count = tonumber(friendCount) or 0
    if count ~= count or count < 0 then
        count = 0
    end
    count = math.floor(count)
    return math.min(count * Party.BonusPerFriendPercent, Party.MaxBonusPercent)
end

function Party.getMultiplier(friendCount)
    return 1 + Party.getBonusPercent(friendCount) / 100
end

return Party
