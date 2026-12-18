local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local BuildController = require(script.Parent:WaitForChild("BuildController"))
local UIHelpers = require(script.Parent:WaitForChild("UIHelpers"))

local ProgressionController = {}
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local panel
local toggleButton
local statsLabel
local questList
local welcomePanel
local welcomeShown = false

local function toggleQuests()
    panel.Visible = not panel.Visible
    toggleButton.Text = panel.Visible and "Close Quests (Q)" or "Quests (Q)"
end

local function createWelcomePanel(screenGui)
    welcomePanel = UIHelpers.createFrame(
        screenGui,
        "WelcomePanel",
        UDim2.new(0.5, -220, 0.5, -160),
        UDim2.new(0, 440, 0, 320),
        Color3.fromRGB(25, 30, 45),
        0.02
    )
    welcomePanel.Visible = false

    local title = UIHelpers.createLabel(
        welcomePanel,
        "Title",
        "WELCOME TO " .. string.upper(Config.GameName),
        UDim2.new(0, 20, 0, 12),
        UDim2.new(1, -40, 0, 40),
        26
    )
    title.Font = Enum.Font.GothamBold
    title.TextScaled = true
    title.TextXAlignment = Enum.TextXAlignment.Center
    title.TextColor3 = Color3.fromRGB(90, 220, 255)

    local tagline = UIHelpers.createLabel(
        welcomePanel,
        "Tagline",
        Config.Tagline,
        UDim2.new(0, 20, 0, 52),
        UDim2.new(1, -40, 0, 28),
        16
    )
    tagline.TextXAlignment = Enum.TextXAlignment.Center
    tagline.TextColor3 = Color3.fromRGB(255, 215, 100)

    local instructions = UIHelpers.createLabel(
        welcomePanel,
        "Instructions",
        Config.MascotName
            .. " saved you a plot in "
            .. Config.WorldName
            .. "!\n1. Press B and choose a piece. Click to place it; R rotates.\n2. Complete quests, earn ticket Cash, and unlock titles.\n3. Build nearby with friends for bonus income.\n4. Press P anytime to open the Robux shop.",
        UDim2.new(0, 28, 0, 86),
        UDim2.new(1, -56, 0, 164),
        15
    )
    instructions.TextXAlignment = Enum.TextXAlignment.Center

    local startButton = UIHelpers.createButton(
        welcomePanel,
        "StartButton",
        "Open my carnival",
        UDim2.new(0.5, -100, 1, -70),
        UDim2.new(0, 200, 0, 46)
    )
    startButton.MouseButton1Click:Connect(function()
        welcomePanel.Visible = false
        BuildController.setOpen(true)
    end)
end

local function createInterface()
    local screenGui = UIHelpers.createScreenGui("ProgressionUI")

    toggleButton = UIHelpers.createButton(
        screenGui,
        "QuestToggle",
        "Quests (Q)",
        UDim2.new(1, -180, 0, 128),
        UDim2.new(0, 160, 0, 44)
    )
    toggleButton.MouseButton1Click:Connect(toggleQuests)

    panel = UIHelpers.createFrame(
        screenGui,
        "QuestPanel",
        UDim2.new(1, -290, 0, 182),
        UDim2.new(0, 270, 0, 420),
        Color3.fromRGB(25, 30, 45),
        0.05
    )
    panel.Visible = false

    local title = UIHelpers.createLabel(
        panel,
        "Title",
        "PARK PROGRESS",
        UDim2.new(0, 12, 0, 8),
        UDim2.new(1, -24, 0, 36),
        20
    )
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Center

    statsLabel = UIHelpers.createLabel(
        panel,
        "Stats",
        "Loading progression...",
        UDim2.new(0, 12, 0, 48),
        UDim2.new(1, -24, 0, 82),
        15
    )

    questList = Instance.new("ScrollingFrame")
    questList.Name = "QuestList"
    questList.Position = UDim2.new(0, 12, 0, 138)
    questList.Size = UDim2.new(1, -24, 0, 230)
    questList.BackgroundTransparency = 1
    questList.BorderSizePixel = 0
    questList.ScrollBarThickness = 6
    questList.CanvasSize = UDim2.new()
    questList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    questList.Parent = panel
    UIHelpers.createListLayout(questList, 8)

    local footer = UIHelpers.createLabel(
        panel,
        "Footer",
        "Every quest grows your park.",
        UDim2.new(0, 12, 0, 378),
        UDim2.new(1, -24, 0, 30),
        13
    )
    footer.TextXAlignment = Enum.TextXAlignment.Center

    createWelcomePanel(screenGui)
end

local function renderQuest(quest, index)
    local frame = UIHelpers.createFrame(
        questList,
        "Quest_" .. quest.Id,
        UDim2.new(),
        UDim2.new(1, 0, 0, 66),
        Color3.fromRGB(40, 48, 68),
        0
    )
    frame.LayoutOrder = index

    local name = UIHelpers.createLabel(
        frame,
        "Name",
        quest.Name,
        UDim2.new(0, 10, 0, 6),
        UDim2.new(1, -20, 0, 24),
        16
    )
    name.Font = Enum.Font.GothamBold

    UIHelpers.createLabel(
        frame,
        "Description",
        quest.Description,
        UDim2.new(0, 10, 0, 29),
        UDim2.new(1, -20, 0, 18),
        12
    )

    local progressText = quest.Claimed and "COMPLETED"
        or string.format("%d / %d", quest.Progress, quest.Goal)
    local progress = UIHelpers.createLabel(
        frame,
        "Progress",
        string.format("%s  |  +$%d", progressText, quest.Reward),
        UDim2.new(0, 10, 0, 46),
        UDim2.new(1, -20, 0, 16),
        12
    )
    progress.TextColor3 = quest.Claimed and Color3.fromRGB(90, 230, 150)
        or Color3.fromRGB(255, 220, 90)
end

local function renderStats(stats)
    local nextTitleText = "Maximum title reached!"
    if stats.NextTitleAt >= 0 then
        nextTitleText = string.format("Next title at $%d earned", stats.NextTitleAt)
    end
    statsLabel.Text = string.format(
        "Title: %s\nTotal earned: $%d\nPieces placed: %d\n%s",
        stats.Title,
        stats.TotalEarned,
        stats.TotalBlocksPlaced,
        nextTitleText
    )

    for _, child in ipairs(questList:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
    for index, quest in ipairs(stats.Quests) do
        renderQuest(quest, index)
    end

    if stats.TotalBlocksPlaced == 0 and not welcomeShown then
        welcomeShown = true
        welcomePanel.Visible = true
    end
end

function ProgressionController.init()
    createInterface()

    remotes:WaitForChild(Config.RemoteNames.StatsUpdated).OnClientEvent:Connect(renderStats)
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.KeyCode == Enum.KeyCode.Q then
            toggleQuests()
        end
    end)
end

return ProgressionController
