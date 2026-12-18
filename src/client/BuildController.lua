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
local undoRemote = remotes:WaitForChild(Config.RemoteNames.UndoLast)
local clearRemote = remotes:WaitForChild(Config.RemoteNames.ClearPlot)

local selectedItem = Catalog.Order[1]
local rotation = 0
local buildMode = false
local plotInfo = nil
local ghost = nil
local ghostValid = false
local panel
local statusLabel
local toggleButton
local clearButton
local clearArmed = false
local clearResetToken = 0
local itemButtons = {}

local hotkeys = {
    [Enum.KeyCode.One] = 1,
    [Enum.KeyCode.Two] = 2,
    [Enum.KeyCode.Three] = 3,
    [Enum.KeyCode.Four] = 4,
    [Enum.KeyCode.Five] = 5,
    [Enum.KeyCode.Six] = 6,
    [Enum.KeyCode.Seven] = 7,
    [Enum.KeyCode.Eight] = 8,
    [Enum.KeyCode.Nine] = 9,
    [Enum.KeyCode.Zero] = 10,
}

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

local function resetClearButton()
    clearArmed = false
    clearResetToken = clearResetToken + 1
    if clearButton then
        clearButton.Text = "Clear plot"
        clearButton.BackgroundColor3 = Color3.fromRGB(150, 70, 90)
    end
end

local function onClearClicked()
    if not clearArmed then
        clearArmed = true
        clearResetToken = clearResetToken + 1
        local token = clearResetToken
        clearButton.Text = "Confirm clear"
        clearButton.BackgroundColor3 = Color3.fromRGB(220, 60, 70)
        setStatus("Click Confirm clear within 3 seconds.", Color3.fromRGB(255, 130, 130))

        task.delay(3, function()
            if token == clearResetToken then
                resetClearButton()
                setStatus("Plot clear cancelled.")
            end
        end)
        return
    end

    clearRemote:FireServer()
    resetClearButton()
end

local function rotate()
    rotation = (rotation + 90) % 360
    setStatus("Rotation: " .. rotation .. " degrees")
end

local function setBuildMode(open)
    if buildMode == open then
        return
    end

    buildMode = open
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
        resetClearButton()
    end
end

local function toggleBuild()
    setBuildMode(not buildMode)
end

function BuildController.setOpen(open)
    setBuildMode(open and true or false)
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
        UDim2.new(0, 250, 0, 530),
        Color3.fromRGB(25, 30, 45),
        0.05
    )
    panel.Visible = false

    local title = UIHelpers.createLabel(
        panel,
        "Title",
        "BUILD YOUR ATTRACTION",
        UDim2.new(0, 12, 0, 8),
        UDim2.new(1, -24, 0, 36),
        22
    )
    title.Font = Enum.Font.GothamBold
    title.TextScaled = true
    title.TextXAlignment = Enum.TextXAlignment.Center

    statusLabel = UIHelpers.createLabel(
        panel,
        "Status",
        "Choose an attraction piece.",
        UDim2.new(0, 12, 0, 48),
        UDim2.new(1, -24, 0, 52),
        14
    )

    local list = Instance.new("ScrollingFrame")
    list.Name = "ItemList"
    list.Position = UDim2.new(0, 12, 0, 108)
    list.Size = UDim2.new(1, -24, 0, 250)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 6
    list.CanvasSize = UDim2.new()
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = panel
    UIHelpers.createListLayout(list, 6)

    for index, itemId in ipairs(Catalog.Order) do
        local item = Catalog.getItem(itemId)
        local selectedId = itemId
        local hotkey = index % 10
        local label =
            string.format("%d. %s%s", hotkey, item.DisplayName, item.Exclusive and "  [PASS]" or "")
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

    local undoButton = UIHelpers.createButton(
        panel,
        "UndoButton",
        "Undo (Z)",
        UDim2.new(0, 12, 0, 366),
        UDim2.new(0, 108, 0, 34)
    )
    undoButton.TextSize = 14
    undoButton.MouseButton1Click:Connect(function()
        undoRemote:FireServer()
    end)

    clearButton = UIHelpers.createButton(
        panel,
        "ClearButton",
        "Clear plot",
        UDim2.new(0, 130, 0, 366),
        UDim2.new(0, 108, 0, 34)
    )
    clearButton.TextSize = 14
    clearButton.BackgroundColor3 = Color3.fromRGB(150, 70, 90)
    clearButton.MouseButton1Click:Connect(onClearClicked)

    local instructions = UIHelpers.createLabel(
        panel,
        "Instructions",
        "LMB place | RMB remove\n1-0 select | Z undo | B close",
        UDim2.new(0, 12, 0, 410),
        UDim2.new(1, -24, 0, 56),
        14
    )
    instructions.TextXAlignment = Enum.TextXAlignment.Center

    local rotateButton = UIHelpers.createButton(
        panel,
        "RotateButton",
        "Rotate (R)",
        UDim2.new(0, 12, 0, 478),
        UDim2.new(1, -24, 0, 34)
    )
    rotateButton.TextSize = 14
    rotateButton.MouseButton1Click:Connect(rotate)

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
        ghost:SetAttribute("Rainbow", nil)
        for _, child in ipairs(ghost:GetChildren()) do
            if child:IsA("ParticleEmitter") then
                child:Destroy()
            end
        end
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
            rotate()
        elseif input.KeyCode == Enum.KeyCode.Z and buildMode then
            undoRemote:FireServer()
        elseif buildMode and hotkeys[input.KeyCode] then
            local itemId = Catalog.Order[hotkeys[input.KeyCode]]
            if itemId then
                selectItem(itemId)
            end
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
            placeBlock()
        elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
            removeBlock()
        end
    end)

    RunService.RenderStepped:Connect(updateGhost)
end

return BuildController
