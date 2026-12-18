local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ModelFactory = require(ReplicatedStorage:WaitForChild("ModelFactory"))

local WorldService = {}

function WorldService.init()
    local existing = Workspace:FindFirstChild("GeneratedWorld")
    if existing then
        existing:Destroy()
    end

    local world = Instance.new("Folder")
    world.Name = "GeneratedWorld"
    world.Parent = Workspace

    local ground = ModelFactory.createGround(Vector3.new(0, -1, 0), Vector3.new(600, 2, 600))
    ground.Parent = world

    local spawn = ModelFactory.createSpawnPlatform(Vector3.new(0, 0, 150))
    spawn.Parent = world

    local brandSign = ModelFactory.createBrandSign(Vector3.new(0, 0, 170))
    brandSign.Parent = world

    local mascot = ModelFactory.createMascot(Vector3.new(28, 0, 145), 1.15)
    mascot.Parent = world

    local tent = ModelFactory.createTent(Vector3.new(75, 0, 145), 1.1)
    tent.Parent = world

    local kiosk = ModelFactory.createKiosk(Vector3.new(0, 0, 125))
    kiosk.Parent = world

    local fountain = ModelFactory.createFountain(Vector3.new(-35, 0, 145))
    fountain.Parent = world

    local benches = {
        { Vector3.new(-52, 0, 145), 90 },
        { Vector3.new(-35, 0, 162), 0 },
        { Vector3.new(-18, 0, 145), -90 },
    }
    for _, benchData in ipairs(benches) do
        local bench = ModelFactory.createBench(benchData[1], benchData[2])
        bench.Parent = world
    end

    for _, xOffset in ipairs({ -18, 18 }) do
        for _, zOffset in ipairs({ 138, 162 }) do
            local lamp = ModelFactory.createLamp(Vector3.new(xOffset, 0, zOffset))
            lamp.Parent = world
        end
    end

    local sceneryPositions = {
        Vector3.new(-190, 0, -140),
        Vector3.new(-130, 0, -170),
        Vector3.new(-60, 0, -185),
        Vector3.new(20, 0, -190),
        Vector3.new(100, 0, -175),
        Vector3.new(180, 0, -130),
        Vector3.new(205, 0, -50),
        Vector3.new(210, 0, 40),
        Vector3.new(190, 0, 125),
        Vector3.new(120, 0, 190),
        Vector3.new(45, 0, 205),
        Vector3.new(-45, 0, 205),
        Vector3.new(-125, 0, 190),
        Vector3.new(-195, 0, 125),
        Vector3.new(-215, 0, 35),
        Vector3.new(-210, 0, -55),
    }

    for index, position in ipairs(sceneryPositions) do
        local scale = 0.85 + (index % 4) * 0.12
        if index % 4 == 0 then
            local rock = ModelFactory.createRock(position, scale)
            rock.Parent = world
        else
            local tree = ModelFactory.createTree(position, scale)
            tree.Parent = world
        end
    end

    for _, effectName in ipairs({ "GameBloom", "GameColorCorrection" }) do
        local existingEffect = Lighting:FindFirstChild(effectName)
        if existingEffect then
            existingEffect:Destroy()
        end
    end

    Workspace.FallenPartsDestroyHeight = -100
    Lighting.Ambient = Color3.fromRGB(110, 90, 140)
    Lighting.OutdoorAmbient = Color3.fromRGB(150, 120, 140)
    Lighting.ClockTime = 17.5
    Lighting.Brightness = 2
    Lighting.GlobalShadows = true

    local bloom = Instance.new("BloomEffect")
    bloom.Name = "GameBloom"
    bloom.Intensity = 0.35
    bloom.Size = 24
    bloom.Threshold = 1.2
    bloom.Parent = Lighting

    local correction = Instance.new("ColorCorrectionEffect")
    correction.Name = "GameColorCorrection"
    correction.Saturation = 0.18
    correction.Contrast = 0.05
    correction.Brightness = 0.02
    correction.Parent = Lighting
end

return WorldService
