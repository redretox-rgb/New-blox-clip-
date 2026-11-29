-- Main (Script)
-- Server ka starting point: Remotes banata hai, data system, map aur video system chalu karta hai.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Characters = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Characters"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local MapBuilder = require(script.Parent:WaitForChild("MapBuilder"))
local StoreService = require(script.Parent:WaitForChild("StoreService"))
local VideoService = require(script.Parent:WaitForChild("VideoService"))

-- Remotes: client aur server ke beech baat karne ke liye
local folder = Instance.new("Folder")
folder.Name = "Remotes"

local function remote(className, name)
	local r = Instance.new(className)
	r.Name = name
	r.Parent = folder
	return r
end

local remotes = {
	GetProfile = remote("RemoteFunction", "GetProfile"),
	ChooseCharacter = remote("RemoteFunction", "ChooseCharacter"),
	Notify = remote("RemoteEvent", "Notify"),
	RequestRecording = remote("RemoteEvent", "RequestRecording"),
	StartRecording = remote("RemoteEvent", "StartRecording"),
	SubmitRecording = remote("RemoteFunction", "SubmitRecording"),
	OpenComputer = remote("RemoteEvent", "OpenComputer"),
	GetChannel = remote("RemoteFunction", "GetChannel"),
	GetUploadOptions = remote("RemoteFunction", "GetUploadOptions"),
	UploadVideo = remote("RemoteFunction", "UploadVideo"),
	VideoProgress = remote("RemoteEvent", "VideoProgress"),
	ShopOpened = remote("RemoteEvent", "ShopOpened"),
	BuyGear = remote("RemoteFunction", "BuyGear"),
	EquipGear = remote("RemoteFunction", "EquipGear"),
	ClaimMilestone = remote("RemoteFunction", "ClaimMilestone"),
}

folder.Parent = ReplicatedStorage

PlayerData.Start()
local stations = MapBuilder.Build()
StoreService.Start(remotes)
VideoService.Start(remotes, stations)

-- Client poochta hai: "mera data kya hai?" (returning player ko intro skip karwane ke liye)
remotes.GetProfile.OnServerInvoke = function(player)
	local data = PlayerData.WaitFor(player)
	if not data then
		return nil
	end
	return table.clone(data)
end

-- Client bolta hai: "maine ye creator choose kiya"
-- Server khud check karta hai ki choice valid hai (client pe kabhi bharosa mat karo)
remotes.ChooseCharacter.OnServerInvoke = function(player, characterId)
	if type(characterId) ~= "string" then
		return false, "Invalid choice"
	end
	local character = Characters.Get(characterId)
	if not character then
		return false, "This creator doesn't exist"
	end
	if not character.Available then
		return false, character.Name .. " is coming soon! 🔒"
	end
	local data = PlayerData.WaitFor(player)
	if not data then
		return false, "Your data didn't load. Please try again"
	end

	PlayerData.Set(player, "Character", characterId)
	print(("[Main] %s ne %s choose kiya"):format(player.Name, character.Name))
	return true
end
