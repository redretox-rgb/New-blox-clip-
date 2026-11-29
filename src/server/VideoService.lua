-- VideoService (ModuleScript)
-- Video banane ka poora flow server pe:
--   Camera → record (mini-game) → PC → title choose → upload → views/subs/money
-- Plus Gear Shop aur tutorial steps.
-- Server hi decide karta hai kitne views mile. Client sirf UI dikhata hai (anti-cheat).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local VideoService = {}

local rng = Random.new()
local remotes
local sessions = {} -- [player] = { Stage = "Idle" | "Recording" | "Recorded" | "Uploading", ... }

local fmt = Config.FormatNumber

local function notify(player, text, kind)
	remotes.Notify:FireClient(player, text, kind or "info")
end

local function getSession(player)
	local session = sessions[player]
	if not session then
		session = { Stage = "Idle" }
		sessions[player] = session
	end
	return session
end

local function shuffle(list)
	for i = #list, 2, -1 do
		local j = rng:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

-- Tutorial ek step aage badhao (sirf agar player abhi usi step pe hai)
local function advanceTutorial(player, fromStep)
	local data = PlayerData.Get(player)
	if data and data.TutorialStep == fromStep then
		PlayerData.Set(player, "TutorialStep", fromStep + 1)
	end
end

local function hasCreator(player)
	local data = PlayerData.Get(player)
	if not data then
		return false
	end
	if not data.Character then
		notify(player, "Pick a creator first! 🎭", "warn")
		return false
	end
	return true
end

local function checkEra(player)
	local data = PlayerData.Get(player)
	if not data or data.Era > Config.LastPlayableEra then
		return
	end
	local era = Config.Eras[data.Era]
	if era and data.Subscribers >= era.Goal then
		local finished = data.Era
		PlayerData.Set(player, "Era", finished + 1)
		local nextEra = Config.Eras[finished + 1]
		notify(player, ("🎉 ERA %d COMPLETE: %s!"):format(finished, era.Name), "era")
		if nextEra then
			notify(player, ("Next: Era %d · %s (coming in the next update!)"):format(finished + 1, nextEra.Name), "info")
		end
	end
end

---------------------------------------------------------------------
-- Camera: recording
---------------------------------------------------------------------

local function onCamera(player)
	if not hasCreator(player) then
		return
	end
	local session = getSession(player)
	if session.Stage == "Recording" and os.clock() - session.RecordStart < Config.Recording.Timeout then
		return
	elseif session.Stage == "Recorded" then
		notify(player, "You already have footage! Go to your PC to edit ✂️", "warn")
		return
	elseif session.Stage == "Uploading" then
		notify(player, "⏳ Wait for your upload to finish!", "warn")
		return
	end
	session.Stage = "Recording"
	session.RecordStart = os.clock()
	remotes.StartRecording:FireClient(player)
end

local function submitRecording(player, hits)
	local session = sessions[player]
	if not session or session.Stage ~= "Recording" then
		return false
	end
	if os.clock() - session.RecordStart < Config.Recording.MinTime then
		return false
	end
	if type(hits) ~= "number" or hits ~= hits then
		hits = 0
	end
	hits = math.clamp(math.floor(hits), 0, Config.Recording.Shots)

	session.Stage = "Recorded"
	session.Quality = Config.Recording.BaseQuality + hits * Config.Recording.QualityPerHit
	advanceTutorial(player, 1)
	return true, hits
end

---------------------------------------------------------------------
-- PC: edit + upload
---------------------------------------------------------------------

local function onPC(player)
	if not hasCreator(player) then
		return
	end
	local session = getSession(player)
	if session.Stage == "Uploading" then
		notify(player, "⏳ Wait for your upload to finish!", "warn")
		return
	elseif session.Stage ~= "Recorded" then
		notify(player, "🎥 No footage yet! Record a video at your camera first.", "warn")
		return
	end

	local data = PlayerData.Get(player)
	local pool = table.clone(Config.Titles[data.Character] or Config.Titles.Default)
	shuffle(pool)
	local multipliers = shuffle(table.clone(Config.TitleMultipliers))

	session.TitleOptions = {}
	local titles = {}
	for i = 1, 3 do
		session.TitleOptions[i] = { Title = pool[i], Multiplier = multipliers[i] }
		titles[i] = pool[i]
	end
	remotes.OpenEditor:FireClient(player, titles)
end

local function publishVideo(player, option, quality)
	task.wait(Config.Video.UploadTime)
	if not player.Parent then
		return
	end
	local session = getSession(player)
	session.Stage = "Idle"
	session.Quality = nil

	local data = PlayerData.Get(player)
	if not data then
		return
	end

	local v = Config.Video
	local camera = Config.GetGear(data.Camera) or Config.Gear[1]
	local accessoryBonus = 1
	for _, gear in Config.Gear do
		if gear.Kind == "Accessory" and data.OwnedGear[gear.Id] then
			accessoryBonus *= gear.Multiplier
		end
	end
	local views = v.BaseViews
		* camera.Multiplier
		* accessoryBonus
		* quality
		* option.Multiplier
		* (1 + data.Subscribers / v.SubscriberBonusPer)
		* rng:NextNumber(0.8, 1.2)
	if data.VideosPosted == 0 then
		views *= v.FirstVideoBonus
	end
	local viral = rng:NextNumber() < v.ViralChance
	if viral then
		views *= v.ViralMultiplier
	end

	views = math.max(1, math.floor(views))
	local subs = math.max(1, math.floor(views * v.SubsPerView + 0.5))
	local money = math.max(1, math.floor(views * v.MoneyPerView))

	PlayerData.Increment(player, "VideosPosted", 1)
	if viral then
		notify(player, "🚀 YOUR VIDEO IS GOING VIRAL!", "viral")
	end

	-- Views dheere-dheere aate hain (real YouTube jaisa feel)
	local given = { Views = 0, Subscribers = 0, Money = 0 }
	local totals = { Views = views, Subscribers = subs, Money = money }
	remotes.VideoProgress:FireClient(player, option.Title, 0, views)
	for tick = 1, v.ViewTicks do
		task.wait(1)
		if not player.Parent or not PlayerData.Get(player) then
			return
		end
		for field, total in totals do
			local target = math.floor(total * tick / v.ViewTicks)
			local delta = target - given[field]
			if delta > 0 then
				PlayerData.Increment(player, field, delta)
				given[field] = target
			end
		end
		remotes.VideoProgress:FireClient(player, option.Title, given.Views, views)
		checkEra(player)
	end

	notify(player, ("✅ Video done! +%s views · +%s subs · +$%s"):format(fmt(views), fmt(subs), fmt(money)), "success")
	advanceTutorial(player, 3)
end

local function uploadVideo(player, index)
	local session = sessions[player]
	if not session or session.Stage ~= "Recorded" or not session.TitleOptions then
		return false
	end
	if type(index) ~= "number" then
		return false
	end
	local option = session.TitleOptions[index]
	if not option then
		return false
	end

	session.Stage = "Uploading"
	session.TitleOptions = nil
	advanceTutorial(player, 2)

	local feedback
	if option.Multiplier >= 1.3 then
		feedback = "🔥 Amazing title choice!"
	elseif option.Multiplier >= 1 then
		feedback = "👍 Solid title."
	else
		feedback = "😬 Hmm... not the best title."
	end

	task.spawn(publishVideo, player, option, session.Quality or Config.Recording.BaseQuality)
	return true, feedback
end

---------------------------------------------------------------------
-- Gear shop
---------------------------------------------------------------------

-- Client ne shop khola (tutorial step 4 complete)
local function onShopOpened(player)
	local data = PlayerData.Get(player)
	if data and data.Character then
		advanceTutorial(player, 4)
	end
end

local function buyGear(player, gearId)
	if type(gearId) ~= "string" then
		return false, "Invalid item"
	end
	local gear = Config.GetGear(gearId)
	if not gear then
		return false, "Unknown item"
	end
	local data = PlayerData.Get(player)
	if not data then
		return false, "Your data didn't load yet"
	end
	if data.OwnedGear[gearId] then
		return false, "You already own this!"
	end
	if (gear.Era or 1) > data.Era then
		return false, ("Unlocks in Era %d"):format(gear.Era)
	end
	if data.Money < gear.Price then
		return false, ("You need $%s more!"):format(fmt(gear.Price - data.Money))
	end

	PlayerData.Increment(player, "Money", -gear.Price)
	PlayerData.GiveGear(player, gearId)
	if gear.Kind == "Camera" then
		PlayerData.Set(player, "Camera", gearId)
		return true, ("%s %s equipped! (%s)"):format(gear.Emoji, gear.Name, Config.GearBonusText(gear))
	end
	return true, ("%s %s added to your room! (%s)"):format(gear.Emoji, gear.Name, Config.GearBonusText(gear))
end

local function equipGear(player, gearId)
	if type(gearId) ~= "string" then
		return false, "Invalid item"
	end
	local gear = Config.GetGear(gearId)
	local data = PlayerData.Get(player)
	if not gear or gear.Kind ~= "Camera" or not data or not data.OwnedGear[gearId] then
		return false, "You don't own this yet"
	end
	PlayerData.Set(player, "Camera", gearId)
	return true, ("%s %s equipped!"):format(gear.Emoji, gear.Name)
end

---------------------------------------------------------------------

function VideoService.Start(remoteTable, stations)
	remotes = remoteTable

	stations.Camera.Triggered:Connect(onCamera)
	stations.PC.Triggered:Connect(onPC)
	remotes.ShopOpened.OnServerEvent:Connect(onShopOpened)

	remotes.SubmitRecording.OnServerInvoke = submitRecording
	remotes.UploadVideo.OnServerInvoke = uploadVideo
	remotes.BuyGear.OnServerInvoke = buyGear
	remotes.EquipGear.OnServerInvoke = equipGear

	Players.PlayerRemoving:Connect(function(player)
		sessions[player] = nil
	end)
end

return VideoService
