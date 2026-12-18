local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BuildMath = require(ReplicatedStorage:WaitForChild("BuildMath"))
local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local ModelFactory = require(ReplicatedStorage:WaitForChild("ModelFactory"))

local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))

local BuildService = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local placeBlockRemote = remotes:WaitForChild(Config.RemoteNames.PlaceBlock)
local removeBlockRemote = remotes:WaitForChild(Config.RemoteNames.RemoveBlock)
local notifyRemote = remotes:WaitForChild(Config.RemoteNames.Notify)
local cooldowns = {}

local function notify(player, message)
    notifyRemote:FireClient(player, message)
end

local function getPlotPosition(plot)
    return Vector3.new(plot.Center.X, plot.TopY, plot.Center.Z)
end

function BuildService.getBlockCount(plot)
    local count = 0
    for _, child in ipairs(plot.BuildsFolder:GetChildren()) do
        if child:IsA("BasePart") and child:GetAttribute("BlockId") then
            count = count + 1
        end
    end
    return count
end

local function savePlot(player, plot)
    local profile = PlayerData.getProfile(player)
    if not profile then
        return
    end

    local origin = getPlotPosition(plot)
    local blocks = {}
    for _, child in ipairs(plot.BuildsFolder:GetChildren()) do
        local blockId = child:GetAttribute("BlockId")
        local itemId = child:GetAttribute("ItemId")
        if child:IsA("BasePart") and blockId and itemId then
            local relative = child.Position - origin
            table.insert(blocks, {
                Id = blockId,
                Item = itemId,
                Position = { X = relative.X, Y = relative.Y, Z = relative.Z },
                Rotation = child:GetAttribute("RotationY") or 0,
            })
        end
    end
    profile.Blocks = blocks
end

local function createBlock(player, plot, itemId, item, position, rotation, blockId)
    local part = ModelFactory.createBlock(itemId, item)
    part.CFrame = CFrame.new(position) * CFrame.Angles(0, math.rad(rotation), 0)
    part:SetAttribute("BlockId", blockId or HttpService:GenerateGUID(false))
    part:SetAttribute("OwnerUserId", player.UserId)
    part:SetAttribute("RotationY", rotation)
    part.Parent = plot.BuildsFolder
    return part
end

function BuildService.restorePlot(player, plot, savedBlocks)
    for _, child in ipairs(plot.BuildsFolder:GetChildren()) do
        child:Destroy()
    end

    if type(savedBlocks) ~= "table" then
        savePlot(player, plot)
        return
    end

    local origin = getPlotPosition(plot)
    local usedIds = {}
    local count = 0

    for _, data in ipairs(savedBlocks) do
        if count >= Config.MaxBlocksPerPlot then
            break
        end

        local item = nil
        local savedPosition = nil
        if type(data) == "table" then
            if type(data.Item) == "string" then
                item = Catalog.getItem(data.Item)
            end
            savedPosition = data.Position
        end

        if item and type(savedPosition) == "table" then
            local relative = Vector3.new(
                tonumber(savedPosition.X) or 0,
                tonumber(savedPosition.Y) or 0,
                tonumber(savedPosition.Z) or 0
            )
            local position = origin + relative
            local rotation = BuildMath.normalizeRotation(data.Rotation)
            local rotatedSize = BuildMath.rotateSize(item.Size, rotation)
            local blockId = type(data.Id) == "string" and data.Id or nil

            if blockId and usedIds[blockId] then
                blockId = nil
            end

            if
                BuildMath.isPositionValid(
                    plot.Center,
                    plot.TopY,
                    plot.Size,
                    position,
                    rotatedSize,
                    Config.BuildHeight
                )
            then
                blockId = blockId or HttpService:GenerateGUID(false)
                usedIds[blockId] = true
                createBlock(player, plot, data.Item, item, position, rotation, blockId)
                count = count + 1
            end
        end
    end

    savePlot(player, plot)
end

local function onPlaceBlock(player, itemId, position, rotationY)
    if type(itemId) ~= "string" or not BuildMath.isFiniteVector(position) then
        return
    end

    local plot = PlotService.getPlot(player)
    if not plot or plot.OwnerUserId ~= player.UserId then
        return
    end

    local item = Catalog.getItem(itemId)
    if not item then
        return
    end

    if item.Exclusive and not player:GetAttribute("ExclusiveItems") then
        notify(player, "Buy the Exclusive Items game pass to use this piece.")
        return
    end

    local userId = player.UserId
    local now = os.clock()
    if now - (cooldowns[userId] or 0) < Config.PlaceCooldown then
        return
    end
    cooldowns[userId] = now

    if BuildService.getBlockCount(plot) >= Config.MaxBlocksPerPlot then
        notify(player, "This plot has reached its block limit.")
        return
    end

    local rotation = BuildMath.normalizeRotation(rotationY)
    position = BuildMath.snapPosition(plot.Center, position, Config.GridSize)
    local rotatedSize = BuildMath.rotateSize(item.Size, rotation)

    if
        not BuildMath.isPositionValid(
            plot.Center,
            plot.TopY,
            plot.Size,
            position,
            rotatedSize,
            Config.BuildHeight
        )
    then
        notify(player, "That piece is outside your build area.")
        return
    end

    createBlock(player, plot, itemId, item, position, rotation)
    savePlot(player, plot)
end

local function onRemoveBlock(player, blockId)
    if type(blockId) ~= "string" or #blockId > 100 then
        return
    end

    local plot = PlotService.getPlot(player)
    if not plot or plot.OwnerUserId ~= player.UserId then
        return
    end

    local userId = player.UserId
    local now = os.clock()
    if now - (cooldowns[userId] or 0) < Config.PlaceCooldown then
        return
    end
    cooldowns[userId] = now

    for _, child in ipairs(plot.BuildsFolder:GetChildren()) do
        if child:GetAttribute("BlockId") == blockId then
            child:Destroy()
            savePlot(player, plot)
            return
        end
    end
end

function BuildService.init()
    placeBlockRemote.OnServerEvent:Connect(onPlaceBlock)
    removeBlockRemote.OnServerEvent:Connect(onRemoveBlock)
    Players.PlayerRemoving:Connect(function(player)
        cooldowns[player.UserId] = nil
    end)
end

return BuildService
