-- GameUI (LocalScript)
-- Creator choose karne ke baad ki saari UI:
--   HUD (money/subs/views + Era progress), tutorial tasks + chamakta arrow,
--   recording mini-game, Edit & Upload screen, Gear Shop, live views card, notifications,
--   aur room mein player ka apna gear (phone/webcam, tripod, ring light).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local R = {}
for _, name in { "Notify", "StartRecording", "SubmitRecording", "OpenEditor", "UploadVideo", "VideoProgress", "ShopOpened", "BuyGear", "EquipGear" } do
	R[name] = Remotes:WaitForChild(name)
end

local fmt = Config.FormatNumber
local rng = Random.new()

local THEME = {
	Panel = Color3.fromRGB(26, 26, 42),
	PanelLight = Color3.fromRGB(44, 44, 68),
	Accent = Color3.fromRGB(255, 55, 85),
	Text = Color3.fromRGB(255, 255, 255),
	Muted = Color3.fromRGB(175, 175, 200),
	Good = Color3.fromRGB(40, 200, 110),
	Gold = Color3.fromRGB(255, 190, 40),
	Disabled = Color3.fromRGB(80, 80, 95),
	TitleFont = Enum.Font.FredokaOne,
	BodyFont = Enum.Font.GothamBold,
}

local TOAST_COLORS = {
	info = Color3.fromRGB(60, 60, 95),
	success = THEME.Good,
	warn = Color3.fromRGB(230, 130, 30),
	viral = Color3.fromRGB(150, 60, 255),
	era = THEME.Gold,
}

local TUTORIAL = {
	{ Text = "Go to your camera 📷 and record a video", Target = "CameraStation" },
	{ Text = "Go to your PC 💻 to edit & upload", Target = "PCStation" },
	{ Text = "Watch the views roll in! 👀", Target = nil },
	{ Text = "Open the 🛒 SHOP (button on the left) to see what you can earn", Target = nil },
}

-- Creator choose hone tak wait karo (IntroUI pehle chalega)
while not player:GetAttribute("Character") do
	player:GetAttributeChangedSignal("Character"):Wait()
end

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

local function tween(instance, time, goal)
	local t = TweenService:Create(instance, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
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
		corner(10),
		scale,
		create("UITextSizeConstraint", { MaxTextSize = maxSize }),
		create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
	})
	btn.MouseEnter:Connect(function()
		tween(scale, 0.12, { Scale = 1.05 })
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
	local frame = create("Frame", props, {
		corner(16),
		create("UIStroke", { Color = THEME.PanelLight, Thickness = 2 }),
	})
	return frame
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
	local value = math.clamp(math.min(size.X / 1280, size.Y / 720), 0.55, 1)
	currentScale = value
	for _, s in scalers do
		s.Scale = value
	end
end

---------------------------------------------------------------------
-- Top: Era progress + stats
---------------------------------------------------------------------

local top = autoScale(create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 6),
	Size = UDim2.fromOffset(460, 96),
	BackgroundTransparency = 1,
	Parent = gui,
}))

local eraPanel = panel({ Size = UDim2.fromOffset(460, 52), Parent = top })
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

local statsRow = create("Frame", {
	Size = UDim2.fromOffset(460, 36),
	Position = UDim2.fromOffset(0, 58),
	BackgroundTransparency = 1,
	Parent = top,
}, {
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
	}),
})

local function statPill()
	local pill = panel({ Size = UDim2.fromOffset(148, 36), Parent = statsRow })
	return label({
		Font = THEME.TitleFont,
		Size = UDim2.new(1, -12, 1, -8),
		Position = UDim2.fromOffset(6, 4),
		MaxTextSize = 20,
		Parent = pill,
	})
end
local moneyLabel = statPill()
local subsLabel = statPill()
local viewsLabel = statPill()

---------------------------------------------------------------------
-- Notifications (toasts)
---------------------------------------------------------------------

local toastArea = autoScale(create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 110),
	Size = UDim2.fromOffset(520, 220),
	BackgroundTransparency = 1,
	Parent = gui,
}, {
	create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 6),
	}),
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
-- Left: Task / Next goal box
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
-- Right: live video card
---------------------------------------------------------------------

local videoCard = autoScale(panel({
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -12, 0.55, 0),
	Size = UDim2.fromOffset(280, 96),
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
	local ratio = total > 0 and views / total or 0
	tween(videoBarFill, 0.4, { Size = UDim2.fromScale(ratio, 1) })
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
local function newModal(width, height)
	local frame = autoScale(panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.55),
		Size = UDim2.fromOffset(width, height),
		Visible = false,
		ZIndex = 5,
		Parent = gui,
	}))
	return frame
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

local function closeButton(frame)
	button({
		Text = "✕",
		Size = UDim2.fromOffset(36, 36),
		Position = UDim2.new(1, -46, 0, 10),
		Color = THEME.PanelLight,
		Parent = frame,
	}, function()
		hideModal(frame)
	end)
end

---------------------------------------------------------------------
-- Recording mini-game
---------------------------------------------------------------------

local recordModal = newModal(540, 300)
label({
	Text = "🎥 RECORDING...",
	Font = THEME.TitleFont,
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
	recording.Active = false
	shotLabel.Text = "🎬 THAT'S A WRAP!"
	local ok, success, hits = pcall(function()
		return R.SubmitRecording:InvokeServer(recording.Hits)
	end)
	if ok and success then
		local stars = string.rep("⭐", hits) .. string.rep("☆", Config.Recording.Shots - hits)
		resultLabel.Text = "Footage quality: " .. stars
		toast("🎞️ Footage saved! Now go to your PC 💻 to edit", "success")
	else
		resultLabel.Text = "⚠️ Recording failed, try again!"
	end
	task.wait(1.6)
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
	if not processed and input.KeyCode == Enum.KeyCode.Space and recording.Active then
		shoot()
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
-- Edit & Upload
---------------------------------------------------------------------

local editorModal = newModal(540, 380)
closeButton(editorModal)
label({
	Text = "✂️ EDIT & UPLOAD",
	Font = THEME.TitleFont,
	Size = UDim2.new(1, -100, 0, 40),
	Position = UDim2.fromOffset(50, 14),
	MaxTextSize = 32,
	Parent = editorModal,
})
label({
	Text = "Pick a title for your video. A good title = more views!",
	TextColor3 = THEME.Muted,
	Size = UDim2.new(1, -40, 0, 22),
	Position = UDim2.fromOffset(20, 58),
	MaxTextSize = 17,
	Parent = editorModal,
})

local editor = { Selected = nil, Busy = false, Buttons = {} }

local function selectTitle(index)
	editor.Selected = index
	for i, btn in editor.Buttons do
		btn.BackgroundColor3 = (i == index) and THEME.Accent or THEME.PanelLight
	end
end

for i = 1, 3 do
	editor.Buttons[i] = button({
		Text = "",
		Font = THEME.BodyFont,
		Size = UDim2.new(1, -60, 0, 44),
		Position = UDim2.fromOffset(30, 92 + (i - 1) * 52),
		Color = THEME.PanelLight,
		MaxTextSize = 18,
		Parent = editorModal,
	}, function()
		if not editor.Busy then
			selectTitle(i)
		end
	end)
end

local editorStatus = label({
	Font = THEME.TitleFont,
	Size = UDim2.new(1, -40, 0, 24),
	Position = UDim2.fromOffset(20, 252),
	MaxTextSize = 20,
	Parent = editorModal,
})
local uploadBarBack = create("Frame", {
	Size = UDim2.new(1, -60, 0, 12),
	Position = UDim2.fromOffset(30, 282),
	BackgroundColor3 = THEME.PanelLight,
	Visible = false,
	Parent = editorModal,
}, { corner(6) })
local uploadBarFill = create("Frame", {
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = THEME.Good,
	Parent = uploadBarBack,
}, { corner(6) })

button({
	Text = "📤 UPLOAD",
	AnchorPoint = Vector2.new(0.5, 0),
	Size = UDim2.fromOffset(220, 50),
	Position = UDim2.new(0.5, 0, 0, 312),
	MaxTextSize = 28,
	Parent = editorModal,
}, function()
	if editor.Busy then
		return
	end
	if not editor.Selected then
		editorStatus.Text = "👆 Pick a title first!"
		return
	end
	editor.Busy = true
	local ok, success, feedback = pcall(function()
		return R.UploadVideo:InvokeServer(editor.Selected)
	end)
	if not (ok and success) then
		editorStatus.Text = "⚠️ Something went wrong, try again"
		editor.Busy = false
		return
	end
	editorStatus.Text = feedback or "Uploading..."
	uploadBarBack.Visible = true
	uploadBarFill.Size = UDim2.fromScale(0, 1)
	tween(uploadBarFill, Config.Video.UploadTime, { Size = UDim2.fromScale(1, 1) }).Completed:Wait()
	hideModal(editorModal)
	toast("📤 Uploaded! Views are coming in...", "success")
	editor.Busy = false
end)

R.OpenEditor.OnClientEvent:Connect(function(titles)
	if editor.Busy then
		return
	end
	for i, btn in editor.Buttons do
		btn.Text = tostring(titles[i] or "")
	end
	selectTitle(nil)
	editorStatus.Text = ""
	uploadBarBack.Visible = false
	showModal(editorModal)
end)

---------------------------------------------------------------------
-- Gear Shop
---------------------------------------------------------------------

local shopModal = newModal(540, 120 + #Config.Gear * 70)
closeButton(shopModal)
label({
	Text = "🛒 GEAR SHOP",
	Font = THEME.TitleFont,
	Size = UDim2.new(1, -100, 0, 40),
	Position = UDim2.fromOffset(50, 14),
	MaxTextSize = 32,
	Parent = shopModal,
})
local shopStatus = label({
	Font = THEME.TitleFont,
	Size = UDim2.new(1, -40, 0, 24),
	Position = UDim2.new(0, 20, 1, -40),
	MaxTextSize = 18,
	Parent = shopModal,
})

local shopRows = {}
for index, gear in Config.Gear do
	local row = create("Frame", {
		Size = UDim2.new(1, -40, 0, 60),
		Position = UDim2.fromOffset(20, 64 + (index - 1) * 70),
		BackgroundColor3 = THEME.PanelLight,
		Parent = shopModal,
	}, { corner(12) })
	label({
		Text = gear.Emoji,
		Size = UDim2.fromOffset(50, 50),
		Position = UDim2.fromOffset(6, 5),
		MaxTextSize = 36,
		Parent = row,
	})
	label({
		Text = gear.Name,
		Font = THEME.TitleFont,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -230, 0, 26),
		Position = UDim2.fromOffset(62, 6),
		MaxTextSize = 22,
		Parent = row,
	})
	label({
		Text = Config.GearBonusText(gear),
		TextColor3 = THEME.Muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -230, 0, 20),
		Position = UDim2.fromOffset(62, 34),
		MaxTextSize = 16,
		Parent = row,
	})
	local action
	action = button({
		Text = "",
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(150, 42),
		Position = UDim2.new(1, -10, 0.5, 0),
		MaxTextSize = 20,
		Parent = row,
	}, function()
		local remote = player:GetAttribute("Owns_" .. gear.Id) and R.EquipGear or R.BuyGear
		local ok, success, message = pcall(function()
			return remote:InvokeServer(gear.Id)
		end)
		if ok then
			shopStatus.TextColor3 = success and THEME.Good or THEME.Accent
			shopStatus.Text = tostring(message or "")
		end
	end)
	shopRows[gear.Id] = action
end

local function refreshShop()
	local money = player:GetAttribute("Money") or 0
	for _, gear in Config.Gear do
		local action = shopRows[gear.Id]
		if gear.Kind == "Accessory" and player:GetAttribute("Owns_" .. gear.Id) then
			action.Text = "✅ OWNED"
			action.BackgroundColor3 = THEME.Disabled
			action:SetAttribute("Disabled", true)
		elseif player:GetAttribute("Camera") == gear.Id then
			action.Text = "✅ EQUIPPED"
			action.BackgroundColor3 = THEME.Disabled
			action:SetAttribute("Disabled", true)
		elseif player:GetAttribute("Owns_" .. gear.Id) then
			action.Text = "EQUIP"
			action.BackgroundColor3 = THEME.PanelLight
			action:SetAttribute("Disabled", false)
		else
			action.Text = "BUY $" .. fmt(gear.Price)
			action.BackgroundColor3 = money >= gear.Price and THEME.Good or THEME.Disabled
			action:SetAttribute("Disabled", false)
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
	showModal(shopModal)
	R.ShopOpened:FireServer()
end

-- 🛒 SHOP button (task box ke upar)
local shopButtonHolder = autoScale(create("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.55, -76),
	Size = UDim2.fromOffset(140, 48),
	BackgroundTransparency = 1,
	Parent = gui,
}))
local shopButton = button({
	Text = "🛒 SHOP",
	Size = UDim2.fromScale(1, 1),
	Color = THEME.Good,
	MaxTextSize = 26,
	Parent = shopButtonHolder,
}, openShop)
local shopButtonStroke = create("UIStroke", {
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Color = THEME.Gold,
	Thickness = 4,
	Transparency = 1,
	Parent = shopButton,
})
local shopPulse = TweenService:Create(
	shopButtonStroke,
	TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{ Transparency = 0 }
)

---------------------------------------------------------------------
-- Tutorial arrow (player se target tak chamakti line + ⬇️ marker)
---------------------------------------------------------------------

local arrow = { Target = nil, Instances = {} }

local function findStation(name)
	local map = workspace:FindFirstChild("Bedroom") or workspace:WaitForChild("Bedroom", 10)
	return map and map:FindFirstChild(name, true)
end

local function clearArrow()
	for _, instance in arrow.Instances do
		instance:Destroy()
	end
	arrow.Instances = {}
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

	local a0 = create("Attachment", { Parent = root })
	local a1 = create("Attachment", { Parent = part })
	local beam = create("Beam", {
		Attachment0 = a0,
		Attachment1 = a1,
		Width0 = 0.4,
		Width1 = 0.4,
		FaceCamera = true,
		LightEmission = 1,
		Color = ColorSequence.new(THEME.Gold),
		Transparency = NumberSequence.new(0.2),
		Parent = root,
	})
	local billboard = create("BillboardGui", {
		Size = UDim2.fromOffset(80, 80),
		StudsOffset = Vector3.new(0, 3, 0),
		AlwaysOnTop = true,
		Parent = part,
	})
	label({ Text = "⬇️", Size = UDim2.fromScale(1, 1), MaxTextSize = 60, Parent = billboard })
	TweenService:Create(
		billboard,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ StudsOffset = Vector3.new(0, 4, 0) }
	):Play()

	arrow.Instances = { a0, a1, beam, billboard }
end

player.CharacterAdded:Connect(function(character)
	character:WaitForChild("HumanoidRootPart")
	setArrow(arrow.Target)
end)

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
	if step == 4 then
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
	moneyLabel.Text = "💰 $" .. fmt(player:GetAttribute("Money") or 0)
	subsLabel.Text = "👥 " .. fmt(subs)
	viewsLabel.Text = "👀 " .. fmt(player:GetAttribute("Views") or 0)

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

	updateTask()
	updateCounter()
	if shopModal.Visible then
		refreshShop()
	end
end

---------------------------------------------------------------------
-- Room mein player ka apna gear (sirf isi player ko dikhta hai)
---------------------------------------------------------------------

local CAMERA_MODELS = {
	Phone = { Size = Vector3.new(0.8, 1.4, 0.2), Color = Color3.fromRGB(10, 10, 10) },
	Webcam = { Size = Vector3.new(1.2, 0.8, 0.8), Color = Color3.fromRGB(60, 60, 70) },
	VlogCam = { Size = Vector3.new(1.6, 1.1, 1), Color = Color3.fromRGB(20, 20, 20) },
}

local gearFolder
local function localPart(props)
	props.Anchored = true
	props.CanCollide = false
	props.CanQuery = false
	props.CanTouch = false
	props.Material = props.Material or Enum.Material.SmoothPlastic
	props.Parent = gearFolder
	return create("Part", props)
end

local function rebuildGear()
	if gearFolder then
		gearFolder:Destroy()
	end
	local map = workspace:FindFirstChild("Bedroom")
	local box = map and map:FindFirstChild("CameraStation")
	if not box then
		return
	end
	gearFolder = create("Folder", { Name = "MyGear", Parent = workspace })

	local base = box.Position
	local hasTripod = player:GetAttribute("Owns_Tripod")
	local model = CAMERA_MODELS[player:GetAttribute("Camera")] or CAMERA_MODELS.Phone
	local deviceY

	if hasTripod then
		-- Tripod mil gaya: box chhupao, tripod lagao
		box.Transparency = 1
		local floorY = base.Y - box.Size.Y / 2
		localPart({ Size = Vector3.new(2, 0.3, 2), Position = Vector3.new(base.X, floorY + 0.15, base.Z), Color = Color3.fromRGB(30, 30, 30) })
		localPart({ Size = Vector3.new(0.3, 4.5, 0.3), Position = Vector3.new(base.X, floorY + 2.55, base.Z), Color = Color3.fromRGB(30, 30, 30) })
		deviceY = floorY + 4.8 + model.Size.Y / 2
	else
		box.Transparency = 0
		deviceY = base.Y + box.Size.Y / 2 + model.Size.Y / 2
	end

	local device = localPart({ Size = model.Size, Position = Vector3.new(base.X, deviceY, base.Z), Color = model.Color })
	if player:GetAttribute("Camera") ~= "Phone" then
		-- lens
		localPart({
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.3, model.Size.Y * 0.6, model.Size.Y * 0.6),
			CFrame = CFrame.new(device.Position + Vector3.new(0, 0, model.Size.Z / 2 + 0.15)) * CFrame.Angles(0, math.rad(90), 0),
			Material = Enum.Material.Glass,
			Color = Color3.fromRGB(40, 90, 160),
		})
	end

	if player:GetAttribute("Owns_RingLight") then
		local ring = localPart({
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.2, 3, 3),
			CFrame = CFrame.new(device.Position + Vector3.new(0, 0, -0.5)) * CFrame.Angles(0, math.rad(90), 0),
			Material = Enum.Material.Neon,
			Color = Color3.fromRGB(255, 255, 255),
		})
		create("PointLight", { Brightness = 1, Range = 12, Parent = ring })
	end
end

task.spawn(function()
	workspace:WaitForChild("Bedroom"):WaitForChild("CameraStation")
	rebuildGear()
end)

player.AttributeChanged:Connect(function(name)
	if name == "Camera" or name:sub(1, 5) == "Owns_" then
		rebuildGear()
	end
	updateHud()
end)
R.Notify.OnClientEvent:Connect(toast)

workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
updateScale()
updateHud()
