-- PlayerData (ModuleScript)
-- Player ka data load/save karta hai (DataStore) aur leaderstats banata hai.
-- Data ki values player "attributes" mein bhi copy hoti hain, taaki client (UI) unhe padh sake.
-- Doosre server scripts isko use karte hain, jaise:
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
	TutorialStep = 1, -- 1-5 = tutorial chal raha hai, 6 = khatam
	Camera = "Phone", -- equipped camera
	OwnedGear = { Phone = true },
	VideosPosted = 0,
	RecentVideos = {}, -- last 5 videos { Title, Views }
	ViralBoosts = 0, -- kharide hue Viral Boosts (agla video viral)
	Purchases = {}, -- Robux purchase IDs (ek purchase do baar na mile)
}

-- Ye values leaderboard (Tab key wali list) mein dikhengi
local LEADERSTATS = { "Subscribers", "Money" }

-- Ye values client ko attributes ke through dikhengi
local ATTRIBUTES = {
	Character = true,
	Money = true,
	Subscribers = true,
	Views = true,
	Era = true,
	TutorialStep = true,
	Camera = true,
	VideosPosted = true,
	ViralBoosts = true,
}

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

local function deepCopy(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, inner in value do
		copy[key] = deepCopy(inner)
	end
	return copy
end

local function keyFor(player)
	return "player_" .. player.UserId
end

local function loadData(player)
	local data = deepCopy(DEFAULT_DATA)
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

-- Field badla to leaderstats aur attribute dono update karo
local function publish(player, field)
	local value = sessions[player][field]
	if ATTRIBUTES[field] then
		player:SetAttribute(field, value)
	end
	local folder = player:FindFirstChild("leaderstats")
	local stat = folder and folder:FindFirstChild(field)
	if stat then
		stat.Value = value or 0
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
	for field in ATTRIBUTES do
		player:SetAttribute(field, data[field])
	end
	for gearId in data.OwnedGear do
		player:SetAttribute("Owns_" .. gearId, true)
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
	publish(player, field)
end

function PlayerData.Increment(player, field, amount)
	local data = sessions[player]
	if not data then
		return
	end
	data[field] = (data[field] or 0) + amount
	publish(player, field)
	return data[field]
end

function PlayerData.GiveGear(player, gearId)
	local data = sessions[player]
	if not data then
		return
	end
	data.OwnedGear[gearId] = true
	player:SetAttribute("Owns_" .. gearId, true)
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
