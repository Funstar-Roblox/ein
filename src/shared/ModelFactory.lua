local ModelFactory = {}

local function createPart(parent, name, size, cframe, color, material, shape)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Shape = shape or Enum.PartType.Block
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function createLabel(parent, text, textColor)
    local surfaceGui = Instance.new("SurfaceGui")
    surfaceGui.Name = "SurfaceGui"
    surfaceGui.Face = Enum.NormalId.Front
    surfaceGui.Parent = parent

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = textColor
    label.TextScaled = true
    label.Parent = surfaceGui

    return label
end

local function createSparkles(parent, color, rate)
    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "Sparkles"
    emitter.Color = ColorSequence.new(color)
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(0.7, 0.35),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.2),
        NumberSequenceKeypoint.new(1, 1),
    })
    emitter.Lifetime = NumberRange.new(0.6, 1.2)
    emitter.Rate = rate
    emitter.Speed = NumberRange.new(0.5, 1.5)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.EmissionDirection = Enum.NormalId.Top
    emitter.Parent = parent
    return emitter
end

function ModelFactory.createBlock(itemId, item)
    local part = Instance.new("Part")
    part.Name = item.DisplayName
    part.Size = item.Size
    part.Color = item.Color
    part.Material = item.Material
    part.Shape = item.Shape
    part.Transparency = item.Transparency or 0
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part:SetAttribute("ItemId", itemId)

    if item.Rainbow then
        part:SetAttribute("Rainbow", true)
    end
    if item.Sparkle then
        part:SetAttribute("Sparkle", true)
        createSparkles(part, item.Color, 5)
    end
    return part
end

function ModelFactory.createGround(center, size)
    local ground = createPart(
        nil,
        "Ground",
        size,
        CFrame.new(center),
        Color3.fromRGB(75, 145, 85),
        Enum.Material.Grass
    )
    ground.TopSurface = Enum.SurfaceType.Smooth
    return ground
end

function ModelFactory.createPlot(plotId, center, size)
    local model = Instance.new("Model")
    model.Name = "Plot_" .. plotId
    model:SetAttribute("PlotId", plotId)
    model:SetAttribute("PlotCenter", center)
    model:SetAttribute("TopY", center.Y + size.Y / 2)
    model:SetAttribute("OwnerName", "Available")

    local base = createPart(
        model,
        "Base",
        size,
        CFrame.new(center),
        Color3.fromRGB(115, 125, 145),
        Enum.Material.Concrete
    )
    model.PrimaryPart = base

    local topY = center.Y + size.Y / 2 + 0.25
    local borderColor = Color3.fromRGB(90, 200, 255)
    local horizontalSize = Vector3.new(size.X + 2, 0.5, 1)
    local verticalSize = Vector3.new(1, 0.5, size.Z + 2)

    for _, zOffset in ipairs({ -size.Z / 2, size.Z / 2 }) do
        local border = createPart(
            model,
            "Border",
            horizontalSize,
            CFrame.new(center.X, topY, center.Z + zOffset),
            borderColor,
            Enum.Material.Neon
        )
        border.CanCollide = false
    end

    for _, xOffset in ipairs({ -size.X / 2, size.X / 2 }) do
        local border = createPart(
            model,
            "Border",
            verticalSize,
            CFrame.new(center.X + xOffset, topY, center.Z),
            borderColor,
            Enum.Material.Neon
        )
        border.CanCollide = false
    end

    local sign = createPart(
        model,
        "Sign",
        Vector3.new(14, 5, 1),
        CFrame.new(center + Vector3.new(0, 4, -size.Z / 2 - 0.5)),
        Color3.fromRGB(35, 40, 55),
        Enum.Material.SmoothPlastic
    )
    sign.CanCollide = false
    createLabel(sign, "PLOT " .. plotId .. " - AVAILABLE", Color3.fromRGB(120, 220, 255))

    local builds = Instance.new("Folder")
    builds.Name = "Builds"
    builds.Parent = model

    return model
end

function ModelFactory.createTree(position, scale)
    local model = Instance.new("Model")
    model.Name = "GeneratedTree"

    local trunk = createPart(
        model,
        "Trunk",
        Vector3.new(2, 8, 2) * scale,
        CFrame.new(position + Vector3.new(0, 4 * scale, 0)),
        Color3.fromRGB(110, 75, 45),
        Enum.Material.Wood,
        Enum.PartType.Cylinder
    )
    model.PrimaryPart = trunk

    local leafColor = Color3.fromRGB(55, 155, 85)
    local leaves = {
        { Vector3.new(0, 10, 0), Vector3.new(10, 8, 10) },
        { Vector3.new(-3, 9, 1), Vector3.new(7, 6, 7) },
        { Vector3.new(3, 11, -1), Vector3.new(7, 6, 7) },
    }

    for index, leaf in ipairs(leaves) do
        local part = createPart(
            model,
            "Leaves_" .. index,
            leaf[2] * scale,
            CFrame.new(position + leaf[1] * scale),
            leafColor,
            Enum.Material.Grass,
            Enum.PartType.Ball
        )
        part.CanCollide = false
    end

    return model
end

function ModelFactory.createRock(position, scale)
    local rock = createPart(
        nil,
        "GeneratedRock",
        Vector3.new(6, 4, 5) * scale,
        CFrame.new(position + Vector3.new(0, 1.5 * scale, 0))
            * CFrame.Angles(0, math.rad(25 * scale), 0),
        Color3.fromRGB(125, 130, 140),
        Enum.Material.Rock,
        Enum.PartType.Ball
    )
    return rock
end

function ModelFactory.createCrystal(position, scale)
    local model = Instance.new("Model")
    model.Name = "GeneratedCrystal"

    local base = createPart(
        model,
        "Base",
        Vector3.new(5, 1, 5) * scale,
        CFrame.new(position + Vector3.new(0, 0.5 * scale, 0)),
        Color3.fromRGB(45, 45, 60),
        Enum.Material.Metal,
        Enum.PartType.Cylinder
    )
    model.PrimaryPart = base

    local crystal = createPart(
        model,
        "Crystal",
        Vector3.new(3, 6, 3) * scale,
        CFrame.new(position + Vector3.new(0, 4 * scale, 0))
            * CFrame.Angles(math.rad(20), math.rad(45), math.rad(20)),
        Color3.fromRGB(190, 85, 255),
        Enum.Material.Neon
    )
    crystal.Transparency = 0.1

    local light = Instance.new("PointLight")
    light.Brightness = 2
    light.Range = 24 * scale
    light.Color = Color3.fromRGB(190, 85, 255)
    light.Parent = crystal
    createSparkles(crystal, Color3.fromRGB(190, 85, 255), 4)

    for _, xOffset in ipairs({ -2.2, 2.2 }) do
        local shard = createPart(
            model,
            "Shard",
            Vector3.new(1.4, 3.5, 1.4) * scale,
            CFrame.new(position + Vector3.new(xOffset * scale, 2.5 * scale, 0))
                * CFrame.Angles(0, 0, math.rad(-xOffset * 8)),
            Color3.fromRGB(120, 200, 255),
            Enum.Material.Neon
        )
        shard.CanCollide = false
    end

    return model
end

function ModelFactory.createKiosk(position)
    local model = Instance.new("Model")
    model.Name = "RobuxShopKiosk"

    local counter = createPart(
        model,
        "Counter",
        Vector3.new(10, 4, 6),
        CFrame.new(position + Vector3.new(0, 2, 0)),
        Color3.fromRGB(45, 50, 70),
        Enum.Material.SmoothPlastic
    )
    model.PrimaryPart = counter

    for _, xOffset in ipairs({ -5, 5 }) do
        createPart(
            model,
            "Post",
            Vector3.new(1, 8, 1),
            CFrame.new(position + Vector3.new(xOffset, 6, 0)),
            Color3.fromRGB(230, 230, 240),
            Enum.Material.Metal
        )
    end

    createPart(
        model,
        "Roof",
        Vector3.new(12, 1, 8),
        CFrame.new(position + Vector3.new(0, 10, 0)),
        Color3.fromRGB(90, 200, 255),
        Enum.Material.Neon
    )

    local sign = createPart(
        model,
        "Sign",
        Vector3.new(10, 3, 1),
        CFrame.new(position + Vector3.new(0, 8, -3.5)),
        Color3.fromRGB(30, 35, 50),
        Enum.Material.SmoothPlastic
    )
    sign.CanCollide = false
    createLabel(sign, "ROBUX SHOP", Color3.fromRGB(255, 215, 70))

    local crystal = ModelFactory.createCrystal(position + Vector3.new(0, 4, 0), 0.45)
    crystal.Parent = model

    return model
end

function ModelFactory.createLamp(position)
    local model = Instance.new("Model")
    model.Name = "GeneratedLamp"

    local post = createPart(
        model,
        "Post",
        Vector3.new(1, 8, 1),
        CFrame.new(position + Vector3.new(0, 4, 0)),
        Color3.fromRGB(55, 60, 70),
        Enum.Material.Metal
    )
    model.PrimaryPart = post

    local bulb = createPart(
        model,
        "Bulb",
        Vector3.new(2, 2, 2),
        CFrame.new(position + Vector3.new(0, 8.5, 0)),
        Color3.fromRGB(255, 240, 170),
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    bulb.CanCollide = false

    local light = Instance.new("PointLight")
    light.Brightness = 1.5
    light.Range = 30
    light.Color = Color3.fromRGB(255, 240, 170)
    light.Parent = bulb

    return model
end

function ModelFactory.createFountain(position)
    local model = Instance.new("Model")
    model.Name = "GeneratedFountain"

    local base = createPart(
        model,
        "Base",
        Vector3.new(16, 2, 16),
        CFrame.new(position + Vector3.new(0, 1, 0)),
        Color3.fromRGB(110, 120, 140),
        Enum.Material.Concrete,
        Enum.PartType.Cylinder
    )
    model.PrimaryPart = base

    local water = createPart(
        model,
        "Water",
        Vector3.new(12, 0.4, 12),
        CFrame.new(position + Vector3.new(0, 2.2, 0)),
        Color3.fromRGB(70, 180, 255),
        Enum.Material.SmoothPlastic,
        Enum.PartType.Cylinder
    )
    water.Transparency = 0.25
    water.CanCollide = false

    createPart(
        model,
        "Pedestal",
        Vector3.new(2, 2, 2),
        CFrame.new(position + Vector3.new(0, 3, 0)),
        Color3.fromRGB(130, 140, 160),
        Enum.Material.Metal,
        Enum.PartType.Cylinder
    )

    local crystal = ModelFactory.createCrystal(position + Vector3.new(0, 4, 0), 0.65)
    crystal.Parent = model
    return model
end

function ModelFactory.createBench(position, rotation)
    local model = Instance.new("Model")
    model.Name = "GeneratedBench"

    local seat = createPart(
        model,
        "Seat",
        Vector3.new(6, 1, 2),
        CFrame.new(0, 1.5, 0),
        Color3.fromRGB(145, 95, 55),
        Enum.Material.Wood
    )
    model.PrimaryPart = seat

    createPart(
        model,
        "Back",
        Vector3.new(6, 3, 0.5),
        CFrame.new(0, 3, -0.75),
        Color3.fromRGB(145, 95, 55),
        Enum.Material.Wood
    )

    for _, xOffset in ipairs({ -2.4, 2.4 }) do
        createPart(
            model,
            "Leg",
            Vector3.new(0.5, 1.5, 1.5),
            CFrame.new(xOffset, 0.75, 0),
            Color3.fromRGB(55, 60, 70),
            Enum.Material.Metal
        )
    end

    model:PivotTo(CFrame.new(position) * CFrame.Angles(0, math.rad(rotation), 0))
    return model
end

function ModelFactory.createSpawnPlatform(position)
    local model = Instance.new("Model")
    model.Name = "SpawnPlatform"

    local platform = createPart(
        model,
        "Platform",
        Vector3.new(24, 2, 24),
        CFrame.new(position + Vector3.new(0, 1, 0)),
        Color3.fromRGB(100, 110, 130),
        Enum.Material.Concrete
    )
    model.PrimaryPart = platform

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "SpawnLocation"
    spawn.Size = Vector3.new(12, 1, 12)
    spawn.CFrame = CFrame.new(position + Vector3.new(0, 2.5, 0))
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.Duration = 0
    spawn.Color = Color3.fromRGB(90, 200, 255)
    spawn.Material = Enum.Material.Neon
    spawn.Parent = model

    return model
end

return ModelFactory
