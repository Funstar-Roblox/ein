local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local BuildController = require(script.Parent:WaitForChild("BuildController"))
local CharacterTagController = require(script.Parent:WaitForChild("CharacterTagController"))
local HUDController = require(script.Parent:WaitForChild("HUDController"))
local ShopController = require(script.Parent:WaitForChild("ShopController"))

HUDController.init()
BuildController.init()
ShopController.init()
CharacterTagController.init()

local remotes = ReplicatedStorage:WaitForChild("Remotes")
remotes:WaitForChild(Config.RemoteNames.ClientReady):FireServer()
