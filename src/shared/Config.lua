-- Config (ModuleScript)
-- Game ke saare numbers yahan hain. Game ko easy/hard karna ho to bas yahan values badlo.

local Config = {}

---------------------------------------------------------------------
-- Eras
---------------------------------------------------------------------
Config.Eras = {
	{ Name = "Bedroom Days", Goal = 1000 },
	{ Name = "First Viral Video", Goal = 100000 },
	{ Name = "Going Full-Time", Goal = 1000000 },
	{ Name = "Big Budget Era", Goal = 10000000 },
	{ Name = "Legend Status", Goal = 100000000 },
}

-- Abhi sirf Era 1 bana hai. Isse aage ki eras "coming soon" hain.
Config.LastPlayableEra = 1

---------------------------------------------------------------------
-- Gear Shop
-- Kind = "Camera": ek time pe ek camera equip hota hai (Multiplier = views x)
-- Kind = "Accessory": kharidte hi hamesha ka bonus (Multiplier stack hota hai)
-- Player shuru mein sirf Old Phone ke saath start karta hai, baaki sab khud kamata hai.
---------------------------------------------------------------------
Config.Gear = {
	{ Id = "Phone", Kind = "Camera", Name = "Old Phone", Emoji = "📱", Price = 0, Multiplier = 1, Era = 1 },
	{ Id = "Tripod", Kind = "Accessory", Name = "Tripod", Emoji = "📐", Price = 80, Multiplier = 1.2, Era = 1 },
	{ Id = "Webcam", Kind = "Camera", Name = "Webcam", Emoji = "📹", Price = 150, Multiplier = 1.6, Era = 1 },
	{ Id = "RingLight", Kind = "Accessory", Name = "Ring Light", Emoji = "💡", Price = 300, Multiplier = 1.4, Era = 1 },
	{ Id = "VlogCam", Kind = "Camera", Name = "Vlog Camera", Emoji = "📷", Price = 600, Multiplier = 2.5, Era = 1 },
}

function Config.GetGear(id)
	for _, gear in Config.Gear do
		if gear.Id == id then
			return gear
		end
	end
	return nil
end

-- Camera ka model (haath mein aur desk pe) kaisa dikhega
Config.CameraModels = {
	Phone = { Size = Vector3.new(0.5, 0.9, 0.15), Color = Color3.fromRGB(15, 15, 15) },
	Webcam = { Size = Vector3.new(0.9, 0.6, 0.6), Color = Color3.fromRGB(60, 60, 70) },
	VlogCam = { Size = Vector3.new(1.1, 0.8, 0.8), Color = Color3.fromRGB(20, 20, 20) },
}

-- Game ke andar ka video platform (real brand ka naam use nahi karte)
Config.PlatformName = "ViewTube"

-- Shop mein dikhne wala bonus text
function Config.GearBonusText(gear)
	if gear.Kind == "Accessory" then
		return ("+%d%% views (forever)"):format(math.floor((gear.Multiplier - 1) * 100 + 0.5))
	end
	return ("%.1fx views"):format(gear.Multiplier)
end

---------------------------------------------------------------------
-- Recording mini-game
---------------------------------------------------------------------
Config.Recording = {
	Shots = 3, -- kitne shots
	ZoneWidth = 0.2, -- green zone kitna bada (0-1)
	MarkerSpeed = 0.9, -- marker ki speed (sweeps per second)
	MinTime = 1.2, -- isse jaldi submit = cheating
	Timeout = 30, -- itne seconds baad recording reset ho sakti hai
	BaseQuality = 0.6, -- 0 hits pe quality
	QualityPerHit = 0.3, -- har perfect shot pe extra quality
}

---------------------------------------------------------------------
-- Video economy
---------------------------------------------------------------------
Config.Video = {
	BaseViews = 40,
	SubscriberBonusPer = 250, -- har 250 subs pe +100% views
	SubsPerView = 0.08,
	MoneyPerView = 0.5, -- $ per view
	ViralChance = 0.04, -- 4% chance video viral ho
	ViralMultiplier = 5,
	FirstVideoBonus = 2, -- pehla video hamesha achha jaye
	UploadTime = 3, -- seconds
	ViewTicks = 15, -- views kitne seconds mein aate hain
}

-- Title choose karne pe hidden multiplier (har baar shuffle hota hai)
Config.TitleMultipliers = { 0.8, 1.0, 1.4 }

-- Video titles har creator ke liye
Config.Titles = {
	CaptainGiveaway = {
		"I Gave My Little Brother $10",
		"Counting To 1,000 Without Stopping",
		"I Tipped A Pizza Guy $20",
		"Last To Leave The Bed Wins $5",
		"Rating Every Snack In My House",
		"I Spent 24 Hours In My Bedroom",
		"Surprising My Mom With A Gift",
		"Can I Get 100 Subscribers In A Week?",
		"I Bought My Friend's Lunch For A Week",
		"My First Ever Giveaway!",
		"Hiding $1 Around My Room",
		"Cheap vs Expensive Candy",
		"My Subscribers Pick My Dinner",
		"Push-Ups Until I Hit 100 Subs",
		"Surprising My Best Friend With $50",
	},
	Default = {
		"My First Video!",
		"Day In My Life",
		"Room Tour",
		"Q&A With My Subscribers",
		"Trying Something New",
	},
}

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------

-- 1234 -> "1,234", 45600 -> "45.6K", 1200000 -> "1.2M"
function Config.FormatNumber(value)
	local n = math.floor(value or 0)
	local abs = math.abs(n)
	local function short(divisor, suffix)
		local text = string.format("%.1f", n / divisor):gsub("%.0$", "")
		return text .. suffix
	end
	if abs >= 1e9 then
		return short(1e9, "B")
	elseif abs >= 1e6 then
		return short(1e6, "M")
	elseif abs >= 1e4 then
		return short(1e3, "K")
	end
	local text = tostring(abs)
	local formatted = text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return (n < 0 and "-" or "") .. formatted
end

return Config
