-- VideoService (ModuleScript)
-- Video banane ka poora flow server pe:
--   Camera desk pe E → camera haath mein → RECORD (mini-game) → PC on → ViewTube → Upload
--   → title choose → publish → views/subs/money dheere-dheere
-- Plus Gear Shop aur tutorial steps.
-- Server hi decide karta hai kitne views mile. Client sirf UI dikhata hai (anti-cheat).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local StoreService = require(script.Parent:WaitForChild("StoreService"))

local VideoService = {}

local TOOL_NAME = "RecordingCamera"
local MAX_RECENT_VIDEOS = 5

-- Tutorial steps (GameUI mein bhi same order hai)
local STEP_PICKUP = 1
local STEP_RECORD = 2
local STEP_UPLOAD = 3
local STEP_WATCH = 4
local STEP_SHOP = 5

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
-- Camera haath mein (Tool, taaki proper pakadne wala pose aaye)
---------------------------------------------------------------------

local function isHolding(player)
	local character = player.Character
	return character ~= nil and character:FindFirstChild(TOOL_NAME) ~= nil
end

local function dropCamera(player)
	local character = player.Character
	local tool = character and character:FindFirstChild(TOOL_NAME)
	if tool then
		tool:Destroy()
	end
	player:SetAttribute("HoldingCamera", false)
end

local function giveCamera(player)
	local data = PlayerData.Get(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not data or not humanoid or humanoid.Health <= 0 then
		return false
	end
	local old = character:FindFirstChild(TOOL_NAME)
	if old then
		old:Destroy()
	end

	local cameraItem = Config.GetGear(data.Equipped.Camera) or Config.GetGear("Camera_1")
	local model = Config.CameraModel(cameraItem.Tier)
	local tool = Instance.new("Tool")
	tool.Name = TOOL_NAME
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.ToolTip = "Click or press R to record"

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = model.Size
	handle.Color = model.Color
	handle.Material = model.Material
	handle.CanCollide = false
	handle.CanQuery = false
	handle.CanTouch = false
	handle.Massless = true
	handle.Parent = tool

	-- Lens (phone ke alawa)
	if cameraItem.Tier > 1 then
		local lens = Instance.new("Part")
		lens.Name = "Lens"
		lens.Shape = Enum.PartType.Cylinder
		lens.Size = Vector3.new(0.25, model.Size.Y * 0.6, model.Size.Y * 0.6)
		lens.Material = Enum.Material.Glass
		lens.Color = Color3.fromRGB(40, 90, 160)
		lens.CanCollide = false
		lens.Massless = true
		lens.CFrame = handle.CFrame * CFrame.new(0, 0, -model.Size.Z / 2 - 0.1) * CFrame.Angles(0, math.rad(90), 0)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = handle
		weld.Part1 = lens
		weld.Parent = lens
		lens.Parent = tool
	end

	-- Camera haath mein ho to click karke bhi record kar sakte ho
	tool.Activated:Connect(function()
		VideoService.RequestRecording(player)
	end)
	-- Agar tool kisi wajah se character se nikal jaye (jaise mar gaye), to hata do
	tool.AncestryChanged:Connect(function()
		if tool.Parent ~= player.Character then
			tool:Destroy()
			player:SetAttribute("HoldingCamera", false)
		end
	end)

	tool.Parent = character -- character mein daalte hi equip ho jata hai
	player:SetAttribute("HoldingCamera", true)
	return true
end

local function onCameraDesk(player)
	if not hasCreator(player) then
		return
	end
	local session = getSession(player)
	if isHolding(player) then
		if session.Stage == "Recording" then
			return
		end
		dropCamera(player)
		notify(player, "📷 Camera placed back on the desk", "info")
		return
	end
	if giveCamera(player) then
		advanceTutorial(player, STEP_PICKUP)
		notify(player, "📷 Camera picked up! Press 🔴 RECORD (or R) to film", "success")
	end
end

---------------------------------------------------------------------
-- Recording
---------------------------------------------------------------------

function VideoService.RequestRecording(player)
	if not hasCreator(player) then
		return
	end
	if not isHolding(player) then
		notify(player, "📷 Pick up your camera from the desk first!", "warn")
		return
	end
	local session = getSession(player)
	if session.Stage == "Recording" and os.clock() - session.RecordStart < Config.Recording.Timeout then
		return
	elseif session.Stage == "Recorded" then
		notify(player, "🎞️ You already have footage! Upload it on your PC 💻", "warn")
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
	session.Hits = hits
	session.Quality = Config.Recording.BaseQuality + hits * Config.Recording.QualityPerHit
	advanceTutorial(player, STEP_RECORD)
	return true, hits
end

---------------------------------------------------------------------
-- PC + ViewTube upload
---------------------------------------------------------------------

local function onPC(player)
	if hasCreator(player) then
		remotes.OpenComputer:FireClient(player)
	end
end

-- ViewTube Studio page ke liye channel ki info
local function getChannel(player)
	local data = PlayerData.Get(player)
	if not data then
		return nil
	end
	return { Recent = data.RecentVideos or {} }
end

-- Upload button dabane pe: footage hai to 3 titles do
local function getUploadOptions(player)
	local data = PlayerData.Get(player)
	if not data or not data.Character then
		return false, "Your data didn't load yet"
	end
	local session = getSession(player)
	if session.Stage == "Uploading" then
		return false, "⏳ Your last video is still uploading..."
	elseif session.Stage ~= "Recorded" then
		return false, "🎥 No footage yet! Pick up your camera and record a video first."
	end

	if not session.TitleOptions then
		local pool = shuffle(table.clone(Config.Titles[data.Character] or Config.Titles.Default))
		local multipliers = shuffle(table.clone(Config.TitleMultipliers))
		session.TitleOptions = {}
		for i = 1, 3 do
			session.TitleOptions[i] = { Title = pool[i], Multiplier = multipliers[i] }
		end
	end
	local titles = {}
	for i, option in session.TitleOptions do
		titles[i] = option.Title
	end
	return true, titles, session.Hits or 0
end

local function publishVideo(player, option, quality)
	task.wait(Config.Video.UploadTime)
	if not player.Parent then
		return
	end
	local session = getSession(player)
	session.Stage = "Idle"
	session.Quality = nil
	session.Hits = nil

	local data = PlayerData.Get(player)
	if not data then
		return
	end

	local v = Config.Video
	-- Saare equipped gear ke multipliers
	local gearBonus = 1
	for _, gearId in data.Equipped do
		local item = Config.GetGear(gearId)
		if item then
			gearBonus *= item.Multiplier
		end
	end
	local views = v.BaseViews
		* gearBonus
		* quality
		* option.Multiplier
		* (1 + data.Subscribers / v.SubscriberBonusPer)
		* rng:NextNumber(0.8, 1.2)
	if data.VideosPosted == 0 then
		views *= v.FirstVideoBonus
	end
	if StoreService.Has(player, "DoubleViews") then
		views *= Config.PassEffects.DoubleViews
	end
	local viral = rng:NextNumber() < v.ViralChance
	if (data.ViralBoosts or 0) > 0 then
		viral = true -- kharida hua Viral Boost use karo
		PlayerData.Increment(player, "ViralBoosts", -1)
	end
	if viral then
		views *= v.ViralMultiplier
	end

	views = math.max(1, math.floor(views))
	local subs = math.max(1, math.floor(views * v.SubsPerView + 0.5))
	local money = math.max(1, math.floor(views * v.MoneyPerView))
	if StoreService.Has(player, "VIP") then
		subs = math.floor(subs * Config.PassEffects.VIP + 0.5)
	end
	if StoreService.Has(player, "DoubleMoney") then
		money *= Config.PassEffects.DoubleMoney
	end

	PlayerData.Increment(player, "VideosPosted", 1)
	data.RecentVideos = data.RecentVideos or {}
	table.insert(data.RecentVideos, 1, { Title = option.Title, Views = views })
	while #data.RecentVideos > MAX_RECENT_VIDEOS do
		table.remove(data.RecentVideos)
	end
	if viral then
		notify(player, "🚀 YOUR VIDEO IS GOING VIRAL!", "viral")
	end

	-- Views dheere-dheere aate hain (real platform jaisa feel)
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
	advanceTutorial(player, STEP_WATCH)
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
	advanceTutorial(player, STEP_UPLOAD)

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

-- Client ne shop khola (tutorial step complete)
local function onShopOpened(player)
	local data = PlayerData.Get(player)
	if data and data.Character then
		advanceTutorial(player, STEP_SHOP)
	end
end

local function refreshHeldCamera(player)
	if isHolding(player) and getSession(player).Stage ~= "Recording" then
		giveCamera(player)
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
	-- Level order mein kharidna hai (pichhle level ka koi ek item chahiye)
	local unlocked = Config.IsTierUnlocked(gear, function(id)
		return data.OwnedGear[id] == true
	end)
	if not unlocked then
		return false, ("🔒 Buy a LV %d %s first!"):format(gear.Tier - 1, gear.Category)
	end
	if data.Money < gear.Price then
		return false, ("You need $%s more!"):format(fmt(gear.Price - data.Money))
	end

	PlayerData.Increment(player, "Money", -gear.Price)
	PlayerData.GiveGear(player, gearId)
	PlayerData.Equip(player, gear.Category, gearId)
	if gear.Category == "Camera" then
		refreshHeldCamera(player)
	end
	local tier = Config.Tiers[gear.Tier]
	return true, ("%s %s equipped! [%s] %s"):format(gear.Emoji, gear.Name, tier.Name, Config.GearBonusText(gear))
end

local function equipGear(player, gearId)
	if type(gearId) ~= "string" then
		return false, "Invalid item"
	end
	local gear = Config.GetGear(gearId)
	local data = PlayerData.Get(player)
	if not gear or not data or not data.OwnedGear[gearId] then
		return false, "You don't own this yet"
	end
	PlayerData.Equip(player, gear.Category, gearId)
	if gear.Category == "Camera" then
		refreshHeldCamera(player)
	end
	return true, ("%s %s equipped!"):format(gear.Emoji, gear.Name)
end

---------------------------------------------------------------------
-- Milestones (Tasks section ka CLAIM button)
---------------------------------------------------------------------

local function claimMilestone(player, milestoneId)
	if type(milestoneId) ~= "string" then
		return false, "Invalid"
	end
	local milestone = Config.GetMilestone(milestoneId)
	local data = PlayerData.Get(player)
	if not milestone or not data then
		return false, "Unknown task"
	end
	if data.Claimed[milestoneId] then
		return false, "Already claimed!"
	end
	if (data[milestone.Stat] or 0) < milestone.Goal then
		return false, "Not finished yet! Keep going 💪"
	end
	PlayerData.MarkClaimed(player, milestoneId)
	PlayerData.Increment(player, "Money", milestone.Reward)
	return true, ("🎁 +$%s claimed!"):format(fmt(milestone.Reward))
end

---------------------------------------------------------------------

local function onPlayerAdded(player)
	player:SetAttribute("HoldingCamera", false)
	player.CharacterAdded:Connect(function()
		player:SetAttribute("HoldingCamera", false)
		local session = sessions[player]
		if session and session.Stage == "Recording" then
			session.Stage = "Idle"
		end
	end)
end

function VideoService.Start(remoteTable, stations)
	remotes = remoteTable

	stations.CameraDesk.Triggered:Connect(onCameraDesk)
	stations.PC.Triggered:Connect(onPC)

	remotes.RequestRecording.OnServerEvent:Connect(VideoService.RequestRecording)
	remotes.ShopOpened.OnServerEvent:Connect(onShopOpened)
	remotes.SubmitRecording.OnServerInvoke = submitRecording
	remotes.GetChannel.OnServerInvoke = getChannel
	remotes.GetUploadOptions.OnServerInvoke = getUploadOptions
	remotes.UploadVideo.OnServerInvoke = uploadVideo
	remotes.BuyGear.OnServerInvoke = buyGear
	remotes.EquipGear.OnServerInvoke = equipGear
	remotes.ClaimMilestone.OnServerInvoke = claimMilestone

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		sessions[player] = nil
	end)
end

return VideoService
