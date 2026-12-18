local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local BuildMath = require(ReplicatedStorage:WaitForChild("BuildMath"))
local Catalog = require(ReplicatedStorage:WaitForChild("Catalog"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local ModelFactory = require(ReplicatedStorage:WaitForChild("ModelFactory"))
local UIHelpers = require(script.Parent:WaitForChild("UIHelpers"))

local BuildController = {}
local player = Players.LocalPlayer
local mouse = player:GetMouse()
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local placeBlockRemote = remotes:WaitForChild(Config.RemoteNames.PlaceBlock)
local removeBlockRemote = remotes:WaitForChild(Config.RemoteNames.RemoveBlock)

local selectedItem = Catalog.Order[1]
local rotation = 0
local buildMode = false
local plotInfo = nil
local ghost = nil
local ghostValid = false
local panel
local statusLabel
local toggleButton
local itemButtons = {}

local function setStatus(message, color)
    if statusLabel then
        statusLabel.Text = message
        statusLabel.TextColor3 = color or Color3.fromRGB(240, 240, 250)
    end
end

local function destroyGhost()
    if ghost then
        ghost:Destroy()
        ghost = nil
    end
    ghostValid = false
end

local function refreshButtons()
    for itemId, button in pairs(itemButtons) do
        local item = Catalog.getItem(itemId)
        if itemId == selectedItem then
            button.BackgroundColor3 = Color3.fromRGB(70, 170, 120)
        elseif item.Exclusive then
            button.BackgroundColor3 = Color3.fromRGB(125, 75, 165)
        else
            button.BackgroundColor3 = Color3.fromRGB(55, 105, 175)
        end
    end
end

local function selectItem(itemId)
    local item = Catalog.getItem(itemId)
    if not item then
        return
    end

    if item.Exclusive and not player:GetAttribute("ExclusiveItems") then
        setStatus(
            "Unlock " .. item.DisplayName .. " with the Exclusive Items pass.",
            Color3.fromRGB(255, 170, 220)
        )
        return
    end

    selectedItem = itemId
    destroyGhost()
    refreshButtons()
    setStatus(item.DisplayName .. " selected.")
end

local function toggleBuild()
    buildMode = not buildMode
    panel.Visible = buildMode
    toggleButton.Text = buildMode and "Close Build (B)" or "Build (B)"

    if buildMode then
        if plotInfo then
            setStatus("Plot #" .. plotInfo.Id .. " ready. Choose a piece.")
        else
            setStatus("Waiting for a plot assignment...")
        end
    else
        destroyGhost()
    end
end

local function createInterface()
    local screenGui = UIHelpers.createScreenGui("BuildUI")

    toggleButton = UIHelpers.createButton(
        screenGui,
        "BuildToggle",
        "Build (B)",
        UDim2.new(1, -180, 0, 20),
        UDim2.new(0, 160, 0, 44)
    )
    toggleButton.MouseButton1Click:Connect(toggleBuild)

    panel = UIHelpers.createFrame(
        screenGui,
        "BuildPanel",
        UDim2.new(0, 20, 0, 145),
        UDim2.new(0, 250, 0, 470),
        Color3.fromRGB(25, 30, 45),
        0.05
    )
    panel.Visible = false

    local title = UIHelpers.createLabel(
        panel,
        "Title",
        "BUILD MENU",
        UDim2.new(0, 12, 0, 8),
        UDim2.new(1, -24, 0, 36),
        22
    )
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Center

    statusLabel = UIHelpers.createLabel(
        panel,
        "Status",
        "Choose a building piece.",
        UDim2.new(0, 12, 0, 48),
        UDim2.new(1, -24, 0, 52),
        14
    )

    local list = UIHelpers.createFrame(
        panel,
        "ItemList",
        UDim2.new(0, 12, 0, 108),
        UDim2.new(1, -24, 0, 280),
        Color3.fromRGB(25, 30, 45),
        1
    )
    UIHelpers.createListLayout(list, 6)

    for index, itemId in ipairs(Catalog.Order) do
        local item = Catalog.getItem(itemId)
        local selectedId = itemId
        local label = item.DisplayName .. (item.Exclusive and "  [PASS]" or "")
        local button = UIHelpers.createButton(
            list,
            "Item_" .. itemId,
            label,
            UDim2.new(),
            UDim2.new(1, 0, 0, 34)
        )
        button.LayoutOrder = index
        button.TextSize = 15
        button.MouseButton1Click:Connect(function()
            selectItem(selectedId)
        end)
        itemButtons[itemId] = button
    end

    local instructions = UIHelpers.createLabel(
        panel,
        "Instructions",
        "LMB place | RMB remove\nR rotate | B close",
        UDim2.new(0, 12, 0, 396),
        UDim2.new(1, -24, 0, 60),
        15
    )
    instructions.TextXAlignment = Enum.TextXAlignment.Center

    refreshButtons()
end

local function updateGhost()
    if not buildMode or not plotInfo then
        destroyGhost()
        return
    end

    local item = Catalog.getItem(selectedItem)
    if not item or (item.Exclusive and not player:GetAttribute("ExclusiveItems")) then
        destroyGhost()
        return
    end

    if not ghost or ghost:GetAttribute("ItemId") ~= selectedItem then
        destroyGhost()
        ghost = ModelFactory.createBlock(selectedItem, item)
        ghost.Name = "BuildGhost"
        ghost.CanCollide = false
        ghost.CanQuery = false
        ghost.CanTouch = false
        ghost.Transparency = 0.45
        ghost.Parent = Workspace
    end

    local normal = mouse.TargetSurfaceNormal
    if normal.Magnitude < 0.5 then
        normal = Vector3.new(0, 1, 0)
    end

    local rotatedSize = BuildMath.rotateSize(item.Size, rotation)
    local halfSize = rotatedSize / 2
    local offset = Vector3.new(
        math.abs(normal.X) * halfSize.X,
        math.abs(normal.Y) * halfSize.Y,
        math.abs(normal.Z) * halfSize.Z
    )
    local position = mouse.Hit.Position + offset
    position = BuildMath.snapPosition(plotInfo.Center, position, Config.GridSize)

    ghost.CFrame = CFrame.new(position) * CFrame.Angles(0, math.rad(rotation), 0)
    ghostValid = BuildMath.isPositionValid(
        plotInfo.Center,
        plotInfo.TopY,
        Config.PlotSize,
        position,
        rotatedSize,
        Config.BuildHeight
    )
    ghost.Color = ghostValid and Color3.fromRGB(80, 255, 140) or Color3.fromRGB(255, 80, 80)
    ghost.Material = Enum.Material.Neon
end

local function placeBlock()
    if buildMode and ghost and ghostValid then
        placeBlockRemote:FireServer(selectedItem, ghost.Position, rotation)
    end
end

local function removeBlock()
    if not buildMode then
        return
    end

    local target = mouse.Target
    local blockId = target and target:GetAttribute("BlockId")
    if blockId then
        removeBlockRemote:FireServer(blockId)
    end
end

function BuildController.init()
    createInterface()

    remotes
        :WaitForChild(Config.RemoteNames.PlotAssigned).OnClientEvent
        :Connect(function(plotId, center, topY)
            plotInfo = {
                Id = plotId,
                Center = center,
                TopY = topY,
            }
            setStatus("Plot #" .. plotId .. " ready. Choose a piece.")
        end)

    player:GetAttributeChangedSignal("ExclusiveItems"):Connect(function()
        local item = Catalog.getItem(selectedItem)
        if item.Exclusive and not player:GetAttribute("ExclusiveItems") then
            selectedItem = Catalog.Order[1]
            destroyGhost()
        end
        refreshButtons()
    end)

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end

        if input.KeyCode == Enum.KeyCode.B then
            toggleBuild()
        elseif input.KeyCode == Enum.KeyCode.R and buildMode then
            rotation = (rotation + 90) % 360
            setStatus("Rotation: " .. rotation .. " degrees")
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
            placeBlock()
        elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
            removeBlock()
        end
    end)

    RunService.RenderStepped:Connect(updateGhost)
end

return BuildController
