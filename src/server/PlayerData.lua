-- PlayerData (ModuleScript)
-- Player ka data load/save karta hai (DataStore) aur leaderstats banata hai.
-- Doosre server scripts isko use karenge, jaise:
--   PlayerData.Increment(player, "Money", 100)

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local DATASTORE_NAME = "ViralLife_PlayerData_v1"

local DEFAULT_DATA = {
	Character = nil, -- chosen creator Id (nil = abhi choose nahi kiya)
	Money = 0,
	Subscribers = 0,
	Views = 0,
	Era = 1,
	TutorialDone = false,
}

-- Ye values leaderboard (Tab key wali list) mein dikhengi
local LEADERSTATS = { "Subscribers", "Money" }

local PlayerData = {}

local sessions = {} -- [player] = data table
local canSave = {} -- [player] = true agar data sahi se load hua (warna save nahi karenge, taaki purana data overwrite na ho)

local store
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(DATASTORE_NAME)
	end)
	if ok then
		store = result
	else
		warn("[PlayerData] DataStore available nahi hai (Studio mein API access on karo). Progress save nahi hoga.", result)
	end
end

local function keyFor(player)
	return "player_" .. player.UserId
end

local function loadData(player)
	local data = table.clone(DEFAULT_DATA)
	if not store then
		return data, false
	end

	local ok, result
	for attempt = 1, 3 do
		ok, result = pcall(function()
			return store:GetAsync(keyFor(player))
		end)
		if ok then
			break
		end
		task.wait(attempt)
	end

	if not ok then
		warn("[PlayerData] Load fail hua for", player.Name, result)
		return data, false
	end

	if type(result) == "table" then
		for key, value in result do
			data[key] = value
		end
	end
	return data, true
end

local function saveData(player)
	local data = sessions[player]
	if not data or not canSave[player] or not store then
		return
	end
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			store:SetAsync(keyFor(player), data)
		end)
		if ok then
			return
		end
		warn("[PlayerData] Save fail hua for", player.Name, err)
		task.wait(attempt)
	end
end

local function createLeaderstats(player, data)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	for _, field in LEADERSTATS do
		local value = Instance.new("IntValue")
		value.Name = field
		value.Value = data[field] or 0
		value.Parent = folder
	end
	folder.Parent = player
end

local function refreshLeaderstat(player, field)
	local folder = player:FindFirstChild("leaderstats")
	local value = folder and folder:FindFirstChild(field)
	if value then
		value.Value = sessions[player][field] or 0
	end
end

local function onPlayerAdded(player)
	local data, ok = loadData(player)
	if not player.Parent then
		return -- load ke dauraan player chala gaya
	end
	sessions[player] = data
	canSave[player] = ok
	createLeaderstats(player, data)
	if data.Character then
		player:SetAttribute("Character", data.Character)
	end
end

local function onPlayerRemoving(player)
	saveData(player)
	sessions[player] = nil
	canSave[player] = nil
end

-- Player ka data (nil agar abhi load nahi hua)
function PlayerData.Get(player)
	return sessions[player]
end

-- Data load hone tak wait karta hai (max `timeout` seconds)
function PlayerData.WaitFor(player, timeout)
	local deadline = os.clock() + (timeout or 15)
	while not sessions[player] and player.Parent and os.clock() < deadline do
		task.wait(0.1)
	end
	return sessions[player]
end

function PlayerData.Set(player, field, value)
	local data = sessions[player]
	if not data then
		return
	end
	data[field] = value
	if field == "Character" then
		player:SetAttribute("Character", value)
	end
	refreshLeaderstat(player, field)
end

function PlayerData.Increment(player, field, amount)
	local data = sessions[player]
	if not data then
		return
	end
	data[field] = (data[field] or 0) + amount
	refreshLeaderstat(player, field)
	return data[field]
end

function PlayerData.Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	-- Server band hone se pehle sabka data save karo
	game:BindToClose(function()
		for _, player in Players:GetPlayers() do
			task.spawn(saveData, player)
		end
		task.wait(3)
	end)

	-- Har 2 minute auto-save (crash se bachne ke liye)
	task.spawn(function()
		while true do
			task.wait(120)
			for _, player in Players:GetPlayers() do
				task.spawn(saveData, player)
			end
		end
	end)
end

return PlayerData
