-- Main (Script)
-- Server ka starting point: data system chalu karta hai aur Remotes banata hai.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Characters = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Characters"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

-- Remotes: client aur server ke beech baat karne ke liye
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"

local getProfile = Instance.new("RemoteFunction")
getProfile.Name = "GetProfile"
getProfile.Parent = remotes

local chooseCharacter = Instance.new("RemoteFunction")
chooseCharacter.Name = "ChooseCharacter"
chooseCharacter.Parent = remotes

remotes.Parent = ReplicatedStorage

PlayerData.Start()

-- Client poochta hai: "mera data kya hai?" (returning player ko intro skip karwane ke liye)
getProfile.OnServerInvoke = function(player)
	local data = PlayerData.WaitFor(player)
	if not data then
		return nil
	end
	return table.clone(data)
end

-- Client bolta hai: "maine ye creator choose kiya"
-- Server khud check karta hai ki choice valid hai (client pe kabhi bharosa mat karo)
chooseCharacter.OnServerInvoke = function(player, characterId)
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
