local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local UIHelpers = require(script.Parent:WaitForChild("UIHelpers"))

local ShopController = {}
local player = Players.LocalPlayer
local panel
local statusLabel
local toggleButton
local passButtons = {}
local baseTexts = {}

local function setStatus(message)
    if statusLabel then
        statusLabel.Text = message
    end
end

local function refreshButton(passKey)
    local pass = Config.GamePasses[passKey]
    local button = passButtons[passKey]
    if not button then
        return
    end

    if player:GetAttribute(pass.Attribute) then
        button.Text = pass.Name .. "\nOwned"
        button.BackgroundColor3 = Color3.fromRGB(70, 170, 120)
    else
        button.Text = baseTexts[passKey] or pass.Name
        button.BackgroundColor3 = Color3.fromRGB(55, 105, 175)
    end
end

local function refreshAll()
    for _, passKey in ipairs(Config.GamePassOrder) do
        refreshButton(passKey)
    end
end

local function promptPurchase(passKey)
    local pass = Config.GamePasses[passKey]
    if player:GetAttribute(pass.Attribute) then
        setStatus(pass.Name .. " is already owned.")
        return
    end

    if pass.Id <= 0 then
        setStatus("Add the " .. pass.Name .. " game pass ID in Config.lua first.")
        return
    end

    local success, err = pcall(function()
        MarketplaceService:PromptGamePassPurchase(player, pass.Id)
    end)

    if success then
        setStatus("Complete the Roblox prompt to buy " .. pass.Name .. ".")
    else
        warn("Could not open game pass prompt: " .. tostring(err))
        setStatus("The purchase prompt could not be opened.")
    end
end

local function toggleShop()
    panel.Visible = not panel.Visible
    toggleButton.Text = panel.Visible and "Close Shop (P)" or "Robux Shop (P)"
end

local function createInterface()
    local screenGui = UIHelpers.createScreenGui("ShopUI")

    toggleButton = UIHelpers.createButton(
        screenGui,
        "ShopToggle",
        "Robux Shop (P)",
        UDim2.new(1, -180, 0, 74),
        UDim2.new(0, 160, 0, 44)
    )
    toggleButton.MouseButton1Click:Connect(toggleShop)

    panel = UIHelpers.createFrame(
        screenGui,
        "ShopPanel",
        UDim2.new(1, -290, 0, 130),
        UDim2.new(0, 270, 0, 500),
        Color3.fromRGB(25, 30, 45),
        0.05
    )
    panel.Visible = false

    local title = UIHelpers.createLabel(
        panel,
        "Title",
        string.upper(Config.MascotName) .. "'S SUPPLY SHOP",
        UDim2.new(0, 12, 0, 8),
        UDim2.new(1, -24, 0, 36),
        22
    )
    title.Font = Enum.Font.GothamBold
    title.TextScaled = true
    title.TextXAlignment = Enum.TextXAlignment.Center
    title.TextColor3 = Color3.fromRGB(255, 220, 90)

    statusLabel = UIHelpers.createLabel(
        panel,
        "Status",
        "Fixed-price game passes. Ticket Cash is not accepted.",
        UDim2.new(0, 12, 0, 48),
        UDim2.new(1, -24, 0, 64),
        14
    )

    local list = UIHelpers.createFrame(
        panel,
        "PassList",
        UDim2.new(0, 12, 0, 120),
        UDim2.new(1, -24, 0, 330),
        Color3.fromRGB(25, 30, 45),
        1
    )
    UIHelpers.createListLayout(list, 8)

    for index, passKey in ipairs(Config.GamePassOrder) do
        local pass = Config.GamePasses[passKey]
        local selectedPass = passKey
        baseTexts[passKey] = pass.Name .. "\n" .. pass.Description .. "\nChecking price..."

        local button = UIHelpers.createButton(
            list,
            "Pass_" .. passKey,
            baseTexts[passKey],
            UDim2.new(),
            UDim2.new(1, 0, 0, 100)
        )
        button.LayoutOrder = index
        button.TextSize = 14
        button.MouseButton1Click:Connect(function()
            promptPurchase(selectedPass)
        end)
        passButtons[passKey] = button
    end

    local footer = UIHelpers.createLabel(
        panel,
        "Footer",
        "Purchases use Roblox's secure prompt.",
        UDim2.new(0, 12, 0, 458),
        UDim2.new(1, -24, 0, 30),
        13
    )
    footer.TextXAlignment = Enum.TextXAlignment.Center

    refreshAll()
end

local function loadProductInfo(passKey)
    local pass = Config.GamePasses[passKey]
    if pass.Id <= 0 then
        baseTexts[passKey] = pass.Name .. "\n" .. pass.Description .. "\nNot configured"
        refreshButton(passKey)
        return
    end

    local success, info = pcall(function()
        return MarketplaceService:GetProductInfo(pass.Id, Enum.InfoType.GamePass)
    end)

    if success and type(info) == "table" then
        local price = info.PriceInRobux or "?"
        baseTexts[passKey] = pass.Name
            .. "\n"
            .. pass.Description
            .. "\nPrice: "
            .. price
            .. " Robux"
    else
        baseTexts[passKey] = pass.Name .. "\n" .. pass.Description .. "\nPrice unavailable"
    end
    refreshButton(passKey)
end

function ShopController.init()
    createInterface()

    for _, passKey in ipairs(Config.GamePassOrder) do
        local pass = Config.GamePasses[passKey]
        player:GetAttributeChangedSignal(pass.Attribute):Connect(function()
            refreshButton(passKey)
        end)
        task.spawn(loadProductInfo, passKey)
    end

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.KeyCode == Enum.KeyCode.P then
            toggleShop()
        end
    end)
end

return ShopController
