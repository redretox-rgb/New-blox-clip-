-- StoreService (ModuleScript)
-- Robux purchases sambhalta hai:
--   • Game Passes (Double Views, Double Money, VIP): ek baar kharido, hamesha ke liye
--   • Developer Products (Viral Boost, Cash Pack): baar-baar kharid sakte ho
-- IDs Config.lua mein daalne hain (Creator Hub pe banane ke baad).

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local StoreService = {}

local owned = {} -- [player] = { DoubleViews = true, ... }
local remotes

local function notify(player, text, kind)
	if remotes then
		remotes.Notify:FireClient(player, text, kind or "info")
	end
end

local function findPass(id)
	for _, pass in Config.GamePasses do
		if pass.Id == id and id ~= 0 then
			return pass
		end
	end
	return nil
end

local function findProduct(id)
	for _, product in Config.Products do
		if product.Id == id and id ~= 0 then
			return product
		end
	end
	return nil
end

local function grantPass(player, pass)
	owned[player] = owned[player] or {}
	owned[player][pass.Key] = true
	player:SetAttribute("Pass_" .. pass.Key, true)
end

-- Kya player ke paas ye game pass hai?
function StoreService.Has(player, key)
	return owned[player] ~= nil and owned[player][key] == true
end

local function checkPasses(player)
	owned[player] = owned[player] or {}
	for _, pass in Config.GamePasses do
		if pass.Id ~= 0 then
			local ok, hasPass = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id)
			end)
			if ok and hasPass then
				grantPass(player, pass)
			end
		end
	end
end

-- Developer Product kharida gaya → item do
-- Roblox ye function tab tak dobara call karta hai jab tak hum PurchaseGranted return na karein
local function processReceipt(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local data = PlayerData.WaitFor(player, 10)
	if not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	data.Purchases = data.Purchases or {}
	if data.Purchases[receipt.PurchaseId] then
		return Enum.ProductPurchaseDecision.PurchaseGranted -- pehle hi de chuke hain
	end

	local product = findProduct(receipt.ProductId)
	if not product then
		warn("[StoreService] Unknown product ID:", receipt.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	if product.Key == "ViralBoost" then
		PlayerData.Increment(player, "ViralBoosts", 1)
		notify(player, "🚀 Viral Boost ready! Your next video will go VIRAL!", "viral")
	elseif product.Key == "CashPack" then
		PlayerData.Increment(player, "Money", product.Amount or 0)
		notify(player, ("💰 +$%s added!"):format(Config.FormatNumber(product.Amount or 0)), "success")
	end

	data.Purchases[receipt.PurchaseId] = true
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function StoreService.Start(remoteTable)
	remotes = remoteTable

	Players.PlayerAdded:Connect(checkPasses)
	for _, player in Players:GetPlayers() do
		task.spawn(checkPasses, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		owned[player] = nil
	end)

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then
			return
		end
		local pass = findPass(passId)
		if pass then
			grantPass(player, pass)
			notify(player, ("%s %s unlocked! Thank you! 💖"):format(pass.Emoji, pass.Name), "era")
		end
	end)

	MarketplaceService.ProcessReceipt = processReceipt
end

return StoreService
