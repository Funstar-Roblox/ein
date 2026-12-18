local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local ModelFactory = require(ReplicatedStorage:WaitForChild("ModelFactory"))

local PlotService = {}
local plots = {}
local assignments = {}

local function updateSign(plot, text)
    local sign = plot.Model:FindFirstChild("Sign")
    local surfaceGui = sign and sign:FindFirstChild("SurfaceGui")
    local label = surfaceGui and surfaceGui:FindFirstChild("Label")
    if label then
        label.Text = text
    end
end

function PlotService.init()
    local existing = Workspace:FindFirstChild("Plots")
    if existing then
        existing:Destroy()
    end

    local folder = Instance.new("Folder")
    folder.Name = "Plots"
    folder.Parent = Workspace

    local rows = math.ceil(Config.PlotCount / Config.PlotColumns)
    for plotId = 1, Config.PlotCount do
        local column = (plotId - 1) % Config.PlotColumns
        local row = math.floor((plotId - 1) / Config.PlotColumns)
        local center = Vector3.new(
            (column - (Config.PlotColumns - 1) / 2) * Config.PlotSpacing,
            0,
            (row - (rows - 1) / 2) * Config.PlotSpacing
        )

        local model = ModelFactory.createPlot(plotId, center, Config.PlotSize)
        model.Parent = folder

        plots[plotId] = {
            Id = plotId,
            Model = model,
            Center = center,
            TopY = center.Y + Config.PlotSize.Y / 2,
            Size = Config.PlotSize,
            BuildsFolder = model:WaitForChild("Builds"),
            OwnerUserId = nil,
        }
    end
end

function PlotService.assignPlot(player, profile)
    local userId = player.UserId
    if assignments[userId] then
        return assignments[userId]
    end

    local plot = profile.PlotId and plots[profile.PlotId] or nil
    if not plot or (plot.OwnerUserId and plot.OwnerUserId ~= userId) then
        plot = nil
        for plotId = 1, Config.PlotCount do
            if not plots[plotId].OwnerUserId then
                plot = plots[plotId]
                break
            end
        end
    end

    if not plot then
        return nil
    end

    plot.OwnerUserId = userId
    plot.Model:SetAttribute("OwnerUserId", userId)
    plot.Model:SetAttribute("OwnerName", player.Name)
    assignments[userId] = plot
    profile.PlotId = plot.Id
    updateSign(plot, string.upper(player.Name) .. "'S PLOT")

    return plot
end

function PlotService.releasePlot(player)
    local userId = player.UserId
    local plot = assignments[userId]
    if not plot then
        return
    end

    assignments[userId] = nil
    plot.OwnerUserId = nil
    plot.Model:SetAttribute("OwnerUserId", nil)
    plot.Model:SetAttribute("OwnerName", "Available")
    updateSign(plot, "PLOT " .. plot.Id .. " - AVAILABLE")

    for _, child in ipairs(plot.BuildsFolder:GetChildren()) do
        child:Destroy()
    end
end

function PlotService.getPlot(player)
    return assignments[player.UserId]
end

function PlotService.getPlotById(plotId)
    return plots[plotId]
end

return PlotService
