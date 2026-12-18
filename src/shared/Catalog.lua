local Catalog = {}

Catalog.Items = {
    Cube = {
        DisplayName = "Cube",
        Size = Vector3.new(4, 4, 4),
        Color = Color3.fromRGB(90, 160, 255),
        Material = Enum.Material.SmoothPlastic,
        Shape = Enum.PartType.Block,
    },
    Slab = {
        DisplayName = "Slab",
        Size = Vector3.new(4, 1, 4),
        Color = Color3.fromRGB(210, 215, 225),
        Material = Enum.Material.SmoothPlastic,
        Shape = Enum.PartType.Block,
    },
    Column = {
        DisplayName = "Column",
        Size = Vector3.new(2, 6, 2),
        Color = Color3.fromRGB(245, 245, 245),
        Material = Enum.Material.Concrete,
        Shape = Enum.PartType.Block,
    },
    Wedge = {
        DisplayName = "Wedge",
        Size = Vector3.new(4, 4, 4),
        Color = Color3.fromRGB(255, 145, 75),
        Material = Enum.Material.SmoothPlastic,
        Shape = Enum.PartType.Wedge,
    },
    Cylinder = {
        DisplayName = "Cylinder",
        Size = Vector3.new(4, 4, 4),
        Color = Color3.fromRGB(85, 210, 160),
        Material = Enum.Material.SmoothPlastic,
        Shape = Enum.PartType.Cylinder,
    },
    Sphere = {
        DisplayName = "Sphere",
        Size = Vector3.new(4, 4, 4),
        Color = Color3.fromRGB(255, 120, 180),
        Material = Enum.Material.SmoothPlastic,
        Shape = Enum.PartType.Ball,
    },
    GlassBlock = {
        DisplayName = "Glass Block",
        Size = Vector3.new(4, 4, 4),
        Color = Color3.fromRGB(170, 230, 255),
        Material = Enum.Material.Glass,
        Shape = Enum.PartType.Block,
        Transparency = 0.35,
    },
    GoldBlock = {
        DisplayName = "Gold Block",
        Size = Vector3.new(4, 4, 4),
        Color = Color3.fromRGB(255, 200, 45),
        Material = Enum.Material.Metal,
        Shape = Enum.PartType.Block,
        Exclusive = true,
    },
    NeonCrystal = {
        DisplayName = "Neon Crystal",
        Size = Vector3.new(3, 5, 3),
        Color = Color3.fromRGB(190, 85, 255),
        Material = Enum.Material.Neon,
        Shape = Enum.PartType.Ball,
        Exclusive = true,
        Sparkle = true,
    },
    RainbowBlock = {
        DisplayName = "Rainbow Block",
        Size = Vector3.new(4, 4, 4),
        Color = Color3.fromRGB(255, 90, 90),
        Material = Enum.Material.Neon,
        Shape = Enum.PartType.Block,
        Exclusive = true,
        Rainbow = true,
    },
}

Catalog.Order = {
    "Cube",
    "Slab",
    "Column",
    "Wedge",
    "Cylinder",
    "Sphere",
    "GlassBlock",
    "GoldBlock",
    "NeonCrystal",
    "RainbowBlock",
}

function Catalog.getItem(itemId)
    return Catalog.Items[itemId]
end

return Catalog
