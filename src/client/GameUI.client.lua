-- GameUI (LocalScript)
-- Creator choose karne ke baad ki saari UI:
--   • Stats (top-right): Subscribers, Money, Views
--   • Era progress bar (top-center) + notifications
--   • Tutorial task box + marker, SHOP button, RECORD button
--   • Recording mini-game
--   • Computer: boot → desktop → ViewTube Studio → upload → publish
--   • Shop: 💵 Gear (in-game paise) + 💎 Exclusive (Robux)
--   • Room mein player ka apna gear (desk camera, tripod, ring light)
--   • PC se udte hue +views / +subs / +money

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Characters = require(Shared:WaitForChild("Characters"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local R = {}
for _, name in {
	"Notify",
	"RequestRecording",
	"StartRecording",
	"SubmitRecording",
	"OpenComputer",
	"GetChannel",
	"GetUploadOptions",
	"UploadVideo",
	"VideoProgress",
	"ShopOpened",
	"BuyGear",
	"EquipGear",
} do
	R[name] = Remotes:WaitForChild(name)
end

local fmt = Config.FormatNumber
local rng = Random.new()
local PLATFORM = Config.PlatformName

local THEME = {
	Panel = Color3.fromRGB(26, 26, 42),
	PanelLight = Color3.fromRGB(44, 44, 68),
	Accent = Color3.fromRGB(255, 55, 85),
	Text = Color3.fromRGB(255, 255, 255),
	Muted = Color3.fromRGB(175, 175, 200),
	Good = Color3.fromRGB(40, 200, 110),
	Gold = Color3.fromRGB(255, 190, 40),
	Disabled = Color3.fromRGB(80, 80, 95),
	-- ViewTube (light theme)
	PageBg = Color3.fromRGB(245, 245, 248),
	Card = Color3.fromRGB(255, 255, 255),
	DarkText = Color3.fromRGB(25, 25, 30),
	GreyText = Color3.fromRGB(110, 110, 120),
	Brand = Color3.fromRGB(235, 40, 50),
	TitleFont = Enum.Font.FredokaOne,
	BodyFont = Enum.Font.GothamBold,
}

local STAT_COLORS = {
	Subscribers = Color3.fromRGB(255, 90, 120),
	Money = Color3.fromRGB(110, 235, 60),
	Views = Color3.fromRGB(80, 190, 255),
}

local TOAST_COLORS = {
	info = Color3.fromRGB(60, 60, 95),
	success = THEME.Good,
	warn = Color3.fromRGB(230, 130, 30),
	viral = Color3.fromRGB(150, 60, 255),
	era = THEME.Gold,
}

-- Server ke tutorial steps ke same order mein
local TUTORIAL = {
	{ Text = "Pick up your camera 📷 from the desk", Target = "CameraDesk" },
	{ Text = "Press 🔴 RECORD (or R) to film a video", Target = nil },
	{ Text = "Turn on your PC 💻 and upload on " .. PLATFORM, Target = "PCStation" },
	{ Text = "Watch the views roll in! 👀", Target = nil },
	{ Text = "Open the 🛒 SHOP to see what you can earn", Target = nil },
}

-- Creator choose hone tak wait karo (IntroUI pehle chalega)
while not player:GetAttribute("Character") do
	player:GetAttributeChangedSignal("Character"):Wait()
end

-- Roblox ki default player list aur backpack band (hamare apne stats hain, aur camera hamesha haath mein rahe)
task.spawn(function()
	for _ = 1, 10 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
		end)
		if ok then
			break
		end
		task.wait(0.5)
	end
end)

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------

local function create(className, props, children)
	local instance = Instance.new(className)
	local parent
	for key, value in props or {} do
		if key == "Parent" then
			parent = value
		else
			instance[key] = value
		end
	end
	for _, child in children or {} do
		child.Parent = instance
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

local function corner(radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 12) })
end

local function tween(instance, time, goal, style)
	local t = TweenService:Create(instance, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function label(props)
	local maxSize = props.MaxTextSize or 24
	props.MaxTextSize = nil
	local defaults = {
		BackgroundTransparency = 1,
		TextColor3 = THEME.Text,
		Font = THEME.BodyFont,
		TextScaled = true,
		TextWrapped = true,
	}
	for key, value in props do
		defaults[key] = value
	end
	return create("TextLabel", defaults, {
		create("UITextSizeConstraint", { MaxTextSize = maxSize }),
	})
end

local function button(props, onClick)
	local color = props.Color or THEME.Accent
	props.Color = nil
	local maxSize = props.MaxTextSize or 24
	props.MaxTextSize = nil
	local radius = props.Radius or 10
	props.Radius = nil
	local defaults = {
		BackgroundColor3 = color,
		TextColor3 = THEME.Text,
		Font = THEME.TitleFont,
		TextScaled = true,
		AutoButtonColor = false,
	}
	for key, value in props do
		defaults[key] = value
	end
	local scale = create("UIScale", { Scale = 1 })
	local btn = create("TextButton", defaults, {
		corner(radius),
		scale,
		create("UITextSizeConstraint", { MaxTextSize = maxSize }),
		create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
	})
	btn.MouseEnter:Connect(function()
		tween(scale, 0.12, { Scale = 1.04 })
	end)
	btn.MouseLeave:Connect(function()
		tween(scale, 0.12, { Scale = 1 })
	end)
	btn.Activated:Connect(function()
		if btn:GetAttribute("Disabled") then
			return
		end
		tween(scale, 0.06, { Scale = 0.94 }).Completed:Wait()
		tween(scale, 0.1, { Scale = 1 })
		onClick()
	end)
	return btn
end

local function panel(props)
	props.BackgroundColor3 = props.BackgroundColor3 or THEME.Panel
	local radius = props.Radius or 16
	props.Radius = nil
	return create("Frame", props, {
		corner(radius),
		create("UIStroke", { Color = THEME.PanelLight, Thickness = 2 }),
	})
end

---------------------------------------------------------------------
-- ScreenGui + auto scaling (chhoti screen / phone pe UI chhota ho jata hai)
---------------------------------------------------------------------

local gui = create("ScreenGui", {
	Name = "GameUI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = player:WaitForChild("PlayerGui"),
})

local scalers = {}
local currentScale = 1
local function autoScale(frame)
	local s = create("UIScale", { Parent = frame })
	table.insert(scalers, s)
	return frame
end

local function updateScale()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local size = camera.ViewportSize
	currentScale = math.clamp(math.min(size.X / 1280, size.Y / 720), 0.55, 1)
	for _, s in scalers do
		s.Scale = currentScale
	end
end

---------------------------------------------------------------------
-- Top-center: Era progress
---------------------------------------------------------------------

local eraPanel = autoScale(panel({
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.fromOffset(400, 52),
	Parent = gui,
}))
local eraTitle = label({
	Font = THEME.TitleFont,
	Size = UDim2.new(1, -20, 0, 20),
	Position = UDim2.fromOffset(10, 4),
	MaxTextSize = 18,
	Parent = eraPanel,
})
local barBack = create("Frame", {
	Size = UDim2.new(1, -20, 0, 20),
	Position = UDim2.fromOffset(10, 27),
	BackgroundColor3 = THEME.PanelLight,
	Parent = eraPanel,
}, { corner(10) })
local barFill = create("Frame", {
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = THEME.Accent,
	Parent = barBack,
}, { corner(10) })
local barText = label({
	Size = UDim2.fromScale(1, 1),
	MaxTextSize = 14,
	ZIndex = 2,
	Parent = barBack,
})

---------------------------------------------------------------------
-- Top-right: Stats (ek ke neeche ek) — bada icon + mota outlined number
---------------------------------------------------------------------

-- Text pe mota kaala outline (cartoon style)
local function outlined(textLabel, thickness)
	create("UIStroke", {
		Color = Color3.fromRGB(15, 15, 20),
		Thickness = thickness or 2.5,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = textLabel,
	})
	return textLabel
end

local statsColumn = autoScale(create("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -16, 0, 6),
	Size = UDim2.fromOffset(230, 3 * 52 + 2 * 2),
	BackgroundTransparency = 1,
	Parent = gui,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
}))

local statWidgets = {}
local function statRow(order, field, emoji)
	local row = create("Frame", {
		LayoutOrder = order,
		Size = UDim2.fromOffset(230, 52),
		BackgroundTransparency = 1,
		Parent = statsColumn,
	})
	label({
		Text = emoji,
		Rotation = -10,
		Size = UDim2.fromOffset(52, 52),
		MaxTextSize = 44,
		Parent = row,
	})
	local value = outlined(label({
		Font = THEME.TitleFont,
		TextColor3 = STAT_COLORS[field],
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -62, 1, -6),
		Position = UDim2.fromOffset(60, 3),
		MaxTextSize = 40,
		Parent = row,
	}), 3)
	local scale = create("UIScale", { Parent = row })
	statWidgets[field] = { Value = value, Scale = scale }
end
statRow(1, "Subscribers", "👥")
statRow(2, "Money", "💵")
statRow(3, "Views", "👀")

local function pulseStat(field)
	local widget = statWidgets[field]
	widget.Scale.Scale = 1.15
	tween(widget.Scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

---------------------------------------------------------------------
-- Notifications (toasts)
---------------------------------------------------------------------

local toastArea = autoScale(create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 70),
	Size = UDim2.fromOffset(520, 220),
	BackgroundTransparency = 1,
	ZIndex = 20, -- computer/shop ke upar bhi dikhe
	Parent = gui,
}, {
	create("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6) }),
}))

local function toast(text, kind)
	local item = label({
		Text = text,
		Font = THEME.TitleFont,
		Size = UDim2.fromOffset(500, 40),
		BackgroundTransparency = 0,
		BackgroundColor3 = TOAST_COLORS[kind] or TOAST_COLORS.info,
		MaxTextSize = 20,
		Parent = toastArea,
	})
	corner(12).Parent = item
	create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }).Parent = item
	local scale = create("UIScale", { Scale = 0.6, Parent = item })
	tween(scale, 0.25, { Scale = 1 })
	task.delay(kind == "era" and 7 or 4, function()
		tween(item, 0.3, { BackgroundTransparency = 1, TextTransparency = 1 }).Completed:Wait()
		item:Destroy()
	end)
end

---------------------------------------------------------------------
-- Left: Task box
---------------------------------------------------------------------

local taskPanel = autoScale(panel({
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.55, 0),
	Size = UDim2.fromOffset(280, 84),
	Parent = gui,
}))
local taskHeader = label({
	Font = THEME.TitleFont,
	TextColor3 = THEME.Gold,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -20, 0, 22),
	Position = UDim2.fromOffset(10, 6),
	MaxTextSize = 18,
	Parent = taskPanel,
})
local taskText = label({
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Size = UDim2.new(1, -20, 0, 46),
	Position = UDim2.fromOffset(10, 32),
	MaxTextSize = 17,
	Parent = taskPanel,
})

---------------------------------------------------------------------
-- Right: live video card (stats ke neeche)
---------------------------------------------------------------------

local videoCard = autoScale(panel({
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -12, 0.6, 0),
	Size = UDim2.fromOffset(260, 96),
	Visible = false,
	Parent = gui,
}))
label({
	Text = "📈 YOUR LATEST VIDEO",
	Font = THEME.TitleFont,
	TextColor3 = THEME.Gold,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -20, 0, 18),
	Position = UDim2.fromOffset(10, 6),
	MaxTextSize = 15,
	Parent = videoCard,
})
local videoTitle = label({
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -20, 0, 22),
	Position = UDim2.fromOffset(10, 26),
	MaxTextSize = 16,
	Parent = videoCard,
})
local videoViews = label({
	TextColor3 = THEME.Muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -20, 0, 18),
	Position = UDim2.fromOffset(10, 50),
	MaxTextSize = 15,
	Parent = videoCard,
})
local videoBarBack = create("Frame", {
	Size = UDim2.new(1, -20, 0, 10),
	Position = UDim2.fromOffset(10, 76),
	BackgroundColor3 = THEME.PanelLight,
	Parent = videoCard,
}, { corner(5) })
local videoBarFill = create("Frame", {
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = THEME.Good,
	Parent = videoBarBack,
}, { corner(5) })

local videoHideToken = 0
R.VideoProgress.OnClientEvent:Connect(function(title, views, total)
	videoCard.Visible = true
	videoTitle.Text = '"' .. tostring(title) .. '"'
	videoViews.Text = ("👀 %s / %s views"):format(fmt(views), fmt(total))
	tween(videoBarFill, 0.4, { Size = UDim2.fromScale(total > 0 and views / total or 0, 1) })
	videoHideToken += 1
	if views >= total then
		local token = videoHideToken
		task.delay(5, function()
			if token == videoHideToken then
				videoCard.Visible = false
			end
		end)
	end
end)

---------------------------------------------------------------------
-- Modals (ek time pe ek hi khulta hai)
---------------------------------------------------------------------

local openModal
local function newModal(width, height, props)
	props = props or {}
	props.AnchorPoint = Vector2.new(0.5, 0.5)
	props.Position = UDim2.fromScale(0.5, 0.53)
	props.Size = UDim2.fromOffset(width, height)
	props.Visible = false
	props.ZIndex = 5
	props.Parent = gui
	return autoScale(panel(props))
end

local function showModal(frame)
	if openModal and openModal ~= frame then
		openModal.Visible = false
	end
	openModal = frame
	frame.Visible = true
	local scale = frame:FindFirstChildOfClass("UIScale")
	scale.Scale = currentScale * 0.85
	tween(scale, 0.2, { Scale = currentScale })
end

local function hideModal(frame)
	frame.Visible = false
	if openModal == frame then
		openModal = nil
	end
end

local function closeButton(frame, onClose)
	return button({
		Text = "✕",
		Size = UDim2.fromOffset(36, 36),
		Position = UDim2.new(1, -46, 0, 10),
		Color = THEME.PanelLight,
		ZIndex = 10,
		Parent = frame,
	}, onClose or function()
		hideModal(frame)
	end)
end

---------------------------------------------------------------------
-- RECORD button (camera haath mein ho tab dikhta hai)
---------------------------------------------------------------------

local recordHolder = autoScale(create("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -24),
	Size = UDim2.fromOffset(220, 58),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = gui,
}))
button({
	Text = "🔴 RECORD  [R]",
	Size = UDim2.fromScale(1, 1),
	Color = Color3.fromRGB(220, 30, 50),
	MaxTextSize = 28,
	Radius = 29,
	Parent = recordHolder,
}, function()
	R.RequestRecording:FireServer()
end)

---------------------------------------------------------------------
-- Recording mini-game
---------------------------------------------------------------------

local recordModal = newModal(540, 300)
label({
	Text = "🔴 REC",
	Font = THEME.TitleFont,
	TextColor3 = THEME.Accent,
	Size = UDim2.new(1, -40, 0, 40),
	Position = UDim2.fromOffset(20, 14),
	MaxTextSize = 34,
	Parent = recordModal,
})
label({
	Text = "Hit SHOOT (or press SPACE) when the marker is in the green zone!",
	TextColor3 = THEME.Muted,
	Size = UDim2.new(1, -40, 0, 22),
	Position = UDim2.fromOffset(20, 58),
	MaxTextSize = 17,
	Parent = recordModal,
})
local shotLabel = label({
	Font = THEME.TitleFont,
	TextColor3 = THEME.Gold,
	Size = UDim2.new(1, -40, 0, 22),
	Position = UDim2.fromOffset(20, 88),
	MaxTextSize = 20,
	Parent = recordModal,
})
local track = create("Frame", {
	Size = UDim2.new(1, -60, 0, 40),
	Position = UDim2.fromOffset(30, 120),
	BackgroundColor3 = THEME.PanelLight,
	ClipsDescendants = true,
	Parent = recordModal,
}, { corner(10) })
local zone = create("Frame", {
	BackgroundColor3 = THEME.Good,
	Size = UDim2.fromScale(Config.Recording.ZoneWidth, 1),
	Parent = track,
}, { corner(8) })
local marker = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = THEME.Text,
	Size = UDim2.new(0, 6, 1, 0),
	ZIndex = 3,
	Parent = track,
})
local resultLabel = label({
	Font = THEME.TitleFont,
	Size = UDim2.new(1, -40, 0, 30),
	Position = UDim2.fromOffset(20, 170),
	MaxTextSize = 26,
	Parent = recordModal,
})

local recording = { Active = false, CanShoot = false, Shot = 0, Hits = 0, Start = 0, Zone = 0.5 }

local function markerPosition()
	local t = (os.clock() - recording.Start) * Config.Recording.MarkerSpeed
	local p = t % 2
	if p > 1 then
		p = 2 - p
	end
	return p
end

local function newZone()
	local w = Config.Recording.ZoneWidth
	recording.Zone = rng:NextNumber(w / 2 + 0.05, 1 - w / 2 - 0.05)
	zone.Position = UDim2.fromScale(recording.Zone - w / 2, 0)
	shotLabel.Text = ("SHOT %d / %d"):format(recording.Shot + 1, Config.Recording.Shots)
	recording.Start = os.clock()
	recording.CanShoot = true
end

local function finishRecording()
	shotLabel.Text = "🎬 THAT'S A WRAP!"
	local ok, success, hits = pcall(function()
		return R.SubmitRecording:InvokeServer(recording.Hits)
	end)
	if ok and success then
		local stars = string.rep("⭐", hits) .. string.rep("☆", Config.Recording.Shots - hits)
		resultLabel.Text = "Footage quality: " .. stars
		toast("🎞️ Footage saved! Now upload it on your PC 💻", "success")
	else
		resultLabel.Text = "⚠️ Recording failed, try again!"
	end
	task.wait(1.6)
	recording.Active = false
	hideModal(recordModal)
end

local function shoot()
	if not (recording.Active and recording.CanShoot) then
		return
	end
	recording.CanShoot = false
	local hit = math.abs(markerPosition() - recording.Zone) <= Config.Recording.ZoneWidth / 2
	if hit then
		recording.Hits += 1
		resultLabel.Text = "✅ PERFECT SHOT!"
		resultLabel.TextColor3 = THEME.Good
	else
		resultLabel.Text = "❌ Missed!"
		resultLabel.TextColor3 = THEME.Accent
	end
	recording.Shot += 1
	task.wait(0.7)
	resultLabel.TextColor3 = THEME.Text
	if recording.Shot >= Config.Recording.Shots then
		finishRecording()
	else
		resultLabel.Text = ""
		newZone()
	end
end

button({
	Text = "📸 SHOOT",
	AnchorPoint = Vector2.new(0.5, 0),
	Size = UDim2.fromOffset(220, 50),
	Position = UDim2.new(0.5, 0, 0, 230),
	MaxTextSize = 28,
	Parent = recordModal,
}, shoot)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.Space and recording.Active then
		shoot()
	elseif input.KeyCode == Enum.KeyCode.R and not recording.Active and player:GetAttribute("HoldingCamera") then
		R.RequestRecording:FireServer()
	end
end)

RunService.RenderStepped:Connect(function()
	if recording.Active and recording.CanShoot then
		marker.Position = UDim2.fromScale(markerPosition(), 0)
	end
end)

R.StartRecording.OnClientEvent:Connect(function()
	recording.Active = true
	recording.Shot = 0
	recording.Hits = 0
	resultLabel.Text = ""
	showModal(recordModal)
	newZone()
end)

---------------------------------------------------------------------
-- COMPUTER: boot → desktop → ViewTube Studio → upload → publish
---------------------------------------------------------------------

local computer = newModal(820, 500, { BackgroundColor3 = Color3.fromRGB(18, 18, 20), Radius = 18 })
local screen = create("Frame", {
	Size = UDim2.new(1, -24, 1, -24),
	Position = UDim2.fromOffset(12, 12),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	ClipsDescendants = true,
	Parent = computer,
}, { corner(10) })

local pages = {}
local function page(name, color)
	local frame = create("Frame", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color or Color3.fromRGB(0, 0, 0),
		Visible = false,
		Parent = screen,
	}, { corner(10) })
	pages[name] = frame
	return frame
end

local function showPage(name)
	for pageName, frame in pages do
		frame.Visible = pageName == name
	end
end

-- 1) Boot
local bootPage = page("Boot")
label({ Text = "🎬", Size = UDim2.fromOffset(120, 100), Position = UDim2.new(0.5, -60, 0.28, 0), MaxTextSize = 80, Parent = bootPage })
label({ Text = "ViewOS", Font = THEME.TitleFont, Size = UDim2.fromOffset(300, 40), Position = UDim2.new(0.5, -150, 0.5, 0), MaxTextSize = 36, Parent = bootPage })
local bootBarBack = create("Frame", {
	Size = UDim2.fromOffset(240, 6),
	Position = UDim2.new(0.5, -120, 0.66, 0),
	BackgroundColor3 = Color3.fromRGB(50, 50, 55),
	Parent = bootPage,
}, { corner(3) })
local bootBarFill = create("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = THEME.Text, Parent = bootBarBack }, { corner(3) })

-- 2) Desktop
local desktopPage = page("Desktop")
create("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(70, 40, 150), Color3.fromRGB(20, 110, 190)),
	Rotation = 35,
	Parent = desktopPage,
})
label({
	Text = "Good luck, creator! ✨",
	Font = THEME.TitleFont,
	TextTransparency = 0.6,
	Size = UDim2.fromOffset(500, 50),
	Position = UDim2.new(0.5, -250, 0.42, 0),
	MaxTextSize = 40,
	Parent = desktopPage,
})
local taskbar = create("Frame", {
	Size = UDim2.new(1, 0, 0, 40),
	Position = UDim2.new(0, 0, 1, -40),
	BackgroundColor3 = Color3.fromRGB(15, 15, 25),
	BackgroundTransparency = 0.2,
	Parent = desktopPage,
})
local clockLabel = label({
	Text = "",
	TextXAlignment = Enum.TextXAlignment.Right,
	Size = UDim2.fromOffset(120, 24),
	Position = UDim2.new(1, -132, 0, 8),
	MaxTextSize = 16,
	Parent = taskbar,
})

local openViewTube -- neeche define hoga

local function desktopIcon(order, emoji, caption, onOpen)
	local icon = create("TextButton", {
		Text = "",
		Size = UDim2.fromOffset(96, 96),
		Position = UDim2.fromOffset(20, 20 + (order - 1) * 106),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Parent = desktopPage,
	}, { corner(12) })
	label({ Text = emoji, Size = UDim2.new(1, 0, 0, 56), Position = UDim2.fromOffset(0, 6), MaxTextSize = 46, Parent = icon })
	label({ Text = caption, Size = UDim2.new(1, -8, 0, 22), Position = UDim2.fromOffset(4, 66), MaxTextSize = 15, Parent = icon })
	icon.MouseEnter:Connect(function()
		tween(icon, 0.1, { BackgroundTransparency = 0.8 })
	end)
	icon.MouseLeave:Connect(function()
		tween(icon, 0.1, { BackgroundTransparency = 1 })
	end)
	icon.Activated:Connect(onOpen)
end

local function desktopMessage(text)
	toast(text, "info")
end

desktopIcon(1, "▶️", PLATFORM, function()
	openViewTube()
end)
desktopIcon(2, "📁", "My Footage", function()
	desktopMessage("📁 Your raw footage gets uploaded through " .. PLATFORM .. "!")
end)
desktopIcon(3, "🗑️", "Recycle Bin", function()
	desktopMessage("🗑️ Recycle Bin is empty... for now 😏")
end)

button({
	Text = "⏻ Shut Down",
	Size = UDim2.fromOffset(130, 30),
	Position = UDim2.fromOffset(6, 5),
	Color = Color3.fromRGB(200, 40, 50),
	MaxTextSize = 16,
	Parent = taskbar,
}, function()
	hideModal(computer)
end)

-- 3) ViewTube (Studio, Upload, Uploading, Done)
local tubePage = page("ViewTube", THEME.PageBg)
local tubeHeader = create("Frame", {
	Size = UDim2.new(1, 0, 0, 50),
	BackgroundColor3 = THEME.Card,
	Parent = tubePage,
}, {
	create("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Color3.fromRGB(225, 225, 230), BorderSizePixel = 0 }),
})
local logo = create("Frame", {
	Size = UDim2.fromOffset(40, 28),
	Position = UDim2.fromOffset(14, 11),
	BackgroundColor3 = THEME.Brand,
	Parent = tubeHeader,
}, { corner(8) })
label({ Text = "▶", Size = UDim2.fromScale(1, 1), MaxTextSize = 18, Parent = logo })
label({
	Text = PLATFORM .. " Studio",
	Font = THEME.TitleFont,
	TextColor3 = THEME.DarkText,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.fromOffset(260, 30),
	Position = UDim2.fromOffset(62, 10),
	MaxTextSize = 24,
	Parent = tubeHeader,
})
button({
	Text = "✕",
	Size = UDim2.fromOffset(34, 34),
	Position = UDim2.new(1, -46, 0, 8),
	Color = Color3.fromRGB(230, 230, 235),
	TextColor3 = THEME.DarkText,
	MaxTextSize = 18,
	Parent = tubeHeader,
}, function()
	showPage("Desktop")
end)

local tubeViews = {}
local function tubeView(name)
	local frame = create("Frame", {
		Name = name,
		Size = UDim2.new(1, 0, 1, -50),
		Position = UDim2.fromOffset(0, 50),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = tubePage,
	})
	tubeViews[name] = frame
	return frame
end
local function showTubeView(name)
	for viewName, frame in tubeViews do
		frame.Visible = viewName == name
	end
end

local function card(props)
	props.BackgroundColor3 = THEME.Card
	return create("Frame", props, {
		corner(12),
		create("UIStroke", { Color = Color3.fromRGB(225, 225, 232), Thickness = 1 }),
	})
end

-- 3a) Studio (channel dashboard)
local studioView = tubeView("Studio")
local channelCard = card({ Size = UDim2.fromOffset(250, 330), Position = UDim2.fromOffset(16, 16), Parent = studioView })
local avatar = create("Frame", {
	Size = UDim2.fromOffset(84, 84),
	Position = UDim2.new(0.5, -42, 0, 18),
	BackgroundColor3 = THEME.Accent,
	Parent = channelCard,
}, { corner(42) })
local avatarEmoji = label({ Size = UDim2.fromScale(1, 1), MaxTextSize = 50, Parent = avatar })
local channelName = label({
	Font = THEME.TitleFont,
	TextColor3 = THEME.DarkText,
	Size = UDim2.new(1, -20, 0, 26),
	Position = UDim2.fromOffset(10, 110),
	MaxTextSize = 22,
	Parent = channelCard,
})
local channelSubs = label({
	TextColor3 = THEME.GreyText,
	Size = UDim2.new(1, -20, 0, 20),
	Position = UDim2.fromOffset(10, 138),
	MaxTextSize = 16,
	Parent = channelCard,
})
local channelStats = label({
	TextColor3 = THEME.GreyText,
	Size = UDim2.new(1, -20, 0, 40),
	Position = UDim2.fromOffset(10, 164),
	MaxTextSize = 15,
	Parent = channelCard,
})
local studioStatus = label({
	TextColor3 = THEME.Brand,
	Size = UDim2.new(1, -20, 0, 50),
	Position = UDim2.fromOffset(10, 206),
	MaxTextSize = 15,
	Parent = channelCard,
})

local videosCard = card({ Size = UDim2.new(1, -298, 0, 330), Position = UDim2.fromOffset(282, 16), Parent = studioView })
label({
	Text = "Your latest videos",
	Font = THEME.TitleFont,
	TextColor3 = THEME.DarkText,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -24, 0, 26),
	Position = UDim2.fromOffset(14, 12),
	MaxTextSize = 20,
	Parent = videosCard,
})
local videoList = create("Frame", {
	Size = UDim2.new(1, -24, 1, -56),
	Position = UDim2.fromOffset(12, 46),
	BackgroundTransparency = 1,
	Parent = videosCard,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
})

local function renderVideoList(recent)
	for _, child in videoList:GetChildren() do
		if child:IsA("Frame") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	if #recent == 0 then
		label({
			Text = "No videos yet. Upload your first one! 🚀",
			TextColor3 = THEME.GreyText,
			Size = UDim2.new(1, 0, 0, 30),
			MaxTextSize = 16,
			Parent = videoList,
		})
		return
	end
	for i, video in recent do
		local row = create("Frame", {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundColor3 = Color3.fromRGB(246, 246, 250),
			Parent = videoList,
		}, { corner(8) })
		local thumb = create("Frame", {
			Size = UDim2.fromOffset(64, 36),
			Position = UDim2.fromOffset(6, 5),
			BackgroundColor3 = THEME.Accent,
			Parent = row,
		}, {
			corner(6),
			create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 180, 40)), Rotation = 30 }),
		})
		label({ Text = "▶", Size = UDim2.fromScale(1, 1), MaxTextSize = 16, Parent = thumb })
		label({
			Text = tostring(video.Title),
			TextColor3 = THEME.DarkText,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -190, 1, -12),
			Position = UDim2.fromOffset(80, 6),
			MaxTextSize = 15,
			Parent = row,
		})
		label({
			Text = "👀 " .. fmt(video.Views or 0),
			TextColor3 = THEME.GreyText,
			TextXAlignment = Enum.TextXAlignment.Right,
			Size = UDim2.fromOffset(96, 30),
			Position = UDim2.new(1, -106, 0, 8),
			MaxTextSize = 15,
			Parent = row,
		})
	end
end

local function refreshChannelCard()
	local character = Characters.Get(player:GetAttribute("Character"))
	avatarEmoji.Text = character and character.Emoji or "🎬"
	avatar.BackgroundColor3 = character and character.Color or THEME.Accent
	channelName.Text = player.DisplayName
	channelSubs.Text = fmt(player:GetAttribute("Subscribers") or 0) .. " subscribers"
	channelStats.Text = ("👀 %s total views\n🎬 %s videos"):format(fmt(player:GetAttribute("Views") or 0), fmt(player:GetAttribute("VideosPosted") or 0))
end

-- 3b) Upload (thumbnail preview + title choose)
local uploadView = tubeView("Upload")
local thumbPreview = create("Frame", {
	Size = UDim2.fromOffset(320, 180),
	Position = UDim2.fromOffset(20, 20),
	BackgroundColor3 = THEME.Accent,
	ClipsDescendants = true,
	Parent = uploadView,
}, {
	corner(12),
	create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 70, 90), Color3.fromRGB(255, 190, 40)), Rotation = 25 }),
})
local thumbEmoji = label({ Size = UDim2.fromOffset(120, 90), Position = UDim2.fromOffset(100, 18), MaxTextSize = 70, Parent = thumbPreview })
local thumbTitle = label({
	Font = THEME.TitleFont,
	Size = UDim2.new(1, 0, 0, 52),
	Position = UDim2.new(0, 0, 1, -52),
	BackgroundTransparency = 0.35,
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	MaxTextSize = 18,
	Parent = thumbPreview,
})
create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }).Parent = thumbTitle
local qualityLabel = label({
	TextColor3 = THEME.DarkText,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.fromOffset(320, 24),
	Position = UDim2.fromOffset(20, 210),
	MaxTextSize = 17,
	Parent = uploadView,
})
label({
	Text = "📌 Tip: a catchy title gets way more views!",
	TextColor3 = THEME.GreyText,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.fromOffset(320, 20),
	Position = UDim2.fromOffset(20, 238),
	MaxTextSize = 14,
	Parent = uploadView,
})
button({
	Text = "← Back",
	Size = UDim2.fromOffset(110, 36),
	Position = UDim2.fromOffset(20, 340),
	Color = Color3.fromRGB(230, 230, 235),
	TextColor3 = THEME.DarkText,
	MaxTextSize = 18,
	Parent = uploadView,
}, function()
	openViewTube()
end)

label({
	Text = "Choose a title",
	Font = THEME.TitleFont,
	TextColor3 = THEME.DarkText,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.fromOffset(400, 28),
	Position = UDim2.fromOffset(362, 18),
	MaxTextSize = 22,
	Parent = uploadView,
})

local upload = { Selected = nil, Busy = false, Titles = {}, Cards = {} }

local function selectTitle(index)
	upload.Selected = index
	for i, titleCard in upload.Cards do
		local chosen = i == index
		titleCard.BackgroundColor3 = chosen and Color3.fromRGB(255, 235, 238) or THEME.Card
		titleCard:FindFirstChildOfClass("UIStroke").Color = chosen and THEME.Brand or Color3.fromRGB(225, 225, 232)
		titleCard:FindFirstChild("Radio").Text = chosen and "🔘" or "⚪"
	end
	thumbTitle.Text = index and upload.Titles[index] or "Pick a title →"
end

for i = 1, 3 do
	local titleCard = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromOffset(400, 62),
		Position = UDim2.fromOffset(362, 54 + (i - 1) * 72),
		BackgroundColor3 = THEME.Card,
		Parent = uploadView,
	}, {
		corner(12),
		create("UIStroke", { Color = Color3.fromRGB(225, 225, 232), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	label({ Name = "Radio", Text = "⚪", Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(10, 16), MaxTextSize = 20, Parent = titleCard })
	label({
		Name = "Title",
		TextColor3 = THEME.DarkText,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -60, 1, -12),
		Position = UDim2.fromOffset(48, 6),
		MaxTextSize = 17,
		Parent = titleCard,
	})
	titleCard.Activated:Connect(function()
		if not upload.Busy then
			selectTitle(i)
		end
	end)
	upload.Cards[i] = titleCard
end

local uploadStatus = label({
	TextColor3 = THEME.Brand,
	Size = UDim2.fromOffset(400, 22),
	Position = UDim2.fromOffset(362, 272),
	MaxTextSize = 16,
	Parent = uploadView,
})

-- 3c) Uploading
local uploadingView = tubeView("Uploading")
local uploadingTitle = label({
	Font = THEME.TitleFont,
	TextColor3 = THEME.DarkText,
	Size = UDim2.new(1, -80, 0, 34),
	Position = UDim2.new(0, 40, 0.22, 0),
	MaxTextSize = 26,
	Parent = uploadingView,
})
local uploadingStep = label({
	TextColor3 = THEME.GreyText,
	Size = UDim2.new(1, -80, 0, 24),
	Position = UDim2.new(0, 40, 0.36, 0),
	MaxTextSize = 18,
	Parent = uploadingView,
})
local progressBack = create("Frame", {
	Size = UDim2.new(1, -160, 0, 18),
	Position = UDim2.new(0, 80, 0.5, 0),
	BackgroundColor3 = Color3.fromRGB(225, 225, 232),
	Parent = uploadingView,
}, { corner(9) })
local progressFill = create("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = THEME.Brand, Parent = progressBack }, { corner(9) })
local progressPercent = label({
	Font = THEME.TitleFont,
	TextColor3 = THEME.DarkText,
	Size = UDim2.fromOffset(120, 30),
	Position = UDim2.new(0.5, -60, 0.58, 0),
	MaxTextSize = 24,
	Parent = uploadingView,
})
local uploadingFeedback = label({
	Font = THEME.TitleFont,
	TextColor3 = THEME.Brand,
	Size = UDim2.new(1, -80, 0, 26),
	Position = UDim2.new(0, 40, 0.7, 0),
	MaxTextSize = 20,
	Parent = uploadingView,
})

-- 3d) Done
local doneView = tubeView("Done")
label({ Text = "✅", Size = UDim2.fromOffset(100, 80), Position = UDim2.new(0.5, -50, 0.1, 0), MaxTextSize = 64, Parent = doneView })
label({
	Text = "Your video is LIVE!",
	Font = THEME.TitleFont,
	TextColor3 = THEME.DarkText,
	Size = UDim2.new(1, -80, 0, 40),
	Position = UDim2.new(0, 40, 0.32, 0),
	MaxTextSize = 34,
	Parent = doneView,
})
local doneTitle = label({
	TextColor3 = THEME.GreyText,
	Size = UDim2.new(1, -80, 0, 24),
	Position = UDim2.new(0, 40, 0.45, 0),
	MaxTextSize = 18,
	Parent = doneView,
})
label({
	Text = "Views are coming in. Watch your PC! 👀",
	TextColor3 = THEME.DarkText,
	Size = UDim2.new(1, -80, 0, 24),
	Position = UDim2.new(0, 40, 0.55, 0),
	MaxTextSize = 18,
	Parent = doneView,
})
button({
	Text = "Back to Studio",
	Size = UDim2.fromOffset(200, 44),
	Position = UDim2.new(0.5, -210, 0.72, 0),
	Color = Color3.fromRGB(230, 230, 235),
	TextColor3 = THEME.DarkText,
	MaxTextSize = 20,
	Parent = doneView,
}, function()
	openViewTube()
end)
button({
	Text = "Close PC",
	Size = UDim2.fromOffset(200, 44),
	Position = UDim2.new(0.5, 10, 0.72, 0),
	Color = THEME.Brand,
	MaxTextSize = 20,
	Parent = doneView,
}, function()
	hideModal(computer)
end)

-- Upload flow
local function openUpload()
	studioStatus.Text = "Checking footage..."
	local ok, success, titles, hits = pcall(function()
		return R.GetUploadOptions:InvokeServer()
	end)
	if not ok then
		studioStatus.Text = "⚠️ Couldn't reach the server"
		return
	end
	if not success then
		studioStatus.Text = tostring(titles)
		return
	end
	studioStatus.Text = ""
	upload.Titles = titles
	for i, titleCard in upload.Cards do
		titleCard:FindFirstChild("Title").Text = tostring(titles[i] or "")
	end
	local character = Characters.Get(player:GetAttribute("Character"))
	thumbEmoji.Text = character and character.Emoji or "🎬"
	local stars = string.rep("⭐", hits or 0) .. string.rep("☆", Config.Recording.Shots - (hits or 0))
	qualityLabel.Text = "🎞️ Footage quality: " .. stars
	uploadStatus.Text = ""
	selectTitle(nil)
	showTubeView("Upload")
end

local UPLOAD_STEPS = { "Uploading video...", "Processing HD...", "Checking copyright... ✅", "Publishing!" }

button({
	Text = "🚀 PUBLISH",
	Size = UDim2.fromOffset(400, 48),
	Position = UDim2.fromOffset(362, 300),
	Color = THEME.Brand,
	MaxTextSize = 24,
	Parent = uploadView,
}, function()
	if upload.Busy then
		return
	end
	if not upload.Selected then
		uploadStatus.Text = "👆 Pick a title first!"
		return
	end
	upload.Busy = true
	local ok, success, feedback = pcall(function()
		return R.UploadVideo:InvokeServer(upload.Selected)
	end)
	if not (ok and success) then
		uploadStatus.Text = "⚠️ Something went wrong, try again"
		upload.Busy = false
		return
	end

	local title = upload.Titles[upload.Selected]
	uploadingTitle.Text = '"' .. tostring(title) .. '"'
	uploadingFeedback.Text = feedback or ""
	progressFill.Size = UDim2.fromScale(0, 1)
	showTubeView("Uploading")

	local duration = Config.Video.UploadTime
	local start = os.clock()
	while os.clock() - start < duration do
		local p = math.clamp((os.clock() - start) / duration, 0, 1)
		progressFill.Size = UDim2.fromScale(p, 1)
		progressPercent.Text = math.floor(p * 100) .. "%"
		uploadingStep.Text = UPLOAD_STEPS[math.clamp(math.floor(p * #UPLOAD_STEPS) + 1, 1, #UPLOAD_STEPS)]
		RunService.RenderStepped:Wait()
	end
	progressFill.Size = UDim2.fromScale(1, 1)
	progressPercent.Text = "100%"

	doneTitle.Text = '"' .. tostring(title) .. '"'
	showTubeView("Done")
	upload.Busy = false
end)

-- Studio ka bada UPLOAD button
button({
	Text = "⬆  UPLOAD VIDEO",
	Size = UDim2.new(1, -24, 0, 46),
	Position = UDim2.new(0, 12, 1, -58),
	Color = THEME.Brand,
	MaxTextSize = 20,
	Parent = channelCard,
}, openUpload)

openViewTube = function()
	showPage("ViewTube")
	refreshChannelCard()
	studioStatus.Text = ""
	showTubeView("Studio")
	task.spawn(function()
		local ok, channel = pcall(function()
			return R.GetChannel:InvokeServer()
		end)
		renderVideoList(ok and channel and channel.Recent or {})
	end)
end

local booting = false
R.OpenComputer.OnClientEvent:Connect(function()
	if computer.Visible or booting then
		return
	end
	booting = true
	showModal(computer)
	if upload.Busy then
		showPage("ViewTube")
		booting = false
		return
	end
	showPage("Boot")
	bootBarFill.Size = UDim2.fromScale(0, 1)
	tween(bootBarFill, 1.2, { Size = UDim2.fromScale(1, 1) }).Completed:Wait()
	clockLabel.Text = os.date("%H:%M")
	showPage("Desktop")
	booting = false
end)

---------------------------------------------------------------------
-- SHOP: 2 tabs — 💵 GEAR (in-game paise) aur 💎 EXCLUSIVE (Robux)
-- Bade rang-birange cards, mota outline wala text, hara price button
---------------------------------------------------------------------

local MarketplaceService = game:GetService("MarketplaceService")

local GEAR_COLORS = {
	Phone = { Color3.fromRGB(150, 160, 175), Color3.fromRGB(95, 105, 120) },
	Tripod = { Color3.fromRGB(70, 210, 200), Color3.fromRGB(20, 140, 150) },
	Webcam = { Color3.fromRGB(80, 170, 255), Color3.fromRGB(30, 100, 220) },
	RingLight = { Color3.fromRGB(255, 220, 80), Color3.fromRGB(240, 150, 20) },
	VlogCam = { Color3.fromRGB(190, 120, 255), Color3.fromRGB(120, 50, 220) },
}
local BUY_GREEN = Color3.fromRGB(70, 210, 70)
local CARD_DISABLED = Color3.fromRGB(140, 140, 150)

local shopModal = newModal(680, 520, { BackgroundColor3 = Color3.fromRGB(250, 250, 252), Radius = 22 })
shopModal:FindFirstChildOfClass("UIStroke").Color = Color3.fromRGB(20, 20, 30)
shopModal:FindFirstChildOfClass("UIStroke").Thickness = 4
closeButton(shopModal)

-- Bada title (box ke upar se bahar nikla hua)
local shopTitle = outlined(label({
	Text = "🛒 Creator Shop!",
	Font = THEME.TitleFont,
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Size = UDim2.fromOffset(460, 70),
	Position = UDim2.new(0.5, -230, 0, -44),
	MaxTextSize = 56,
	ZIndex = 8,
	Parent = shopModal,
}), 4)
create("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(255, 240, 90), Color3.fromRGB(255, 150, 20)),
	Rotation = 90,
	Parent = shopTitle,
})

local shopStatus = outlined(label({
	Font = THEME.TitleFont,
	Size = UDim2.new(1, -40, 0, 26),
	Position = UDim2.new(0, 20, 1, -36),
	MaxTextSize = 20,
	Parent = shopModal,
}), 2)

local function setShopStatus(text, good)
	shopStatus.TextColor3 = good and Color3.fromRGB(120, 240, 120) or Color3.fromRGB(255, 110, 110)
	shopStatus.Text = text
end

-- Tabs
local tabs = {}
local function scrollArea()
	return create("ScrollingFrame", {
		Size = UDim2.new(1, -24, 1, -146),
		Position = UDim2.fromOffset(12, 96),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = Color3.fromRGB(120, 120, 130),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = shopModal,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
		create("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }),
	})
end
local gearScroll = scrollArea()
local exclusiveScroll = scrollArea()

local function selectTab(name)
	gearScroll.Visible = name == "Gear"
	exclusiveScroll.Visible = name == "Exclusive"
	for tabName, tabButton in tabs do
		local active = tabName == name
		tabButton.BackgroundColor3 = active and (tabName == "Gear" and BUY_GREEN or Color3.fromRGB(80, 150, 255))
			or Color3.fromRGB(200, 200, 210)
	end
end

local function tabButton(name, text, x)
	local tab = button({
		Text = text,
		Size = UDim2.fromOffset(190, 42),
		Position = UDim2.new(0.5, x, 0, 42),
		MaxTextSize = 22,
		Parent = shopModal,
	}, function()
		selectTab(name)
	end)
	create("UIStroke", { Color = Color3.fromRGB(20, 20, 30), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = tab })
	tab.TextStrokeTransparency = 0
	tabs[name] = tab
end
tabButton("Gear", "💵 GEAR", -196)
tabButton("Exclusive", "💎 EXCLUSIVE", 6)

-- Ek bada card
local function shopCard(parent, order, opts, onClick)
	local cardFrame = create("Frame", {
		LayoutOrder = order,
		Size = UDim2.new(1, -16, 0, 126),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Parent = parent,
	}, {
		corner(18),
		create("UIGradient", { Color = ColorSequence.new(opts.Colors[1], opts.Colors[2]), Rotation = 90 }),
		create("UIStroke", { Color = Color3.fromRGB(20, 20, 30), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	label({
		Text = opts.Emoji,
		Rotation = -8,
		Size = UDim2.fromOffset(104, 104),
		Position = UDim2.fromOffset(12, 11),
		MaxTextSize = 84,
		Parent = cardFrame,
	})
	if opts.Badge then
		outlined(label({
			Text = opts.Badge,
			Font = THEME.TitleFont,
			Rotation = -12,
			Size = UDim2.fromOffset(56, 40),
			Position = UDim2.fromOffset(78, 78),
			MaxTextSize = 34,
			Parent = cardFrame,
		}), 3)
	end
	outlined(label({
		Text = opts.Title,
		Font = THEME.TitleFont,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -310, 0, 40),
		Position = UDim2.fromOffset(128, 10),
		MaxTextSize = 34,
		Parent = cardFrame,
	}), 3)
	local description = outlined(label({
		Text = opts.Description,
		Font = THEME.TitleFont,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, -310, 0, 62),
		Position = UDim2.fromOffset(128, 54),
		MaxTextSize = 19,
		Parent = cardFrame,
	}), 2)
	local action = button({
		Text = "",
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(160, 60),
		Position = UDim2.new(1, -16, 0.5, 0),
		Color = BUY_GREEN,
		MaxTextSize = 30,
		Radius = 12,
		Parent = cardFrame,
	}, onClick)
	action.TextStrokeTransparency = 0
	create("UIStroke", { Color = Color3.fromRGB(20, 20, 30), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = action })
	return action, description
end

-- 💵 GEAR tab
local gearButtons = {}
for index, gear in Config.Gear do
	gearButtons[gear.Id] = shopCard(gearScroll, index, {
		Emoji = gear.Emoji,
		Title = gear.Name,
		Description = (gear.Description or "") .. "\n" .. Config.GearBonusText(gear),
		Colors = GEAR_COLORS[gear.Id] or { Color3.fromRGB(120, 200, 255), Color3.fromRGB(60, 120, 220) },
	}, function()
		local remote = player:GetAttribute("Owns_" .. gear.Id) and R.EquipGear or R.BuyGear
		local ok, success, message = pcall(function()
			return remote:InvokeServer(gear.Id)
		end)
		if ok then
			setShopStatus(tostring(message or ""), success)
		end
	end)
end

-- 💎 EXCLUSIVE tab (Robux)
local function promptRobux(item, isPass)
	if not item.Id or item.Id == 0 then
		setShopStatus("⚙️ Not set up yet! Add the ID in Config.lua", false)
		return
	end
	local ok = pcall(function()
		if isPass then
			MarketplaceService:PromptGamePassPurchase(player, item.Id)
		else
			MarketplaceService:PromptProductPurchase(player, item.Id)
		end
	end)
	if not ok then
		setShopStatus("⚠️ Couldn't open the purchase window", false)
	end
end

local passButtons = {}
local order = 0
for _, pass in Config.GamePasses do
	order += 1
	passButtons[pass.Key] = shopCard(exclusiveScroll, order, {
		Emoji = pass.Emoji,
		Badge = pass.Badge,
		Title = pass.Name,
		Description = pass.Description,
		Colors = pass.Colors,
	}, function()
		if not player:GetAttribute("Pass_" .. pass.Key) then
			promptRobux(pass, true)
		end
	end)
end
local productButtons = {}
for _, product in Config.Products do
	order += 1
	local action, description = shopCard(exclusiveScroll, order, {
		Emoji = product.Emoji,
		Badge = product.Badge,
		Title = product.Name,
		Description = product.Description,
		Colors = product.Colors,
	}, function()
		promptRobux(product, false)
	end)
	productButtons[product.Key] = { Button = action, Description = description, Product = product }
end

local function refreshShop()
	local money = player:GetAttribute("Money") or 0
	for _, gear in Config.Gear do
		local action = gearButtons[gear.Id]
		if gear.Kind == "Accessory" and player:GetAttribute("Owns_" .. gear.Id) then
			action.Text = "✅ OWNED"
			action.BackgroundColor3 = CARD_DISABLED
			action:SetAttribute("Disabled", true)
		elseif player:GetAttribute("Camera") == gear.Id then
			action.Text = "✅ EQUIPPED"
			action.BackgroundColor3 = CARD_DISABLED
			action:SetAttribute("Disabled", true)
		elseif player:GetAttribute("Owns_" .. gear.Id) then
			action.Text = "EQUIP"
			action.BackgroundColor3 = Color3.fromRGB(80, 150, 255)
			action:SetAttribute("Disabled", false)
		else
			action.Text = "$" .. fmt(gear.Price)
			action.BackgroundColor3 = money >= gear.Price and BUY_GREEN or Color3.fromRGB(230, 90, 90)
			action:SetAttribute("Disabled", false)
		end
	end
	for _, pass in Config.GamePasses do
		local action = passButtons[pass.Key]
		if player:GetAttribute("Pass_" .. pass.Key) then
			action.Text = "✅ OWNED"
			action.BackgroundColor3 = CARD_DISABLED
			action:SetAttribute("Disabled", true)
		else
			action.Text = "R$ " .. pass.Price
			action.BackgroundColor3 = BUY_GREEN
			action:SetAttribute("Disabled", false)
		end
	end
	for _, entry in productButtons do
		entry.Button.Text = "R$ " .. entry.Product.Price
		if entry.Product.Key == "ViralBoost" then
			local boosts = player:GetAttribute("ViralBoosts") or 0
			entry.Description.Text = entry.Product.Description .. (boosts > 0 and ("\n🚀 You have " .. boosts .. " ready!") or "")
		end
	end
end

local function openShop()
	if shopModal.Visible then
		hideModal(shopModal)
		return
	end
	shopStatus.Text = ""
	refreshShop()
	selectTab("Gear")
	showModal(shopModal)
	R.ShopOpened:FireServer()
end

-- 🛒 SHOP button (task box ke upar): chaukor icon + neeche naam
local shopButtonHolder = autoScale(create("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 14, 0.55, -104),
	Size = UDim2.fromOffset(80, 96),
	BackgroundTransparency = 1,
	Parent = gui,
}))
local shopGlow = create("Frame", {
	Size = UDim2.fromOffset(80, 80),
	BackgroundTransparency = 1,
	Parent = shopButtonHolder,
}, { corner(20) })
local shopButtonStroke = create("UIStroke", {
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Color = THEME.Gold,
	Thickness = 5,
	Transparency = 1,
	Parent = shopGlow,
})
local shopButton = button({
	Text = "🛒",
	Size = UDim2.fromOffset(72, 72),
	Position = UDim2.fromOffset(4, 4),
	Color = Color3.fromRGB(255, 255, 255),
	MaxTextSize = 48,
	Radius = 18,
	Parent = shopButtonHolder,
}, openShop)
create("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(255, 90, 90), Color3.fromRGB(200, 20, 40)),
	Rotation = 90,
	Parent = shopButton,
})
create("UIStroke", { Color = Color3.fromRGB(20, 20, 30), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = shopButton })
outlined(label({
	Text = "SHOP",
	Font = THEME.TitleFont,
	Size = UDim2.fromOffset(80, 22),
	Position = UDim2.fromOffset(0, 76),
	MaxTextSize = 20,
	Parent = shopButtonHolder,
}), 2.5)
local shopPulse = TweenService:Create(
	shopButtonStroke,
	TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{ Transparency = 0 }
)

---------------------------------------------------------------------
-- Tutorial marker: chhota gol transparent marker + patli halki line + distance
---------------------------------------------------------------------

local arrow = { Target = nil, Instances = {}, Part = nil, DistanceLabel = nil }

local function findStation(name)
	local map = workspace:FindFirstChild("Bedroom") or workspace:WaitForChild("Bedroom", 10)
	return map and map:FindFirstChild(name, true)
end

local function clearArrow()
	for _, instance in arrow.Instances do
		instance:Destroy()
	end
	arrow.Instances = {}
	arrow.Part = nil
	arrow.DistanceLabel = nil
end

local function setArrow(targetName)
	arrow.Target = targetName
	clearArrow()
	if not targetName then
		return
	end
	local part = findStation(targetName)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not part or not root or arrow.Target ~= targetName then
		return
	end

	local a0 = create("Attachment", { Position = Vector3.new(0, -1.5, 0), Parent = root })
	local a1 = create("Attachment", { Parent = part })
	local beam = create("Beam", {
		Attachment0 = a0,
		Attachment1 = a1,
		Width0 = 0.12,
		Width1 = 0.12,
		FaceCamera = true,
		LightEmission = 0.6,
		Color = ColorSequence.new(THEME.Gold),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(0.3, 0.55),
			NumberSequenceKeypoint.new(1, 0.55),
		}),
		Parent = root,
	})

	local billboard = create("BillboardGui", {
		Size = UDim2.fromOffset(64, 64),
		StudsOffset = Vector3.new(0, 2.6, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		Parent = part,
	})
	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(34, 34),
		Position = UDim2.new(0.5, 0, 0, 0),
		BackgroundColor3 = THEME.Gold,
		BackgroundTransparency = 0.35,
		Parent = billboard,
	}, {
		corner(17),
		create("UIStroke", { Color = THEME.Text, Thickness = 2, Transparency = 0.4 }),
	})
	label({ Text = "▼", Font = THEME.TitleFont, Size = UDim2.fromScale(1, 1), MaxTextSize = 16, TextTransparency = 0.1, Parent = dot })
	local distance = label({
		Font = THEME.TitleFont,
		TextStrokeTransparency = 0.5,
		TextTransparency = 0.15,
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.fromOffset(0, 38),
		MaxTextSize = 14,
		Parent = billboard,
	})
	TweenService:Create(
		billboard,
		TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ StudsOffset = Vector3.new(0, 3.2, 0) }
	):Play()

	arrow.Instances = { a0, a1, beam, billboard }
	arrow.Part = part
	arrow.DistanceLabel = distance
end

RunService.Heartbeat:Connect(function()
	if arrow.Part and arrow.DistanceLabel then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			arrow.DistanceLabel.Text = math.floor((root.Position - arrow.Part.Position).Magnitude) .. "m"
		end
	end
end)

player.CharacterAdded:Connect(function(character)
	character:WaitForChild("HumanoidRootPart")
	setArrow(arrow.Target)
end)

---------------------------------------------------------------------
-- Room mein player ka apna gear (sirf isi player ko dikhta hai)
---------------------------------------------------------------------

local gearFolder
local function localPart(props)
	props.Anchored = true
	props.CanCollide = false
	props.CanQuery = false
	props.CanTouch = false
	props.Material = props.Material or Enum.Material.SmoothPlastic
	local shape = props.Shape
	props.Shape = nil
	local p = Instance.new("Part")
	if shape then
		p.Shape = shape
	end
	for key, value in props do
		p[key] = value
	end
	p.Parent = gearFolder
	return p
end

local function rebuildGear()
	if gearFolder then
		gearFolder:Destroy()
	end
	local map = workspace:FindFirstChild("Bedroom")
	local desk = map and map:FindFirstChild("CameraDesk")
	if not desk then
		return
	end
	gearFolder = create("Folder", { Name = "MyGear", Parent = workspace })
	local floorY = 1
	local dark = Color3.fromRGB(30, 30, 30)

	-- Desk pe camera (jab haath mein nahi hai)
	if not player:GetAttribute("HoldingCamera") then
		local model = Config.CameraModels[player:GetAttribute("Camera")] or Config.CameraModels.Phone
		local top = desk.Position.Y + desk.Size.Y / 2
		local cameraPart = localPart({
			Size = model.Size,
			CFrame = CFrame.new(desk.Position.X, top + model.Size.Y / 2, desk.Position.Z) * CFrame.Angles(0, math.rad(-90), 0),
			Color = model.Color,
		})
		if player:GetAttribute("Camera") ~= "Phone" then
			localPart({
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.25, model.Size.Y * 0.6, model.Size.Y * 0.6),
				CFrame = cameraPart.CFrame * CFrame.new(0, 0, -model.Size.Z / 2 - 0.1) * CFrame.Angles(0, math.rad(90), 0),
				Material = Enum.Material.Glass,
				Color = Color3.fromRGB(40, 90, 160),
			})
		end
	end

	-- Tripod (room decor, kharidne ke baad)
	if player:GetAttribute("Owns_Tripod") then
		local x, z = -11.5, 12.5
		local top = Vector3.new(x, floorY + 4, z)
		for i = 0, 2 do
			local angle = math.rad(i * 120)
			local foot = Vector3.new(x + math.cos(angle) * 1.2, floorY, z + math.sin(angle) * 1.2)
			-- leg ki lambai Z axis pe, lookAt se foot se top ki taraf ghoomti hai
			localPart({ Size = Vector3.new(0.15, 0.15, (top - foot).Magnitude), CFrame = CFrame.lookAt((foot + top) / 2, top), Color = dark })
		end
		localPart({ Size = Vector3.new(0.25, 2, 0.25), Position = Vector3.new(x, floorY + 4.5, z), Color = dark })
		localPart({ Size = Vector3.new(0.8, 0.2, 0.8), Position = Vector3.new(x, floorY + 5.6, z), Color = dark })
	end

	-- Ring light (room decor, kharidne ke baad)
	if player:GetAttribute("Owns_RingLight") then
		local x, z = -12.5, 2.5
		localPart({ Size = Vector3.new(1.6, 0.2, 1.6), Position = Vector3.new(x, floorY + 0.1, z), Color = dark })
		localPart({ Size = Vector3.new(0.2, 6, 0.2), Position = Vector3.new(x, floorY + 3.1, z), Color = dark })
		local ring = localPart({
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.2, 3, 3),
			Position = Vector3.new(x, floorY + 7.4, z),
			Material = Enum.Material.Neon,
			Color = Color3.fromRGB(255, 255, 255),
		})
		create("PointLight", { Brightness = 1.2, Range = 14, Parent = ring })
	end
end

task.spawn(function()
	workspace:WaitForChild("Bedroom"):WaitForChild("CameraDesk")
	rebuildGear()
end)

---------------------------------------------------------------------
-- PC se udte hue gains: +12 👀  +3 👥  +$6 💰
---------------------------------------------------------------------

local FLOATERS = {
	Views = { Prefix = "+", Suffix = " 👀", X = -1.6 },
	Subscribers = { Prefix = "+", Suffix = " 👥", X = 0 },
	Money = { Prefix = "+$", Suffix = " 💰", X = 1.6 },
}

local lastValues = {}
for field in FLOATERS do
	lastValues[field] = player:GetAttribute(field) or 0
end

local function spawnFloater(field, amount)
	local map = workspace:FindFirstChild("Bedroom")
	local pc = map and map:FindFirstChild("PCStation")
	if not pc then
		return
	end
	local info = FLOATERS[field]
	local startOffset = Vector3.new(info.X + rng:NextNumber(-0.4, 0.4), 1.6, 0.6)
	local billboard = create("BillboardGui", {
		Adornee = pc,
		Size = UDim2.fromOffset(140, 40),
		StudsOffset = startOffset,
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 80,
		Parent = gui,
	})
	local text = label({
		Text = info.Prefix .. fmt(amount) .. info.Suffix,
		Font = THEME.TitleFont,
		TextColor3 = STAT_COLORS[field],
		TextStrokeTransparency = 0.2,
		TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		Size = UDim2.fromScale(1, 1),
		MaxTextSize = 30,
		Parent = billboard,
	})
	local scale = create("UIScale", { Scale = 0.4, Parent = text })
	tween(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	tween(billboard, 1.6, { StudsOffset = startOffset + Vector3.new(0, 4, 0) })
	task.delay(0.9, function()
		tween(text, 0.7, { TextTransparency = 1, TextStrokeTransparency = 1 })
	end)
	task.delay(1.7, function()
		billboard:Destroy()
	end)
end

---------------------------------------------------------------------
-- HUD refresh
---------------------------------------------------------------------

local function nextGoalText()
	local era = player:GetAttribute("Era") or 1
	if era > Config.LastPlayableEra then
		return "🎉 Era 1 complete! The City opens in the next update."
	end
	for _, gear in Config.Gear do
		if not player:GetAttribute("Owns_" .. gear.Id) then
			return ("Save $%s for a %s %s (%s)"):format(fmt(gear.Price), gear.Emoji, gear.Name, Config.GearBonusText(gear))
		end
	end
	return ("Reach %s subscribers to finish Era %d!"):format(fmt(Config.Eras[era].Goal), era)
end

local function updateTask()
	local step = player:GetAttribute("TutorialStep") or 1
	local stepInfo = TUTORIAL[step]
	if step == 5 then
		shopPulse:Play()
	else
		shopPulse:Cancel()
		shopButtonStroke.Transparency = 1
	end
	if stepInfo then
		taskHeader.Text = ("📌 TASK %d / %d"):format(step, #TUTORIAL)
		taskText.Text = stepInfo.Text
		if arrow.Target ~= stepInfo.Target then
			task.spawn(setArrow, stepInfo.Target)
		end
	else
		taskHeader.Text = "🎯 NEXT GOAL"
		taskText.Text = nextGoalText()
		if arrow.Target then
			setArrow(nil)
		end
	end
end

local function updateCounter()
	local map = workspace:FindFirstChild("Bedroom")
	local counter = map and map:FindFirstChild("SubCounter")
	local text = counter and counter:FindFirstChild("Text", true)
	if text then
		text.Text = ("👥 %s SUBSCRIBERS"):format(fmt(player:GetAttribute("Subscribers") or 0))
	end
end

local function updateHud()
	local era = player:GetAttribute("Era") or 1
	local subs = player:GetAttribute("Subscribers") or 0
	statWidgets.Subscribers.Value.Text = fmt(subs)
	statWidgets.Money.Value.Text = "$" .. fmt(player:GetAttribute("Money") or 0)
	statWidgets.Views.Value.Text = fmt(player:GetAttribute("Views") or 0)

	local shownEra = math.min(era, Config.LastPlayableEra)
	local info = Config.Eras[shownEra]
	if era > Config.LastPlayableEra then
		eraTitle.Text = ("✅ ERA %d COMPLETE · %s"):format(shownEra, info.Name:upper())
		barText.Text = "More eras coming soon!"
		tween(barFill, 0.4, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = THEME.Gold })
	else
		eraTitle.Text = ("ERA %d · %s"):format(shownEra, info.Name:upper())
		barText.Text = ("%s / %s subscribers"):format(fmt(subs), fmt(info.Goal))
		tween(barFill, 0.4, { Size = UDim2.fromScale(math.clamp(subs / info.Goal, 0, 1), 1) })
	end

	recordHolder.Visible = player:GetAttribute("HoldingCamera") == true and not recording.Active
	updateTask()
	updateCounter()
	if shopModal.Visible then
		refreshShop()
	end
	if computer.Visible and pages.ViewTube.Visible then
		refreshChannelCard()
	end
end

player.AttributeChanged:Connect(function(name)
	if FLOATERS[name] then
		local value = player:GetAttribute(name) or 0
		local delta = value - (lastValues[name] or 0)
		lastValues[name] = value
		if delta > 0 then
			spawnFloater(name, delta)
			pulseStat(name)
		end
	end
	if name == "Camera" or name == "HoldingCamera" or name:sub(1, 5) == "Owns_" then
		rebuildGear()
	end
	updateHud()
end)

-- Recording khatam hone pe RECORD button wapas dikhao
RunService.Heartbeat:Connect(function()
	local shouldShow = player:GetAttribute("HoldingCamera") == true and not recording.Active
	if recordHolder.Visible ~= shouldShow then
		recordHolder.Visible = shouldShow
	end
end)

R.Notify.OnClientEvent:Connect(toast)

workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
updateScale()
updateHud()
