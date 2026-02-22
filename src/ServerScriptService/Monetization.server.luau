local MS = game:GetService("MarketplaceService")
local RS = game:GetService("ReplicatedStorage")
local P = game:GetService("Players")
local HS = game:GetService("HttpService")
local SSS = game:GetService("ServerScriptService")
local SS = game:GetService("ServerStorage")

local GamepassIds = require(RS:WaitForChild("PRODUCT_IDS"))
local CurrencyService = require(SSS:WaitForChild("Modules"):WaitForChild("CurrencyService"))
local SeedService = require(SSS:WaitForChild("Modules"):WaitForChild("SeedService"))
local GearService = require(SSS:WaitForChild("Modules"):WaitForChild("GearService"))
local PlayerData = require(SS:WaitForChild("PlayerData"))
local SeedData = require(RS:WaitForChild("Data"):WaitForChild("SeedData"))
local GearData = require(RS:WaitForChild("Data"):WaitForChild("GearData"))

local GameEvents = RS:WaitForChild("GameEvents")
local GrowAllBought = script.Parent:WaitForChild("GrowAllBought")

local GearMap = {
	["Watering Can"] = 10,
	["Trowel"] = 5
}

local itemValues = {
	Blueberry = 10,
	["Candy Blossom"] = 10,
	Bamboo = 25,
	Carrot = 50,
	["Dragon Fruit"] = 10,
	["Orange Tulip"] = 10
}

local randomSeedsList = {"Sigma Seed", "Walking Shark", "Wooden Statue", "Eden Fruit", "Candy Blossom", "Lotus Seed", "Mushroom Seed"}

local function GetInventory(player)
	local character = player.Character
	local items = {}

	for _, tool in player.Backpack:GetChildren() do
		if tool:IsA("Tool") then
			table.insert(items, tool)
		end
	end

	if character then
		for _, tool in character:GetChildren() do
			if tool:IsA("Tool") then
				table.insert(items, tool)
			end
		end
	end

	return items
end

local function CreateSeed(Player, seed)
	local profile = PlayerData[Player]
	if not profile then return end
	
	local seedUUID = nil
	for UUID, data in profile.Data.InventoryData do
		if data.ItemType == "Seed" and data.ItemData.ItemName == seed then
			data.ItemData.Quantity += 1
			for _, v in GetInventory(Player) do
				if v:GetAttribute("ItemType") == "Seed" and string.find(v.Name, seed) then
					v.Name = seed .. " Seed X" .. data.ItemData.Quantity
					seedUUID = v:GetAttribute("ITEM_UUID")
					break
				end
			end
			break
		end
	end

	if not seedUUID then 
		seedUUID = SeedService:Create(Player, seed) 
	end

	if seedUUID and profile.Data.InventoryData[seedUUID] then
		GameEvents.DataStream:FireAllClients("UpdateData", (("%*_DataServiceProfile"):format(Player.Name)), {
			{"ROOT/Inventory/" .. seedUUID, profile.Data.InventoryData[seedUUID]}
		})
	end
end

local function CreateGear(Player, gear)
	local profile = PlayerData[Player]
	if not profile then return end
	
	local GearUUID = nil
	if gear:match("Sprinkler") or gear:match("Lightning Rod") then
		for UUID, data in profile.Data.InventoryData do
			if data.ItemType == "Gear" and data.ItemData.ItemName == gear then
				data.ItemData.Quantity += 1
				for _, v in GetInventory(Player) do
					if v:GetAttribute("ItemType") == "Gear" and string.find(v.Name, gear) then
						v.Name = gear .. " X" .. data.ItemData.Quantity
						GearUUID = v:GetAttribute("ITEM_UUID")
						break
					end
				end
				break
			end
		end

		if not GearUUID then 
			GearUUID = GearService:Create(Player, gear, GearMap[gear] or 1, 1)
		end
	else
		GearUUID = GearService:Create(Player, gear, GearMap[gear] or 1, 1)
	end

	if GearUUID and profile.Data.InventoryData[GearUUID] then
		GameEvents.DataStream:FireAllClients("UpdateData", (("%*_DataServiceProfile"):format(Player.Name)), {
			{"ROOT/Inventory/" .. GearUUID, profile.Data.InventoryData[GearUUID]}
		})
	end
end

local productFunctions = {}
local gamepassFunctions = {}

-- [[ Developer Product Functions ]]

productFunctions[GamepassIds.Scheckles["1000"]] = function(receipt, player)
	CurrencyService:Add(player, 1000)
	return true
end

productFunctions[GamepassIds.Scheckles["2500"]] = function(receipt, player)
	CurrencyService:Add(player, 2500)
	return true
end

productFunctions[GamepassIds.Scheckles["10000"]] = function(receipt, player)
	CurrencyService:Add(player, 10000)
	return true
end

productFunctions[GamepassIds.Scheckles["100000"]] = function(receipt, player)
	CurrencyService:Add(player, 100000)
	return true
end

productFunctions[GamepassIds.Products.UltimateSeedPack] = function(receipt, player)
	for seedName, amount in pairs(itemValues) do
		for _ = 1, amount do
			CreateSeed(player, seedName)
		end
	end
	return true
end

productFunctions[GamepassIds.Products.RandomSeedPack] = function(receipt, player)
	local seedName = randomSeedsList[math.random(1, #randomSeedsList)]
	for _ = 1, 10 do
		CreateSeed(player, seedName)
	end
	return true
end

productFunctions[GamepassIds.Products.GrowAll] = function(receipt, player)
	GrowAllBought:Fire(player)
	return true
end

productFunctions[GamepassIds.Products.StealPlant] = function(receipt, player)
	script.Parent.StealPlant:Fire(player)
	return true
end

productFunctions[GamepassIds.Products.CollectAll] = function(receipt, player)
	local plants = require(SS:WaitForChild("Plants"))
	local plrPlants = plants[player]
	
	local toCollect = {}
	if plrPlants then
		for _, v in pairs(plrPlants.Plants) do
			local model = v.model
			if model then
				local proxim = model:FindFirstChild("ProximityPrompt", true)
				if proxim and proxim.Enabled then
					table.insert(toCollect, model)
				end
			end
		end
		
		for _, v in pairs(plrPlants.Fruits) do
			local model = v.model
			if model then
				local proxim = model:FindFirstChild("ProximityPrompt", true)
				if proxim and proxim.Enabled then
					table.insert(toCollect, model)
				end
			end
		end
	end
	
	SSS.Collect:Fire(player, toCollect)
	return true
end

-- [[ Default Handler for Data-Driven Products ]]

local function defaultHandler(receipt, player, productId) 
	for seedName, data in pairs(SeedData) do
		if data.PurchaseID == productId then
			CreateSeed(player, seedName)
			return true
		end
	end
	
	for gearName, data in pairs(GearData) do
		if data.PurchaseID == productId then
			CreateGear(player, gearName)
			return true
		end
	end
	
	return false
end

-- [[ Process Receipt Callback ]]

local function processReceipt(receiptInfo)
	local userId = receiptInfo.PlayerId
	local productId = receiptInfo.ProductId
	local player = P:GetPlayerByUserId(userId)
	
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	
	local handler = productFunctions[productId] or defaultHandler
	
	local success, result = pcall(handler, receiptInfo, player, productId)
	
	if success and result == true then
		task.spawn(function()
			GameEvents.Notification:FireClient(player, "Successfully bought! Thank you 💖")
		end)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	else
		warn(("[Monetization] Failed to process receipt for ProductId %d: %s"):format(productId, tostring(result)))
		task.spawn(function()
			GameEvents.Notification:FireClient(player, "Something went wrong, your account was not changed!")
		end)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
end

MS.ProcessReceipt = processReceipt 

-- [[ Gamepass Functions ]]

local VIPStuff = {
	"Candy Blossom", "Lotus", "Red Lollipop", "Dragon Fruit", "Sigma",
	"Wooden Statue", "Peach", "Mango", "Durian", "Coconut"
}

gamepassFunctions[GamepassIds.Gamepass.VIP] = function(player)
	player:SetAttribute("VIP", true)
	for _, seedName in ipairs(VIPStuff) do
		CreateSeed(player, seedName)
	end
	return true
end

MS.PromptGamePassPurchaseFinished:Connect(function(player, id, wasPurchased)
	if not wasPurchased then return end
	
	local handler = gamepassFunctions[id]
	if handler then
		local success, result = pcall(handler, player)
		if success then
			GameEvents.Notification:FireClient(player, "Successfully bought! Thank you 💖")
		else
			warn(("[Monetization] Failed to process Gamepass %d: %s"):format(id, tostring(result)))
			GameEvents.Notification:FireClient(player, "Something went wrong, your account was not changed!")
		end
	end
end)
