local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BuildMath = require(ReplicatedStorage:WaitForChild("BuildMath"))
local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local ModelFactory = require(ReplicatedStorage:WaitForChild("ModelFactory"))

local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local PlotService = require(script.Parent:WaitForChild("PlotService"))
local ProgressionService = require(script.Parent:WaitForChild("ProgressionService"))

local BuildService = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local placeBlockRemote = remotes:WaitForChild(Config.RemoteNames.PlaceBlock)
local removeBlockRemote = remotes:WaitForChild(Config.RemoteNames.RemoveBlock)
local undoRemote = remotes:WaitForChild(Config.RemoteNames.UndoLast)
local clearRemote = remotes:WaitForChild(Config.RemoteNames.ClearPlot)
local notifyRemote = remotes:WaitForChild(Config.RemoteNames.Notify)
local effectRemote = remotes:WaitForChild(Config.RemoteNames.BuildEffect)
local cooldowns = {}
local histories = {}

local function notify(player, message)
    notifyRemote:FireClient(player, message)
end

local function getPlotPosition(plot)
    return Vector3.new(plot.Center.X, plot.TopY, plot.Center.Z)
end

local function getOwnedPlot(player)
    local plot = PlotService.getPlot(player)
    if plot and plot.OwnerUserId == player.UserId then
        return plot
    end
    return nil
end

local function checkCooldown(player)
    local now = os.clock()
    if now - (cooldowns[player] or 0) < Config.PlaceCooldown then
        return false
    end
    cooldowns[player] = now
    return true
end

local function findBlock(plot, blockId)
    for _, child in ipairs(plot.BuildsFolder:GetChildren()) do
        if child:GetAttribute("BlockId") == blockId then
            return child
        end
    end
    return nil
end

local function serializeBlock(child, plot)
    local relative = child.Position - getPlotPosition(plot)
    return {
        Id = child:GetAttribute("BlockId"),
        Item = child:GetAttribute("ItemId"),
        Position = { X = relative.X, Y = relative.Y, Z = relative.Z },
        Rotation = child:GetAttribute("RotationY") or 0,
    }
end

local function recordHistory(player, action)
    local history = histories[player]
    if not history then
        history = {}
        histories[player] = history
    end

    table.insert(history, action)
    if #history > Config.HistoryLimit then
        table.remove(history, 1)
    end
end

local function playEffect(position, color, kind)
    effectRemote:FireAllClients(position, color, kind)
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

    local blocks = {}
    for _, child in ipairs(plot.BuildsFolder:GetChildren()) do
        local blockId = child:GetAttribute("BlockId")
        local itemId = child:GetAttribute("ItemId")
        if child:IsA("BasePart") and blockId and itemId then
            table.insert(blocks, serializeBlock(child, plot))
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

    local plot = getOwnedPlot(player)
    if not plot then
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

    if not checkCooldown(player) then
        return
    end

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

    local part = createBlock(player, plot, itemId, item, position, rotation)
    recordHistory(player, { Type = "Place", BlockId = part:GetAttribute("BlockId") })
    savePlot(player, plot)

    local profile = PlayerData.getProfile(player)
    if profile then
        ProgressionService.onBlockPlaced(player, profile)
    end
    playEffect(position, item.Color, "Place")
end

local function onRemoveBlock(player, blockId)
    if type(blockId) ~= "string" or #blockId > 100 then
        return
    end

    local plot = getOwnedPlot(player)
    if not plot or not checkCooldown(player) then
        return
    end

    local child = findBlock(plot, blockId)
    if not child then
        return
    end

    local data = serializeBlock(child, plot)
    local position = child.Position
    local color = child.Color
    child:Destroy()
    recordHistory(player, { Type = "Remove", Block = data })
    savePlot(player, plot)
    playEffect(position, color, "Remove")
end

local function onUndoLast(player)
    local plot = getOwnedPlot(player)
    if not plot or not checkCooldown(player) then
        return
    end

    local history = histories[player]
    if not history or #history == 0 then
        notify(player, "There is no build action to undo.")
        return
    end

    local action = table.remove(history)
    if action.Type == "Place" then
        local child = findBlock(plot, action.BlockId)
        if child then
            local position = child.Position
            local color = child.Color
            child:Destroy()
            savePlot(player, plot)
            playEffect(position, color, "Remove")
            notify(player, "Undid the last placement.")
        else
            notify(player, "That placed block no longer exists.")
        end
        return
    end

    if action.Type == "Remove" then
        local data = action.Block
        local item = nil
        local savedPosition = nil
        if type(data) == "table" then
            if type(data.Item) == "string" then
                item = Catalog.getItem(data.Item)
            end
            savedPosition = data.Position
        end
        if not item or type(savedPosition) ~= "table" then
            notify(player, "The removed block could not be restored.")
            return
        end

        if BuildService.getBlockCount(plot) >= Config.MaxBlocksPerPlot then
            notify(player, "This plot has reached its block limit.")
            return
        end

        local relative = Vector3.new(
            tonumber(savedPosition.X) or 0,
            tonumber(savedPosition.Y) or 0,
            tonumber(savedPosition.Z) or 0
        )
        local position = getPlotPosition(plot) + relative
        local rotation = BuildMath.normalizeRotation(data.Rotation)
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
            notify(player, "The removed block no longer fits in this plot.")
            return
        end

        local blockId = type(data.Id) == "string" and data.Id or nil
        if blockId and findBlock(plot, blockId) then
            blockId = nil
        end
        createBlock(player, plot, data.Item, item, position, rotation, blockId)
        savePlot(player, plot)
        playEffect(position, item.Color, "Place")
        notify(player, "Undid the last removal.")
    end
end

local function onClearPlot(player)
    local plot = getOwnedPlot(player)
    if not plot or not checkCooldown(player) then
        return
    end

    if BuildService.getBlockCount(plot) == 0 then
        notify(player, "Your plot is already empty.")
        return
    end

    for _, child in ipairs(plot.BuildsFolder:GetChildren()) do
        child:Destroy()
    end
    histories[player] = {}
    savePlot(player, plot)
    playEffect(getPlotPosition(plot) + Vector3.new(0, 2, 0), Color3.fromRGB(90, 200, 255), "Clear")
    notify(player, "Plot cleared. Undo history was reset.")
end

function BuildService.init()
    placeBlockRemote.OnServerEvent:Connect(onPlaceBlock)
    removeBlockRemote.OnServerEvent:Connect(onRemoveBlock)
    undoRemote.OnServerEvent:Connect(onUndoLast)
    clearRemote.OnServerEvent:Connect(onClearPlot)

    Players.PlayerRemoving:Connect(function(player)
        cooldowns[player] = nil
        histories[player] = nil
    end)
end

return BuildService
