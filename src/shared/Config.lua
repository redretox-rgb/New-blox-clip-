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
-- Gear Shop: har category mein 8 levels (NOOB se ULTRA BRAINROT tak)
-- Har category ka ek item equip hota hai. Saare equipped items ke multipliers
-- aapas mein multiply hote hain (zyada achha gear = zyada views).
-- Item ka Id = "<Category>_<Tier>", jaise "Camera_3".
-- Har player shuru mein har category ka level 1 (NOOB) item free mein rakhta hai.
---------------------------------------------------------------------
Config.Tiers = {
	{ Name = "NOOB", Color = Color3.fromRGB(150, 140, 130), Material = Enum.Material.SmoothPlastic, PriceFactor = 0, Bonus = 0 },
	{ Name = "BASIC", Color = Color3.fromRGB(80, 150, 230), Material = Enum.Material.SmoothPlastic, PriceFactor = 1, Bonus = 0.1 },
	{ Name = "PRO", Color = Color3.fromRGB(45, 45, 60), Material = Enum.Material.SmoothPlastic, PriceFactor = 4, Bonus = 0.25 },
	{ Name = "ELITE", Color = Color3.fromRGB(150, 70, 230), Material = Enum.Material.SmoothPlastic, PriceFactor = 15, Bonus = 0.5 },
	{ Name = "LEGEND", Color = Color3.fromRGB(255, 190, 40), Material = Enum.Material.Foil, PriceFactor = 60, Bonus = 0.8 },
	{ Name = "BRAINROT", Brainrot = true, Color = Color3.fromRGB(255, 80, 200), Material = Enum.Material.Neon, PriceFactor = 250, Bonus = 1.3 },
	{ Name = "MEGA BRAINROT", Brainrot = true, Color = Color3.fromRGB(0, 240, 170), Material = Enum.Material.Neon, PriceFactor = 1000, Bonus = 2 },
	{ Name = "ULTRA BRAINROT", Brainrot = true, Rainbow = true, Color = Color3.fromRGB(255, 255, 255), Material = Enum.Material.Neon, PriceFactor = 5000, Bonus = 3 },
}

local TIER_DESCRIPTIONS = {
	"Everyone starts somewhere!",
	"A solid first upgrade.",
	"Pro creators use this!",
	"Elite gear for elite creators.",
	"Legendary! Other creators are jealous.",
	"🧠 Brainrot energy detected...",
	"🧠🧠 Your viewers' brains are melting!",
	"🌈 The final form. ULTRA BRAINROT!",
}

-- Power = ye category views pe kitna asar daalti hai
Config.GearCategories = {
	{ Id = "Camera", Name = "Camera", Emoji = "📷", BasePrice = 150, Power = 2.5, Items = {
		"Old Phone", "Webcam", "Vlog Camera", "DSLR", "Cinema Camera", "Cameriono Standinino", "Flashino Blindolini", "Il Cinematico Supremo",
	} },
	{ Id = "Mic", Name = "Mic", Emoji = "🎤", BasePrice = 120, Power = 1.2, Items = {
		"Earphone Mic", "Clip-On Mic", "USB Mic", "Studio Mic", "Golden Mic", "Microfono Screamatello", "Bassolini Earthquakino", "Il Vocalissimo Supremo",
	} },
	{ Id = "PC", Name = "PC", Emoji = "🖥️", BasePrice = 200, Power = 1, Items = {
		"Potato PC", "Office PC", "Gaming PC", "RGB Beast", "Quantum PC", "Computeroni Lagolini", "Processorino Turbotto", "Il Cervellone Infinito",
	} },
	{ Id = "Monitor", Name = "Monitor", Emoji = "📺", BasePrice = 160, Power = 0.8, Items = {
		"Tiny Monitor", "HD Monitor", "Curved Monitor", "4K Monitor", "Triple Monitor", "Pixelino Glowini", "Schermo Gigantino", "L'Occhio Cosmico",
	} },
	{ Id = "Lights", Name = "Lights", Emoji = "💡", BasePrice = 100, Power = 1, Items = {
		"Desk Lamp", "LED Strip", "Ring Light", "Softbox Kit", "Studio Rig", "Lampadino Discotto", "Neonissimo Flashata", "Il Sole Tascabile",
	} },
	{ Id = "Stand", Name = "Stand", Emoji = "📐", BasePrice = 80, Power = 0.6, Items = {
		"Stack of Books", "Mini Tripod", "Tripod", "Gimbal", "Camera Crane", "Tripodino Ballerino", "Gimballo Spinnerino", "La Gru Volante",
	} },
	{ Id = "Keyboard", Name = "Keyboard", Emoji = "⌨️", BasePrice = 50, Power = 0.3, Items = {
		"Rubber Keyboard", "Basic Keyboard", "RGB Keyboard", "Mechanical Keyboard", "Custom Keyboard", "Keyboardo Spaghettino", "Tastierino Clackeroni", "La Tastiera Infinita",
	} },
	{ Id = "Mouse", Name = "Mouse", Emoji = "🖱️", BasePrice = 40, Power = 0.3, Items = {
		"Ball Mouse", "Basic Mouse", "Gaming Mouse", "Pro Mouse", "Wireless Legend", "Mousolino Squeakini", "Clickerino Turbotto", "Il Topo Supremo",
	} },
	{ Id = "Desk", Name = "Desk", Emoji = "🗄️", BasePrice = 90, Power = 0.4, Items = {
		"Folding Table", "Wooden Desk", "Gaming Desk", "Standing Desk", "Glass Desk", "Tavolino Bouncino", "Scrivania Galattica", "Il Tavolo Supremo",
	} },
	{ Id = "Chair", Name = "Chair", Emoji = "💺", BasePrice = 90, Power = 0.4, Items = {
		"Plastic Stool", "Office Chair", "Gaming Chair", "Racing Chair", "Throne Chair", "Sediolina Spinnerina", "Poltrona Rocketta", "Il Trono Brainrotto",
	} },
	{ Id = "Bed", Name = "Bed", Emoji = "🛏️", BasePrice = 70, Power = 0.3, Items = {
		"Floor Mattress", "Single Bed", "Double Bed", "Water Bed", "Royal Bed", "Lettino Bouncino", "Materasso Nuvolino", "Il Letto Cosmico",
	} },
}

-- Saare items ki list banao
Config.Gear = {}
Config.GearById = {}
for _, category in Config.GearCategories do
	category.ItemIds = {}
	for tier, name in category.Items do
		local tierInfo = Config.Tiers[tier]
		local multiplier = 1 + tierInfo.Bonus * category.Power
		local item = {
			Id = category.Id .. "_" .. tier,
			Category = category.Id,
			Tier = tier,
			Name = name,
			Emoji = category.Emoji,
			Price = math.floor(category.BasePrice * tierInfo.PriceFactor),
			Multiplier = math.floor(multiplier * 100 + 0.5) / 100,
			Description = TIER_DESCRIPTIONS[tier],
		}
		table.insert(Config.Gear, item)
		table.insert(category.ItemIds, item.Id)
		Config.GearById[item.Id] = item
	end
end

-- 🎨 Shop cards ki custom images (optional)
-- Image Creator Hub pe upload karo (Creations → Development Items → Images),
-- uska ID yahan daalo. Jis item ki image nahi hai, uska emoji dikhega.
-- Example:  ["Camera_2"] = "rbxassetid://1234567890",
Config.GearImages = {
}

function Config.GetGear(id)
	return Config.GearById[id]
end

function Config.GetCategory(id)
	for _, category in Config.GearCategories do
		if category.Id == id then
			return category
		end
	end
	return nil
end

function Config.DefaultGearId(categoryId)
	return categoryId .. "_1"
end

-- Shop mein dikhne wala bonus text
function Config.GearBonusText(item)
	if item.Tier == 1 then
		return "Starter gear"
	end
	return ("x%s views"):format(tostring(item.Multiplier))
end

-- Camera ka model (haath mein aur desk pe): level ke saath bada aur rangeen
function Config.CameraModel(tier)
	tier = tier or 1
	local tierInfo = Config.Tiers[tier] or Config.Tiers[1]
	local grow = 1 + 0.12 * (tier - 1)
	if tier == 1 then
		return { Size = Vector3.new(0.5, 0.9, 0.15), Color = Color3.fromRGB(15, 15, 15), Material = Enum.Material.SmoothPlastic }
	end
	return {
		Size = Vector3.new(0.9, 0.65, 0.6) * grow,
		Color = tier <= 3 and Color3.fromRGB(30, 30, 35) or tierInfo.Color,
		Material = tierInfo.Material,
	}
end

---------------------------------------------------------------------
-- 📋 Milestones (Tasks section): goal poora karo → CLAIM karke paisa lo
---------------------------------------------------------------------
Config.Milestones = {
	{ Id = "FirstVideo", Emoji = "🎬", Text = "Upload your first video", Stat = "VideosPosted", Goal = 1, Reward = 20 },
	{ Id = "Subs10", Emoji = "👥", Text = "Reach 10 subscribers", Stat = "Subscribers", Goal = 10, Reward = 25 },
	{ Id = "Videos5", Emoji = "🎬", Text = "Upload 5 videos", Stat = "VideosPosted", Goal = 5, Reward = 50 },
	{ Id = "Views1K", Emoji = "👀", Text = "Get 1,000 total views", Stat = "Views", Goal = 1000, Reward = 60 },
	{ Id = "Subs100", Emoji = "👥", Text = "Reach 100 subscribers", Stat = "Subscribers", Goal = 100, Reward = 120 },
	{ Id = "Videos25", Emoji = "🎬", Text = "Upload 25 videos", Stat = "VideosPosted", Goal = 25, Reward = 250 },
	{ Id = "Views10K", Emoji = "👀", Text = "Get 10,000 total views", Stat = "Views", Goal = 10000, Reward = 300 },
	{ Id = "Subs500", Emoji = "👥", Text = "Reach 500 subscribers", Stat = "Subscribers", Goal = 500, Reward = 400 },
	{ Id = "Subs1K", Emoji = "🏆", Text = "Reach 1,000 subscribers", Stat = "Subscribers", Goal = 1000, Reward = 1000 },
}

function Config.GetMilestone(id)
	for _, milestone in Config.Milestones do
		if milestone.Id == id then
			return milestone
		end
	end
	return nil
end

---------------------------------------------------------------------
-- 💎 Robux items (Shop ka EXCLUSIVE tab)
-- Id = 0 matlab abhi set nahi hua. Creator Hub pe Game Pass / Developer Product banao,
-- uska ID yahan daalo. Price sirf dikhane ke liye hai: asli price Creator Hub wala hi lagega,
-- isliye dono same rakhna.
---------------------------------------------------------------------
Config.GamePasses = {
	{
		Key = "DoubleViews",
		Id = 0,
		Name = "Double Views",
		Emoji = "👀",
		Badge = "x2",
		Price = 99,
		Description = "Every video gets 2x the views. Forever!",
		Colors = { Color3.fromRGB(90, 180, 255), Color3.fromRGB(30, 100, 230) },
	},
	{
		Key = "DoubleMoney",
		Id = 0,
		Name = "Double Money",
		Emoji = "💵",
		Badge = "x2",
		Price = 105,
		Description = "Earn 2x money from every video!",
		Colors = { Color3.fromRGB(130, 230, 70), Color3.fromRGB(40, 160, 40) },
	},
	{
		Key = "VIP",
		Id = 0,
		Name = "VIP Creator",
		Emoji = "👑",
		Price = 199,
		Description = "+50% subscribers from every video!",
		Colors = { Color3.fromRGB(255, 215, 70), Color3.fromRGB(235, 140, 20) },
	},
}

Config.Products = {
	{
		Key = "ViralBoost",
		Id = 0,
		Name = "Viral Boost",
		Emoji = "🚀",
		Price = 49,
		Description = "Your next video goes VIRAL! (5x views)",
		Colors = { Color3.fromRGB(200, 110, 255), Color3.fromRGB(120, 40, 220) },
	},
	{
		Key = "CashPack",
		Id = 0,
		Name = "Cash Pack",
		Emoji = "💰",
		Price = 25,
		Amount = 1000,
		Description = "Get $1,000 instantly!",
		Colors = { Color3.fromRGB(255, 150, 80), Color3.fromRGB(230, 80, 40) },
	},
}

-- Game pass ke effects
Config.PassEffects = {
	DoubleViews = 2, -- views x2
	DoubleMoney = 2, -- money x2
	VIP = 1.5, -- subscribers x1.5
}

-- Game ke andar ka video platform (real brand ka naam use nahi karte)
Config.PlatformName = "ViewTube"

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
