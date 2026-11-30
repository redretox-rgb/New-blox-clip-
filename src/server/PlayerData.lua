-- PlayerData (ModuleScript)
-- Player ka data load/save karta hai (DataStore) aur leaderstats banata hai.
-- Data ki values player "attributes" mein bhi copy hoti hain, taaki client (UI) unhe padh sake.
-- Doosre server scripts isko use karte hain, jaise:
--   PlayerData.Increment(player, "Money", 100)

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local DATASTORE_NAME = "ViralLife_PlayerData_v1"

local DEFAULT_DATA = {
	Character = nil, -- chosen creator Id (nil = abhi choose nahi kiya)
	Money = 0,
	Subscribers = 0,
	Views = 0,
	Era = 1,
	TutorialStep = 1, -- 1-5 = tutorial chal raha hai, 6 = khatam
	OwnedGear = {}, -- { ["Camera_2"] = true, ... } (level 1 items apne aap mil jaate hain)
	Equipped = {}, -- { Camera = "Camera_2", Mic = "Mic_1", ... }
	Claimed = {}, -- claimed milestones { Subs10 = true }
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

-- Purane version ka gear naye system mein badlo, aur level 1 items sabko do
local OLD_GEAR = { Phone = "Camera_1_1", Webcam = "Camera_2_1", VlogCam = "Camera_3_1", Tripod = "Stand_3_1", RingLight = "Lights_3_1" }

-- "Camera_3" (1 item per level wala purana format) → "Camera_3_1"
local function upgradeId(id)
	if type(id) == "string" and id:match("^%a+_%d+$") then
		return id .. "_1"
	end
	return id
end

local function fixGear(data)
	data.OwnedGear = data.OwnedGear or {}
	data.Equipped = data.Equipped or {}
	data.Claimed = data.Claimed or {}
	local owned = {}
	for id, value in data.OwnedGear do
		owned[upgradeId(id)] = value
	end
	data.OwnedGear = owned
	for categoryId, id in data.Equipped do
		data.Equipped[categoryId] = upgradeId(id)
	end
	for oldId, newId in OLD_GEAR do
		if data.OwnedGear[oldId] then
			data.OwnedGear[oldId] = nil
			data.OwnedGear[newId] = true
			local item = Config.GetGear(newId)
			if item.Category ~= "Camera" then
				data.Equipped[item.Category] = newId
			end
		end
	end
	if type(data.Camera) == "string" then
		data.Equipped.Camera = OLD_GEAR[data.Camera] or data.Equipped.Camera
		data.Camera = nil
	end
	for _, category in Config.GearCategories do
		local default = Config.DefaultGearId(category.Id)
		data.OwnedGear[default] = true
		local equipped = data.Equipped[category.Id]
		if not equipped or not Config.GetGear(equipped) or not data.OwnedGear[equipped] then
			data.Equipped[category.Id] = default
		end
	end
	for id in data.OwnedGear do
		if not Config.GetGear(id) then
			data.OwnedGear[id] = nil
		end
	end
end

local function onPlayerAdded(player)
	local data, ok = loadData(player)
	if not player.Parent then
		return -- load ke dauraan player chala gaya
	end
	fixGear(data)
	sessions[player] = data
	canSave[player] = ok
	createLeaderstats(player, data)
	for field in ATTRIBUTES do
		player:SetAttribute(field, data[field])
	end
	for gearId in data.OwnedGear do
		player:SetAttribute("Owns_" .. gearId, true)
	end
	for categoryId, gearId in data.Equipped do
		player:SetAttribute("Equip_" .. categoryId, gearId)
	end
	for milestoneId in data.Claimed do
		player:SetAttribute("Claimed_" .. milestoneId, true)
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

function PlayerData.Equip(player, categoryId, gearId)
	local data = sessions[player]
	if not data then
		return
	end
	data.Equipped[categoryId] = gearId
	player:SetAttribute("Equip_" .. categoryId, gearId)
end

function PlayerData.MarkClaimed(player, milestoneId)
	local data = sessions[player]
	if not data then
		return
	end
	data.Claimed[milestoneId] = true
	player:SetAttribute("Claimed_" .. milestoneId, true)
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
