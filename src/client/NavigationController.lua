local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local UIHelpers = require(script.Parent:WaitForChild("UIHelpers"))

local NavigationController = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local teleportRemote = remotes:WaitForChild(Config.RemoteNames.TeleportRequest)

local function createButton(parent, text, destination, layoutOrder)
    local button = UIHelpers.createButton(
        parent,
        "Travel_" .. destination,
        text,
        UDim2.new(),
        UDim2.new(1, 0, 0, 34)
    )
    button.LayoutOrder = layoutOrder
    button.TextSize = 14
    button.MouseButton1Click:Connect(function()
        teleportRemote:FireServer(destination)
    end)
end

function NavigationController.init()
    local screenGui = UIHelpers.createScreenGui("NavigationUI")
    local frame = UIHelpers.createFrame(
        screenGui,
        "NavigationFrame",
        UDim2.new(1, -180, 1, -176),
        UDim2.new(0, 160, 0, 156),
        Color3.fromRGB(25, 30, 45),
        0.15
    )

    local title = UIHelpers.createLabel(
        frame,
        "Title",
        "QUICK TRAVEL",
        UDim2.new(0, 8, 0, 6),
        UDim2.new(1, -16, 0, 28),
        14
    )
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Center

    local list = UIHelpers.createFrame(
        frame,
        "Buttons",
        UDim2.new(0, 8, 0, 38),
        UDim2.new(1, -16, 1, -46),
        Color3.fromRGB(25, 30, 45),
        1
    )
    UIHelpers.createListLayout(list, 6)
    createButton(list, "My plot", "Plot", 1)
    createButton(list, "Spawn", "Spawn", 2)
    createButton(list, "Shop kiosk", "Shop", 3)
end

return NavigationController
