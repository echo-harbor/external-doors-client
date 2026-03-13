local dependencies = loadstring(game:HttpGet("https://raw.githubusercontent.com/echo-harbor/rbx-debug/refs/heads/main/dependencies.lua"))()

if dependencies == nil then
  warn("[RUNTIME]: failed to load dependencies")
  return
end

local replicatedStorage = game:GetService("ReplicatedStorage")
local httpService = game:GetService("HttpService")
local runService = game:GetService("RunService")
local players = game:GetService("Players")

local currentVersion = "1.0"

if not runService:IsClient() then
  warn("[RUNTIME]: cannot require this module from server-side")
  return
end

if dependencies.LatestVersion ~= currentVersion then
  warn("[RUNTIME]: using outdated module, you can get the newer version using the loadstring")
end

if not table.find(dependencies.SupportedUniverses, game.GameId) then
  warn("[RUNTIME]: universe ".. tostring(game.GameId) .. " is not a supported universe")
end

local player = players.LocalPlayer
player:WaitForChild("PlayerGui"):WaitForChild("MainUI"):WaitForChild("Initiator")

local mainUI = player.PlayerGui.MainUI
local client

for i = 1, 10000000 do
  task.wait(.01)
  if mainUI.Initiator:FindFirstChildOfClass("ModuleScript") then
    client = require(mainUI.Initiator:FindFirstChildOfClass("ModuleScript"))
    print("loaded client!")
    break
  end
end

if client == nil then
  warn("couldn't load client")
  return
end

local achievements = require(replicatedStorage.ModulesShared.Achievements)
local replica = require(replicatedStorage.ReplicaDataModule)
local remotes = replicatedStorage.RemotesFolder

local uiSerializer = loadstring(game:HttpGet("https://raw.githubusercontent.com/echo-harbor/external-doors-client/refs/heads/main/UISerializer.lua"))()

local dataStore = "doors\\DataStuff.json"
local playerdata
local template = {
	["UIStuff"] = {}
}

local function getData()
	playerdata = httpService:JSONDecode(readfile(dataStore))
	return playerdata
end

local function saveData(t)
	writefile(dataStore, httpService:JSONEncode(t))
	playerdata = t
end

local success, dataWritten = pcall(isfile, dataStore)

if not success or not dataWritten then
	if game.ReplicatedStorage.GameData.InGame.Value then warn("script not set up in lobby") return end
	print("setting up player data!")
	local newdata = template
	newdata.LastTime = tick()
	newdata.UIStuff["Achievements"] = uiSerializer.serialize(mainUI.LobbyFrame.Achievements)
	saveData(newdata)
end

playerdata = getData()

print("[RUNTIME]: successfully loaded into the environment")

doors = {
  battlemode = function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/echo-harbor/battle-mode/refs/heads/main/source.lua"))()
  end,
  fetchdata = function(player)
    local target = typeof(player) == "string" and game.Players:FindFirstChild(player)
    if target == nil then
      if player == nil then
        player = game.Players.LocalPlayer
      end
      target = player
    end
    if replica.players[target] == nil then
      warn("Unexpected error occured, replica of ".. target .." is nil")
      return false
    end
    local filename = "fetched-data-".. player.Name ..".json"
    writefile("doors\\".. filename, replica.players[target])
    print("data written to workspace > doors > Data.json")
  end,
  fetchshop = function()
    local shop = game.ReplicatedStorage.RemotesFolder.RequestShop:InvokeServer()
    if shop == nil then
      warn("Unexpected error occured, could not get a response from server")
      return false
    end
    shop = game:GetService("HttpService"):JSONEncode(shop)
    local date = os.date("!%Y-%m-%d", os.time() - 14400)
    local filename = "fetched-shop-".. date ..".json"
    print("written to executor workspace/doors/".. filename)
    return shop
  end,
  fetchinventory = function()
    local inventory = game.ReplicatedStorage.RemotesFolder.RequestInventory:InvokeServer()
    if inventory == nil then
      warn("Unexpected error occured, could not get a response from server")
      return false
    end
    inventory = game:GetService("HttpService"):JSONEncode(inventory)
    local date = os.date("!%Y-%m-%d", os.time() - 14400)
    local filename = "fetched-inventory-".. date ..".json"
    print("inventory written to executor workspace/doors/".. filename)
    return inventory
  end,

  revampclient = function()
	  local settingsUI = mainUI:WaitForChild("Settings")
	  local achievementsButton = settingsUI:WaitForChild("Inventory"):Clone()
	  achievementsButton.Parent = settingsUI
	  achievementsButton.Position = UDim2.new(-0.1, 0, 0.767, 0)
	  achievementsButton.Name = "Achievements"

	  local globalFrame = Instance.new("Frame")
  	globalFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	  globalFrame.BackgroundTransparency = 1
	  globalFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
  	globalFrame.Size = UDim2.new(1, 0, 1, 0)
  	globalFrame.Name = "GlobalFrame"
  	globalFrame.Parent = mainUI
  	globalFrame.Visible = true

	  uiSerializer.load(playerdata.UIStuff.Achievements, globalFrame)

  	local achievementsFrame = globalFrame:WaitForChild("Achievements")
  	achievementsFrame.ProgressBar.Bar.Size = UDim2.new(0, 0, 1, 0)
  	achievementsFrame.ProgressBar.Progress.Text = "0/0 (0%)"
  	achievementsFrame:AddTag("HideCore")
  	achievementsFrame:AddTag("UnlockMoudeVisible")

  	for _, stuff in ipairs(achievementsFrame.List:GetChildren()) do
  		if stuff.Name ~= "UIListLayout" or stuff.Name ~= "UIPadding" or stuff.Name ~= "Badge" or stuff.Name ~= "Header" then
  			stuff:Destroy()
  		end
  	end
  end,
}

if not game.ReplicatedStorage.GameData.InGame.Value then return end
if game.ReplicatedStorage.GameData.Floor.Value == "Party" then doors.battlemode() end

print("[RUNTIME]: executing client revamp!")
doors.revampclient()

