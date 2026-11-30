-- GameUI (LocalScript)
-- Creator choose karne ke baad ki saari UI:
--   • Stats (top-right corner): Subscribers, Money, Views
--   • Notifications (top-center)
--   • Left: SHOP + TASKS buttons, tutorial marker, RECORD button
--   • Recording mini-game
--   • Computer: boot → desktop → ViewTube Studio → upload → publish
--   • Shop: 💵 Gear (11 categories × 8 levels) + 💎 Exclusive (Robux)
--   • Tasks: Era progress, current task, milestones (CLAIM rewards)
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
	"ClaimMilestone",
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
	IgnoreGuiInset = true, -- stats ekdum top-right corner mein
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
	Position = UDim2.new(1, -10, 0, 8),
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
		Font = Enum.Font.LuckiestGuy,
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
	Position = UDim2.new(0.5, 0, 0, 14),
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
local blur = create("BlurEffect", { Name = "GameUIBlur", Size = 0, Parent = game:GetService("Lighting") })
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
	tween(blur, 0.25, { Size = 14 })
	local scale = frame:FindFirstChildOfClass("UIScale")
	scale.Scale = currentScale * 0.85
	tween(scale, 0.2, { Scale = currentScale })
end

local function hideModal(frame)
	frame.Visible = false
	if openModal == frame then
		openModal = nil
		tween(blur, 0.25, { Size = 0 })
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
-- SHOP: 💵 GEAR (11 categories × 8 levels) + 💎 EXCLUSIVE (Robux)
--   • Upar category bar (right slide)
--   • Products lambe (vertical) cards mein, ek line mein. Right slide = aur products
--   • ◀ ▶ arrows, upar paisa, equipped pe gold border, locked pe 🔒
---------------------------------------------------------------------

local MarketplaceService = game:GetService("MarketplaceService")

local BUY_GREEN = Color3.fromRGB(80, 225, 60)
local ROBUX_PINK = Color3.fromRGB(230, 70, 230)
local CANT_AFFORD = Color3.fromRGB(230, 90, 90)
local CARD_DISABLED = Color3.fromRGB(140, 140, 150)
local OUTLINE = Color3.fromRGB(20, 20, 30)
local GOLD = Color3.fromRGB(255, 205, 40)

local CARD_WIDTH = 214
local CARD_HEIGHT = 360
local CARD_GAP = 14

local function strokeBorder(target, thickness)
	return create("UIStroke", { Color = OUTLINE, Thickness = thickness or 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = target })
end

-- Tier ke hisaab se card ka gradient
local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 70)),
	ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 180, 40)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(120, 230, 60)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(40, 200, 255)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(140, 80, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 70, 200)),
})
local function tierGradient(tier)
	local info = Config.Tiers[tier]
	if info.Rainbow then
		return RAINBOW
	end
	local base = tier == 3 and Color3.fromRGB(90, 95, 120) or info.Color
	return ColorSequence.new(base:Lerp(Color3.new(1, 1, 1), 0.3), base:Lerp(Color3.new(0, 0, 0), 0.3))
end

local DISPLAY_FONT = Enum.Font.LuckiestGuy

-- Cartoon store jaisa popup: upar gradient header (chalti stripes), bada title, laal X
local function fancyModal(width, height, emoji, titleText, color1, color2)
	local modal = newModal(width, height, { BackgroundColor3 = Color3.fromRGB(32, 30, 44), Radius = 16 })
	local outer = modal:FindFirstChildOfClass("UIStroke")
	outer.Color = OUTLINE
	outer.Thickness = 5

	local header = create("Frame", {
		Size = UDim2.new(1, -12, 0, 76),
		Position = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		ClipsDescendants = true,
		Parent = modal,
	}, {
		corner(12),
		create("UIGradient", { Color = ColorSequence.new(color1, color2), Rotation = 90 }),
	})
	strokeBorder(header, 3)
	-- Diagonal stripes jo dheere-dheere chalti hain
	local stripes = create("Frame", { Size = UDim2.new(2, 0, 1, 0), BackgroundTransparency = 1, Parent = header })
	for i = 0, 15 do
		create("Frame", {
			Size = UDim2.fromOffset(34, 220),
			Position = UDim2.new(0, i * 110, 0.5, -110),
			Rotation = 30,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.86,
			BorderSizePixel = 0,
			Parent = stripes,
		})
	end
	TweenService:Create(stripes, TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Position = UDim2.fromOffset(-110, 0) }):Play()
	-- Header ke neeche halka andhera (depth)
	create("Frame", {
		Size = UDim2.new(1, 0, 0.45, 0),
		Position = UDim2.fromScale(0, 0.55),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = header,
	})

	label({ Text = emoji, Rotation = -8, Size = UDim2.fromOffset(64, 64), Position = UDim2.fromOffset(12, 6), MaxTextSize = 52, ZIndex = 3, Parent = header })
	outlined(label({
		Text = titleText,
		Font = DISPLAY_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(0.55, 0, 0, 54),
		Position = UDim2.fromOffset(82, 12),
		MaxTextSize = 46,
		ZIndex = 3,
		Parent = header,
	}), 4)

	local close = button({
		Text = "X",
		Font = DISPLAY_FONT,
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(58, 58),
		Position = UDim2.new(1, -9, 0.5, 0),
		Color = Color3.fromRGB(240, 40, 40),
		MaxTextSize = 40,
		Radius = 10,
		ZIndex = 4,
		Parent = header,
	}, function()
		hideModal(modal)
	end)
	close.TextStrokeTransparency = 0
	create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 190, 190)), Rotation = 90, Parent = close })
	strokeBorder(close, 3)
	return modal, header
end

-- Purane code ke liye (ab use nahi hota)
local function bigTitle() end

local shopModal, shopHeader = fancyModal(860, 580, "🛒", "Creator Shop", Color3.fromRGB(240, 110, 255), Color3.fromRGB(150, 30, 210))

-- Upar-left: aapka paisa
local shopMoney = outlined(label({
	Font = DISPLAY_FONT,
	TextColor3 = Color3.fromRGB(120, 245, 70),
	TextXAlignment = Enum.TextXAlignment.Right,
	Size = UDim2.fromOffset(200, 40),
	Position = UDim2.new(1, -230, 1, -42),
	MaxTextSize = 30,
	Parent = shopModal,
}), 3)

local shopStatus = outlined(label({
	Font = THEME.TitleFont,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -260, 0, 28),
	Position = UDim2.new(0, 20, 1, -38),
	MaxTextSize = 20,
	Parent = shopModal,
}), 2)
local function setShopStatus(text, good)
	shopStatus.TextColor3 = good and Color3.fromRGB(120, 240, 120) or Color3.fromRGB(255, 110, 110)
	shopStatus.Text = text
end

-- Vertical scroll (Tasks section use karta hai)
local function scrollArea(parent, top)
	return create("ScrollingFrame", {
		Size = UDim2.new(1, -24, 1, -(top + 48)),
		Position = UDim2.fromOffset(12, top),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = Color3.fromRGB(120, 120, 130),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = parent,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
		create("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }),
	})
end

-- Horizontal row (right slide) + ◀ ▶ arrows
local function slider(parent, top, height, gap, sidePad)
	local frame = create("ScrollingFrame", {
		Size = UDim2.new(1, -2 * sidePad, 0, height),
		Position = UDim2.fromOffset(sidePad, top),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Color3.fromRGB(150, 150, 160),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollingDirection = Enum.ScrollingDirection.X,
		Visible = false,
		Parent = parent,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, gap),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
	})

	local function scrollBy(amount)
		local maxX = math.max(0, frame.AbsoluteCanvasSize.X - frame.AbsoluteWindowSize.X)
		local target = math.clamp(frame.CanvasPosition.X + amount, 0, maxX)
		tween(frame, 0.3, { CanvasPosition = Vector2.new(target, 0) })
	end

	local arrows = {}
	for _, side in { -1, 1 } do
		local arrowButton = button({
			Text = side < 0 and "◀" or "▶",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(34, 34),
			Position = side < 0 and UDim2.fromOffset(sidePad - 4, top + height / 2) or UDim2.new(1, -(sidePad - 4), 0, top + height / 2),
			Color = Color3.fromRGB(255, 255, 255),
			TextColor3 = OUTLINE,
			MaxTextSize = 18,
			Radius = 17,
			ZIndex = 9,
			Visible = false,
			Parent = parent,
		}, function()
			scrollBy(side * frame.AbsoluteWindowSize.X * 0.7)
		end)
		strokeBorder(arrowButton, 2.5)
		arrows[side] = arrowButton
	end

	local active = false
	local function updateArrows()
		local maxX = frame.AbsoluteCanvasSize.X - frame.AbsoluteWindowSize.X
		arrows[-1].Visible = active and frame.CanvasPosition.X > 4
		arrows[1].Visible = active and frame.CanvasPosition.X < maxX - 4
	end
	frame:GetPropertyChangedSignal("CanvasPosition"):Connect(updateArrows)
	frame:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(updateArrows)

	return {
		Frame = frame,
		SetVisible = function(visible)
			active = visible
			frame.Visible = visible
			updateArrows()
		end,
		ScrollTo = function(x)
			-- Layout ek frame baad banta hai, isliye thoda ruk ke scroll karo
			task.delay(0.05, function()
				local maxX = math.max(0, frame.AbsoluteCanvasSize.X - frame.AbsoluteWindowSize.X)
				frame.CanvasPosition = Vector2.new(math.clamp(x, 0, maxX), 0)
				updateArrows()
			end)
		end,
	}
end

local categorySlider = slider(shopModal, 90, 48, 8, 24)
local gearSlider = slider(shopModal, 144, CARD_HEIGHT + 14, CARD_GAP, 24)
local exclusiveSlider = slider(shopModal, 96, CARD_HEIGHT + 14, CARD_GAP, 24)

-- Tabs
local tabs = {}
local currentTab = "Gear"
local function selectTab(name)
	currentTab = name
	categorySlider.SetVisible(name == "Gear")
	gearSlider.SetVisible(name == "Gear")
	exclusiveSlider.SetVisible(name == "Exclusive")
	for tabName, tab in tabs do
		local active = tabName == name
		tab.BackgroundColor3 = active and (tabName == "Gear" and BUY_GREEN or ROBUX_PINK) or Color3.fromRGB(110, 105, 130)
	end
end
local function tabButton(name, text, x)
	local tab = button({
		Text = text,
		Font = DISPLAY_FONT,
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(150, 44),
		Position = UDim2.new(1, x, 0.5, 0),
		MaxTextSize = 22,
		ZIndex = 4,
		Parent = shopHeader,
	}, function()
		selectTab(name)
	end)
	strokeBorder(tab)
	tab.TextStrokeTransparency = 0
	tabs[name] = tab
end
tabButton("Gear", "💵 GEAR", -236)
tabButton("Exclusive", "💎 ROBUX", -78)

-- Ek lamba (vertical) product card — trading-card style
--   naam + rarity (upar), glow ke saath bada icon/image (beech), stat bar, bada button
local function productCard(parent, order, opts, onClick)
	local holder = create("Frame", {
		LayoutOrder = order,
		Size = UDim2.fromOffset(CARD_WIDTH, CARD_HEIGHT),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	local cardScale = create("UIScale", { Parent = holder })
	local cardFrame = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		ClipsDescendants = true,
		Parent = holder,
	}, {
		corner(14),
		create("UIGradient", { Color = opts.Gradient or ColorSequence.new(opts.Colors[1], opts.Colors[2]), Rotation = opts.Gradient and 60 or 90 }),
	})
	local cardStroke = strokeBorder(cardFrame, 4)

	-- Andar ki chamakdar patli border
	local inner = create("Frame", {
		Size = UDim2.new(1, -10, 1, -10),
		Position = UDim2.fromOffset(5, 5),
		BackgroundTransparency = 1,
		Parent = cardFrame,
	}, { corner(10) })
	create("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Thickness = 2, Transparency = 0.45, Parent = inner })

	-- Neeche ki taraf andhera (depth)
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Parent = cardFrame,
	}, {
		create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.55, 0.85),
				NumberSequenceKeypoint.new(1, 0.45),
			}),
			Rotation = 90,
		}),
	})

	-- Naam
	outlined(label({
		Text = opts.Title,
		Font = DISPLAY_FONT,
		Size = UDim2.new(1, -16, 0, 40),
		Position = UDim2.fromOffset(8, 12),
		MaxTextSize = 28,
		ZIndex = 3,
		Parent = cardFrame,
	}), 3)
	-- Rarity (rangeen gradient text)
	local rarity = outlined(label({
		Text = opts.TopText or "",
		Font = DISPLAY_FONT,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Size = UDim2.new(1, -16, 0, 24),
		Position = UDim2.fromOffset(8, 50),
		MaxTextSize = 20,
		ZIndex = 3,
		Parent = cardFrame,
	}), 2.5)
	create("UIGradient", { Color = opts.RarityGradient or ColorSequence.new(opts.TopColor or GOLD, Color3.fromRGB(255, 255, 255)), Rotation = 0, Parent = rarity })

	-- Glow + icon / image
	for i, size in { 190, 140 } do
		create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			Position = UDim2.new(0.5, 0, 0, 170),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = i == 1 and 0.88 or 0.8,
			Parent = cardFrame,
		}, { corner(size) })
	end
	local art
	if opts.Image then
		art = create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(170, 170),
			Position = UDim2.new(0.5, 0, 0, 168),
			BackgroundTransparency = 1,
			Image = opts.Image,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 2,
			Parent = cardFrame,
		})
	else
		art = label({
			Text = opts.Emoji,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = -8,
			Size = UDim2.fromOffset(150, 130),
			Position = UDim2.new(0.5, 0, 0, 168),
			MaxTextSize = 110,
			ZIndex = 2,
			Parent = cardFrame,
		})
	end
	TweenService:Create(
		art,
		TweenInfo.new(1.3 + (order % 3) * 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Rotation = 6, Position = UDim2.new(0.5, 0, 0, 160) }
	):Play()
	if opts.Badge then
		outlined(label({
			Text = opts.Badge,
			Font = DISPLAY_FONT,
			Rotation = -12,
			Size = UDim2.fromOffset(64, 46),
			Position = UDim2.new(0.5, 30, 0, 196),
			MaxTextSize = 40,
			ZIndex = 3,
			Parent = cardFrame,
		}), 3)
	end

	-- Chhota description (exclusive cards / viral boost count)
	local description = outlined(label({
		Text = opts.Description or "",
		Font = THEME.TitleFont,
		Size = UDim2.new(1, -20, 0, 18),
		Position = UDim2.fromOffset(10, 238),
		MaxTextSize = 14,
		ZIndex = 3,
		Visible = opts.ShowDescription == true,
		Parent = cardFrame,
	}), 1.5)

	-- Stat bar:  x1.25 Views
	local statBar = create("Frame", {
		Size = UDim2.new(1, -20, 0, 44),
		Position = UDim2.fromOffset(10, 258),
		BackgroundColor3 = Color3.fromRGB(20, 20, 30),
		BackgroundTransparency = 0.25,
		ZIndex = 3,
		Parent = cardFrame,
	}, { corner(10) })
	strokeBorder(statBar, 2.5)
	outlined(label({
		Text = opts.StatText or "",
		RichText = true,
		Font = DISPLAY_FONT,
		Size = UDim2.new(1, -12, 1, -8),
		Position = UDim2.fromOffset(6, 4),
		MaxTextSize = 26,
		ZIndex = 4,
		Parent = statBar,
	}), 2.5)

	-- Locked overlay
	local overlay = create("Frame", {
		Size = UDim2.new(1, 0, 0, 304),
		BackgroundColor3 = Color3.fromRGB(10, 10, 15),
		BackgroundTransparency = 0.4,
		Visible = false,
		ZIndex = 6,
		Parent = cardFrame,
	}, { corner(14) })
	local overlayText = outlined(label({
		Font = DISPLAY_FONT,
		Size = UDim2.new(1, -20, 0, 100),
		Position = UDim2.fromOffset(10, 110),
		MaxTextSize = 22,
		ZIndex = 7,
		Parent = overlay,
	}), 2.5)

	-- Bada button
	local action = button({
		Text = "",
		Font = DISPLAY_FONT,
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.new(1, -20, 0, 46),
		Position = UDim2.new(0.5, 0, 1, -8),
		Color = BUY_GREEN,
		MaxTextSize = 28,
		Radius = 10,
		ZIndex = 8,
		Parent = cardFrame,
	}, onClick)
	action.TextStrokeTransparency = 0
	create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(185, 185, 185)), Rotation = 90, Parent = action })
	strokeBorder(action, 3)

	holder.MouseEnter:Connect(function()
		tween(cardScale, 0.12, { Scale = 1.04 })
	end)
	holder.MouseLeave:Connect(function()
		tween(cardScale, 0.12, { Scale = 1 })
	end)

	return {
		Button = action,
		Description = description,
		Stroke = cardStroke,
		Overlay = overlay,
		OverlayText = overlayText,
		Bounce = function()
			cardScale.Scale = 1.12
			tween(cardScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		end,
	}
end

local function setButton(card, text, color, disabled)
	card.Button.Text = text
	card.Button.BackgroundColor3 = color
	card.Button:SetAttribute("Disabled", disabled)
end

-- 💵 GEAR
local currentCategory = Config.GearCategories[1].Id
local categoryChips = {}
local gearCards = {} -- [itemId] = card (sirf current category)

local function gearAction(item)
	local owned = player:GetAttribute("Owns_" .. item.Id)
	local remote = owned and R.EquipGear or R.BuyGear
	local ok, success, message = pcall(function()
		return remote:InvokeServer(item.Id)
	end)
	if ok then
		setShopStatus(tostring(message or ""), success)
		if success and gearCards[item.Id] then
			gearCards[item.Id].Bounce()
		end
	end
end

local function refreshGearCards()
	local money = player:GetAttribute("Money") or 0
	for itemId, card in gearCards do
		local item = Config.GetGear(itemId)
		local owned = player:GetAttribute("Owns_" .. itemId)
		local equipped = player:GetAttribute("Equip_" .. item.Category) == itemId
		local unlocked = Config.IsTierUnlocked(item, function(id)
			return player:GetAttribute("Owns_" .. id) == true
		end)

		card.Stroke.Color = equipped and GOLD or OUTLINE
		card.Stroke.Thickness = equipped and 5 or 3
		card.Overlay.Visible = not owned and not unlocked
		if item.Tier > 1 then
			card.OverlayText.Text = ("🔒\nBuy any LV %d\n%s first"):format(item.Tier - 1, item.Category)
		end

		if equipped then
			setButton(card, "Equipped", Color3.fromRGB(255, 200, 40), true)
		elseif owned then
			setButton(card, "Equip", BUY_GREEN, false)
		elseif not unlocked then
			setButton(card, "🔒 $" .. fmt(item.Price), Color3.fromRGB(120, 120, 130), false)
		elseif money >= item.Price then
			setButton(card, "$" .. fmt(item.Price), BUY_GREEN, false)
		else
			setButton(card, "$" .. fmt(item.Price), Color3.fromRGB(175, 175, 185), false)
		end
	end
end

local function showCategory(categoryId, autoScroll)
	currentCategory = categoryId
	for id, chip in categoryChips do
		local active = id == categoryId
		chip.BackgroundColor3 = active and Color3.fromRGB(255, 200, 40) or Color3.fromRGB(70, 66, 92)
		chip.TextColor3 = Color3.fromRGB(255, 255, 255)
		chip.TextStrokeTransparency = 0
	end
	for _, child in gearSlider.Frame:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	gearCards = {}
	local category = Config.GetCategory(categoryId)
	for _, itemId in category.ItemIds do
		local item = Config.GetGear(itemId)
		local tier = Config.Tiers[item.Tier]
		gearCards[itemId] = productCard(gearSlider.Frame, (item.Tier - 1) * 2 + item.Variant, {
			Emoji = (tier.Brainrot and "🧠" or "") .. item.Emoji,
			Image = Config.GearImages and Config.GearImages[itemId],
			TopText = tier.Name,
			RarityGradient = tier.Rainbow and RAINBOW or ColorSequence.new(tier.Color:Lerp(Color3.new(1, 1, 1), 0.55), tier.Color:Lerp(Color3.new(1, 1, 1), 0.15)),
			Title = item.Name,
			StatText = item.Tier == 1 and '<font color="#FFE14D">Starter</font> Gear'
				or ('<font color="#6CFF3A">x%s</font> Views'):format(tostring(item.Multiplier)),
			Gradient = tierGradient(item.Tier),
		}, function()
			gearAction(item)
		end)
	end
	refreshGearCards()

	-- Equipped item ke baad wala card dikhao (agla upgrade)
	if autoScroll ~= false then
		local equipped = Config.GetGear(player:GetAttribute("Equip_" .. categoryId) or "")
		-- equipped item ka index (har level mein 2 cards)
		local index = equipped and math.max(0, (equipped.Tier - 1) * 2 + equipped.Variant - 1) or 0
		gearSlider.ScrollTo(index * (CARD_WIDTH + CARD_GAP))
	end
end

for index, category in Config.GearCategories do
	local chip = button({
		LayoutOrder = index,
		Text = category.Emoji .. " " .. category.Name,
		Font = DISPLAY_FONT,
		Size = UDim2.fromOffset(128, 40),
		Color = Color3.fromRGB(70, 66, 92),
		MaxTextSize = 18,
		Radius = 10,
		Parent = categorySlider.Frame,
	}, function()
		showCategory(category.Id)
	end)
	strokeBorder(chip, 2.5)
	categoryChips[category.Id] = chip
end

-- 💎 EXCLUSIVE (Robux)
local RIBBONS = { DoubleViews = "🔥 POPULAR", VIP = "👑 BEST VALUE", ViralBoost = "⚡ HOT" }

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

local passCards = {}
local productCards = {}
do
	local order = 0
	for _, pass in Config.GamePasses do
		order += 1
		passCards[pass.Key] = productCard(exclusiveSlider.Frame, order, {
			Emoji = pass.Emoji,
			Badge = pass.Badge,
			TopText = RIBBONS[pass.Key] or "♾️ FOREVER",
			TopColor = GOLD,
			Title = pass.Name,
			Description = pass.Description,
			ShowDescription = true,
			StatText = pass.Key == "VIP" and '<font color="#6CFF3A">+50%</font> Subs' or ('<font color="#6CFF3A">x2</font> %s'):format(pass.Key == "DoubleViews" and "Views" or "Money"),
			Colors = pass.Colors,
		}, function()
			if not player:GetAttribute("Pass_" .. pass.Key) then
				promptRobux(pass, true)
			end
		end)
	end
	for _, product in Config.Products do
		order += 1
		productCards[product.Key] = {
			Card = productCard(exclusiveSlider.Frame, order, {
				Emoji = product.Emoji,
				Badge = product.Badge,
				TopText = RIBBONS[product.Key] or "🔁 BUY ANYTIME",
				TopColor = GOLD,
				Title = product.Name,
				Description = product.Description,
				ShowDescription = true,
				StatText = product.Key == "ViralBoost" and '<font color="#6CFF3A">x5</font> Views' or ('<font color="#6CFF3A">+$%s</font>'):format(fmt(product.Amount or 0)),
				Colors = product.Colors,
			}, function()
				promptRobux(product, false)
			end),
			Product = product,
		}
	end
end

local function refreshShop()
	shopMoney.Text = "💵 $" .. fmt(player:GetAttribute("Money") or 0)
	refreshGearCards()
	for _, pass in Config.GamePasses do
		local card = passCards[pass.Key]
		local owned = player:GetAttribute("Pass_" .. pass.Key)
		card.Stroke.Color = owned and GOLD or OUTLINE
		card.Stroke.Thickness = owned and 5 or 3
		if owned then
			setButton(card, "✅ OWNED", CARD_DISABLED, true)
		else
			setButton(card, "R$ " .. pass.Price, ROBUX_PINK, false)
		end
	end
	for _, entry in productCards do
		setButton(entry.Card, "R$ " .. entry.Product.Price, ROBUX_PINK, false)
		if entry.Product.Key == "ViralBoost" then
			local boosts = player:GetAttribute("ViralBoosts") or 0
			entry.Card.Description.Text = boosts > 0 and ("🚀 You have " .. boosts .. " ready!") or entry.Product.Description
		end
	end
end

local function openShop()
	if shopModal.Visible then
		hideModal(shopModal)
		return
	end
	shopStatus.Text = ""
	showModal(shopModal)
	selectTab(currentTab)
	showCategory(currentCategory)
	refreshShop()
	R.ShopOpened:FireServer()
end

---------------------------------------------------------------------
-- 📋 TASKS: Era progress, current task, milestones (CLAIM rewards)
---------------------------------------------------------------------

local tasksModal = fancyModal(720, 580, "📋", "Creator Tasks", Color3.fromRGB(110, 210, 255), Color3.fromRGB(30, 100, 220))

local tasksStatus = outlined(label({
	Font = THEME.TitleFont,
	Size = UDim2.new(1, -40, 0, 26),
	Position = UDim2.new(0, 20, 1, -36),
	MaxTextSize = 20,
	Parent = tasksModal,
}), 2)
local tasksScroll = scrollArea(tasksModal, 92)
tasksScroll.Visible = true

local function progressBar(parent, position, size)
	local back = create("Frame", {
		Size = size,
		Position = position,
		BackgroundColor3 = Color3.fromRGB(30, 30, 40),
		BackgroundTransparency = 0.3,
		Parent = parent,
	}, { corner(10) })
	strokeBorder(back, 2)
	local fill = create("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(120, 240, 90), Parent = back }, { corner(10) })
	local text = outlined(label({ Font = THEME.TitleFont, Size = UDim2.fromScale(1, 1), MaxTextSize = 16, ZIndex = 2, Parent = back }), 2)
	return fill, text
end

-- Era card
local eraCard = create("Frame", {
	LayoutOrder = 1,
	Size = UDim2.new(1, -16, 0, 132),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	Parent = tasksScroll,
}, {
	corner(18),
	create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(170, 110, 255), Color3.fromRGB(90, 40, 200)), Rotation = 90 }),
})
strokeBorder(eraCard)
label({ Text = "🏆", Rotation = -8, Size = UDim2.fromOffset(90, 90), Position = UDim2.fromOffset(14, 20), MaxTextSize = 70, Parent = eraCard })
local eraName = outlined(label({
	Font = THEME.TitleFont,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -130, 0, 36),
	Position = UDim2.fromOffset(116, 10),
	MaxTextSize = 30,
	Parent = eraCard,
}), 3)
local eraFill, eraText = progressBar(eraCard, UDim2.fromOffset(116, 54), UDim2.new(1, -136, 0, 26))
local eraReward = outlined(label({
	Font = THEME.TitleFont,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -130, 0, 24),
	Position = UDim2.fromOffset(116, 92),
	MaxTextSize = 18,
	Parent = eraCard,
}), 2)

-- Current task card
local currentCard = create("Frame", {
	LayoutOrder = 2,
	Size = UDim2.new(1, -16, 0, 96),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	Parent = tasksScroll,
}, {
	corner(18),
	create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 220, 90), Color3.fromRGB(240, 150, 20)), Rotation = 90 }),
})
strokeBorder(currentCard)
label({ Text = "📌", Rotation = -8, Size = UDim2.fromOffset(70, 70), Position = UDim2.fromOffset(20, 13), MaxTextSize = 56, Parent = currentCard })
local currentHeader = outlined(label({
	Font = THEME.TitleFont,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -130, 0, 26),
	Position = UDim2.fromOffset(110, 10),
	MaxTextSize = 22,
	Parent = currentCard,
}), 2.5)
local currentText = outlined(label({
	Font = THEME.TitleFont,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Size = UDim2.new(1, -130, 0, 48),
	Position = UDim2.fromOffset(110, 40),
	MaxTextSize = 19,
	Parent = currentCard,
}), 2)

-- Milestones
local milestoneWidgets = {}
for index, milestone in Config.Milestones do
	local cardFrame = create("Frame", {
		LayoutOrder = 10 + index,
		Size = UDim2.new(1, -16, 0, 92),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Parent = tasksScroll,
	}, {
		corner(16),
		create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(110, 200, 255), Color3.fromRGB(40, 120, 230)), Rotation = 90 }),
	})
	strokeBorder(cardFrame)
	label({ Text = milestone.Emoji, Rotation = -8, Size = UDim2.fromOffset(64, 64), Position = UDim2.fromOffset(14, 14), MaxTextSize = 50, Parent = cardFrame })
	outlined(label({
		Text = milestone.Text,
		Font = THEME.TitleFont,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -280, 0, 28),
		Position = UDim2.fromOffset(90, 10),
		MaxTextSize = 22,
		Parent = cardFrame,
	}), 2.5)
	local fill, text = progressBar(cardFrame, UDim2.fromOffset(90, 48), UDim2.new(1, -280, 0, 24))
	local action = button({
		Text = "",
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(160, 56),
		Position = UDim2.new(1, -14, 0.5, 0),
		Color = BUY_GREEN,
		MaxTextSize = 22,
		Radius = 12,
		Parent = cardFrame,
	}, function()
		local ok, success, message = pcall(function()
			return R.ClaimMilestone:InvokeServer(milestone.Id)
		end)
		if ok then
			tasksStatus.TextColor3 = success and Color3.fromRGB(120, 240, 120) or Color3.fromRGB(255, 110, 110)
			tasksStatus.Text = tostring(message or "")
		end
	end)
	action.TextStrokeTransparency = 0
	strokeBorder(action)
	milestoneWidgets[milestone.Id] = { Card = cardFrame, Fill = fill, Text = text, Button = action }
end

local function currentTaskInfo()
	local step = player:GetAttribute("TutorialStep") or 1
	local stepInfo = TUTORIAL[step]
	if stepInfo then
		return ("📌 TASK %d / %d"):format(step, #TUTORIAL), stepInfo.Text
	end
	local era = player:GetAttribute("Era") or 1
	if era > Config.LastPlayableEra then
		return "🎯 NEXT GOAL", "🎉 Era 1 complete! The City opens in the next update."
	end
	-- Sabse sasta agla upgrade suggest karo
	local best
	for _, category in Config.GearCategories do
		local equipped = Config.GetGear(player:GetAttribute("Equip_" .. category.Id) or "")
		local nextItem = equipped and Config.GetGear(category.Id .. "_" .. (equipped.Tier + 1) .. "_1")
		if nextItem and not player:GetAttribute("Owns_" .. nextItem.Id) and (not best or nextItem.Price < best.Price) then
			best = nextItem
		end
	end
	if best then
		return "🎯 NEXT GOAL", ("Save $%s for %s %s (%s)"):format(fmt(best.Price), best.Emoji, best.Name, Config.GearBonusText(best))
	end
	return "🎯 NEXT GOAL", ("Reach %s subscribers to finish Era %d!"):format(fmt(Config.Eras[era].Goal), era)
end

-- Kitne milestones claim karne ke liye ready hain
local function claimableCount()
	local count = 0
	for _, milestone in Config.Milestones do
		if not player:GetAttribute("Claimed_" .. milestone.Id) and (player:GetAttribute(milestone.Stat) or 0) >= milestone.Goal then
			count += 1
		end
	end
	return count
end

local function refreshTasks()
	local era = player:GetAttribute("Era") or 1
	local subs = player:GetAttribute("Subscribers") or 0
	local shownEra = math.min(era, Config.LastPlayableEra)
	local info = Config.Eras[shownEra]
	if era > Config.LastPlayableEra then
		eraName.Text = ("✅ ERA %d · %s"):format(shownEra, info.Name:upper())
		eraFill.Size = UDim2.fromScale(1, 1)
		eraText.Text = "COMPLETE!"
		eraReward.Text = "🏙️ The City opens in the next update!"
	else
		eraName.Text = ("ERA %d · %s"):format(shownEra, info.Name:upper())
		eraFill.Size = UDim2.fromScale(math.clamp(subs / info.Goal, 0, 1), 1)
		eraText.Text = ("%s / %s subscribers"):format(fmt(subs), fmt(info.Goal))
		eraReward.Text = "🔓 Reward: The City (Era 2)"
	end

	local header, text = currentTaskInfo()
	currentHeader.Text = header
	currentText.Text = text

	for _, milestone in Config.Milestones do
		local widget = milestoneWidgets[milestone.Id]
		local value = player:GetAttribute(milestone.Stat) or 0
		local claimed = player:GetAttribute("Claimed_" .. milestone.Id)
		widget.Fill.Size = UDim2.fromScale(math.clamp(value / milestone.Goal, 0, 1), 1)
		widget.Text.Text = ("%s / %s"):format(fmt(math.min(value, milestone.Goal)), fmt(milestone.Goal))
		if claimed then
			widget.Button.Text = "✅ CLAIMED"
			widget.Button.BackgroundColor3 = CARD_DISABLED
			widget.Button:SetAttribute("Disabled", true)
			widget.Card.LayoutOrder = 100 + table.find(Config.Milestones, milestone)
		elseif value >= milestone.Goal then
			widget.Button.Text = "🎁 CLAIM $" .. fmt(milestone.Reward)
			widget.Button.BackgroundColor3 = BUY_GREEN
			widget.Button:SetAttribute("Disabled", false)
			widget.Card.LayoutOrder = 5
		else
			widget.Button.Text = "💵 $" .. fmt(milestone.Reward)
			widget.Button.BackgroundColor3 = Color3.fromRGB(110, 110, 120)
			widget.Button:SetAttribute("Disabled", true)
			widget.Card.LayoutOrder = 10 + table.find(Config.Milestones, milestone)
		end
	end
end

local function openTasks()
	if tasksModal.Visible then
		hideModal(tasksModal)
		return
	end
	tasksStatus.Text = ""
	refreshTasks()
	tasksScroll.CanvasPosition = Vector2.zero
	showModal(tasksModal)
end

---------------------------------------------------------------------
-- Left side: lambe cartoon buttons (🛒 Shop, 📋 Tasks)
---------------------------------------------------------------------

local sideButtons = autoScale(create("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 14, 0.45, 0),
	Size = UDim2.fromOffset(190, 2 * 64 + 12),
	BackgroundTransparency = 1,
	Parent = gui,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
}))

local function iconButton(order, emoji, caption, color1, color2, onClick)
	local holder = create("Frame", { LayoutOrder = order, Size = UDim2.fromOffset(190, 64), BackgroundTransparency = 1, Parent = sideButtons })
	local glowStroke = create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = THEME.Gold,
		Thickness = 5,
		Transparency = 1,
		Parent = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = holder }, { corner(12) }),
	})
	local btn = button({
		Text = "",
		Size = UDim2.new(1, -8, 1, -8),
		Position = UDim2.fromOffset(4, 4),
		Color = Color3.fromRGB(255, 255, 255),
		Radius = 10,
		Parent = holder,
	}, onClick)
	create("UIGradient", { Color = ColorSequence.new(color1, color2), Rotation = 90, Parent = btn })
	strokeBorder(btn, 3.5)
	label({ Text = emoji, Rotation = -8, Size = UDim2.fromOffset(50, 50), Position = UDim2.fromOffset(6, 3), MaxTextSize = 40, Parent = btn })
	outlined(label({
		Text = caption,
		Font = DISPLAY_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -66, 1, -10),
		Position = UDim2.fromOffset(60, 5),
		MaxTextSize = 32,
		Parent = btn,
	}), 3)
	-- Red badge (jaise notification)
	local badge = create("Frame", {
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.new(1, -22, 0, -8),
		BackgroundColor3 = Color3.fromRGB(240, 40, 50),
		Visible = false,
		ZIndex = 4,
		Parent = holder,
	}, { corner(15) })
	strokeBorder(badge, 2.5)
	local badgeText = outlined(label({ Font = DISPLAY_FONT, Size = UDim2.fromScale(1, 1), MaxTextSize = 18, ZIndex = 5, Parent = badge }), 1.5)
	local pulse = TweenService:Create(
		glowStroke,
		TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0 }
	)
	return {
		Badge = badge,
		BadgeText = badgeText,
		SetPulse = function(on)
			if on then
				pulse:Play()
			else
				pulse:Cancel()
				glowStroke.Transparency = 1
			end
		end,
	}
end

local shopIcon = iconButton(1, "🛒", "Shop", Color3.fromRGB(120, 245, 80), Color3.fromRGB(40, 170, 40), openShop)
local tasksIcon = iconButton(2, "📋", "Tasks", Color3.fromRGB(110, 210, 255), Color3.fromRGB(30, 110, 230), openTasks)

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
--   • Bed/Desk/Chair/PC/Monitor/Keyboard/Mouse: rang aur material level ke hisaab se
--   • Camera (desk pe), Stand (tripod), Lights (ring light), Mic: naye models
--   • Brainrot levels: upar 🧠 tairta hai, ULTRA BRAINROT: rainbow chamakta hai 🌈
---------------------------------------------------------------------

local STYLE_PARTS = {
	Bed = { "BedFrame", "Blanket" },
	Desk = { "DeskTop" },
	Chair = { "GamingChairSeat", "GamingChairBack" },
	PC = { "PCTower" },
	Monitor = { "PCStation", "MonitorStand" },
	Keyboard = { "Keyboard" },
	Mouse = { "Mouse" },
}

local originals = {} -- [part] = { Color, Material } (NOOB level pe wapas lane ke liye)
local rainbowParts = {}
local gearFolder

local function equippedTier(categoryId)
	local item = Config.GetGear(player:GetAttribute("Equip_" .. categoryId) or "")
	return item and item.Tier or 1
end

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

local function tierColor(tier, fallback)
	local info = Config.Tiers[tier]
	if tier <= 3 then
		return fallback
	end
	return info.Color
end

local function brainrotTag(part, tier)
	if not Config.Tiers[tier].Brainrot then
		return
	end
	local tag = create("BillboardGui", {
		Adornee = part,
		Size = UDim2.fromOffset(34, 34),
		StudsOffset = Vector3.new(0, part.Size.Y / 2 + 1.2, 0),
		AlwaysOnTop = false,
		LightInfluence = 0,
		MaxDistance = 60,
		Parent = gearFolder,
	})
	label({ Text = "🧠", Size = UDim2.fromScale(1, 1), MaxTextSize = 28, Parent = tag })
	TweenService:Create(
		tag,
		TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ StudsOffset = Vector3.new(0, part.Size.Y / 2 + 1.7, 0) }
	):Play()
end

local function restyle(map)
	for categoryId, partNames in STYLE_PARTS do
		local tier = equippedTier(categoryId)
		local info = Config.Tiers[tier]
		for index, partName in partNames do
			local part = map:FindFirstChild(partName)
			if part then
				originals[part] = originals[part] or { Color = part.Color, Material = part.Material }
				if tier == 1 then
					part.Color = originals[part].Color
					part.Material = originals[part].Material
				else
					part.Color = tier == 2 and info.Color or (tier == 3 and Color3.fromRGB(35, 35, 45) or info.Color)
					part.Material = tier <= 3 and Enum.Material.SmoothPlastic or info.Material
					-- Monitor ka stand aur bed ka blanket thoda alag rang
					if index > 1 and tier >= 4 then
						part.Color = info.Color:Lerp(Color3.new(1, 1, 1), 0.3)
					end
					if info.Rainbow then
						table.insert(rainbowParts, part)
					end
				end
				if index == 1 then
					brainrotTag(part, tier)
				end
			end
		end
	end
	-- PC ki glow strip
	local glow = map:FindFirstChild("PCGlow")
	if glow then
		local tier = equippedTier("PC")
		glow.Color = tier >= 4 and Config.Tiers[tier].Color or Color3.fromRGB(80, 200, 255)
		glow.Transparency = tier == 1 and 1 or 0
		if Config.Tiers[tier].Rainbow then
			table.insert(rainbowParts, glow)
		end
	end
end

local function rebuildGear()
	if gearFolder then
		gearFolder:Destroy()
	end
	rainbowParts = {}
	local map = workspace:FindFirstChild("Bedroom")
	local desk = map and map:FindFirstChild("CameraDesk")
	if not desk then
		return
	end
	gearFolder = create("Folder", { Name = "MyGear", Parent = workspace })
	local floorY = 1
	local dark = Color3.fromRGB(30, 30, 35)
	local deskTop = desk.Position.Y + desk.Size.Y / 2

	restyle(map)

	-- 📷 Camera (desk pe, jab haath mein nahi hai)
	local cameraTier = equippedTier("Camera")
	local standTier = equippedTier("Stand")
	local baseY = deskTop
	if standTier == 1 then
		-- Stack of books
		local bookColors = { Color3.fromRGB(200, 60, 60), Color3.fromRGB(60, 120, 200), Color3.fromRGB(240, 190, 60) }
		for i, color in bookColors do
			localPart({ Size = Vector3.new(1.6, 0.3, 2.2), Position = Vector3.new(desk.Position.X, deskTop + 0.15 + (i - 1) * 0.3, desk.Position.Z + 1.2), Color = color })
		end
		baseY = deskTop + 0.9
	end
	if not player:GetAttribute("HoldingCamera") then
		local model = Config.CameraModel(cameraTier)
		local z = desk.Position.Z + (standTier == 1 and 1.2 or 0)
		local cameraPart = localPart({
			Size = model.Size,
			CFrame = CFrame.new(desk.Position.X, baseY + model.Size.Y / 2, z) * CFrame.Angles(0, math.rad(-90), 0),
			Color = model.Color,
			Material = model.Material,
		})
		if Config.Tiers[cameraTier].Rainbow then
			table.insert(rainbowParts, cameraPart)
		end
		if cameraTier > 1 then
			localPart({
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.25, model.Size.Y * 0.6, model.Size.Y * 0.6),
				CFrame = cameraPart.CFrame * CFrame.new(0, 0, -model.Size.Z / 2 - 0.1) * CFrame.Angles(0, math.rad(90), 0),
				Material = Enum.Material.Glass,
				Color = Color3.fromRGB(40, 90, 160),
			})
		end
		brainrotTag(cameraPart, cameraTier)
	end

	-- 📐 Stand (level 2+): tripod room mein
	if standTier >= 2 then
		local x, z = -11.5, 12.5
		local color = tierColor(standTier, dark)
		local material = standTier >= 5 and Config.Tiers[standTier].Material or Enum.Material.SmoothPlastic
		local height = 3.5 + standTier * 0.3
		local top = Vector3.new(x, floorY + height, z)
		for i = 0, 2 do
			local angle = math.rad(i * 120)
			local foot = Vector3.new(x + math.cos(angle) * 1.2, floorY, z + math.sin(angle) * 1.2)
			local leg = localPart({ Size = Vector3.new(0.15, 0.15, (top - foot).Magnitude), CFrame = CFrame.lookAt((foot + top) / 2, top), Color = color, Material = material })
			if Config.Tiers[standTier].Rainbow then
				table.insert(rainbowParts, leg)
			end
		end
		local head = localPart({ Size = Vector3.new(0.9, 0.25, 0.9), Position = top + Vector3.new(0, 0.2, 0), Color = color, Material = material })
		brainrotTag(head, standTier)
	end

	-- 💡 Lights (level 2+): ring light / softbox
	local lightTier = equippedTier("Lights")
	if lightTier >= 2 then
		local x, z = -12.5, 2.5
		local info = Config.Tiers[lightTier]
		local glowColor = lightTier <= 5 and Color3.fromRGB(255, 255, 255) or info.Color
		localPart({ Size = Vector3.new(1.6, 0.2, 1.6), Position = Vector3.new(x, floorY + 0.1, z), Color = dark })
		localPart({ Size = Vector3.new(0.2, 6, 0.2), Position = Vector3.new(x, floorY + 3.1, z), Color = dark })
		local size = 2.2 + lightTier * 0.25
		local ring = localPart({
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.2, size, size),
			Position = Vector3.new(x, floorY + 6.4 + size / 2, z),
			Material = Enum.Material.Neon,
			Color = glowColor,
		})
		create("PointLight", { Brightness = 0.8 + lightTier * 0.15, Range = 10 + lightTier * 1.5, Color = glowColor, Parent = ring })
		if info.Rainbow then
			table.insert(rainbowParts, ring)
		end
		brainrotTag(ring, lightTier)
	end

	-- 🎤 Mic (level 2+): PC desk pe
	local micTier = equippedTier("Mic")
	if micTier >= 2 then
		local x, z = 5.6, -13.8
		local top = 4.6
		local color = tierColor(micTier, Color3.fromRGB(25, 25, 30))
		local material = micTier >= 5 and Config.Tiers[micTier].Material or Enum.Material.SmoothPlastic
		localPart({ Size = Vector3.new(1, 0.15, 1), Position = Vector3.new(x, top + 0.08, z), Color = dark })
		localPart({ Size = Vector3.new(0.12, 1.4, 0.12), Position = Vector3.new(x, top + 0.8, z), Color = dark })
		local head = localPart({
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(1, 1, 1) * (0.55 + micTier * 0.06),
			Position = Vector3.new(x, top + 1.8, z),
			Color = color,
			Material = material,
		})
		if Config.Tiers[micTier].Rainbow then
			table.insert(rainbowParts, head)
		end
		brainrotTag(head, micTier)
	end
end

-- 🌈 ULTRA BRAINROT: rang ghoomte rehte hain
RunService.Heartbeat:Connect(function()
	if #rainbowParts == 0 then
		return
	end
	local hue = (os.clock() * 0.25) % 1
	for i, part in rainbowParts do
		part.Color = Color3.fromHSV((hue + i * 0.07) % 1, 0.9, 1)
	end
end)

task.spawn(function()
	workspace:WaitForChild("Bedroom"):WaitForChild("CameraDesk")
	rebuildGear()
end)

---------------------------------------------------------------------
-- PC se udte hue gains: chhota saaf text, ek ke baad ek (0.5 sec gap)
--   +13 VIEWS → (0.5s) → +2 SUBS → (0.5s) → +$6
---------------------------------------------------------------------

local FLOATERS = {
	Views = { Delay = 0, Format = "+%s VIEWS", X = -0.9 },
	Subscribers = { Delay = 0.5, Format = "+%s SUBS", X = 0 },
	Money = { Delay = 1, Format = "+$%s", X = 0.9 },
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
	local startOffset = Vector3.new(info.X, 1.9, 0.3)
	-- Size studs mein hai, isliye paas ya door se hamesha chhota aur saaf dikhega
	local billboard = create("BillboardGui", {
		Adornee = pc,
		Size = UDim2.new(2.4, 0, 0.5, 0),
		StudsOffset = startOffset,
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 60,
		Parent = gui,
	})
	local text = label({
		Text = info.Format:format(fmt(amount)),
		Font = THEME.TitleFont,
		TextColor3 = STAT_COLORS[field],
		TextStrokeColor3 = Color3.fromRGB(10, 10, 15),
		TextStrokeTransparency = 0.15,
		Size = UDim2.fromScale(1, 1),
		MaxTextSize = 40,
		Parent = billboard,
	})
	text.TextTransparency = 1
	text.TextStrokeTransparency = 1
	tween(text, 0.15, { TextTransparency = 0, TextStrokeTransparency = 0.15 })
	tween(billboard, 1.4, { StudsOffset = startOffset + Vector3.new(0, 1.8, 0) })
	task.delay(0.9, function()
		tween(text, 0.45, { TextTransparency = 1, TextStrokeTransparency = 1 })
	end)
	task.delay(1.45, function()
		billboard:Destroy()
	end)
end

local function queueFloater(field, amount)
	task.delay(FLOATERS[field].Delay, function()
		spawnFloater(field, amount)
		pulseStat(field)
	end)
end

---------------------------------------------------------------------
-- HUD refresh
---------------------------------------------------------------------

local lastTutorialStep = player:GetAttribute("TutorialStep") or 1

local function updateTask()
	local step = player:GetAttribute("TutorialStep") or 1
	local stepInfo = TUTORIAL[step]
	shopIcon.SetPulse(step == 5)
	local target = stepInfo and stepInfo.Target or nil
	if arrow.Target ~= target then
		task.spawn(setArrow, target)
	end
	if step ~= lastTutorialStep then
		lastTutorialStep = step
		if stepInfo then
			toast(("📌 TASK %d/%d: %s"):format(step, #TUTORIAL, stepInfo.Text), "info")
		else
			toast("🎉 Tutorial complete! Check 📋 TASKS for goals & rewards", "era")
		end
	end
	-- TASKS button pe red badge: tutorial chal raha ho ya reward claim karna ho
	local claimable = claimableCount()
	tasksIcon.Badge.Visible = claimable > 0 or stepInfo ~= nil
	tasksIcon.BadgeText.Text = claimable > 0 and tostring(claimable) or "!"
	tasksIcon.SetPulse(claimable > 0)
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
	statWidgets.Subscribers.Value.Text = fmt(player:GetAttribute("Subscribers") or 0)
	statWidgets.Money.Value.Text = "$" .. fmt(player:GetAttribute("Money") or 0)
	statWidgets.Views.Value.Text = fmt(player:GetAttribute("Views") or 0)

	recordHolder.Visible = player:GetAttribute("HoldingCamera") == true and not recording.Active
	updateTask()
	updateCounter()
	if shopModal.Visible then
		refreshShop()
	end
	if tasksModal.Visible then
		refreshTasks()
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
			queueFloater(name, delta)
		end
	end
	if name == "HoldingCamera" or name:sub(1, 6) == "Equip_" then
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

-- Pehli baar: current task batao
task.delay(1.5, function()
	local stepInfo = TUTORIAL[player:GetAttribute("TutorialStep") or 1]
	if stepInfo then
		toast(("📌 TASK %d/%d: %s"):format(player:GetAttribute("TutorialStep") or 1, #TUTORIAL, stepInfo.Text), "info")
	end
end)
