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
        Description = "Shows a gold VIP tag above your avatar.",
    },
    ExclusiveItems = {
        Id = 0,
        Attribute = "ExclusiveItems",
        Name = "Exclusive Items",
        Description = "Unlocks gold blocks and neon crystals in the build menu.",
    },
}

Config.GamePassOrder = { "DoubleMoney", "VIPTag", "ExclusiveItems" }

Config.RemoteNames = {
    PlaceBlock = "PlaceBlock",
    RemoveBlock = "RemoveBlock",
    PlotAssigned = "PlotAssigned",
    CashUpdated = "CashUpdated",
    Notify = "Notify",
    ClientReady = "ClientReady",
}

return Config
