local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local UIHelpers = require(script.Parent:WaitForChild("UIHelpers"))

local HUDController = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local cashLabel
local plotLabel
local friendFrame
local friendLabel
local notificationFrame
local notificationLabel
local notificationVersion = 0

local function createInterface()
    local screenGui = UIHelpers.createScreenGui("HUD")

    local cashFrame = UIHelpers.createFrame(
        screenGui,
        "CashFrame",
        UDim2.new(0, 20, 0, 20),
        UDim2.new(0, 280, 0, 60),
        Color3.fromRGB(25, 30, 45),
        0.15
    )
    cashLabel = UIHelpers.createLabel(
        cashFrame,
        "CashLabel",
        "Cash: $0",
        UDim2.new(0, 14, 0, 0),
        UDim2.new(1, -28, 1, 0),
        24
    )
    cashLabel.Font = Enum.Font.GothamBold
    cashLabel.TextColor3 = Color3.fromRGB(255, 220, 90)

    local plotFrame = UIHelpers.createFrame(
        screenGui,
        "PlotFrame",
        UDim2.new(0, 20, 0, 88),
        UDim2.new(0, 280, 0, 44),
        Color3.fromRGB(25, 30, 45),
        0.25
    )
    plotLabel = UIHelpers.createLabel(
        plotFrame,
        "PlotLabel",
        "Plot: assigning...",
        UDim2.new(0, 14, 0, 0),
        UDim2.new(1, -28, 1, 0),
        17
    )

    friendFrame = UIHelpers.createFrame(
        screenGui,
        "FriendFrame",
        UDim2.new(0.5, -190, 0, 20),
        UDim2.new(0, 380, 0, 48),
        Color3.fromRGB(35, 85, 65),
        0.1
    )
    friendFrame.Visible = false
    friendLabel = UIHelpers.createLabel(
        friendFrame,
        "FriendLabel",
        "",
        UDim2.new(0, 12, 0, 0),
        UDim2.new(1, -24, 1, 0),
        17
    )
    friendLabel.Font = Enum.Font.GothamBold
    friendLabel.TextColor3 = Color3.fromRGB(130, 255, 190)
    friendLabel.TextXAlignment = Enum.TextXAlignment.Center

    local controlsFrame = UIHelpers.createFrame(
        screenGui,
        "ControlsFrame",
        UDim2.new(0, 20, 1, -54),
        UDim2.new(0, 420, 0, 34),
        Color3.fromRGB(25, 30, 45),
        0.35
    )
    local controlsLabel = UIHelpers.createLabel(
        controlsFrame,
        "ControlsLabel",
        "B Build   |   P Shop   |   Q Quests   |   Z Undo",
        UDim2.new(0, 10, 0, 0),
        UDim2.new(1, -20, 1, 0),
        14
    )
    controlsLabel.TextXAlignment = Enum.TextXAlignment.Center

    notificationFrame = UIHelpers.createFrame(
        screenGui,
        "NotificationFrame",
        UDim2.new(0.5, -250, 1, -100),
        UDim2.new(0, 500, 0, 64),
        Color3.fromRGB(25, 30, 45),
        0.1
    )
    notificationFrame.Visible = false
    notificationLabel = UIHelpers.createLabel(
        notificationFrame,
        "NotificationLabel",
        "",
        UDim2.new(0, 16, 0, 0),
        UDim2.new(1, -32, 1, 0),
        18
    )
    notificationLabel.TextXAlignment = Enum.TextXAlignment.Center
end

local function showNotification(message)
    notificationVersion = notificationVersion + 1
    local version = notificationVersion
    notificationLabel.Text = message
    notificationFrame.Visible = true

    task.spawn(function()
        task.wait(4)
        if version == notificationVersion then
            notificationFrame.Visible = false
        end
    end)
end

function HUDController.init()
    createInterface()

    remotes
        :WaitForChild(Config.RemoteNames.CashUpdated).OnClientEvent
        :Connect(function(cash, income)
            cashLabel.Text = string.format("Cash: $%d   +$%d", math.floor(cash), math.floor(income))
        end)

    remotes:WaitForChild(Config.RemoteNames.PlotAssigned).OnClientEvent:Connect(function(plotId)
        plotLabel.Text = "Plot #" .. plotId .. " assigned"
    end)

    remotes
        :WaitForChild(Config.RemoteNames.FriendBonusUpdated).OnClientEvent
        :Connect(function(percent, count)
            friendFrame.Visible = percent > 0
            if percent > 0 then
                local friendWord = count == 1 and "friend" or "friends"
                friendLabel.Text =
                    string.format("%d %s nearby  |  +%d%% income", count, friendWord, percent)
            end
        end)

    remotes:WaitForChild(Config.RemoteNames.Notify).OnClientEvent:Connect(showNotification)
end

return HUDController
