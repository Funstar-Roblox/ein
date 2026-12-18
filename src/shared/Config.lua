local Config = {
    SaveName = "FunstarBuildingGame_V1",
    GridSize = 4,
    MaxBlocksPerPlot = 120,
    PlotCount = 12,
    PlotColumns = 4,
    PlotSize = Vector3.new(64, 2, 64),
    PlotSpacing = 80,
    BuildHeight = 64,
    IncomeInterval = 5,
    BaseIncome = 5,
    IncomePerBlock = 1,
    MaxIncomeBlocks = 50,
    PlaceCooldown = 0.15,
    HistoryLimit = 30,
    TeleportCooldown = 2,
}

Config.GamePasses = {
    DoubleMoney = {
        Id = 0,
        Attribute = "DoubleMoney",
        Name = "2x Money",
        Description = "Permanently doubles the Cash your plot generates.",
    },
    VIPTag = {
        Id = 0,
        Attribute = "VIPTag",
        Name = "VIP Tag",
        Description = "Shows a gold VIP tag and sparkles above your avatar.",
    },
    ExclusiveItems = {
        Id = 0,
        Attribute = "ExclusiveItems",
        Name = "Exclusive Items",
        Description = "Unlocks gold, neon crystal, and rainbow building pieces.",
    },
}

Config.GamePassOrder = { "DoubleMoney", "VIPTag", "ExclusiveItems" }

Config.RemoteNames = {
    PlaceBlock = "PlaceBlock",
    RemoveBlock = "RemoveBlock",
    UndoLast = "UndoLast",
    ClearPlot = "ClearPlot",
    TeleportRequest = "TeleportRequest",
    PlotAssigned = "PlotAssigned",
    CashUpdated = "CashUpdated",
    StatsUpdated = "StatsUpdated",
    FriendBonusUpdated = "FriendBonusUpdated",
    BuildEffect = "BuildEffect",
    Notify = "Notify",
    ClientReady = "ClientReady",
}

return Config
