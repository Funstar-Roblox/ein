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
    },
}

Catalog.Order = { "Cube", "Slab", "Column", "Wedge", "Cylinder", "GoldBlock", "NeonCrystal" }

function Catalog.getItem(itemId)
    return Catalog.Items[itemId]
end

return Catalog
