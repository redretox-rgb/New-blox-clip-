-- IntroUI (LocalScript)
-- Game start hone pe: Welcome Screen → 3 Tutorial Slides → Character Select
-- Saari UI code se banti hai, Studio mein kuch design karne ki zaroorat nahi.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local Characters = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Characters"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local GetProfile = Remotes:WaitForChild("GetProfile")
local ChooseCharacter = Remotes:WaitForChild("ChooseCharacter")

local THEME = {
	Background = Color3.fromRGB(12, 12, 22),
	Panel = Color3.fromRGB(26, 26, 42),
	PanelLight = Color3.fromRGB(40, 40, 62),
	Accent = Color3.fromRGB(255, 55, 85),
	Text = Color3.fromRGB(255, 255, 255),
	Muted = Color3.fromRGB(175, 175, 200),
	Disabled = Color3.fromRGB(80, 80, 95),
	TitleFont = Enum.Font.FredokaOne,
	BodyFont = Enum.Font.GothamBold,
}

local SLIDES = {
	{ Emoji = "🎭", Title = "Pick your creator", Text = "Every creator lives a different life!" },
	{ Emoji = "🎥", Title = "Make videos", Text = "Shoot, upload and rack up views!" },
	{ Emoji = "💰", Title = "Become a LEGEND", Text = "Earn money, upgrade and reach the top!" },
}

---------------------------------------------------------------------
-- Chhote helpers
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
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 16) })
end

local function label(props)
	local maxSize = props.MaxTextSize or 32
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

local function tween(instance, time, goal)
	local t = TweenService:Create(instance, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function button(props, onClick)
	local color = props.Color or THEME.Accent
	props.Color = nil
	local maxSize = props.MaxTextSize or 28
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
		corner(14),
		scale,
		create("UITextSizeConstraint", { MaxTextSize = maxSize }),
		create("UIPadding", { PaddingLeft = UDim.new(0.05, 0), PaddingRight = UDim.new(0.05, 0) }),
	})
	btn.MouseEnter:Connect(function()
		tween(scale, 0.12, { Scale = 1.06 })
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

local function showToast(text, color)
	local toastGui = create("ScreenGui", {
		Name = "Toast",
		ResetOnSpawn = false,
		DisplayOrder = 20,
		Parent = player:WaitForChild("PlayerGui"),
	})
	local toast = label({
		Text = text,
		Size = UDim2.fromScale(0.5, 0.08),
		Position = UDim2.fromScale(0.5, -0.1),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 0,
		BackgroundColor3 = color or THEME.Accent,
		Font = THEME.TitleFont,
		MaxTextSize = 30,
		Parent = toastGui,
	})
	corner(14).Parent = toast
	create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }).Parent = toast
	tween(toast, 0.4, { Position = UDim2.fromScale(0.5, 0.04) })
	task.delay(3.5, function()
		tween(toast, 0.4, { Position = UDim2.fromScale(0.5, -0.1) }).Completed:Wait()
		toastGui:Destroy()
	end)
end

---------------------------------------------------------------------
-- Returning player? To intro skip karo
---------------------------------------------------------------------

local profile
do
	local ok, result = pcall(function()
		return GetProfile:InvokeServer()
	end)
	if ok then
		profile = result
	else
		warn("[IntroUI] Profile load nahi hua:", result)
	end
end

if profile and profile.Character and Characters.Get(profile.Character) then
	local character = Characters.Get(profile.Character)
	showToast(("Welcome back, %s %s!"):format(character.Emoji, character.Name), character.Color)
	return
end

---------------------------------------------------------------------
-- Main GUI
---------------------------------------------------------------------

local gui = create("ScreenGui", {
	Name = "IntroUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 10,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = player:WaitForChild("PlayerGui"),
})

local background = create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = THEME.Background,
	Parent = gui,
}, {
	create("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(40, 10, 60), Color3.fromRGB(10, 20, 50)),
		Rotation = 45,
	}),
	-- Upar Roblox ke buttons (menu, chat) ke liye jagah chhodo
	create("UIPadding", {
		PaddingTop = UDim.new(0, 64),
		PaddingBottom = UDim.new(0, 12),
	}),
})

-- Har screen ek CanvasGroup hai, taaki fade in/out kar sakein
local function newScreen(name)
	local screen = create("CanvasGroup", {
		Name = name,
		Size = UDim2.fromScale(0.92, 0.88),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = THEME.Panel,
		GroupTransparency = 1,
		Visible = false,
		Parent = background,
	}, {
		corner(24),
		create("UISizeConstraint", { MaxSize = Vector2.new(1000, 640) }),
		create("UIStroke", { Color = THEME.PanelLight, Thickness = 3 }),
	})
	return screen
end

local currentScreen
local function showScreen(screen)
	if currentScreen then
		local old = currentScreen
		tween(old, 0.25, { GroupTransparency = 1 }).Completed:Wait()
		old.Visible = false
	end
	currentScreen = screen
	screen.Visible = true
	tween(screen, 0.3, { GroupTransparency = 0 })
end

---------------------------------------------------------------------
-- Screen 1: Welcome
---------------------------------------------------------------------

local welcome = newScreen("Welcome")

label({
	Text = "🎬 VIRAL LIFE 🎬",
	Font = THEME.TitleFont,
	Size = UDim2.fromScale(0.9, 0.2),
	Position = UDim2.fromScale(0.05, 0.12),
	MaxTextSize = 80,
	Parent = welcome,
})
label({
	Text = "Start in a tiny bedroom...\nand become the biggest creator in the world! 🏆",
	TextColor3 = THEME.Muted,
	Size = UDim2.fromScale(0.8, 0.22),
	Position = UDim2.fromScale(0.1, 0.38),
	MaxTextSize = 34,
	Parent = welcome,
})

---------------------------------------------------------------------
-- Screen 2: Tutorial slides
---------------------------------------------------------------------

local slidesScreen = newScreen("Slides")
local slideIndex = 1

local slideEmoji = label({
	Size = UDim2.fromScale(0.3, 0.3),
	Position = UDim2.fromScale(0.35, 0.08),
	MaxTextSize = 140,
	Parent = slidesScreen,
})
local slideTitle = label({
	Font = THEME.TitleFont,
	Size = UDim2.fromScale(0.8, 0.12),
	Position = UDim2.fromScale(0.1, 0.42),
	MaxTextSize = 54,
	Parent = slidesScreen,
})
local slideText = label({
	TextColor3 = THEME.Muted,
	Size = UDim2.fromScale(0.8, 0.1),
	Position = UDim2.fromScale(0.1, 0.56),
	MaxTextSize = 30,
	Parent = slidesScreen,
})
local dots = label({
	TextColor3 = THEME.Muted,
	Size = UDim2.fromScale(0.3, 0.06),
	Position = UDim2.fromScale(0.35, 0.68),
	MaxTextSize = 26,
	Parent = slidesScreen,
})

---------------------------------------------------------------------
-- Screen 3: Character Select
---------------------------------------------------------------------

local selectScreen = newScreen("CharacterSelect")
local selectedIndex = Characters.GetRecommended().Index

label({
	Text = "🎭 CHOOSE YOUR CREATOR LIFE 🎭",
	Font = THEME.TitleFont,
	Size = UDim2.fromScale(0.9, 0.1),
	Position = UDim2.fromScale(0.05, 0.03),
	MaxTextSize = 48,
	Parent = selectScreen,
})

-- Left side: character "avatar" (abhi emoji, baad mein 3D model)
local avatarCircle = create("Frame", {
	Size = UDim2.fromScale(0.3, 0.5),
	Position = UDim2.fromScale(0.05, 0.17),
	BackgroundColor3 = THEME.PanelLight,
	Parent = selectScreen,
}, {
	corner(999),
	create("UIAspectRatioConstraint", { AspectRatio = 1 }),
	create("UIStroke", { Thickness = 6, Color = THEME.Accent }),
})
local avatarEmoji = label({
	Size = UDim2.fromScale(0.8, 0.8),
	Position = UDim2.fromScale(0.1, 0.1),
	MaxTextSize = 160,
	Parent = avatarCircle,
})
local avatarStroke = avatarCircle:FindFirstChildOfClass("UIStroke")

-- Right side: info
local infoFrame = create("Frame", {
	Size = UDim2.fromScale(0.55, 0.58),
	Position = UDim2.fromScale(0.4, 0.14),
	BackgroundTransparency = 1,
	Parent = selectScreen,
}, {
	create("UIListLayout", {
		Padding = UDim.new(0.02, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})

local function infoLine(order, heightScale, maxSize, font, color)
	return label({
		LayoutOrder = order,
		Size = UDim2.fromScale(1, heightScale),
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = font or THEME.BodyFont,
		TextColor3 = color or THEME.Text,
		MaxTextSize = maxSize,
		Parent = infoFrame,
	})
end

local tagLabel = infoLine(1, 0.09, 22, THEME.BodyFont, THEME.Accent)
local nameLabel = infoLine(2, 0.17, 52, THEME.TitleFont)
local taglineLabel = infoLine(3, 0.1, 26, THEME.BodyFont, THEME.Muted)
local contentLabel = infoLine(4, 0.1, 24)
local gameplayLabel = infoLine(5, 0.1, 24)
local dreamLabel = infoLine(6, 0.1, 24)
local difficultyLabel = infoLine(7, 0.1, 24)

local statusLabel = label({
	Text = "",
	TextColor3 = THEME.Accent,
	Size = UDim2.fromScale(0.9, 0.05),
	Position = UDim2.fromScale(0.05, 0.72),
	MaxTextSize = 22,
	Parent = selectScreen,
})

label({
	Text = "💡 You can try other creator lives later",
	TextColor3 = THEME.Muted,
	Size = UDim2.fromScale(0.9, 0.05),
	Position = UDim2.fromScale(0.05, 0.93),
	MaxTextSize = 18,
	Parent = selectScreen,
})

local startButton -- neeche banega

local function renderCharacter()
	local character = Characters.List[selectedIndex]
	avatarEmoji.Text = character.Emoji
	avatarStroke.Color = character.Color
	tween(avatarCircle, 0.25, { BackgroundColor3 = character.Color:Lerp(THEME.Panel, 0.6) })

	tagLabel.Text = character.Tag or ""
	nameLabel.Text = character.Name:upper()
	taglineLabel.Text = '"' .. character.Tagline .. '"'
	contentLabel.Text = "🎥 Content:  " .. character.Content
	gameplayLabel.Text = "🎮 Gameplay: " .. character.Gameplay
	dreamLabel.Text = "🏝️ Dream:    " .. character.Dream
	local filled = string.rep("●", character.Difficulty) .. string.rep("○", 5 - character.Difficulty)
	difficultyLabel.Text = ("⭐ Difficulty: %s %s"):format(filled, Characters.DifficultyNames[character.Difficulty])
	statusLabel.Text = ""

	if character.Available then
		startButton.Text = "▶ START CAREER"
		startButton.BackgroundColor3 = THEME.Accent
		startButton:SetAttribute("Disabled", false)
	else
		startButton.Text = "🔒 COMING SOON"
		startButton.BackgroundColor3 = THEME.Disabled
		startButton:SetAttribute("Disabled", true)
	end
end

local function changeSelection(delta)
	local count = #Characters.List
	selectedIndex = (selectedIndex - 1 + delta) % count + 1
	renderCharacter()
end

local starting = false
local function startCareer(character)
	if starting then
		return
	end
	starting = true
	startButton.Text = "⏳ Loading..."
	startButton:SetAttribute("Disabled", true)

	local ok, success, message = pcall(function()
		return ChooseCharacter:InvokeServer(character.Id)
	end)

	if ok and success then
		tween(currentScreen, 0.3, { GroupTransparency = 1 })
		tween(background, 0.5, { BackgroundTransparency = 1 }).Completed:Wait()
		gui:Destroy()
		showToast(("%s %s's career begins! Era 1: Bedroom Days"):format(character.Emoji, character.Name), character.Color)
	else
		starting = false
		statusLabel.Text = "⚠️ " .. tostring(ok and message or "Couldn't reach the server. Please try again")
		renderCharacter()
	end
end

button({
	Text = "◀",
	Size = UDim2.fromScale(0.08, 0.1),
	Position = UDim2.fromScale(0.05, 0.79),
	Color = THEME.PanelLight,
	MaxTextSize = 40,
	Parent = selectScreen,
}, function()
	changeSelection(-1)
end)

button({
	Text = "▶",
	Size = UDim2.fromScale(0.08, 0.1),
	Position = UDim2.fromScale(0.87, 0.79),
	Color = THEME.PanelLight,
	MaxTextSize = 40,
	Parent = selectScreen,
}, function()
	changeSelection(1)
end)

startButton = button({
	Text = "▶ START CAREER",
	Size = UDim2.fromScale(0.34, 0.11),
	Position = UDim2.fromScale(0.15, 0.785),
	MaxTextSize = 34,
	Parent = selectScreen,
}, function()
	startCareer(Characters.List[selectedIndex])
end)

button({
	Text = "🎲 Not sure? Pick for me!",
	Size = UDim2.fromScale(0.34, 0.11),
	Position = UDim2.fromScale(0.51, 0.785),
	Color = THEME.PanelLight,
	MaxTextSize = 22,
	Parent = selectScreen,
}, function()
	local recommended = Characters.GetRecommended()
	selectedIndex = recommended.Index
	renderCharacter()
	task.wait(0.4)
	startCareer(recommended)
end)

---------------------------------------------------------------------
-- Welcome + Slides ke buttons
---------------------------------------------------------------------

local function renderSlide()
	local slide = SLIDES[slideIndex]
	slideEmoji.Text = slide.Emoji
	slideTitle.Text = slide.Title
	slideText.Text = slide.Text
	local dotText = {}
	for i = 1, #SLIDES do
		table.insert(dotText, i == slideIndex and "●" or "○")
	end
	dots.Text = table.concat(dotText, "  ")
end

local nextButton
local function onNext()
	if slideIndex < #SLIDES then
		slideIndex += 1
		renderSlide()
		if slideIndex == #SLIDES then
			nextButton.Text = "CHOOSE CREATOR ▶"
		end
	else
		renderCharacter()
		showScreen(selectScreen)
	end
end

nextButton = button({
	Text = "NEXT ▶",
	Size = UDim2.fromScale(0.3, 0.12),
	Position = UDim2.fromScale(0.62, 0.8),
	Parent = slidesScreen,
}, onNext)

button({
	Text = "SKIP",
	Size = UDim2.fromScale(0.2, 0.12),
	Position = UDim2.fromScale(0.08, 0.8),
	Color = THEME.PanelLight,
	Parent = slidesScreen,
}, function()
	renderCharacter()
	showScreen(selectScreen)
end)

button({
	Text = "▶ LET'S GO",
	Size = UDim2.fromScale(0.36, 0.14),
	Position = UDim2.fromScale(0.32, 0.7),
	MaxTextSize = 40,
	Parent = welcome,
}, function()
	renderSlide()
	showScreen(slidesScreen)
end)

-- Start!
renderCharacter()
showScreen(welcome)
